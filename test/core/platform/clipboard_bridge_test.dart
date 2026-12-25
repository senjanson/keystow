import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/platform/clipboard_bridge_provider.dart';
import 'package:password_vault/core/security/clipboard_service.dart';
import 'package:password_vault/features/sync/domain/clipboard_bridge.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = ClipboardService.sensitiveChannel;
  late List<MethodCall> calls;
  late bool blockedAtStart;

  setUp(() {
    calls = [];
    blockedAtStart = false;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return switch (call.method) {
        'start' => blockedAtStart,
        'read' => '内容',
        _ => true,
      };
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  Future<void> native(String method, Object args) =>
      messenger.handlePlatformMessage(
        channel.name,
        channel.codec.encodeMethodCall(MethodCall(method, args)),
        (_) {},
      );

  test('Mac：别的 App 复制的内容带着隐藏标记发出来', () async {
    final bridge = MacClipboardBridge();
    addTearDown(bridge.dispose);
    final got = <CopiedText>[];
    bridge.copied.listen(got.add);
    await bridge.startWatching();
    await native('copied', {'text': '你好', 'concealed': true});
    await pumpEventQueue();

    expect(got.single.text, '你好');
    expect(got.single.concealed, isTrue);
  });

  test('Mac：系统不让读时 blockedBySystem 为真，读到内容后恢复', () async {
    blockedAtStart = true;
    final bridge = MacClipboardBridge();
    addTearDown(bridge.dispose);
    await bridge.startWatching();
    expect(bridge.blockedBySystem.value, isTrue);

    await native('copied', {'text': 'a', 'concealed': false});
    expect(bridge.blockedBySystem.value, isFalse);
    await native('blocked', true);
    expect(bridge.blockedBySystem.value, isTrue);
  });

  test('Mac：敏感内容走带隐藏标记的写入，普通内容不标记', () async {
    ClipboardService.debugUseNativeOverride = true;
    addTearDown(() => ClipboardService.debugUseNativeOverride = null);
    final bridge = MacClipboardBridge();
    addTearDown(bridge.dispose);
    await bridge.write('a');
    // clearAfter 为 0 不启动计时器
    await bridge.write('b', sensitive: true, clearAfter: Duration.zero);

    expect(calls.map((c) => c.method), ['setText', 'setSensitiveText']);
    expect(calls.last.arguments, {'text': 'b', 'expireSeconds': 0});
  });
}
