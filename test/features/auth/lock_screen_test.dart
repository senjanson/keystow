import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/presentation/lock_screen.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

class _FakeSessionManager extends SessionManager {
  int biometricAttempts = 0;
  bool hasKey = true;

  /// 模拟密钥已过期：这次认证通过，但密钥对不上，被清除。
  bool keysAreStale = false;

  /// 模拟旧版明文库，要先用主密码解锁一次完成迁移。
  bool needsPassword = false;

  @override
  VaultStatus get status => VaultStatus.locked;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> lock() async {}

  @override
  Future<bool> hasBiometricKey() async => hasKey;

  @override
  Future<bool> needsPasswordUnlock() async => needsPassword;

  @override
  Future<bool> unlockWithBiometrics({required String reason}) async {
    biometricAttempts++;
    if (keysAreStale) hasKey = false;
    return false;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const authChannel = MethodChannel('plugins.flutter.io/local_auth');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    messenger.setMockMethodCallHandler(authChannel, (call) async {
      return switch (call.method) {
        'getAvailableBiometrics' => <String>['face'],
        'isDeviceSupported' => true,
        _ => null,
      };
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(authChannel, null);
  });

  late _FakeSessionManager manager;
  late ProviderContainer container;

  setUp(() {
    manager = _FakeSessionManager();
    container = ProviderContainer(
      overrides: [sessionManagerProvider.overrideWithValue(manager)],
    );
    addTearDown(container.dispose);
  });

  final biometricButton = find.byIcon(Icons.face_outlined);

  Future<void> pumpLockScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: LockScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('冷启动时自动弹生物识别', (tester) async {
    await pumpLockScreen(tester);

    expect(manager.biometricAttempts, 1);
  });

  testWidgets('旧版明文库要先用主密码迁移时不自动弹生物识别，按钮还在', (tester) async {
    manager.needsPassword = true;

    await pumpLockScreen(tester);

    expect(manager.biometricAttempts, 0);
    expect(biometricButton, findsOneWidget);
  });

  testWidgets('超时自动锁定后自动弹生物识别', (tester) async {
    await container.read(vaultStatusProvider.notifier).lock(auto: true);

    await pumpLockScreen(tester);

    expect(manager.biometricAttempts, 1);
  });

  testWidgets('手动锁定后不自动弹，否则立刻又被解开；按钮还能用', (tester) async {
    await container.read(vaultStatusProvider.notifier).lock();

    await pumpLockScreen(tester);
    expect(manager.biometricAttempts, 0);

    await tester.tap(biometricButton);
    await tester.pump();
    expect(manager.biometricAttempts, 1);
  });

  testWidgets('手动锁定只影响紧接着的那一次锁屏', (tester) async {
    await container.read(vaultStatusProvider.notifier).lock();
    await pumpLockScreen(tester);
    expect(manager.biometricAttempts, 0);

    await tester.pumpWidget(const SizedBox.shrink());
    await pumpLockScreen(tester);

    expect(manager.biometricAttempts, 1);
  });

  testWidgets('密钥已被清除后隐藏按钮，不再让用户认证了却没有任何结果', (tester) async {
    manager.keysAreStale = true;

    await pumpLockScreen(tester);

    expect(manager.biometricAttempts, 1);
    expect(biometricButton, findsNothing);
  });

  testWidgets('只是取消认证时按钮还在', (tester) async {
    await pumpLockScreen(tester);

    expect(manager.biometricAttempts, 1);
    expect(biometricButton, findsOneWidget);
  });
}
