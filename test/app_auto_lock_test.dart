import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/app.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/router/app_router.dart';
import 'package:password_vault/core/security/auto_lock_hold.dart';
import 'package:password_vault/core/security/lock_timeout.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/settings/data/export_file.dart';
import 'package:password_vault/features/settings/data/plaintext_share.dart';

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

void main() {
  late AppDatabase db;
  late _FakeSessionManager manager;
  late ProviderContainer container;

  Future<void> pumpApp(WidgetTester tester, String timeout) async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() => db.setSetting('lockTimeout', timeout));
    manager = _FakeSessionManager(db);
    container = ProviderContainer(
      overrides: [
        sessionManagerProvider.overrideWithValue(manager),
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
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await tester.runAsync(db.close);
  }

  /// 进后台，等真实时间过去 [away]。读超时设置要经过 pump 才能完成。
  Future<void> goBackground(WidgetTester tester, Duration away) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(away));
    await tester.pump();
  }

  testWidgets('超时后在回到前台的同一个回调里就锁定，不先画出已解锁的内容', (tester) async {
    await pumpApp(tester, '1');

    await goBackground(tester, const Duration(milliseconds: 1100));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    // 这里不能 pump：pump 就是画下一帧
    expect(container.read(vaultStatusProvider), VaultStatus.locked);

    await cleanUp(tester);
  });

  testWidgets('macOS 窗口只是失去焦点（inactive）也计时，超时后锁定', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await pumpApp(tester, '1');

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 1100)),
    );
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    expect(container.read(vaultStatusProvider), VaultStatus.locked);

    await cleanUp(tester);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('手机上 inactive（控制中心、Face ID 弹窗）不算离开', (tester) async {
    await pumpApp(tester, '1');

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 1100)),
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(container.read(vaultStatusProvider), VaultStatus.unlocked);

    await cleanUp(tester);
  });

  testWidgets('Android 分享明文时熄屏再亮屏，面板还盖着、没到 resumed 也锁定', (tester) async {
    await pumpApp(tester, '$kLockTimeoutImmediate');
    const share = MethodChannel('dev.fluttercommunity.plus/share');
    const storage = MethodChannel('com.sen.password_vault/backup_storage');
    final messenger = tester.binding.defaultBinaryMessenger;
    final native = <String>[];
    final sheet = Completer<Object?>();
    messenger.setMockMethodCallHandler(share, (_) => sheet.future);
    messenger.setMockMethodCallHandler(storage, (call) async {
      native.add(call.method);
      return true;
    });
    final dir = Directory.systemTemp.createTempSync('auto_lock');
    addTearDown(() {
      messenger.setMockMethodCallHandler(share, null);
      messenger.setMockMethodCallHandler(storage, null);
      dir.deleteSync(recursive: true);
    });
    final changes = ValueNotifier(0);
    container.listen(vaultStatusProvider, (_, __) => changes.value++);
    final file = File('${dir.path}/passwords_export_1.csv');
    Object? error;
    await tester.runAsync(() async {
      unawaited(
        sharePlaintextFile(
          file,
          'x',
          mimeType: 'text/csv',
          subject: 's',
          sharePositionOrigin: const Rect.fromLTWH(0, 0, 1, 1),
          lockChanges: changes,
          stillUnlocked: () =>
              container.read(vaultStatusProvider) == VaultStatus.unlocked,
        ).catchError((Object e) {
          error = e;
        }),
      );
      for (var i = 0; i < 100 && !file.existsSync(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    expect(file.existsSync(), isTrue);

    await goBackground(tester, const Duration(milliseconds: 50));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    for (var i = 0; i < 100 && error == null; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }

    expect(container.read(vaultStatusProvider), VaultStatus.locked);
    expect(error, isA<ExportLockedException>());
    expect(native, contains('dismissShareSheet'));
    expect(file.existsSync(), isFalse);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await cleanUp(tester);
  });

  testWidgets('从后台回来、刚看得见还没拿到焦点（inactive）就锁，不等 resumed', (tester) async {
    await pumpApp(tester, '1');

    await goBackground(tester, const Duration(milliseconds: 1100));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    // 不能 pump：下一帧就画出内容了
    expect(container.read(vaultStatusProvider), VaultStatus.locked);

    await cleanUp(tester);
  });

  testWidgets('没到超时、停在看得见但没焦点的状态，仍按无操作时间锁定', (tester) async {
    await pumpApp(tester, '30');

    await goBackground(tester, const Duration(milliseconds: 100));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(container.read(vaultStatusProvider), VaultStatus.unlocked);
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(seconds: 10));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
    }
    await tester.pump();
    expect(container.read(vaultStatusProvider), VaultStatus.locked);

    await cleanUp(tester);
  });

  testWidgets('没到超时不锁定', (tester) async {
    await pumpApp(tester, '900');

    await goBackground(tester, const Duration(milliseconds: 1100));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(container.read(vaultStatusProvider), VaultStatus.unlocked);

    await cleanUp(tester);
  });

  testWidgets('设置为从不锁定时不锁定', (tester) async {
    await pumpApp(tester, '0');

    await goBackground(tester, const Duration(milliseconds: 1100));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(container.read(vaultStatusProvider), VaultStatus.unlocked);

    await cleanUp(tester);
  });

  testWidgets('进后台时没来得及读完设置，回到前台时再读，仍然锁定', (tester) async {
    await pumpApp(tester, '1');

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    // 不 pump，读取还没完成
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 1100)),
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(container.read(vaultStatusProvider), VaultStatus.locked);

    await cleanUp(tester);
  });

  group('本 App 自己打开的系统选择器开着时', () {
    testWidgets('离开超过设置的超时也不锁，选好的文件回来有人接', (tester) async {
      await pumpApp(tester, '1');
      final picked = Completer<void>();
      final picking = AutoLockHold.during(() => picked.future);

      await goBackground(tester, const Duration(milliseconds: 1100));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      expect(container.read(vaultStatusProvider), VaultStatus.unlocked);

      picked.complete();
      await picking;
      await cleanUp(tester);
    });

    testWidgets('选择器的结果比回到前台的通知先到，也不锁', (tester) async {
      await pumpApp(tester, '1');
      final picked = Completer<void>();
      final picking = AutoLockHold.during(() => picked.future);

      await goBackground(tester, const Duration(milliseconds: 1100));
      picked.complete();
      await picking;
      expect(AutoLockHold.active, isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      expect(container.read(vaultStatusProvider), VaultStatus.unlocked);

      await cleanUp(tester);
    });

    testWidgets('「立即」也不锁', (tester) async {
      await pumpApp(tester, '-1');
      final picked = Completer<void>();
      final picking = AutoLockHold.during(() => picked.future);

      await goBackground(tester, const Duration(milliseconds: 300));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      expect(container.read(vaultStatusProvider), VaultStatus.unlocked);

      picked.complete();
      await picking;
      await cleanUp(tester);
    });

    testWidgets('开得太久，超过上限照样锁', (tester) async {
      AutoLockHold.debugMaxHold = const Duration(seconds: 1);
      addTearDown(() => AutoLockHold.debugMaxHold = null);
      await pumpApp(tester, '-1');
      final picked = Completer<void>();
      final picking = AutoLockHold.during(() => picked.future);

      await goBackground(tester, const Duration(milliseconds: 1100));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

      expect(container.read(vaultStatusProvider), VaultStatus.locked);

      picked.complete();
      await picking;
      await cleanUp(tester);
    });

    testWidgets('选择器关掉以后再离开，按平常的超时锁', (tester) async {
      await pumpApp(tester, '1');
      await AutoLockHold.during(() async {});

      await goBackground(tester, const Duration(milliseconds: 1100));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

      expect(container.read(vaultStatusProvider), VaultStatus.locked);

      await cleanUp(tester);
    });
  });

  testWidgets('自动锁定不影响下次回到锁屏时自动弹生物识别', (tester) async {
    await pumpApp(tester, '1');

    await goBackground(tester, const Duration(milliseconds: 1100));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(
      container.read(vaultStatusProvider.notifier).takeManualLock(),
      isFalse,
    );

    await cleanUp(tester);
  });
}
