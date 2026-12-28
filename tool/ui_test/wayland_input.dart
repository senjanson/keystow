// Wayland 桌面上的鼠标、键盘、截图。Wayland 不让程序替别人点击，所以在 sway 里开一个
// wayvnc，像远程桌面那样连上去操作；窗口用 swaymsg 管。只给 wayland.sh 用。
part of 'input.dart';

class WaylandInput extends LinuxInput {
  late Socket _vnc;
  var _buttons = 0;
  var _at = (0, 0);

  static const _keys = {
    'ctrl': 0xffe3, 'shift': 0xffe1, 'alt': 0xffe9, 'Return': 0xff0d, //
    'Escape': 0xff1b, 'Tab': 0xff09, 'Delete': 0xffff, 'BackSpace': 0xff08,
    'Up': 0xff52, 'Down': 0xff54,
  };

  static Future<WaylandInput> start() async {
    final input = WaylandInput();
    final vnc = input._vnc = await Socket.connect('127.0.0.1', 5900);
    vnc.setOption(SocketOption.tcpNoDelay, true);
    final received = <int>[];
    vnc.listen(received.addAll);
    Future<List<int>> read(int count) async {
      for (var i = 0; received.length < count; i++) {
        if (i > 200) throw StateError('wayvnc 没有回应');
        await _pause(50);
      }
      final out = received.sublist(0, count);
      received.removeRange(0, count);
      return out;
    }

    await read(12);
    vnc.add(ascii.encode('RFB 003.008\n'));
    await read((await read(1)).single);
    vnc.add([1]); // 不用密码，只有本机能连
    await read(4);
    vnc.add([1]);
    final about = await read(24);
    await read(ByteData.sublistView(Uint8List.fromList(about)).getUint32(20));
    return input;
  }

  Future<dynamic> _sway(String command) async {
    final out = await _run('swaymsg', ['-r', command], check: false);
    if (!out.contains('"success": true')) throw StateError('$command: $out');
  }

  Future<List<Map<String, dynamic>>> _all() async {
    final out = <Map<String, dynamic>>[];
    void walk(Map<String, dynamic> node) {
      if (node['pid'] != null) out.add(node);
      for (final key in ['nodes', 'floating_nodes']) {
        (node[key] as List).cast<Map<String, dynamic>>().forEach(walk);
      }
    }

    final tree = await _run('swaymsg', ['-r', '-t', 'get_tree']);
    walk(jsonDecode(tree) as Map<String, dynamic>);
    return out;
  }

  static bool _isMain(Map<String, dynamic> w) =>
      w['app_id'] == 'com.asen.password' && w['name'] == 'Keystow';

  Future<Map<String, dynamic>> _main() async {
    final all = await _all();
    return all.firstWhere(
      (w) => _isMain(w) && (target == null || w['pid'] == target),
      orElse: () => throw StateError(
        '找不到 Keystow 窗口，现有：'
        '${all.map((w) => '${w['app_id']} ${w['name']} ${w['pid']}')}',
      ),
    );
  }

  @override
  Future<void> focus() async {
    await _sway('[con_id=${(await _main())['id']}] focus');
    await _pause(300);
  }

  void _pointer(int x, int y) {
    _at = (x, y);
    _vnc.add([5, _buttons, x >> 8, x & 255, y >> 8, y & 255]);
  }

  /// 标题栏是应用自己画的，算在窗口里，要跳过
  Future<(int, int)> _screen(int x, int y) async {
    final r = (await _main())['rect'] as Map;
    final (w, h) = await viewSize!();
    return (
      (r['x'] as int) + ((r['width'] as int) - w) ~/ 2 + x,
      (r['y'] as int) + (r['height'] as int) - h + y,
    );
  }

  @override
  Future<void> move(int x, int y) async {
    final (sx, sy) = await _screen(x, y);
    _pointer(sx, sy);
    await _pause(60);
  }

  Future<void> _press(int mask) async {
    _buttons = mask;
    _pointer(_at.$1, _at.$2);
    await _pause(40);
    _buttons = 0;
    _pointer(_at.$1, _at.$2);
    await _pause(30);
  }

  @override
  Future<void> click(int x, int y, {bool right = false}) async {
    await move(x, y);
    await _press(right ? 4 : 1);
  }

  @override
  Future<void> drag(int x, int y, int x2, int y2) async {
    await move(x, y);
    _buttons = 1;
    for (var i = 0; i <= 12; i++) {
      await move(x + (x2 - x) * i ~/ 12, y + (y2 - y) * i ~/ 12);
    }
    _buttons = 0;
    _pointer(_at.$1, _at.$2);
  }

  @override
  Future<void> wheel(int notches) async {
    for (var i = 0; i < notches.abs(); i++) {
      await _press(notches > 0 ? 16 : 8);
    }
  }

  void _key(int symbol, bool down) => _vnc.add([
        4, down ? 1 : 0, 0, 0, //
        symbol >> 24 & 255, symbol >> 16 & 255, symbol >> 8 & 255, symbol & 255,
      ]);

  @override
  Future<void> key(String combo) async {
    // 桌面收到 Alt+F4 后请窗口关闭；sway 默认没有这个快捷键
    if (combo == 'alt+F4') {
      return _sway('[con_id=${(await _main())['id']}] kill')
          .then((_) => _pause(100));
    }
    final symbols = [
      for (final k in combo.split('+')) _keys[k] ?? k.codeUnitAt(0),
    ];
    for (final s in symbols) {
      _key(s, true);
      await _pause(12);
    }
    for (final s in symbols.reversed) {
      _key(s, false);
      await _pause(12);
    }
  }

  @override
  Future<void> type(String text, {int delay = 12}) async {
    for (final c in text.codeUnits) {
      final shift = RegExp(r'[A-Z~!@#$%^&*()_+{}|:"<>?]')
          .hasMatch(String.fromCharCode(c));
      if (shift) _key(_keys['shift']!, true);
      _key(c, true);
      await _pause(6);
      _key(c, false);
      if (shift) _key(_keys['shift']!, false);
      await _pause(delay);
    }
  }

  @override
  Future<String> state() async => [
        for (final w in await _all())
          '${w['app_id']} "${w['name']}"${w['focused'] == true ? ' 前台' : ''}',
      ].join('，');

  @override
  Future<String> clipboard() => _run('wl-paste', ['-n'], check: false);

  @override
  Future<String> clipboardFormats() => _run('wl-paste', ['-l'], check: false);

  @override
  Future<void> setClipboard(String text) => _run('sh', [
        '-c', r'printf %s "$1" | wl-copy >/dev/null 2>&1', 'sh', text, //
      ]);

  @override
  Future<void> screenshot(String path) => _run('grim', [path]);

  Future<void> _place(int x, int y, int width, int height) async {
    final id = (await _main())['id'];
    await _sway('[con_id=$id] floating enable');
    await _sway('[con_id=$id] resize set $width $height');
    await _sway('[con_id=$id] move absolute position $x $y');
    await _pause(500);
  }

  @override
  Future<void> resize(int width, int height) => _place(20, 20, width, height);

  @override
  Future<void> maximize() => _place(0, 0, 1440, 900);

  @override
  Future<void> minimize() async =>
      _sway('[con_id=${(await _main())['id']}] move scratchpad');

  @override
  Future<bool> dialogOpen() async {
    final open = (await _all()).where(
      (w) =>
          !_isMain(w) &&
          (w['app_id'] == 'com.asen.password' ||
              '${w['app_id']}'.toLowerCase().contains('zenity')),
    );
    if (open.isEmpty) return false;
    await _sway('[con_id=${open.last['id']}] focus');
    return true;
  }

  @override
  Future<void> close() async => _vnc.destroy();
}
