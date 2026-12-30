// 像真人一样操作电脑：鼠标、键盘、剪贴板、截图、窗口。坐标都是窗口内的物理像素。
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

part 'wayland_input.dart';

abstract class Input {
  static Future<Input> open() async => Platform.isWindows
      ? await WindowsInput.start()
      : Platform.environment['WAYLAND_DISPLAY'] != null
          ? await WaylandInput.start()
          : LinuxInput();

  /// 操作哪个进程的窗口；null 是第一个找到的
  int? target;

  /// 应用内容区现在多大
  Future<(int, int)> Function()? viewSize;

  /// 等到窗口出现并切到前台
  Future<void> focus();
  Future<void> click(int x, int y, {bool right = false});
  Future<void> move(int x, int y);
  Future<void> drag(int x, int y, int x2, int y2);
  Future<void> wheel(int notches);

  /// 例如 `ctrl+f`、`Return`、`Escape`
  Future<void> key(String combo);
  Future<void> type(String text, {int delay = 12});

  /// 放进剪贴板，用来输入键盘打不出的字
  Future<void> setClipboard(String text);

  /// 现在的前台窗口和鼠标位置，出错时查原因用
  Future<String> state();
  Future<String> clipboard();

  /// 剪贴板里有哪些格式
  Future<String> clipboardFormats();
  Future<void> screenshot(String path);
  Future<void> resize(int width, int height);
  Future<void> maximize();
  Future<void> minimize();

  /// 装作系统锁屏、睡眠：发一样的消息，不会真的锁屏、睡眠
  List<String> get systemEvents;
  Future<void> systemEvent(String event, {required bool begin});

  /// 系统的打开、保存窗口现在开着没有；开着时切到前台
  Future<bool> dialogOpen();

  /// 在打开、保存窗口里填路径并确定；null 是不改，直接确定
  Future<void> answerDialog(String? path,
      {required bool save, bool confirmAgain = true});
  Future<void> close();
}

/// 一个动作最多等这么久
const _limit = Duration(seconds: 20);

Future<void> _pause(int ms) => Future.delayed(Duration(milliseconds: ms));

class LinuxInput extends Input {
  String? _window;

  Future<String> _run(String cmd, List<String> args,
      {bool check = true}) async {
    final r = await Process.run(cmd, args).timeout(_limit);
    if (check && r.exitCode != 0) {
      throw StateError('$cmd ${args.join(' ')}: ${r.stderr}');
    }
    return '${r.stdout}'.trim();
  }

  Future<void> _x(List<Object> args) =>
      _run('xdotool', [for (final a in args) '$a']);

  /// 所有窗口：编号、桌面、进程号、类名、主机、标题
  Future<List<List<String>>> _windows() async => [
        for (final line in (await _run('wmctrl', ['-lpx'])).split('\n'))
          line.split(RegExp(r'\s+')),
      ];

  static bool _isApp(List<String> w) =>
      w.length > 3 && w[3].startsWith('com.asen.password');

  Future<String> _find() async {
    final all = await _windows();
    return all
        .firstWhere(
          (w) =>
              _isApp(w) &&
              (target == null || w[2] == '$target') &&
              w.skip(5).join(' ') == 'Keystow',
          orElse: () => throw StateError('找不到 Keystow 窗口，现有：$all'),
        )
        .first;
  }

  @override
  Future<void> focus() async {
    _window = await _find();
    await _x(['windowactivate', _window!]);
    await _pause(300);
  }

  @override
  Future<void> move(int x, int y) =>
      _x(['mousemove', '--window', _window!, x, y]);

  @override
  Future<void> click(int x, int y, {bool right = false}) async {
    await move(x, y);
    await _pause(60);
    await _x(['click', right ? 3 : 1]);
  }

  @override
  Future<void> drag(int x, int y, int x2, int y2) async {
    await move(x, y);
    await _x(['mousedown', 1]);
    for (var i = 1; i <= 12; i++) {
      await move(x + (x2 - x) * i ~/ 12, y + (y2 - y) * i ~/ 12);
      await _pause(15);
    }
    await _x(['mouseup', 1]);
  }

  @override
  Future<void> wheel(int notches) => _x([
        'click',
        '--repeat',
        notches.abs(),
        '--delay',
        30,
        notches > 0 ? 5 : 4,
      ]);

  @override
  Future<void> key(String combo) => _x(['key', '--clearmodifiers', combo]);

  @override
  Future<void> type(String text, {int delay = 12}) =>
      _x(['type', '--delay', delay, '--', text]);

  @override
  Future<String> state() async => '${await _run('xdotool', [
            'getactivewindow',
            'getwindowname'
          ], check: false)} '
      '${await _run('xdotool', ['getmouselocation'], check: false)}';

  @override
  Future<String> clipboard() =>
      _run('xclip', ['-selection', 'clipboard', '-o'], check: false);

  @override
  Future<String> clipboardFormats() => _run(
        'xclip',
        ['-selection', 'clipboard', '-o', '-t', 'TARGETS'],
        check: false,
      );

  @override
  Future<void> setClipboard(String text) => _run('sh', [
        '-c', r'printf %s "$1" | xclip -selection clipboard >/dev/null 2>&1', //
        'sh', text,
      ]);

  @override
  Future<void> screenshot(String path) =>
      _run('import', ['-window', 'root', path]);

  @override
  Future<void> resize(int width, int height) async {
    await _run('wmctrl', [
      '-ir', _window!, '-b', 'remove,maximized_vert,maximized_horz', //
    ]);
    await _x(['windowsize', _window!, width, height]);
    await _pause(500);
  }

  @override
  Future<void> maximize() => _run('wmctrl', [
        '-ir', _window!, '-b', 'add,maximized_vert,maximized_horz', //
      ]);

  @override
  Future<void> minimize() => _x(['windowminimize', _window!]);

  /// 睡眠的信号只有系统自己能发，这里只试两种桌面的锁屏
  @override
  List<String> get systemEvents => const ['freedesktop', 'gnome'];

  @override
  Future<void> systemEvent(String event, {required bool begin}) =>
      _run('dbus-send', [
        '--session', '--type=signal', '/org/$event/ScreenSaver', //
        'org.$event.ScreenSaver.ActiveChanged', 'boolean:$begin',
      ]);

  /// 打开窗口是 zenity 开的，保存窗口是应用自己开的。同时有几个时取最后开的
  Future<String> _dialog() async {
    final open = (await _windows()).where(
      (w) => _isApp(w)
          ? w.skip(5).join(' ') != 'Keystow'
          : w.length > 3 && w[3].toLowerCase().contains('zenity'),
    );
    return open.lastOrNull?.first ?? '';
  }

  @override
  Future<bool> dialogOpen() async {
    final id = await _dialog();
    if (id.isEmpty) return false;
    await _x(['windowactivate', id]);
    return true;
  }

  @override
  Future<void> answerDialog(String? path,
      {required bool save, bool confirmAgain = true}) async {
    if (path == null) return key('Return');
    // 保存窗口的文件名框本来就有焦点；打开窗口按 Ctrl+L 出现路径框
    if (!save) {
      await key('ctrl+l');
      await _pause(300);
    }
    await key('ctrl+a');
    // 一个字一个字打时，自动补全会改掉路径，所以粘贴
    await setClipboard(path);
    await key('ctrl+v');
    await _pause(500);
    await key('Return');
    await _pause(700);
    // 路径自动补全会吃掉第一次回车
    if (confirmAgain && await dialogOpen()) await key('Return');
  }

  @override
  Future<void> close() async {}
}

class WindowsInput extends Input {
  late Process _process;
  late Socket _socket;
  late StreamIterator<String> _lines;

  static Future<WindowsInput> start() async {
    final input = WindowsInput();
    await input._open();
    return input;
  }

  /// 命令走本机端口：标准输入会被 PowerShell 自己先读走
  Future<void> _open() async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    _process = await Process.start('powershell.exe', [
      '-NoProfile', '-ExecutionPolicy', 'Bypass', //
      '-File', r'tool\ui_test\windows_input.ps1', '${server.port}',
    ]);
    for (final output in [_process.stdout, _process.stderr]) {
      output
          .transform(const SystemEncoding().decoder)
          .listen((s) => stdout.writeln('  [ps] $s'));
    }
    _socket = await server.first.timeout(const Duration(minutes: 1));
    _lines = StreamIterator(
      _socket.cast<List<int>>().transform(ascii.decoder).transform(
            const LineSplitter(),
          ),
    );
  }

  Future<String> _send(List<Object> args) async {
    _socket.writeln(args.join('\t'));
    await _socket.flush();
    try {
      if (!await _lines.moveNext().timeout(_limit)) {
        throw StateError('windows_input.ps1 退出了');
      }
    } on TimeoutException {
      _process.kill();
      await _open();
      throw StateError('${args.first} 没有回应');
    }
    final line = _lines.current;
    final space = line.indexOf(' ');
    final out = utf8.decode(base64Decode(line.substring(space + 1).trim()));
    if (!line.startsWith('OK')) throw StateError('${args.first}: $out');
    return out;
  }

  Future<(int, int)> _screen(int x, int y) async {
    final [left, top] =
        (await _send(['origin'])).split(',').map(int.parse).toList();
    return (left + x, top + y);
  }

  @override
  Future<void> focus() async {
    await _send(['pid', target ?? 0]);
    await _send(['front']);
    await _pause(300);
  }

  @override
  Future<void> click(int x, int y, {bool right = false}) async {
    final (sx, sy) = await _screen(x, y);
    await _send([right ? 'rightclick' : 'click', sx, sy]);
  }

  @override
  Future<void> move(int x, int y) async {
    final (sx, sy) = await _screen(x, y);
    await _send(['move', sx, sy]);
  }

  @override
  Future<void> drag(int x, int y, int x2, int y2) async {
    final (sx, sy) = await _screen(x, y);
    await _send(['drag', sx, sy, sx + x2 - x, sy + y2 - y]);
  }

  @override
  Future<void> wheel(int notches) => _send(['wheel', notches]);

  @override
  Future<void> key(String combo) => _send(['key', combo]);

  @override
  Future<void> type(String text, {int delay = 12}) =>
      _send(['type', base64Encode(utf8.encode(text)), delay]);

  @override
  Future<String> state() => _send(['state']);

  @override
  Future<String> clipboard() => _send(['clip']);

  @override
  Future<String> clipboardFormats() => _send(['formats']);

  @override
  Future<void> setClipboard(String text) =>
      _send(['paste', base64Encode(utf8.encode(text))]);

  @override
  List<String> get systemEvents => const ['lock', 'sleep'];

  @override
  Future<void> systemEvent(String event, {required bool begin}) =>
      _send(['system', event, begin ? '1' : '0']);

  /// 主屏幕的缩放比例，0 是 100%，2 是 150%
  Future<void> scale(int step) => _send(['dpi', step]);

  /// 窗口超出屏幕可用区域（去掉任务栏）多少像素
  Future<int> overflow() async => int.parse(await _send(['overflow']));

  @override
  Future<void> screenshot(String path) =>
      _send(['shot', base64Encode(utf8.encode(File(path).absolute.path))]);

  @override
  Future<void> resize(int width, int height) =>
      _send(['resize', width, height]);

  @override
  Future<void> maximize() => _send(['maximize']);

  @override
  Future<void> minimize() => _send(['minimize']);

  @override
  Future<bool> dialogOpen() async => (await _send(['dialog'])).isNotEmpty;

  @override
  Future<void> answerDialog(String? path,
      {required bool save, bool confirmAgain = true}) async {
    if (path == null) return key('Return');
    // 文件名框本来就有焦点
    await key('ctrl+a');
    if (path.codeUnits.every((c) => c < 0x7f)) {
      await type(path);
    } else {
      await setClipboard(path);
      await key('ctrl+v');
    }
    await _pause(400);
    await key('Return');
    await _pause(700);
    // 选文件夹时第一次回车只是进到那个文件夹
    if (confirmAgain && await dialogOpen()) await key('Return');
  }

  @override
  Future<void> close() async {
    _process.kill();
  }
}
