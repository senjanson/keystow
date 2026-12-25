import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/desktop/mac_desktop_shell.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Map<String, Object?> replies;
  late List<MethodCall> calls;

  setUp(() {
    replies = {};
    calls = [];
    messenger.setMockMethodCallHandler(MacDesktopShell.channel, (call) async {
      calls.add(call);
      return replies[call.method];
    });
  });
  tearDown(
    () => messenger.setMockMethodCallHandler(MacDesktopShell.channel, null),
  );

  Future<MacDesktopShell> shell([Map<String, Object> saved = const {}]) async {
    SharedPreferences.setMockInitialValues(saved);
    return MacDesktopShell(await SharedPreferences.getInstance());
  }

  test('没设置过时用默认值，启动时交给原生端', () async {
    replies['start'] = {'hotkeyTaken': true, 'openAtLogin': true};
    final s = await shell();
    await s.start();

    expect(calls.single.arguments, {
      'showInMenuBar': true,
      'hotkey': 'alt+meta+k',
      'allowScreenCapture': false,
    });
    expect(s.settings.value.hotkeyTaken, isTrue);
    expect(s.settings.value.openAtLogin, isTrue);
    expect(s.settings.value.closeAfterCopy, isTrue);
  });

  test('改过的设置下次启动还在', () async {
    replies['setHotkey'] = true;
    final s = await shell();
    await s.setShowInMenuBar(false);
    await s.setCloseAfterCopy(false);
    await s.setAllowScreenCapture(true);
    expect(await s.setHotkey('ctrl+shift+p'), isTrue);

    final again = MacDesktopShell(await SharedPreferences.getInstance());
    final v = again.settings.value;
    expect(v.showInMenuBar, isFalse);
    expect(v.closeAfterCopy, isFalse);
    expect(v.allowScreenCapture, isTrue);
    expect(v.hotkey, 'ctrl+shift+p');
  });

  test('快捷键被占用时保留原来的', () async {
    replies['setHotkey'] = false;
    final s = await shell();
    expect(await s.setHotkey('meta+space'), isFalse);
    expect(s.settings.value.hotkey, 'alt+meta+k');
    expect(s.settings.value.hotkeyTaken, isFalse);
  });

  test('登录时打开以系统的结果为准', () async {
    replies['setOpenAtLogin'] = false;
    final s = await shell();
    await s.setOpenAtLogin(true);
    expect(s.settings.value.openAtLogin, isFalse);
  });

  test('hotkeyLabel 按苹果的顺序写修饰键', () {
    expect(hotkeyLabel('alt+meta+k'), '⌥⌘K');
    expect(hotkeyLabel('meta+shift+ctrl+space'), '⌃⇧⌘Space');
  });
}
