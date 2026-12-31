import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/app.dart';
import 'package:password_vault/core/security/clipboard_service.dart';

const _toBackground = [
  AppLifecycleState.inactive,
  AppLifecycleState.hidden,
  AppLifecycleState.paused,
];
const _toForeground = [
  AppLifecycleState.hidden,
  AppLifecycleState.inactive,
  AppLifecycleState.resumed,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String?> writes;
  late int reads;
  String? clipboard;
  Completer<void>? readGate;
  Completer<void>? writeGate;
  // 读不到剪贴板，比如 Android 失去焦点
  late bool readsUnavailable;
  // 写入这些内容时平台报错
  late Set<String> failingWrites;

  setUp(() {
    writes = [];
    reads = 0;
    clipboard = null;
    readGate = null;
    writeGate = null;
    readsUnavailable = false;
    failingWrites = {};
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      switch (call.method) {
        case 'Clipboard.setData':
          final text = (call.arguments as Map)['text'] as String?;
          await writeGate?.future;
          if (failingWrites.contains(text)) {
            throw PlatformException(code: 'write_failed');
          }
          writes.add(text);
          clipboard = text;
        case 'Clipboard.getData':
          reads++;
          await readGate?.future;
          if (readsUnavailable || clipboard == null) return null;
          return {'text': clipboard};
      }
      return null;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Future<void> moveThrough(
    WidgetTester tester,
    List<AppLifecycleState> states,
  ) async {
    for (final state in states) {
      tester.binding.handleAppLifecycleStateChanged(state);
      await tester.pump();
    }
  }

  testWidgets('到期后才清除', (tester) async {
    await ClipboardService.copyWithAutoClear('secret');
    expect(writes, ['secret']);

    await tester.pump(const Duration(seconds: 29));
    expect(writes, ['secret']);

    await tester.pump(const Duration(seconds: 2));
    expect(writes.last, '');
  });

  testWidgets('到期前剪贴板已换成别的内容：不清，不能抹掉用户在别处复制的东西', (tester) async {
    await ClipboardService.copyWithAutoClear('secret');
    clipboard = 'from another app';

    await tester.pump(const Duration(seconds: 31));

    expect(writes, ['secret']);
    expect(clipboard, 'from another app');
  });

  testWidgets('未到期时回到前台不清除', (tester) async {
    await ClipboardService.copyWithAutoClear('secret');

    await ClipboardService.onAppResumed();
    expect(writes, ['secret']);

    await ClipboardService.clear();
  });

  testWidgets('没有复制过时回到前台不碰剪贴板', (tester) async {
    await ClipboardService.onAppResumed();

    expect(reads, 0);
    expect(writes, isEmpty);
  });

  testWidgets('在后台到期：先不读不清，回到前台确认还是自己那条再清，只读一次', (tester) async {
    await ClipboardService.copyWithAutoClear('secret');
    await moveThrough(tester, _toBackground);

    await tester.pump(const Duration(seconds: 31));
    expect(reads, 0);
    expect(writes, ['secret']);

    await moveThrough(tester, _toForeground);
    // iOS 回到前台时到期的计时器和 onAppResumed 会一起触发
    await Future.wait([
      ClipboardService.onAppResumed(),
      ClipboardService.onAppResumed(),
    ]);

    expect(reads, 1);
    expect(writes.last, '');
  });

  testWidgets('后台期间别的 App 复制了新内容：回到前台不清', (tester) async {
    await ClipboardService.copyWithAutoClear('secret');
    await moveThrough(tester, _toBackground);
    clipboard = 'from another app';

    await tester.pump(const Duration(seconds: 31));
    await moveThrough(tester, _toForeground);
    await ClipboardService.onAppResumed();

    expect(writes, ['secret']);
    expect(clipboard, 'from another app');
  });

  testWidgets('锁定时只清自己复制的内容', (tester) async {
    await ClipboardService.copyWithAutoClear('secret', clearAfterSeconds: 0);
    clipboard = 'from another app';
    await ClipboardService.clear();
    expect(writes, ['secret']);

    await ClipboardService.copyWithAutoClear('secret', clearAfterSeconds: 0);
    await ClipboardService.clear();
    expect(clipboard, '');
  });

  testWidgets('确认归属期间又复制了新内容：不清新内容，之后的清除照常', (tester) async {
    readGate = Completer<void>();
    await ClipboardService.copyWithAutoClear('secret', clearAfterSeconds: 0);
    final first = ClipboardService.clear();
    await tester.pump();

    await ClipboardService.copyWithAutoClear('second', clearAfterSeconds: 0);
    readGate!.complete();
    readGate = null;
    await first;
    expect(clipboard, 'second');

    await ClipboardService.clear();
    expect(clipboard, '');
  });

  testWidgets('排队的清除只针对当时那次复制，不提前清掉之后的复制', (tester) async {
    readGate = Completer<void>();
    await ClipboardService.copyWithAutoClear('A', clearAfterSeconds: 0);
    final first = ClipboardService.clear();
    await tester.pump();
    expect(reads, 1);
    await ClipboardService.copyWithAutoClear('B', clearAfterSeconds: 0);
    final queued = ClipboardService.clear();
    await ClipboardService.copyWithAutoClear('C', clearAfterSeconds: 0);

    readGate!.complete();
    readGate = null;
    await Future.wait([first, queued]);
    expect(clipboard, 'C');

    await ClipboardService.clear();
    expect(clipboard, '');
  });

  testWidgets('清除写入失败：还记得剪贴板里是自己的，下次再清', (tester) async {
    await ClipboardService.copyWithAutoClear('secret', clearAfterSeconds: 0);
    failingWrites = {' '};
    await ClipboardService.clear();
    expect(clipboard, 'secret');

    failingWrites = {};
    await ClipboardService.onAppResumed();
    expect(clipboard, '');
  });

  testWidgets('新的复制写入失败：上一次的密码照样到期清除', (tester) async {
    await ClipboardService.copyWithAutoClear('secret');
    failingWrites = {'second'};
    expect(await ClipboardService.copyWithAutoClear('second'), isFalse);
    expect(clipboard, 'secret');

    await tester.pump(const Duration(seconds: 31));
    expect(clipboard, '');
  });

  testWidgets('Android 前台读不到剪贴板：先不放下，下次能读时再清', (tester) async {
    await ClipboardService.copyWithAutoClear('secret');
    readsUnavailable = true;
    await tester.pump(const Duration(seconds: 31));
    expect(writes, ['secret']);

    readsUnavailable = false;
    await ClipboardService.onAppResumed();
    expect(clipboard, '');
  });

  testWidgets('iOS 读不到剪贴板（拒绝了粘贴授权）：当作已被替换，不反复去读', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await ClipboardService.copyWithAutoClear('secret', clearAfterSeconds: 0);
      readsUnavailable = true;
      await ClipboardService.clear();
      expect(reads, 1);

      readsUnavailable = false;
      await ClipboardService.onAppResumed();
      await ClipboardService.clear();
      expect(reads, 1);
      expect(writes, ['secret']);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('复制还没写完就锁定：写完后立即清，不再重新计时', (tester) async {
    writeGate = Completer<void>();
    final copy = ClipboardService.copyWithAutoClear('secret');
    await tester.pump();
    final lock = ClipboardService.clear();

    writeGate!.complete();
    writeGate = null;
    expect(await copy, isTrue);
    await lock;
    await tester.pump();
    expect(clipboard, '');

    final cleared = writes.length;
    await tester.pump(const Duration(seconds: 31));
    expect(writes, hasLength(cleared));
  });

  group('退出前', () {
    /// 剪贴板的读写不走假时钟，重试的间隔走
    Future<Duration> exit(WidgetTester tester) async {
      final start = tester.binding.clock.now();
      var done = false;
      unawaited(ClipboardService.clearBeforeExit().then((_) => done = true));
      while (!done) {
        await tester.pump(const Duration(milliseconds: 50));
        if (tester.binding.clock.now().difference(start).inSeconds > 5) break;
      }
      expect(done, isTrue, reason: '不能拦着退出');
      return tester.binding.clock.now().difference(start);
    }

    testWidgets('等清完再走；没复制过、已经换成别人的内容都不动', (tester) async {
      await exit(tester);
      expect(reads, 0);
      expect(writes, isEmpty);

      await ClipboardService.copyWithAutoClear('secret');
      await exit(tester);
      expect(clipboard, '');

      await ClipboardService.copyWithAutoClear('secret');
      clipboard = 'from another app';
      await exit(tester);
      expect(clipboard, 'from another app');
    });

    testWidgets('剪贴板正被占用：过一会儿再试', (tester) async {
      await ClipboardService.copyWithAutoClear('secret', clearAfterSeconds: 0);
      failingWrites = {' '};
      Timer(const Duration(milliseconds: 250), () => failingWrites = {});
      await exit(tester);
      expect(clipboard, '');
    });

    testWidgets('一直清不掉、或者系统没有回应：最多等 1 秒', (tester) async {
      await ClipboardService.copyWithAutoClear('secret', clearAfterSeconds: 0);
      failingWrites = {' '};
      expect(await exit(tester), lessThan(const Duration(milliseconds: 1200)));
      expect(clipboard, 'secret');

      failingWrites = {};
      readGate = Completer<void>();
      expect(await exit(tester), lessThan(const Duration(milliseconds: 1200)));
      readGate!.complete();
      await tester.pump(const Duration(seconds: 1));
      await ClipboardService.clear();
    });
  });

  testWidgets('切到后台不清除，否则无法粘贴到其他 App', (tester) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: App()));
    await tester.pump();

    await ClipboardService.copyWithAutoClear('secret');
    writes.clear();

    await moveThrough(tester, _toBackground);
    expect(writes, isEmpty);

    await moveThrough(tester, _toForeground);
    expect(writes, isEmpty);

    await ClipboardService.clear();
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
