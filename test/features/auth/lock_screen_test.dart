import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/core/theme/skins/aurora_skin.dart';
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

  /// 按钮最外层的底和描边
  BoxDecoration buttonDecoration(WidgetTester tester, String key) {
    final box = tester.widget<Container>(
      find
          .descendant(
            of: find.byKey(ValueKey(key)),
            matching: find.byType(Container),
          )
          .first,
    );
    return box.decoration! as BoxDecoration;
  }

  // 测试用裸 MaterialApp，context.skin 回退到默认皮肤的浅色
  const skin = auroraLight;

  testWidgets('开了生物识别：生物识别是主按钮，在密码输入框上方；解锁按钮是描边样式',
      (tester) async {
    await pumpLockScreen(tester);

    final bio = find.byKey(const ValueKey('lock-biometric-button'));
    expect(bio, findsOneWidget);
    expect(find.descendant(of: bio, matching: biometricButton), findsOneWidget);

    final bioRect = tester.getRect(bio);
    final fieldRect = tester.getRect(find.byType(TextField));
    final unlockRect =
        tester.getRect(find.byKey(const ValueKey('lock-unlock-button')));
    expect(bioRect.bottom, lessThanOrEqualTo(fieldRect.top));
    expect(fieldRect.bottom, lessThanOrEqualTo(unlockRect.top));
    // 整宽，和输入框外框一样宽
    expect(
      bioRect.width,
      tester.getRect(find.byKey(const ValueKey('lock-password-field'))).width,
    );
    expect(bioRect.height, 50);

    final bioBox = buttonDecoration(tester, 'lock-biometric-button');
    expect(bioBox.color, skin.accent);

    final unlockBox = buttonDecoration(tester, 'lock-unlock-button');
    expect(unlockBox.color, Colors.transparent);
    expect(unlockBox.border, isNotNull);
  });

  testWidgets('生物识别按钮出现后，输入框保持原来的焦点', (tester) async {
    await pumpLockScreen(tester);

    expect(find.byKey(const ValueKey('lock-biometric-button')), findsOneWidget);
    final editable = tester.state<EditableTextState>(find.byType(EditableText));
    expect(editable.widget.focusNode.hasFocus, isTrue);
  });

  testWidgets('没开生物识别：没有生物识别按钮，解锁是实心主按钮', (tester) async {
    manager.hasKey = false;

    await pumpLockScreen(tester);

    expect(find.byKey(const ValueKey('lock-biometric-button')), findsNothing);
    expect(biometricButton, findsNothing);
    expect(find.byIcon(Icons.fingerprint), findsNothing);

    final unlockBox = buttonDecoration(tester, 'lock-unlock-button');
    expect(unlockBox.color, skin.accent);
    expect(unlockBox.border, isNull);
    expect(
      tester.getRect(find.byType(TextField)).bottom,
      lessThanOrEqualTo(
        tester.getRect(find.byKey(const ValueKey('lock-unlock-button'))).top,
      ),
    );
  });
}
