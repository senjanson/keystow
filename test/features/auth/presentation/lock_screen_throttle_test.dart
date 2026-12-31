import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/presentation/lock_screen.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

class _FakeSessionManager extends SessionManager {
  Duration? wait;
  final attempts = <String>[];

  /// 输错后 SessionManager 开始限流的时长
  Duration? waitAfterWrongPassword;

  @override
  VaultStatus get status => VaultStatus.locked;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> lock() async {}

  @override
  Future<bool> hasBiometricKey() async => false;

  @override
  Future<Duration?> unlockWaitRemaining() async => wait;

  @override
  Future<bool> unlockWithPassword(String password) async {
    attempts.add(password);
    if (wait != null) throw UnlockThrottledException(wait!);
    wait = waitAfterWrongPassword;
    return false;
  }
}

/// B4：锁屏限流倒计时、「忘记主密码？」说明页；B27：显隐图标语义。
void main() {
  final loc = lookupAppLocalizations(const Locale('zh'));

  late _FakeSessionManager manager;

  Future<void> pumpLockScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionManagerProvider.overrideWithValue(manager)],
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const LockScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  String throttled(int seconds) =>
      loc.authLockThrottled(loc.authLockWaitSeconds(seconds));

  setUp(() => manager = _FakeSessionManager());

  testWidgets('打开锁屏时还在限流：显示倒计时，每秒更新，到点后消失', (tester) async {
    manager.wait = const Duration(seconds: 3);
    await pumpLockScreen(tester);

    expect(find.text(throttled(3)), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text(throttled(2)), findsOneWidget);

    manager.wait = null;
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.byKey(const ValueKey('lock-message')), findsNothing);
  });

  testWidgets('等待时间在后台过完了，回来就能输，不用再等一遍', (tester) async {
    manager.wait = const Duration(minutes: 15);
    await pumpLockScreen(tester);
    final minutes = loc.authLockThrottled(loc.authLockWaitMinutes(15));
    expect(find.text(minutes), findsOneWidget);

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    // App 被挂起，计时器不走
    manager.wait = null;
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('lock-message')), findsNothing);

    await tester.enterText(find.byType(TextField), 'secret');
    await tester.tap(find.byTooltip(loc.authLockUnlockButton));
    await tester.pump();
    expect(manager.attempts, ['secret']);
  });

  testWidgets('倒计时期间提交主密码不去解锁', (tester) async {
    manager.wait = const Duration(seconds: 30);
    await pumpLockScreen(tester);

    await tester.enterText(find.byType(TextField), 'secret');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.tap(find.byTooltip(loc.authLockUnlockButton));
    await tester.pump();

    expect(manager.attempts, isEmpty);

    // 让倒计时走完，不留计时器
    manager.wait = null;
    await tester.pump(const Duration(seconds: 31));
  });

  testWidgets('这次输错触发了限流：马上显示倒计时', (tester) async {
    manager.waitAfterWrongPassword = const Duration(seconds: 30);
    await pumpLockScreen(tester);

    await tester.enterText(find.byType(TextField), 'wrong');
    await tester.tap(find.byTooltip(loc.authLockUnlockButton));
    await tester.pump();
    await tester.pump();

    expect(manager.attempts, ['wrong']);
    expect(find.text(throttled(30)), findsOneWidget);

    manager.wait = null;
    await tester.pump(const Duration(seconds: 31));
  });

  testWidgets('「忘记主密码？」打开说明页，能返回', (tester) async {
    await pumpLockScreen(tester);

    await tester.tap(find.text(loc.lockForgotPasswordLink));
    await tester.pumpAndSettle();

    expect(find.text(loc.lockForgotNoRecoveryTitle), findsOneWidget);
    expect(find.text(loc.lockForgotRestoreTitle), findsOneWidget);
    expect(find.text(loc.lockForgotBackupTitle), findsOneWidget);

    await tester.tap(find.text(loc.lockForgotBack));
    await tester.pumpAndSettle();

    expect(find.byType(LockScreen), findsOneWidget);
    expect(find.text(loc.lockForgotNoRecoveryTitle), findsNothing);
  });

  testWidgets('显隐图标表示点了之后的动作，和建库页一致', (tester) async {
    await pumpLockScreen(tester);

    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    expect(find.byTooltip(loc.lockShowPassword), findsOneWidget);

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();

    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    expect(find.byTooltip(loc.lockHidePassword), findsOneWidget);
  });
}
