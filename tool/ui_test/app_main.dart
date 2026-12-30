// 界面自动测试的入口：照常启动应用，另开一个只有本机能连的端口，告诉 run.dart
// 控件在窗口的什么位置、出过什么错。点击和按键不经过这里，都由系统发。
//
// 正式版从 lib/main.dart 编译，不含这个文件。用法见 run.dart。
import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:ffi' as c;
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:password_vault/core/theme/glass.dart';
import 'package:password_vault/main.dart' as app;

import 'peer.dart';

final _errors = <String>[];

const _icons = {
  'back': Icons.arrow_back_rounded,
  'close': Icons.close_rounded,
  'more': Icons.more_horiz_rounded,
};

Future<void> main() async {
  final port = int.parse(Platform.environment['KEYSTOW_UI_PORT'] ?? '47611');
  final peer = Platform.environment['KEYSTOW_UI_PEER'];
  if (peer != null) return runPeer(peer, port);

  final present = FlutterError.onError;
  FlutterError.onError = (details) {
    _errors.add('${details.exceptionAsString()} '
        '(${details.context?.toDescription() ?? ''})');
    present?.call(details);
  };
  await app.main();
  final uncaught = WidgetsBinding.instance.platformDispatcher.onError;
  WidgetsBinding.instance.platformDispatcher.onError = (error, stack) {
    _errors.add('未捕获：$error');
    return uncaught?.call(error, stack) ?? true;
  };

  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  await for (final request in server) {
    Object? out;
    try {
      final body = await utf8.decodeStream(request);
      final query =
          body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map;
      // 画完一帧再量位置，机器慢时不会把动画中间的位置当成停稳了
      await WidgetsBinding.instance.endOfFrame.timeout(
        const Duration(seconds: 1),
        onTimeout: () {},
      );
      out = switch (request.uri.path) {
        '/find' => _find(query).map(_describe).toList(),
        '/reveal' => await _reveal(query),
        '/texts' => _texts(),
        '/errors' => _drainErrors(),
        '/info' => _info(),
        '/objects' => await _objects(),
        '/holders' => await _holders(query['id'] as String),
        '/memory' => await _memory(collect: query['collect'] == true),
        _ => {'error': 'unknown path'},
      };
    } catch (e, st) {
      out = {'error': '$e\n$st'};
    }
    request.response.headers.contentType = ContentType.json;
    request.response.write(jsonEncode(out));
    await request.response.close();
  }
}

RenderView get _view => WidgetsBinding.instance.renderViews.first;

List<String> _drainErrors() {
  final out = List.of(_errors);
  _errors.clear();
  return out;
}

/// 问 Dart 虚拟机。正式版没有这个接口，只有调试版和性能分析版能用
Future<Map> _vm(String method, Map<String, String> query) async {
  final base = (await dev.Service.getInfo()).serverUri!;
  final uri = base.resolve(method).replace(
    queryParameters: {
      'isolateId': dev.Service.getIsolateId(Isolate.current)!,
      ...query,
    },
  );
  final client = HttpClient();
  try {
    final response = await (await client.getUrl(uri)).close();
    final body = jsonDecode(await utf8.decodeStream(response)) as Map;
    return (body['result'] ?? body) as Map;
  } finally {
    client.close();
  }
}

/// 先回收，再数每个类还活着多少个、占多少字节
Future<Map<String, Object?>> _objects() async {
  await _vm('getAllocationProfile', {'gc': 'true'});
  final profile = await _vm('getAllocationProfile', {'gc': 'true'});
  return {
    for (final m in profile['members'] as List)
      if (m['instancesCurrent'] as int > 0)
        '${m['class']['id']}': [
          m['class']['name'],
          m['instancesCurrent'],
          m['bytesCurrent'],
        ],
  };
}

/// 这个类活着的对象被谁引用着，一层层往上到根
Future<List<String>> _holders(String classId) async {
  final found =
      await _vm('getInstances', {'objectId': classId, 'limit': '200'});
  final instances = found['instances'] as List? ?? const [];
  final out = <String>[];
  for (final i in {
    0,
    instances.length ~/ 3,
    instances.length ~/ 2,
    instances.length - 1,
  }) {
    if (i < 0 || i >= instances.length) continue;
    final path = await _vm('getRetainingPath', {
      'targetId': instances[i]['id'] as String,
      'limit': '200',
    });
    out.add([
      for (final e in path['elements'] as List? ?? const [])
        '${e['value']['class']?['name'] ?? e['value']['type']}'
            '${e['value']['name'] == null ? '' : ' ${e['value']['name']}'}'
            '.${e['parentField'] ?? e['parentListIndex'] ?? ''}',
      '根：${path['gcRootType']}',
    ].join(' ← '));
  }
  return out;
}

/// glibc 的 `struct mallinfo2`
final class _MallInfo extends c.Struct {
  @c.Size()
  external int arena;
  @c.Size()
  external int ordblks;
  @c.Size()
  external int smblks;
  @c.Size()
  external int hblks;
  @c.Size()
  external int hblkhd;
  @c.Size()
  external int usmblks;
  @c.Size()
  external int fsmblks;
  @c.Size()
  external int uordblks;
  @c.Size()
  external int fordblks;
  @c.Size()
  external int keepcost;
}

/// [collect]：先逼 Dart 回收一次，再让 C 分配器把空闲的还给系统，剩下的才是真占着的
Future<Map<String, Object?>> _memory({required bool collect}) async {
  if (collect) {
    // 正式版没有回收的接口，申请一大堆再丢掉，它就会回收
    for (var i = 0; i < 20; i++) {
      Uint8List(32 << 20)[i] = 1;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }
  final total = {'total': ProcessInfo.currentRss >> 20};
  if (!Platform.isLinux) return total;
  final libc = c.DynamicLibrary.process();
  if (collect) {
    libc.lookupFunction<c.Int Function(c.Size), int Function(int)>(
      'malloc_trim',
    )(0);
  }
  final info = libc.lookupFunction<_MallInfo Function(), _MallInfo Function()>(
    'mallinfo2',
  )();
  return {
    'total': ProcessInfo.currentRss >> 20,
    'used': (info.uordblks + info.hblkhd) >> 20,
    'free': info.fordblks >> 20,
    'kinds': _kinds(),
  };
}

/// 占的内存按来源分，单位 MB
Map<String, int> _kinds() {
  final kinds = <String, int>{};
  var kind = '';
  for (final line in File('/proc/self/smaps').readAsLinesSync()) {
    final head = RegExp(r'^[0-9a-f]+-[0-9a-f]+ (\S+) \S+ \S+ \d+\s*(.*)$')
        .firstMatch(line);
    if (head != null) {
      final name = head.group(2)!;
      kind = switch (name) {
        '' when head.group(1)!.contains('x') => '现编的代码',
        '' => '没名字的',
        _ when name.startsWith('[') => name,
        _ => '文件',
      };
    } else if (line.startsWith('Rss:')) {
      final kb = int.parse(RegExp(r'\d+').firstMatch(line)!.group(0)!);
      kinds[kind] = (kinds[kind] ?? 0) + kb;
    }
  }
  return kinds.map((k, v) => MapEntry(k, v >> 10))
    ..removeWhere((_, v) => v == 0);
}

Map<String, Object?> _info() {
  final size = ui.PlatformDispatcher.instance.implicitView!.physicalSize;
  return {
    'width': size.width,
    'height': size.height,
    'textScale': ui.PlatformDispatcher.instance.textScaleFactor,
    'lifecycle': WidgetsBinding.instance.lifecycleState?.name,
    'typing': _typing?.controller.text,
    'focus': '${FocusManager.instance.primaryFocus}',
  };
}

EditableText? get _typing {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;
  final widget = context.widget;
  return widget is EditableText
      ? widget
      : context.findAncestorWidgetOfExactType<EditableText>();
}

/// 换行提示用的看不见的字符，比对时去掉
String _plain(String s) =>
    s.replaceAll(RegExp('[\u200b-\u200f\u2060\u00ad\ufeff]'), '');

String? _textOf(Widget widget) => widget is RichText
    ? _plain(widget.text.toPlainText(includeSemanticsLabels: false))
    : null;

void _walk(Element root, void Function(Element) visit) {
  void go(Element e) {
    visit(e);
    e.debugVisitOnstageChildren(go);
  }

  go(root);
}

/// 查找条件，写了几个就要同时满足几个：
///   text 文字完全一样；contains 文字包含；value 输入框里的内容；label 读屏标签或悬停提示；
///   icon 图标名；type 控件类名；field 标题是它的输入框；toggle 标题是它的开关；
///   within 在这个类名的控件里面。
List<Element> _find(Map query) {
  final found = <Element>[];
  _walk(WidgetsBinding.instance.rootElement!, (e) {
    if (_matches(e, query)) found.add(e);
  });
  return found;
}

bool _matches(Element e, Map query) {
  final widget = e.widget;
  for (final MapEntry(:key, :value) in query.entries) {
    final ok = switch (key) {
      'text' => _textOf(widget) == value,
      'contains' => _textOf(widget)?.contains(value as String) ?? false,
      'value' => widget is EditableText && widget.controller.text == value,
      'label' => (widget is Semantics &&
              _plain(widget.properties.label ?? '') == value) ||
          (widget is Tooltip && _plain(widget.message ?? '') == value),
      'icon' => widget is Icon && widget.icon == _icons[value],
      'type' => '${widget.runtimeType}'.split('<').first == value,
      'field' => widget is EditableText && _titled(e, value as String),
      'toggle' => widget is GlassSwitch && _titled(e, value as String),
      'within' => _inside(e, value as String),
      _ => throw ArgumentError('unknown query: $key'),
    };
    if (!ok) return false;
  }
  return true;
}

bool _inside(Element e, String type) {
  var found = false;
  e.visitAncestorElements((a) {
    found = '${a.widget.runtimeType}'.split('<').first == type;
    return !found;
  });
  return found;
}

/// 往外找，直到圈进了第二个同类控件；这之前遇到的文字就是它的标题
bool _titled(Element control, String title) {
  final type = control.widget.runtimeType;
  var found = false;
  control.visitAncestorElements((a) {
    var same = 0;
    _walk(a, (e) {
      if (e.widget.runtimeType == type) same++;
      if (_textOf(e.widget) == title) found = true;
    });
    if (same > 1) found = false;
    return !found && same <= 1;
  });
  return found;
}

/// 位置按窗口的物理像素给，左上角是 (0, 0)
Map<String, Object?> _describe(Element e) {
  final box = e.renderObject;
  if (box is! RenderBox || !box.attached || !box.hasSize) {
    return {'visible': false};
  }
  final rect = MatrixUtils.transformRect(
    box.getTransformTo(null),
    Offset.zero & box.size,
  );
  final ratio = _view.configuration.devicePixelRatio;
  final center = rect.center;
  return {
    'visible': _hits(box, center),
    'whole': _hits(box, rect.topCenter + const Offset(0, 1)) &&
        _hits(box, rect.bottomCenter - const Offset(0, 1)),
    'x': center.dx * ratio,
    'y': center.dy * ratio,
    'w': rect.width * ratio,
    'h': rect.height * ratio,
    'text': _textOf(e.widget),
    if (e.widget case final EditableText field) 'value': field.controller.text,
    if (e.widget case final GlassSwitch toggle) 'on': toggle.value,
  };
}

/// 点在 [at] 时最先碰到的是不是 [box]：滚出屏幕、被弹窗盖住都算点不到
bool _hits(RenderBox box, Offset at) {
  final bounds = Offset.zero & _view.size;
  if (!bounds.contains(at) || _clipped(box, at)) return false;
  final result = HitTestResult();
  WidgetsBinding.instance.hitTestInView(result, at, _view.flutterView.viewId);
  // 正好点在字上时，最先碰到的是 TextSpan，它外面才是画文字的控件
  final first =
      result.path.map((e) => e.target).whereType<RenderObject>().first;
  return _under(first, box) || _under(box, first);
}

/// [at] 这一点被外面的控件裁掉了，例如列表里还没滚出来的
bool _clipped(RenderObject box, Offset at) {
  var child = box;
  for (var parent = box.parent; parent != null; parent = parent.parent) {
    final clip = parent.describeApproximatePaintClip(child);
    if (clip != null &&
        !MatrixUtils.transformRect(parent.getTransformTo(null), clip)
            .contains(at)) {
      return true;
    }
    child = parent;
  }
  return false;
}

bool _under(RenderObject child, RenderObject parent) {
  RenderObject? at = child;
  while (at != null) {
    if (identical(at, parent)) return true;
    at = at.parent;
  }
  return false;
}

Future<bool> _reveal(Map query) async {
  final found = _find(query);
  if (found.isEmpty) return false;
  final at = found.firstWhere(
    (e) => _describe(e)['visible'] == true,
    orElse: () => found.last,
  );
  await Scrollable.ensureVisible(at, alignment: .5);
  return true;
}

/// 屏幕上看得到的文字；[cut] 是放不下、末尾变成省略号的
Map<String, List<String>> _texts() {
  final all = <String>[];
  final cut = <String>[];
  _walk(WidgetsBinding.instance.rootElement!, (e) {
    final text = _textOf(e.widget);
    final box = e.renderObject;
    if (text == null || text.trim().isEmpty) return;
    // 图标也是用文字画的
    if (text.runes.length == 1 && text.runes.first >= 0xe000) return;
    if (_describe(e)['visible'] != true) return;
    all.add(text);
    if (box is RenderParagraph && box.didExceedMaxLines) cut.add(text);
  });
  return {'all': all, 'cut': cut};
}
