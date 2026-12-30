import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/app.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/desktop/system_lock_host.dart';
import 'package:password_vault/core/router/app_router.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';

import '../../support/desktop.dart';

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
  Future<void> lock() async => locked = true;
}

void main() {
  // Windows 原生端发来的消息，见 windows/runner/flutter_window.cpp
  Future<void> native(WidgetTester tester, String reason, bool away) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemLockHost.channel.name,
      SystemLockHost.channel.codec.encodeMethodCall(MethodCall(reason, away)),
      (_) {},
    );
    await tester.pump();
  }

  for (final reason in ['sleep', 'lock', 'switched']) {
    testDesktop('$reason：设了不自动锁定也马上锁，旧提示一起收掉',
        platform: TargetPlatform.windows, (tester) async {
      SharedPreferences.setMockInitialValues({});
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() => db.setSetting('lockTimeout', '0'));
      final container = ProviderContainer(
        overrides: [
          sessionManagerProvider.overrideWithValue(_FakeSessionManager(db)),
          routerProvider.overrideWithValue(
            GoRouter(routes: [
              GoRoute(path: '/', builder: (_, __) => const Scaffold()),
            ]),
          ),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const App()),
      );
      await SystemLockHost(container).start();
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold)))
        ..showSnackBar(const SnackBar(content: Text('已复制')))
        ..showSnackBar(const SnackBar(content: Text('排队的')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('已复制'), findsOneWidget);

      // 回来、醒来的消息不会锁
      await native(tester, reason, false);
      expect(container.read(vaultStatusProvider), VaultStatus.unlocked);

      await native(tester, reason, true);
      expect(container.read(vaultStatusProvider), VaultStatus.locked);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(SnackBar), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(SnackBar), findsNothing);

      SystemLockHost.channel.setMethodCallHandler(null);
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await tester.runAsync(db.close);
    });
  }
}
