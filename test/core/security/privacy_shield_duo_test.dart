import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/layout/duo_layout.dart';
import 'package:password_vault/core/security/privacy_shield.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';

import '../../support/duo.dart';
import '../../support/shot.dart';

class _FakeSessionManager extends SessionManager {
  @override
  VaultStatus get status => VaultStatus.unlocked;

  @override
  Future<void> initialize() async {}
}

/// 后台遮挡在 iPhone Duo 各形态下盖满整屏，钥匙不压折痕。
void main() {
  for (final pose in DuoPose.values) {
    testDuo('后台遮挡 ${pose.name}', (tester) async {
      await setDuoPose(tester, pose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sessionManagerProvider.overrideWithValue(_FakeSessionManager()),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: shotTheme(dark: false),
            builder: (_, child) =>
                DuoScope(child: PrivacyShield(child: child!)),
            home: const Scaffold(),
          ),
        ),
      );
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      final shield = find.byKey(const ValueKey('privacy-shield'));
      expect(tester.getSize(shield), pose.size);
      final logo = tester.getRect(
        find.descendant(of: shield, matching: find.byType(CustomPaint)).first,
      );
      expect(logo.width, 132);
      if (pose.fold case final fold?) expect(logo.overlaps(fold), isFalse);
      await saveShot(tester, 'auth_shield_${pose.name}');
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
    });
  }
}
