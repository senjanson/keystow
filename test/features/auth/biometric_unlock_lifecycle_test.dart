import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/security/privacy_shield.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';

class _FakeSessionManager extends SessionManager {
  VaultStatus _status = VaultStatus.locked;
  int lockCount = 0;

  @override
  VaultStatus get status => _status;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> unlockWithBiometrics({required String reason}) async {
    _status = VaultStatus.unlocked;
    return true;
  }

  @override
  Future<void> lock() async {
    lockCount++;
    _status = VaultStatus.locked;
  }
}

/// 面容弹窗开着和正在收起时 iOS 是 inactive，认证结果在这期间就回来了。
void main() {
  final shield = find.byKey(const ValueKey('privacy-shield'));
  late _FakeSessionManager manager;
  late ProviderContainer container;

  Future<void> pumpPages(WidgetTester tester) async {
    manager = _FakeSessionManager();
    container = ProviderContainer(
      overrides: [sessionManagerProvider.overrideWithValue(manager)],
    );
    addTearDown(container.dispose);
    addTearDown(
      () => tester.binding
          .handleAppLifecycleStateChanged(AppLifecycleState.resumed),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: PrivacyShield(
            child: Consumer(
              builder: (_, ref, __) => Text(
                ref.watch(vaultStatusProvider) == VaultStatus.unlocked
                    ? '列表'
                    : '锁屏',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<bool> startUnlock() => container
      .read(vaultStatusProvider.notifier)
      .unlockWithBiometrics(reason: '');

  testWidgets(
    'iOS 面容弹窗没收完时留在锁屏页，收完直接进列表，中间不闪遮罩',
    (tester) async {
      await pumpPages(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);

      final result = startUnlock();
      await tester.pump(const Duration(milliseconds: 300));
      expect(shield, findsNothing);
      expect(find.text('锁屏'), findsOneWidget);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(await result, isTrue);
      await tester.pump();
      expect(shield, findsNothing);
      expect(find.text('列表'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'iOS 弹窗没收完就切走 App：重新锁上，回来还在锁屏页',
    (tester) async {
      await pumpPages(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);

      final result = startUnlock();
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      expect(await result, isFalse);
      expect(manager.lockCount, 1);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(container.read(vaultStatusProvider), VaultStatus.locked);
      expect(find.text('锁屏'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    '已经在前台时马上解锁；Android 不等',
    (tester) async {
      await pumpPages(tester);
      if (defaultTargetPlatform == TargetPlatform.android) {
        tester.binding
            .handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      }

      expect(await startUnlock(), isTrue);
      await tester.pump();
      expect(find.text('列表'), findsOneWidget);
    },
    variant: const TargetPlatformVariant(
      {TargetPlatform.iOS, TargetPlatform.android},
    ),
  );
}
