import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/app.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/presentation/lock_screen.dart';
import 'package:password_vault/features/auth/presentation/setup_master_password_screen.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  /// 和 main() 一样先初始化会话再 runApp。之前不 mock 存储，初始化还没跑完测试
  /// 就结束了，“进入设置页”只是默认状态，测不到启动流程。
  Future<void> pumpApp(WidgetTester tester, Map<String, Object> prefs) async {
    SharedPreferences.setMockInitialValues(prefs);
    final manager = SessionManager();
    await tester.runAsync(manager.initialize);
    expect(
      manager.status,
      prefs.isEmpty ? VaultStatus.uninitialized : VaultStatus.locked,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionManagerProvider.overrideWithValue(manager)],
        child: const App(),
      ),
    );
  }

  /// VaultStatusNotifier 还会再初始化一次，等它跑完。
  Future<void> settleInit(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('未初始化时进入设置主密码页', (tester) async {
    await pumpApp(tester, {});
    await tester.pump();
    expect(find.byType(SetupMasterPasswordScreen), findsOneWidget);

    await settleInit(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(SetupMasterPasswordScreen), findsOneWidget);
    expect(find.byType(LockScreen), findsNothing);
  });

  testWidgets('已有密码库时直接进锁屏，不先闪一下设置页', (tester) async {
    await pumpApp(tester, {'vault_salt': 'c2FsdA==', 'vault_verify': 'verify'});
    expect(find.byType(SetupMasterPasswordScreen), findsNothing);
    await tester.pump();
    expect(find.byType(SetupMasterPasswordScreen), findsNothing);
    expect(find.byType(LockScreen), findsOneWidget);

    await settleInit(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(LockScreen), findsOneWidget);
    expect(find.byType(SetupMasterPasswordScreen), findsNothing);
  });
}
