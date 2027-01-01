import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/presentation/forgot_master_password_screen.dart';
import 'package:password_vault/features/auth/presentation/lock_screen.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/biometrics.dart';
import '../../../support/duo.dart';
import '../../../support/shot.dart';

class _FakeSessionManager extends SessionManager {
  bool hasKey = true;
  Duration? wait;
  int biometricCalls = 0;

  @override
  VaultStatus get status => VaultStatus.locked;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasBiometricKey() async => hasKey;

  @override
  Future<bool> needsPasswordUnlock() async => false;

  @override
  Future<bool> unlockWithBiometrics({required String reason}) async {
    biometricCalls++;
    return false;
  }

  @override
  Future<Duration?> unlockWaitRemaining() async => wait;

  @override
  Future<bool> unlockWithPassword(String password) async => false;
}

/// iPhone Duo 各形态的锁屏和“忘记主密码”。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadAppFonts);

  const authChannel = MethodChannel('plugins.flutter.io/local_auth');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late _FakeSessionManager manager;

  setUp(() {
    manager = _FakeSessionManager();
    mockAndroidBiometrics();
    messenger.setMockMethodCallHandler(
      authChannel,
      (call) async => switch (call.method) {
        'getAvailableBiometrics' => <String>['face'],
        'isDeviceSupported' => true,
        _ => null,
      },
    );
  });
  tearDown(() => messenger.setMockMethodCallHandler(authChannel, null));

  Future<void> pump(
    WidgetTester tester,
    DuoPose pose, {
    bool dark = false,
    double textScale = 1,
    Widget home = const LockScreen(),
  }) async {
    await setDuoPose(tester, pose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionManagerProvider.overrideWithValue(manager)],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: shotTheme(dark: dark),
          locale: const Locale('zh'),
          localizationsDelegates: shotLocalizations,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: Directionality(
              textDirection: shotDirection(Directionality.of(context)),
              child: duoBuilder(context, child),
            ),
          ),
          home: home,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> enterWrong(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), 'wrong');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  final field = find.byKey(const ValueKey('lock-password-field'));
  final unlock = find.byKey(const ValueKey('lock-unlock-button'));
  final message = find.byKey(const ValueKey('lock-message'));

  for (final pose in DuoPose.values) {
    testDuo('锁屏 ${pose.name}', (tester) async {
      await pump(tester, pose);
      // 解锁的两个入口和“忘记主密码”首屏都看得到，也不压折痕
      final screen = Offset.zero & pose.size;
      for (final f in [
        find.byKey(const ValueKey('lock-biometric-button')),
        field,
        unlock,
        find.byType(TextButton),
      ]) {
        final rect = tester.getRect(f);
        expect(screen.expandToInclude(rect), screen, reason: '$f');
        if (pose.fold case final fold?) {
          expect(rect.overlaps(fold), isFalse, reason: '$f');
        }
        for (final c in pose.covered) {
          expect(rect.overlaps(c), isFalse, reason: '$f');
        }
      }
      await saveShot(tester, 'auth_lock_${pose.name}');
    });
  }

  for (final pose in [DuoPose.open, DuoPose.closed, DuoPose.laptop]) {
    testDuo('锁屏深色 ${pose.name}', (tester) async {
      await pump(tester, pose, dark: true);
      await saveShot(tester, 'auth_lock_dark_${pose.name}');
    });
  }

  for (final (pose, keyboard) in const [
    (DuoPose.closed, 330.0),
    (DuoPose.closedWide, 230.0),
    (DuoPose.closedFlipped, 230.0),
    (DuoPose.open, 340.0),
    (DuoPose.tall, 340.0),
    (DuoPose.laptop, 340.0),
  ]) {
    testDuo('锁屏弹出键盘 ${pose.name}', (tester) async {
      await pump(tester, pose);
      await tester.tap(find.byType(TextField));
      await setDuoPose(tester, pose, keyboard: keyboard);
      await enterWrong(tester);
      await tester.enterText(find.byType(TextField), 'again');
      await tester.pump(const Duration(milliseconds: 300));
      for (final f in [field, message, unlock]) {
        final rect = tester.getRect(f);
        expect(rect.top, greaterThanOrEqualTo(0), reason: '$f');
        expect(
          rect.bottom,
          lessThanOrEqualTo(pose.size.height - keyboard),
          reason: '$f',
        );
      }
      await saveShot(tester, 'auth_lock_kb_${pose.name}');
    });
  }

  testDuo('没有生物识别、大字号', (tester) async {
    manager.hasKey = false;
    for (final pose in DuoPose.values) {
      await pump(tester, pose, textScale: 1.6);
      expect(tester.takeException(), isNull, reason: pose.name);
    }
    await pump(tester, DuoPose.open);
    await saveShot(tester, 'auth_lock_nobio_open');
  });

  testDuo('换遍所有形态：密码、焦点、错误提示都在，也不再弹面容 ID', (tester) async {
    await pump(tester, DuoPose.closed);
    expect(manager.biometricCalls, 1);
    await enterWrong(tester);
    await tester.enterText(find.byType(TextField), 'half typed');
    final error = tester.widget<Text>(message).data;
    for (final pose in [...DuoPose.values, DuoPose.closed]) {
      for (final keyboard in [0.0, 240.0]) {
        await setDuoPose(tester, pose, keyboard: keyboard);
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull, reason: pose.name);
        final input = tester.widget<TextField>(find.byType(TextField));
        expect(input.controller!.text, 'half typed', reason: pose.name);
        expect(
          tester.state<EditableTextState>(find.byType(EditableText)).widget
              .focusNode.hasFocus,
          isTrue,
          reason: pose.name,
        );
        expect(tester.widget<Text>(message).data, error, reason: pose.name);
      }
    }
    expect(manager.biometricCalls, 1);
  });

  testDuo('倒计时换形态接着走', (tester) async {
    manager.wait = const Duration(seconds: 30);
    await pump(tester, DuoPose.closed);
    final before = tester.widget<Text>(message).data;
    await setDuoPose(tester, DuoPose.open);
    expect(tester.widget<Text>(message).data, before);
    await tester.pump(const Duration(seconds: 2));
    expect(tester.widget<Text>(message).data, isNot(before));
    expect(tester.widget<Text>(message).data, contains('27'));
    // 停掉计时器
    await tester.pumpWidget(const SizedBox());
  });

  for (final pose in DuoPose.values) {
    testDuo('忘记主密码 ${pose.name}', (tester) async {
      await pump(tester, pose, home: const ForgotMasterPasswordScreen());
      await saveShot(tester, 'auth_forgot_${pose.name}');
    });
  }
}
