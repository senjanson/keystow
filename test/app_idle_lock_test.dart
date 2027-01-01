import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/app.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/platform/screen_security_service.dart';
import 'package:password_vault/core/router/app_router.dart';
import 'package:password_vault/core/security/auto_lock_hold.dart';
import 'package:password_vault/core/security/lock_timeout.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';

class _FakeSessionManager extends SessionManager {
  final AppDatabase db;
  bool locked = false;

  _FakeSessionManager(this.db);

  @override
  VaultStatus get status => locked ? VaultStatus.locked : VaultStatus.unlocked;

  @override
  AppDatabase? get database => locked ? null : db;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> lock() async => locked = true;
}

/// B1：前台无操作自动锁定；B3：解锁后按设置应用截屏开关。
void main() {
  late AppDatabase db;
  late _FakeSessionManager manager;
  late ProviderContainer container;

  Future<void> pumpApp(
    WidgetTester tester,
    String timeout, {
    Map<String, String> settings = const {},
    Widget page = const SizedBox.expand(),
  }) async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      await db.setSetting(kLockTimeoutSettingKey, timeout);
      for (final e in settings.entries) {
        await db.setSetting(e.key, e.value);
      }
    });
    manager = _FakeSessionManager(db);
    container = ProviderContainer(
      overrides: [
        sessionManagerProvider.overrideWithValue(manager),
        routerProvider.overrideWithValue(
          GoRouter(
            routes: [
              GoRoute(path: '/', builder: (_, __) => page),
            ],
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    await tester.pump();
  }

  Future<void> cleanUp(WidgetTester tester) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await tester.runAsync(db.close);
  }

  VaultStatus status() => container.read(vaultStatusProvider);

  group('foregroundIdleLimit', () {
    test('0 不锁定，-1 和不足 30 秒的都按 30 秒，其余按设置', () {
      expect(foregroundIdleLimit(kLockTimeoutNever), isNull);
      expect(foregroundIdleLimit(kLockTimeoutImmediate),
          const Duration(seconds: 30));
      expect(foregroundIdleLimit(1), const Duration(seconds: 30));
      expect(foregroundIdleLimit(300), const Duration(seconds: 300));
    });
  });

  testWidgets('前台停着不操作，到时间就锁定', (tester) async {
    await pumpApp(tester, '60');

    await tester.pump(const Duration(seconds: 59));
    expect(status(), VaultStatus.unlocked);

    await tester.pump(const Duration(seconds: 2));
    expect(status(), VaultStatus.locked);

    await cleanUp(tester);
  });

  testWidgets('触摸会重新开始计时', (tester) async {
    await pumpApp(tester, '60');

    await tester.pump(const Duration(seconds: 40));
    await tester.tapAt(const Offset(20, 20));
    await tester.pump(const Duration(seconds: 40));
    expect(status(), VaultStatus.unlocked);

    await tester.pump(const Duration(seconds: 21));
    expect(status(), VaultStatus.locked);

    await cleanUp(tester);
  });

  testWidgets('按键也算操作', (tester) async {
    await pumpApp(tester, '60');

    await tester.pump(const Duration(seconds: 40));
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.pump(const Duration(seconds: 40));
    expect(status(), VaultStatus.unlocked);

    await cleanUp(tester);
  });

  testWidgets('软键盘打字也算操作，停下来照常锁', (tester) async {
    await pumpApp(
      tester,
      '$kDefaultLockTimeoutSeconds',
      page: const Scaffold(body: TextField()),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
    // 软键盘的字走输入法通道，没有触摸和按键事件
    var text = '';
    for (var i = 0; i < 90; i++) {
      text += 'a';
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(status(), VaultStatus.unlocked, reason: '第 $i 秒');
    }
    await tester.pump(const Duration(seconds: 31));
    expect(status(), VaultStatus.locked);

    await cleanUp(tester);
  });

  testWidgets('系统选择器开着（iOS、桌面端 App 还在前台）时不按平常的无操作时间锁，关掉后从头计',
      (tester) async {
    await pumpApp(tester, '60');
    await tester.pump(const Duration(seconds: 40));
    final picked = Completer<void>();
    final picking = AutoLockHold.during(() => picked.future);

    // 选择器里的触摸到不了 App，这 100 秒在 App 看来都是无操作
    await tester.pump(const Duration(seconds: 100));
    expect(status(), VaultStatus.unlocked);

    picked.complete();
    await picking;
    await tester.pump(const Duration(seconds: 59));
    expect(status(), VaultStatus.unlocked);
    await tester.pump(const Duration(seconds: 2));
    expect(status(), VaultStatus.locked);

    await cleanUp(tester);
  });

  testWidgets('系统选择器开得太久，超过上限照样锁', (tester) async {
    AutoLockHold.debugMaxHold = const Duration(seconds: 90);
    addTearDown(() => AutoLockHold.debugMaxHold = null);
    await pumpApp(tester, '60');
    final picked = Completer<void>();
    final picking = AutoLockHold.during(() => picked.future);

    await tester.pump(const Duration(seconds: 89));
    expect(status(), VaultStatus.unlocked);
    await tester.pump(const Duration(seconds: 2));
    expect(status(), VaultStatus.locked);

    picked.complete();
    await picking;
    await cleanUp(tester);
  });

  testWidgets('「立即」：前台按最短的 30 秒无操作锁定', (tester) async {
    await pumpApp(tester, '$kLockTimeoutImmediate');

    await tester.pump(const Duration(seconds: 29));
    expect(status(), VaultStatus.unlocked);
    await tester.pump(const Duration(seconds: 2));
    expect(status(), VaultStatus.locked);

    await cleanUp(tester);
  });

  testWidgets('「立即」：离开 App 再回来就锁定，不管离开多久', (tester) async {
    await pumpApp(tester, '$kLockTimeoutImmediate');

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    expect(status(), VaultStatus.locked);

    await cleanUp(tester);
  });

  testWidgets('不锁定：前台停多久都不锁', (tester) async {
    await pumpApp(tester, '$kLockTimeoutNever');

    await tester.pump(const Duration(minutes: 30));
    expect(status(), VaultStatus.unlocked);

    await cleanUp(tester);
  });

  testWidgets('解锁期间在设置里改了超时，最迟 30 秒后按新值计时', (tester) async {
    await pumpApp(tester, '$kLockTimeoutNever');

    await tester.pump(const Duration(seconds: 10));
    await tester.runAsync(() => db.setSetting(kLockTimeoutSettingKey, '60'));
    await tester.pump(const Duration(seconds: 25));
    expect(status(), VaultStatus.unlocked);

    // 计时从上次操作算起，这时已过了 60 秒以上
    await tester.pump(const Duration(seconds: 30));
    expect(status(), VaultStatus.locked);

    await cleanUp(tester);
  });

  testWidgets('在后台时不按前台计时锁定，回到前台重新计', (tester) async {
    await pumpApp(tester, '60');

    await tester.pump(const Duration(seconds: 50));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 30));
    // 真实时间几乎没过，后台计时不会锁；前台计时在后台停着
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(status(), VaultStatus.unlocked);

    await tester.pump(const Duration(seconds: 50));
    expect(status(), VaultStatus.unlocked);
    await tester.pump(const Duration(seconds: 11));
    expect(status(), VaultStatus.locked);

    await cleanUp(tester);
  });

  group('截屏开关', () {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    late List<bool> secureCalls;

    setUp(() {
      secureCalls = [];
      ScreenSecurityService.debugIsSupportedOverride = true;
      messenger.setMockMethodCallHandler(ScreenSecurityService.channel,
          (call) async {
        expect(call.method, 'setSecure');
        secureCalls.add((call.arguments as Map)['secure'] as bool);
        return null;
      });
    });

    tearDown(() {
      ScreenSecurityService.debugIsSupportedOverride = null;
      messenger.setMockMethodCallHandler(ScreenSecurityService.channel, null);
    });

    testWidgets('解锁时按设置允许截屏，锁定后恢复禁止', (tester) async {
      await pumpApp(
        tester,
        '60',
        settings: {ScreenSecurityService.settingKey: 'true'},
      );
      await tester.pump();
      expect(secureCalls, [false]);

      await container.read(vaultStatusProvider.notifier).lock();
      await tester.pump();
      expect(secureCalls, [false, true]);

      await cleanUp(tester);
    });

    testWidgets('没设置过时解锁后也保持禁止截屏', (tester) async {
      await pumpApp(tester, '60');
      await tester.pump();
      expect(secureCalls, [true]);

      await cleanUp(tester);
    });
  });
}
