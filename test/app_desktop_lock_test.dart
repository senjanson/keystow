import 'dart:ui' show AppExitResponse;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/app.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/desktop/desktop_presence.dart';
import 'package:password_vault/core/router/app_router.dart';
import 'package:password_vault/core/security/auto_lock_hold.dart';
import 'package:password_vault/core/security/clipboard_service.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/vault/providers/vault_editor_provider.dart';

import 'support/desktop.dart';

class _FakeSessionManager extends SessionManager {
  _FakeSessionManager(this.db);

  final AppDatabase db;
  bool locked = false;

  @override
  VaultStatus get status => locked ? VaultStatus.locked : VaultStatus.unlocked;

  @override
  AppDatabase? get database => locked ? null : db;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> unlockWithPassword(String password) async {
    locked = false;
    return true;
  }

  @override
  Future<void> lock() async => locked = true;
}

/// 电脑上窗口关着、在后台都不等于离开了会回来：到点主动锁，从最后一次操作算起。
void main() {
  late AppDatabase db;
  late ProviderContainer container;

  Future<void> pumpApp(WidgetTester tester, String timeout) async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() => db.setSetting('lockTimeout', timeout));
    container = ProviderContainer(
      overrides: [
        sessionManagerProvider.overrideWithValue(_FakeSessionManager(db)),
        routerProvider.overrideWithValue(
          GoRouter(
            routes: [
              GoRoute(path: '/', builder: (_, __) => const SizedBox.shrink()),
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
    DesktopPresence.panelOpen.value = false;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await tester.runAsync(db.close);
  }

  VaultStatus status() => container.read(vaultStatusProvider);

  void lifecycle(WidgetTester tester, AppLifecycleState state) =>
      tester.binding.handleAppLifecycleStateChanged(state);

  /// 过去这么久：真实时钟和测试里的计时器都要走
  Future<void> pass(WidgetTester tester, int ms) async {
    final d = Duration(milliseconds: ms);
    await tester.runAsync(() => Future<void>.delayed(d));
    await tester.pump(d);
    await tester.pump();
  }

  testDesktop('窗口关着也到点就锁，不等用户回来', (tester) async {
    await pumpApp(tester, '1');
    lifecycle(tester, AppLifecycleState.inactive);
    lifecycle(tester, AppLifecycleState.hidden);
    await tester.pump();
    expect(status(), VaultStatus.unlocked);

    await pass(tester, 1100);
    expect(status(), VaultStatus.locked);
    await cleanUp(tester);
  });

  testDesktop('从最后一次操作算起，不从切走时算起', (tester) async {
    // 用的是真时间，机器忙时会多花几百毫秒，要留够余量
    await pumpApp(tester, '3');
    await pass(tester, 1800);
    lifecycle(tester, AppLifecycleState.inactive);
    await tester.pump();
    expect(status(), VaultStatus.unlocked);

    await pass(tester, 1400);
    expect(status(), VaultStatus.locked);
    await cleanUp(tester);
  });

  testDesktop('小窗里的操作也算', (tester) async {
    await pumpApp(tester, '3');
    lifecycle(tester, AppLifecycleState.inactive);
    await pass(tester, 1800);
    DesktopPresence.touch();
    await pass(tester, 1800);
    expect(status(), VaultStatus.unlocked);

    await pass(tester, 1400);
    expect(status(), VaultStatus.locked);
    await cleanUp(tester);
  });

  testDesktop('不锁定：离开多久都不锁', (tester) async {
    await pumpApp(tester, '0');
    lifecycle(tester, AppLifecycleState.inactive);
    await pass(tester, 1100);
    await tester.pump(const Duration(hours: 1));
    expect(status(), VaultStatus.unlocked);
    await cleanUp(tester);
  });

  testDesktop('选择器开着时离开，按放宽的时间算', (tester) async {
    await pumpApp(tester, '1');
    await AutoLockHold.during(() async {
      lifecycle(tester, AppLifecycleState.inactive);
      await pass(tester, 1100);
      expect(status(), VaultStatus.unlocked);
    });
    await cleanUp(tester);
  });

  testDesktop('关窗口：先问没保存的，放弃后锁定再退出', (tester) async {
    await pumpApp(tester, '0');
    var discard = false;
    container.read(unsavedEditsProvider).mark('page', () async => discard);
    expect(
      await tester.binding.handleRequestAppExit(),
      AppExitResponse.cancel,
    );
    expect(status(), VaultStatus.unlocked);

    discard = true;
    expect(await tester.binding.handleRequestAppExit(), AppExitResponse.exit);
    expect(status(), VaultStatus.locked);
    await cleanUp(tester);
  }, platform: TargetPlatform.windows);

  for (final locked in [false, true]) {
    testDesktop('退出前清掉复制的密码${locked ? '，已经锁着也清' : ''}', (tester) async {
      await pumpApp(tester, '0');
      String? clipboard;
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard = (call.arguments as Map)['text'] as String?;
        }
        return call.method == 'Clipboard.getData' ? {'text': clipboard} : null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await ClipboardService.copyWithAutoClear('secret');
      if (locked) {
        await container.read(vaultStatusProvider.notifier).lock();
        await tester.pump();
        // 自动锁定不清剪贴板，刚复制的还要能粘贴
        expect(clipboard, 'secret');
      }
      expect(await tester.binding.handleRequestAppExit(), AppExitResponse.exit);
      expect(clipboard, '');
      await tester.pump(const Duration(seconds: 31));
      await cleanUp(tester);
    }, platform: TargetPlatform.windows);
  }

  group('「立即」', () {
    testDesktop('切到别的 App 就锁', (tester) async {
      await pumpApp(tester, '-1');
      lifecycle(tester, AppLifecycleState.inactive);
      await pass(tester, 10);
      expect(status(), VaultStatus.locked);
      await cleanUp(tester);
    });

    testDesktop('小窗开着先不锁，关掉后锁', (tester) async {
      await pumpApp(tester, '-1');
      DesktopPresence.panelOpen.value = true;
      lifecycle(tester, AppLifecycleState.inactive);
      await pass(tester, 100);
      expect(status(), VaultStatus.unlocked);

      DesktopPresence.panelOpen.value = false;
      await pass(tester, 100);
      expect(status(), VaultStatus.unlocked, reason: '可能正在打开主窗口');
      await pass(tester, 500);
      expect(status(), VaultStatus.locked);
      await cleanUp(tester);
    });

    testDesktop('从小窗打开主窗口，不锁', (tester) async {
      await pumpApp(tester, '-1');
      DesktopPresence.panelOpen.value = true;
      lifecycle(tester, AppLifecycleState.inactive);
      await pass(tester, 100);
      DesktopPresence.panelOpen.value = false;
      lifecycle(tester, AppLifecycleState.resumed);
      await pass(tester, 700);
      expect(status(), VaultStatus.unlocked);
      await cleanUp(tester);
    });

    testDesktop('触控 ID 弹窗让 App 失去前台，验证完回来不锁', (tester) async {
      await pumpApp(tester, '-1');
      await container.read(vaultStatusProvider.notifier).lock();
      lifecycle(tester, AppLifecycleState.inactive);
      await tester.pump();
      await container
          .read(vaultStatusProvider.notifier)
          .unlockWithPassword('x');
      await pass(tester, 100);
      lifecycle(tester, AppLifecycleState.resumed);
      await pass(tester, 100);
      expect(status(), VaultStatus.unlocked);

      lifecycle(tester, AppLifecycleState.inactive);
      await pass(tester, 10);
      expect(status(), VaultStatus.locked, reason: '真的切走了就锁');
      await cleanUp(tester);
    });
  });
}
