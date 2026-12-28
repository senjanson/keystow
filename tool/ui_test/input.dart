// 像真人一样操作电脑：鼠标、键盘、剪贴板、截图、窗口。坐标都是窗口内的物理像素。
import 'dart:async';
import 'dart:convert';
import 'dart:io';

abstract class Input {
  static Future<Input> open() async =>
      Platform.isWindows ? await _Windows.start() : _Linux();

  /// 应用的进程号，启动后设
  late int pid;

  /// 等到窗口出现并切到前台
  Future<void> focus();
  Future<void> click(int x, int y, {bool right = false});
  Future<void> move(int x, int y);
  Future<void> drag(int x, int y, int x2, int y2);
  Future<void> wheel(int notches);

  /// 例如 `ctrl+f`、`Return`、`Escape`
  Future<void> key(String combo);
  Future<void> type(String text);
  Future<String> clipboard();
  Future<void> screenshot(String path);
  Future<void> resize(int width, int height);
  Future<void> maximize();

  /// 系统的打开、保存窗口现在开着没有；开着时切到前台
  Future<bool> dialogOpen();

  /// 在打开、保存窗口里填路径并确定
  Future<void> answerDialog(String path, {required bool save});
  Future<void> close();
}

Future<void> _pause(int ms) => Future.delayed(Duration(milliseconds: ms));

class _Linux extends Input {
  String? _window;

  Future<String> _run(String cmd, List<String> args, {bool check = true}) async {
    final r = await Process.run(cmd, args);
    if (check && r.exitCode != 0) {
      throw StateError('$cmd ${args.join(' ')}: ${r.stderr}');
    }
    return '${r.stdout}'.trim();
  }

  Future<void> _x(List<Object> args) =>
      _run('xdotool', [for (final a in args) '$a']);

  /// 名字是 Keystow、属于这个进程的窗口
  Future<String> _find() async {
    final out = await _run(
      'xdotool',
      ['search', '--all', '--onlyvisible', '--pid', '$pid', '--name', '^Keystow\$'],
      check: false,
    );
    if (out.isEmpty) throw StateError('找不到 Keystow 窗口');
    return out.split('\n').last;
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
        'click', '--repeat', notches.abs(), '--delay', 30, notches > 0 ? 5 : 4,
      ]);

  @override
  Future<void> key(String combo) => _x(['key', '--clearmodifiers', combo]);

  @override
  Future<void> type(String text) => _x(['type', '--delay', 12, '--', text]);

  @override
  Future<String> clipboard() =>
      _run('xclip', ['-selection', 'clipboard', '-o'], check: false);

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

  /// 打开、保存窗口是 zenity 开的，不属于应用的进程
  Future<String> _dialog() async {
    final out = await _run(
      'xdotool',
      ['search', '--onlyvisible', '--class', 'zenity'],
      check: false,
    );
    return out.split('\n').last;
  }

  @override
  Future<bool> dialogOpen() async {
    final id = await _dialog();
    if (id.isEmpty) return false;
    await _x(['windowactivate', id]);
    return true;
  }

  @override
  Future<void> answerDialog(String path, {required bool save}) async {
    // 保存窗口的文件名框本来就有焦点；打开窗口按 Ctrl+L 出现路径框
    if (!save) {
      await key('ctrl+l');
      await _pause(300);
    }
    await key('ctrl+a');
    await type(path);
    await _pause(500);
    await key('Return');
    await _pause(700);
    // 路径自动补全会吃掉第一次回车
    if (await dialogOpen()) await key('Return');
  }

  @override
  Future<void> close() async {}
}

class _Windows extends Input {
  _Windows(this._process, this._lines);

  final Process _process;
  final StreamIterator<String> _lines;

  static Future<_Windows> start() async {
    final process = await Process.start('powershell.exe', [
      '-NoProfile', '-ExecutionPolicy', 'Bypass', //
      '-File', r'tool\ui_test\windows_input.ps1',
    ]);
    stderr.addStream(process.stderr).ignore();
    final lines = StreamIterator(
      process.stdout.transform(ascii.decoder).transform(const LineSplitter()),
    );
    if (!await lines.moveNext() || lines.current != 'READY') {
      throw StateError('windows_input.ps1 没启动起来');
    }
    return _Windows(process, lines);
  }

  Future<String> _send(List<Object> args) async {
    _process.stdin.writeln(args.join('\t'));
    await _process.stdin.flush();
    if (!await _lines.moveNext()) throw StateError('windows_input.ps1 退出了');
    final line = _lines.current;
    final space = line.indexOf(' ');
    final out = utf8.decode(base64Decode(line.substring(space + 1)));
    if (!line.startsWith('OK')) throw StateError('${args.first}: $out');
    return out;
  }

  Future<(int, int)> _screen(int x, int y) async {
    final [left, top] =
        (await _send(['origin', pid])).split(',').map(int.parse).toList();
    return (left + x, top + y);
  }

  @override
  Future<void> focus() async {
    await _send(['front', pid]);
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
  Future<void> type(String text) =>
      _send(['type', base64Encode(utf8.encode(text))]);

  @override
  Future<String> clipboard() => _send(['clip']);

  @override
  Future<void> screenshot(String path) =>
      _send(['shot', base64Encode(utf8.encode(File(path).absolute.path))]);

  @override
  Future<void> resize(int width, int height) =>
      _send(['resize', pid, width, height]);

  @override
  Future<void> maximize() => _send(['maximize', pid]);

  @override
  Future<bool> dialogOpen() async =>
      (await _send(['dialog', pid])).isNotEmpty;

  @override
  Future<void> answerDialog(String path, {required bool save}) async {
    // 文件名框本来就有焦点
    await key('ctrl+a');
    await type(path);
    await _pause(400);
    await key('Return');
    await _pause(700);
    // 选文件夹时第一次回车只是进到那个文件夹
    if (await dialogOpen()) await key('Return');
  }

  @override
  Future<void> close() async {
    _process.kill();
  }
}
