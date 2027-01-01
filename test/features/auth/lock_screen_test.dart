import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/presentation/lock_screen.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../support/biometrics.dart';

class _FakeSessionManager extends SessionManager {
  int biometricAttempts = 0;
  bool hasKey = true;

  /// 模拟密钥已过期：这次认证通过，但密钥对不上，被清除。
  bool keysAreStale = false;

  /// 模拟旧版明文库，要先用主密码解锁一次完成迁移。
  bool needsPassword = false;

  /// 录入的指纹、面容变过，密钥已经或即将删掉
  bool enrollmentChanged = false;

  @override
  bool takeBiometricsChanged() {
    final changed = enrollmentChanged && !hasKey;
    if (changed) enrollmentChanged = false;
    return changed;
  }

  /// 非 null 时认证停在进行中
  Completer<bool>? pending;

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
    if (enrollmentChanged) {
      hasKey = enrollmentChanged = false;
      throw const VaultOperationException(VaultErrorKind.biometricsChanged);
    }
    if (keysAreStale) hasKey = false;
    return pending?.future ?? false;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const authChannel = MethodChannel('plugins.flutter.io/local_auth');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    mockAndroidBiometrics();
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

  testWidgets('录入的指纹、面容变过：说明原因，没有生物识别按钮', (tester) async {
    final text =
        lookupAppLocalizations(const Locale('en')).vaultErrorBiometricsChanged;

    // 打开锁屏时就发现了
    manager
      ..hasKey = false
      ..enrollmentChanged = true;
    await pumpLockScreen(tester);
    expect(manager.biometricAttempts, 0);
    expect(biometricButton, findsNothing);
    expect(find.text(text), findsOneWidget);

    // 识别的时候才发现
    await tester.pumpWidget(const SizedBox.shrink());
    manager
      ..hasKey = true
      ..enrollmentChanged = true;
    await pumpLockScreen(tester);
    expect(manager.biometricAttempts, 1);
    expect(biometricButton, findsNothing);
    expect(find.text(text), findsOneWidget);
  });

  testWidgets('只是取消认证时按钮还在', (tester) async {
    await pumpLockScreen(tester);

    expect(manager.biometricAttempts, 1);
    expect(biometricButton, findsOneWidget);
  });

  final unlockButton = find.byKey(const ValueKey('lock-unlock-button'));

  /// 解锁按钮在输入框行尾
  void expectUnlockInsideField(WidgetTester tester) {
    final row =
        tester.getRect(find.byKey(const ValueKey('lock-password-field')));
    final unlock = tester.getRect(unlockButton);
    expect(row.contains(unlock.topLeft), isTrue);
    expect(row.contains(unlock.bottomRight), isTrue);
    expect(
      unlock.left,
      greaterThanOrEqualTo(tester.getRect(find.byType(TextField)).right),
    );
    expect(unlock.size, const Size(44, 44));
  }

  testWidgets('开了生物识别：生物识别是主按钮，在密码输入框上方；解锁按钮在输入框行尾', (tester) async {
    await pumpLockScreen(tester);

    final bio = find.byKey(const ValueKey('lock-biometric-button'));
    expect(bio, findsOneWidget);
    expect(find.descendant(of: bio, matching: biometricButton), findsOneWidget);

    final bioRect = tester.getRect(bio);
    final fieldRect = tester.getRect(find.byType(TextField));
    expect(bioRect.bottom, lessThanOrEqualTo(fieldRect.top));
    expectUnlockInsideField(tester);
    // 整宽，和输入框外框一样宽
    expect(
      bioRect.width,
      tester.getRect(find.byKey(const ValueKey('lock-password-field'))).width,
    );
    expect(bioRect.height, greaterThanOrEqualTo(50));
  });

  testWidgets('生物识别按钮出现后，输入框保持原来的焦点', (tester) async {
    await pumpLockScreen(tester);

    expect(find.byKey(const ValueKey('lock-biometric-button')), findsOneWidget);
    final editable = tester.state<EditableTextState>(find.byType(EditableText));
    expect(editable.widget.focusNode.hasFocus, isTrue);
  });

  testWidgets('没开生物识别：没有生物识别按钮，只剩密码框和行尾的解锁按钮，写明要输入主密码', (tester) async {
    manager.hasKey = false;

    await pumpLockScreen(tester);

    expect(find.byKey(const ValueKey('lock-biometric-button')), findsNothing);
    expect(biometricButton, findsNothing);
    expect(find.byIcon(Icons.fingerprint), findsNothing);

    expectUnlockInsideField(tester);
    final loc = AppLocalizations.of(tester.element(find.byType(LockScreen)));
    expect(find.text(loc.authLockSubtitle), findsOneWidget);
    expect(find.text(loc.authLockPasswordHint), findsOneWidget);
  });

  testWidgets('正在验证时转圈，两个按钮都不能重复点', (tester) async {
    await container.read(vaultStatusProvider.notifier).lock();
    await pumpLockScreen(tester);
    manager.pending = Completer<bool>();

    await tester.tap(biometricButton);
    await tester.pump();
    final bio = find.byKey(const ValueKey('lock-biometric-button'));
    expect(
      find.descendant(
        of: bio,
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );

    await tester.tap(bio);
    await tester.pump();
    expect(manager.biometricAttempts, 1);
    expect(
        tester
            .widget<IconButton>(find.descendant(
              of: unlockButton,
              matching: find.byType(IconButton),
            ))
            .onPressed,
        isNull);

    manager.pending!.complete(false);
    await tester.pump();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(biometricButton, findsOneWidget);
  });
}
