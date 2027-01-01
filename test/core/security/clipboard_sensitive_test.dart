import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/security/clipboard_service.dart';

/// A2：复制密码时走原生通道标记为敏感内容，失败或其他平台退回 Clipboard.setData。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = ClipboardService.sensitiveChannel;

  late List<String?> flutterWrites;
  late List<Map<Object?, Object?>> nativeWrites;
  late int nativeClears;
  late int reads;
  String? clipboard;
  // null：原生通道没注册；true / false：返回值；'throw'：抛 PlatformException
  Object? nativeBehavior;

  setUp(() {
    flutterWrites = [];
    nativeWrites = [];
    nativeClears = 0;
    reads = 0;
    clipboard = null;
    nativeBehavior = true;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      switch (call.method) {
        case 'Clipboard.setData':
          final text = (call.arguments as Map)['text'] as String?;
          flutterWrites.add(text);
          clipboard = text;
        case 'Clipboard.getData':
          reads++;
          return clipboard == null ? null : {'text': clipboard};
      }
      return null;
    });
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (nativeBehavior == null) throw MissingPluginException();
      if (nativeBehavior == 'throw') {
        throw PlatformException(code: 'copy_failed');
      }
      if (call.method == 'clearOwned') {
        nativeClears++;
        return null;
      }
      expect(call.method, 'setSensitiveText');
      final args = call.arguments as Map<Object?, Object?>;
      nativeWrites.add(args);
      if (nativeBehavior == true) clipboard = args['text'] as String?;
      return nativeBehavior;
    });
  });

  // 每个测试结束前都 clear()：放下这次复制、取消计时器，不影响下一个测试
  tearDown(() {
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    messenger.setMockMethodCallHandler(channel, null);
    ClipboardService.debugUseNativeOverride = null;
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('Android 走原生通道写入，带上到期秒数，不再用 Clipboard.setData', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    ClipboardService.debugUseNativeOverride = true;

    final ok = await ClipboardService.copyWithAutoClear(
      'secret',
      clearAfterSeconds: 45,
    );

    expect(ok, isTrue);
    expect(nativeWrites, [
      {'text': 'secret', 'expireSeconds': 45},
    ]);
    expect(flutterWrites, isEmpty);
    await ClipboardService.clear();
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('Android 原生写入后计时清除照常：到期确认还是自己那条再清', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    ClipboardService.debugUseNativeOverride = true;

    await ClipboardService.copyWithAutoClear('secret');
    await tester.pump(const Duration(seconds: 31));

    expect(nativeWrites.single['text'], 'secret');
    // 清除用普通写入，写的不是机密
    expect(flutterWrites, [' ', '']);
    expect(clipboard, '');
    await ClipboardService.clear();
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('iPhone 到期、锁定时交给原生端比较计数，不读剪贴板（读了系统会问允不允许粘贴）', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    ClipboardService.debugUseNativeOverride = true;

    // 切走后在别的 App 又复制了东西，到期后才回来
    await ClipboardService.copyWithAutoClear('secret');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    clipboard = 'from another app';
    await tester.pump(const Duration(seconds: 31));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await ClipboardService.onAppResumed();
    expect(nativeClears, 1);

    await ClipboardService.copyWithAutoClear('secret');
    await ClipboardService.clear();
    expect(nativeClears, 2);

    expect(reads, 0);
    expect(flutterWrites, isEmpty);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('原生调用报错时退回 Clipboard.setData', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    ClipboardService.debugUseNativeOverride = true;
    nativeBehavior = 'throw';

    final ok = await ClipboardService.copyWithAutoClear('secret');

    expect(ok, isTrue);
    expect(flutterWrites, ['secret']);
    await ClipboardService.clear();
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('原生侧没注册时退回 Clipboard.setData', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    ClipboardService.debugUseNativeOverride = true;
    nativeBehavior = null;

    final ok = await ClipboardService.copyWithAutoClear('secret');

    expect(ok, isTrue);
    expect(flutterWrites, ['secret']);
    await ClipboardService.clear();
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('原生返回 false 时退回 Clipboard.setData', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    ClipboardService.debugUseNativeOverride = true;
    nativeBehavior = false;

    await ClipboardService.copyWithAutoClear('secret');

    expect(flutterWrites, ['secret']);
    await ClipboardService.clear();
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('不是在 Android / iOS 上运行时不走原生通道', (tester) async {
    // 测试跑在桌面上，不覆盖时就是这种情况
    ClipboardService.debugUseNativeOverride = null;

    await ClipboardService.copyWithAutoClear('secret');

    expect(nativeWrites, isEmpty);
    expect(flutterWrites, ['secret']);
    await ClipboardService.clear();
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('macOS 清除时让原生端比较变化计数，不读剪贴板', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    ClipboardService.debugUseNativeOverride = true;
    final native = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      native.add(call.method);
      return true;
    });
    final reads = <String>[];
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      reads.add(call.method);
      return null;
    });

    await ClipboardService.copyWithAutoClear('secret');
    await ClipboardService.clear();

    expect(native, ['setSensitiveText', 'clearOwned']);
    expect(reads, isEmpty);
    debugDefaultTargetPlatformOverride = null;
  });
}
