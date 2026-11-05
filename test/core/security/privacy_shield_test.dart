import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/security/privacy_shield.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';

class _FakeSessionManager extends SessionManager {
  final VaultStatus fixedStatus;

  _FakeSessionManager(this.fixedStatus);

  @override
  VaultStatus get status => fixedStatus;

  @override
  Future<void> initialize() async {}
}

void main() {
  final shield = find.byKey(const ValueKey('privacy-shield'));

  Future<void> pumpShield(WidgetTester tester, VaultStatus status) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionManagerProvider.overrideWithValue(_FakeSessionManager(status)),
        ],
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: PrivacyShield(child: Text('secret')),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> setLifecycle(WidgetTester tester, AppLifecycleState state) async {
    tester.binding.handleAppLifecycleStateChanged(state);
    await tester.pump();
  }

  testWidgets(
    'iOS 在 inactive 时就盖住，从后台回来时一直盖着，回到前台才移除',
    (tester) async {
      await pumpShield(tester, VaultStatus.unlocked);
      expect(shield, findsNothing);

      await setLifecycle(tester, AppLifecycleState.inactive);
      expect(shield, findsOneWidget);

      await setLifecycle(tester, AppLifecycleState.hidden);
      await setLifecycle(tester, AppLifecycleState.paused);
      await setLifecycle(tester, AppLifecycleState.hidden);
      await setLifecycle(tester, AppLifecycleState.inactive);
      expect(shield, findsOneWidget);

      await setLifecycle(tester, AppLifecycleState.resumed);
      expect(shield, findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Android 在 inactive 时不盖，分屏时窗口还在用',
    (tester) async {
      await pumpShield(tester, VaultStatus.unlocked);

      await setLifecycle(tester, AppLifecycleState.inactive);
      expect(shield, findsNothing);

      await setLifecycle(tester, AppLifecycleState.resumed);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    '未解锁时不盖，避免 Face ID 弹窗时闪烁',
    (tester) async {
      await pumpShield(tester, VaultStatus.locked);

      await setLifecycle(tester, AppLifecycleState.inactive);
      expect(shield, findsNothing);

      await setLifecycle(tester, AppLifecycleState.resumed);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
