// 应用的启动、查找、点击、输入和等待。
import 'dart:convert';
import 'dart:io';

import 'input.dart';

typedef Query = Map<String, Object>;

Query text(String s) => {'text': s};
Query label(String s) => {'label': s};
Query field(String title) => {'field': title};

class Ui {
  Ui(this.exe, this.out, this.input, {int port = 47611, this.log = 'app.log'})
      : _port = port;

  String exe;

  /// 日志文件名
  final String log;

  /// 启动时另加的环境变量
  final env = <String, String>{};
  final Directory out;
  final Input input;

  final int _port;
  final _http = HttpClient();
  Process? _app;
  int? _exitCode;
  IOSink? _log;
  static var _shots = 0;

  /// 不算失败、但要写进报告的
  final notes = <String>[];

  int get pid => _app!.pid;

  bool get running => _app != null && _exitCode == null;

  // ── 启动、退出 ──

  Future<void> launch() async {
    final log = _log ??= File('${out.path}/${this.log}').openWrite();
    _exitCode = null;
    final app = _app = await Process.start(
      exe,
      [],
      environment: {...env, 'KEYSTOW_UI_PORT': '$_port'},
    );
    app.stdout.listen(log.add);
    app.stderr.listen(log.add);
    app.exitCode.then((code) => _exitCode = code).ignore();
    input.target = app.pid;
    input.viewSize = _viewSize;
    await until('应用启动', () async {
      if (!running) throw Failure('应用启动后就退出了，代码 $_exitCode');
      try {
        // 不用 ask：端口还没开时，它会当成应用崩了，白等 10 秒
        final info = await _post('info', const {});
        return ((info as Map)['width'] ?? 0) != 0;
      } on IOException {
        return false;
      }
    }, seconds: 60);
    await pause(1500);
    await input.focus();
  }

  /// 按 Alt+F4 关窗口，应用要自己退出
  Future<void> quit() async {
    // 应用不在最前面时，Windows 会把它当成要关机
    await input.focus();
    await input.key('alt+F4');
    await exited();
  }

  Future<void> exited() async {
    await until('关窗口后退出', () async => !running, seconds: 15);
    if (_exitCode != 0) throw Failure('退出代码是 $_exitCode');
  }

  Future<(int, int)> _viewSize() async {
    final info = await ask('info');
    return ((info['width'] as num).round(), (info['height'] as num).round());
  }

  /// 开着好几份时，接下来的点击和按键发给这一份
  Future<void> front() async {
    input.target = _app!.pid;
    input.viewSize = _viewSize;
    await input.focus();
  }

  /// 像断电、死机那样直接没了，不给收尾的机会
  Future<void> crash() async {
    _app!.kill(ProcessSignal.sigkill);
    await until('进程结束', () async => !running, seconds: 15);
  }

  Future<void> kill() async {
    if (running) _app!.kill(ProcessSignal.sigkill);
    killPeer();
    await _log?.close();
    await input.close();
    _http.close(force: true);
  }

  // ── 另一台电脑（peer.dart） ──

  static const _peerPort = 47612;
  Process? _peer;

  Future<void> launchPeer(String name) async {
    final log = File('${out.path}/peer.log').openWrite(mode: FileMode.append);
    final peer = _peer = await Process.start(
      exe,
      [],
      environment: {
        ...env,
        'KEYSTOW_UI_PORT': '$_peerPort',
        'KEYSTOW_UI_PEER': name,
      },
    );
    peer.stdout.listen(log.add);
    peer.stderr.listen(log.add);
    peer.exitCode.then((_) => log.close()).ignore();
    await until('另一台启动', () async {
      try {
        await askPeer('state');
        return true;
      } on IOException {
        return false;
      }
    }, seconds: 60);
    // 新开的那台可能抢走了键盘
    await front();
  }

  void killPeer() => _peer?.kill(ProcessSignal.sigkill);

  Future<Map<String, dynamic>> askPeer(String path, [String arg = '']) async {
    final request = await _http.post('127.0.0.1', _peerPort, '/$path');
    request.add(utf8.encode(arg));
    final response = await request.close();
    final out = jsonDecode(await utf8.decodeStream(response)) as Map;
    if (out case {'error': final Object error}) throw Failure('另一台：$error');
    return out.cast();
  }

  /// 等另一台的状态变成 [test] 要的样子
  Future<Map<String, dynamic>> peerIs(
    String what,
    bool Function(Map<String, dynamic> state) test, {
    int seconds = 30,
  }) async {
    var now = <String, dynamic>{};
    try {
      await until('另一台$what', () async {
        return test(now = await askPeer('state'));
      }, seconds: seconds);
    } on Failure catch (e) {
      throw Failure('$e，现在是 $now');
    }
    return now;
  }

  // ── 问应用 ──

  Future<dynamic> ask(String path, [Query query = const {}]) async {
    if (!running) throw Failure('应用退出了，代码 $_exitCode');
    final dynamic body;
    try {
      body = await _post(path, query).timeout(
        const Duration(seconds: 20),
        onTimeout: () => throw Failure('应用 20 秒没有回应（$path）'),
      );
    } on IOException {
      // 连接断了，多半是应用崩了，等一下就有退出代码
      for (var i = 0; i < 100 && running; i++) {
        await pause(100);
      }
      if (!running && _exitCode != 0) throw Failure('应用崩溃了，代码 $_exitCode');
      rethrow;
    }
    if (body case {'error': final Object error}) throw Failure('$error');
    return body;
  }

  Future<dynamic> _post(String path, Query query) async {
    final request = await _http.post('127.0.0.1', _port, '/$path');
    request.add(utf8.encode(jsonEncode(query)));
    final response = await request.close();
    return jsonDecode(await utf8.decodeStream(response));
  }

  Future<List<Map<String, dynamic>>> find(Query query) async =>
      ((await ask('find', query)) as List).cast();

  /// 只露出一部分的先滚到中间，不然点在边上可能不算
  Future<void> _reveal(Query query) async {
    final at = (await visible(query)).firstOrNull;
    if (at == null || at['whole'] != true) await ask('reveal', query);
  }

  Future<List<Map<String, dynamic>>> visible(Query query) async =>
      (await find(query)).where((e) => e['visible'] == true).toList();

  Future<List<String>> texts() async =>
      ((await ask('texts'))['all'] as List).cast();

  Future<List<String>> cutTexts() async =>
      ((await ask('texts'))['cut'] as List).cast();

  Future<List<String>> drainErrors() async =>
      ((await ask('errors')) as List).cast();

  // ── 等待 ──

  Future<void> pause(int ms) => Future.delayed(Duration(milliseconds: ms));

  Future<void> until(
    String what,
    Future<bool> Function() test, {
    int seconds = 20,
  }) async {
    final deadline = DateTime.now().add(Duration(seconds: seconds));
    while (!await test()) {
      if (DateTime.now().isAfter(deadline)) {
        throw Failure('等了 $seconds 秒还没有：$what');
      }
      await pause(120);
    }
  }

  /// 等它出现并停稳（没有动画在推它走）
  Future<Map<String, dynamic>> see(Query query, {int seconds = 20}) async {
    Map<String, dynamic>? last;
    Map<String, dynamic>? stable;
    await until('$query', () async {
      final now = (await visible(query)).firstOrNull;
      if (now != null && last != null) {
        final same = (now['x'] - last!['x'] as num).abs() < 1 &&
            (now['y'] - last!['y'] as num).abs() < 1;
        if (same) stable = now;
      }
      last = now;
      return stable != null;
    }, seconds: seconds);
    return stable!;
  }

  Future<void> gone(Query query, {int seconds = 20}) => until(
        '$query 消失',
        () async => (await visible(query)).isEmpty,
        seconds: seconds,
      );

  // ── 操作 ──

  Future<void> tap(Query query, {bool right = false, int seconds = 20}) async {
    // 滚出屏幕的先滚进来
    await until('$query', () async {
      if ((await find(query)).isNotEmpty) await _reveal(query);
      return (await visible(query)).isNotEmpty;
    }, seconds: seconds);
    final at = await see(query, seconds: seconds);
    await input.click(
      (at['x'] as num).round(),
      (at['y'] as num).round(),
      right: right,
    );
    await pause(350);
  }

  /// 点进输入框，换成 [value]，再确认真的填进去了
  Future<void> fill(Query query, String value, {int delay = 12}) async {
    await tap(query);
    for (var i = 0; i < 12 && !await _inField(); i++) {
      await pause(120);
    }
    if (!await _inField()) {
      notes.add('$step：点了 $query 光标没进去，又点了一次；'
          '${await ask('info')}；${await input.state()}');
      await tap(query);
    }
    await input.key('ctrl+a');
    if (value.codeUnits.every((c) => c < 0x7f && c >= 0x20)) {
      await input.type(value, delay: delay);
    } else {
      // 键盘上没有的字粘贴进去
      await input.setClipboard(value);
      await input.key('ctrl+v');
    }
    await typed(value);
  }

  Future<bool> _inField() async => (await ask('info'))['typing'] != null;

  /// 光标所在的输入框里正好是 [value]
  Future<void> typed(String value) async {
    String? now;
    try {
      await until('输入', () async {
        now = (await ask('info'))['typing'] as String?;
        // 卡号会自动加空格
        return now == value ||
            now?.replaceAll(' ', '') == value.replaceAll(' ', '');
      }, seconds: 5);
    } on Failure {
      throw Failure(
        now == null ? '光标不在输入框里' : '输入框里的内容和键盘打的不一样（长度 ${now!.length}）',
      );
    }
  }

  Future<void> key(String combo) async {
    await input.key(combo);
    await pause(350);
  }

  Future<void> clipboardIs(String what, bool Function(String) test,
      {int seconds = 5}) async {
    await until(
      '剪贴板里是$what',
      () async => test(await input.clipboard()),
      seconds: seconds,
    );
  }

  /// 等系统的打开、保存窗口出来，填 [path] 并确定；null 是用它填好的
  Future<void> choose(String? path, {required bool save}) async {
    await until('系统的文件窗口', input.dialogOpen, seconds: 20);
    await pause(900);
    await shot('文件窗口');
    await input.answerDialog(path, save: save);
    await until(
      '文件窗口关闭',
      () async => !await input.dialogOpen(),
      seconds: 10,
    );
    await input.focus();
  }

  String step = '';

  Future<void> shot(String name) async {
    final number = '${++_shots}'.padLeft(3, '0');
    await input.screenshot('${out.path}/${number}_${step}_$name.png');
  }
}

class Failure implements Exception {
  Failure(this.message);
  final String message;
  @override
  String toString() => message;
}
