import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/security/privacy_shield.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/presentation/lock_screen.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/biometrics.dart';
import '../../../support/shot.dart';

class _FakeSessionManager extends SessionManager {
  bool hasKey = true;
  bool biometricsChanged = false;
  Duration? wait;
  VaultStatus fixedStatus = VaultStatus.locked;
  Completer<bool>? pending;

  @override
  VaultStatus get status => fixedStatus;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasBiometricKey() async => hasKey;

  @override
  bool takeBiometricsChanged() => biometricsChanged;

  @override
  Future<bool> needsPasswordUnlock() async => false;

  @override
  Future<bool> unlockWithBiometrics({required String reason}) async => false;

  @override
  Future<Duration?> unlockWaitRemaining() async => wait;

  @override
  Future<bool> unlockWithPassword(String password) async =>
      pending?.future ?? false;
}

/// 锁屏各状态的截图；不设 SHOT_DIR 时只检查不溢出、该看见的都看得见。
void main() {
  setUpAll(loadAppFonts);

  const authChannel = MethodChannel('plugins.flutter.io/local_auth');
  late _FakeSessionManager manager;

  setUp(() {
    mockAndroidBiometrics();
    manager = _FakeSessionManager();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      authChannel,
      (call) async => switch (call.method) {
        'getAvailableBiometrics' => <String>['face'],
        'isDeviceSupported' => true,
        _ => null,
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(authChannel, null);
  });

  Future<void> pumpLock(
    WidgetTester tester, {
    bool dark = false,
    Locale locale = const Locale('zh'),
    double textScale = 1,
    TextDirection? direction,
    Widget home = const LockScreen(),
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionManagerProvider.overrideWithValue(manager)],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: shotTheme(dark: dark),
          locale: locale,
          localizationsDelegates: shotLocalizations,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) {
            final scaled = MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            );
            return Directionality(
              textDirection:
                  shotDirection(direction ?? Directionality.of(context)),
              child: scaled,
            );
          },
          home: home,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  void showKeyboard(WidgetTester tester, [double height = 336]) {
    tester.view
      ..viewInsets = FakeViewPadding(bottom: height * 2)
      ..padding = FakeViewPadding(top: tester.view.padding.top);
  }

  Future<void> enterWrong(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), 'wrong');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// 标题、输入框、提示、解锁按钮都要整个露在键盘上方
  void expectAboveKeyboard(WidgetTester tester, {bool message = false}) {
    final view = tester.view;
    final bottom = (view.physicalSize.height - view.viewInsets.bottom) /
        view.devicePixelRatio;
    final top = view.padding.top / view.devicePixelRatio;
    for (final f in [
      find.text('Keystow'),
      find.byKey(const ValueKey('lock-password-field')),
      find.byKey(const ValueKey('lock-unlock-button')),
      if (message) find.byKey(const ValueKey('lock-message')),
    ]) {
      final rect = tester.getRect(f);
      expect(rect.top, greaterThanOrEqualTo(top), reason: '$f');
      expect(rect.bottom, lessThanOrEqualTo(bottom), reason: '$f');
    }
  }

  testWidgets('浅色', (tester) async {
    useDesignScreen(tester);
    await pumpLock(tester);
    await saveShot(tester, 'lock_light');
  });

  testWidgets('深色', (tester) async {
    useDesignScreen(tester);
    await pumpLock(tester, dark: true);
    await saveShot(tester, 'lock_dark');
  });

  testWidgets('密码错误', (tester) async {
    useDesignScreen(tester);
    await pumpLock(tester);
    await enterWrong(tester);
    expect(find.byKey(const ValueKey('lock-message')), findsOneWidget);
    await saveShot(tester, 'lock_error');
  });

  for (final dark in [false, true]) {
    testWidgets('录入的指纹、面容变过，${dark ? '深色' : '浅色'}', (tester) async {
      useDesignScreen(tester);
      manager
        ..hasKey = false
        ..biometricsChanged = true;
      await pumpLock(tester, dark: dark);
      expect(find.byKey(const ValueKey('lock-message')), findsOneWidget);
      await saveShot(
          tester, 'lock_biometrics_changed_${dark ? 'dark' : 'light'}');
    });
  }

  testWidgets('375×667 小屏弹起键盘，录入变过的说明在德语里最长', (tester) async {
    useDesignScreen(tester, size: const Size(375, 667));
    tester.view.padding = const FakeViewPadding(top: 20 * 2);
    showKeyboard(tester);
    manager
      ..hasKey = false
      ..biometricsChanged = true;
    await pumpLock(tester, locale: const Locale('de'));
    await saveShot(tester, 'lock_biometrics_changed_small');
    // 说明太长时要滚动看，输入框必须一直露着
    final bottom = (667 * 2 - tester.view.viewInsets.bottom) / 2;
    for (final key in ['lock-password-field', 'lock-unlock-button']) {
      expect(
        tester.getRect(find.byKey(ValueKey(key))).bottom,
        lessThanOrEqualTo(bottom),
      );
    }
  });

  testWidgets('正在验证主密码', (tester) async {
    useDesignScreen(tester);
    await pumpLock(tester);
    manager.pending = Completer<bool>();
    await enterWrong(tester);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('lock-unlock-button')),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    await saveShot(tester, 'lock_busy');
    manager.pending!.complete(false);
    await tester.pump();
  });

  testWidgets('限时等待，没有生物识别', (tester) async {
    useDesignScreen(tester);
    manager
      ..hasKey = false
      ..wait = const Duration(seconds: 30);
    await pumpLock(tester, dark: true);
    await saveShot(tester, 'lock_throttled');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('键盘弹起', (tester) async {
    useDesignScreen(tester);
    showKeyboard(tester);
    await pumpLock(tester);
    await enterWrong(tester);
    expectAboveKeyboard(tester, message: true);
    await saveShot(tester, 'lock_keyboard');
  });

  for (final biometric in [true, false]) {
    testWidgets('375×667 小屏弹起键盘，生物识别 $biometric', (tester) async {
      useDesignScreen(tester, size: const Size(375, 667));
      tester.view.padding = const FakeViewPadding(top: 20 * 2);
      showKeyboard(tester);
      manager.hasKey = biometric;
      await pumpLock(tester);
      await enterWrong(tester);
      expectAboveKeyboard(tester, message: true);
      if (biometric) await saveShot(tester, 'lock_keyboard_small');
    });
  }

  testWidgets('375×667 小屏弹起键盘，英文大字号倒计时', (tester) async {
    useDesignScreen(tester, size: const Size(375, 667));
    tester.view.padding = const FakeViewPadding(top: 20 * 2);
    showKeyboard(tester);
    manager.wait = const Duration(minutes: 5);
    await pumpLock(tester, locale: const Locale('en'), textScale: 1.3);
    expectAboveKeyboard(tester, message: true);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('英文 1.3 倍字号，375 宽', (tester) async {
    useDesignScreen(tester, size: const Size(375, 812));
    manager.wait = const Duration(minutes: 5);
    await pumpLock(tester, locale: const Locale('en'), textScale: 1.3);
    await saveShot(tester, 'lock_en_large');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('从右往左', (tester) async {
    useDesignScreen(tester);
    await pumpLock(
      tester,
      locale: const Locale('en'),
      direction: TextDirection.rtl,
    );
    await enterWrong(tester);
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pump();
    await saveShot(tester, 'lock_rtl');
  });

  for (final (name, size) in [
    ('lock_tablet', const Size(596, 853)),
    ('lock_landscape', const Size(853, 596)),
    ('lock_phone_landscape', const Size(624, 287)),
  ]) {
    testWidgets('宽屏 $size：内容最多 402 宽，不溢出', (tester) async {
      useDesignScreen(tester, size: size);
      tester.view
        ..padding = const FakeViewPadding(top: 24 * 2, bottom: 20 * 2)
        ..viewPadding = const FakeViewPadding(top: 24 * 2, bottom: 20 * 2);
      await pumpLock(tester);
      expect(
        tester.getSize(find.byKey(const ValueKey('lock-password-field'))).width,
        402 - 48,
      );
      await saveShot(tester, name);
    });
  }

  testWidgets('转屏后输入的内容和焦点还在', (tester) async {
    useDesignScreen(tester, size: const Size(596, 853));
    await pumpLock(tester);
    await tester.enterText(find.byType(TextField), 'abc');
    tester.view.physicalSize = const Size(853, 596) * 2;
    await tester.pump();
    final editable = tester.state<EditableTextState>(find.byType(EditableText));
    expect(editable.textEditingValue.text, 'abc');
    expect(editable.widget.focusNode.hasFocus, isTrue);
  });

  for (final dark in [false, true]) {
    testWidgets(
      '切到后台的遮挡，深色 $dark',
      (tester) async {
        useDesignScreen(tester);
        manager.fixedStatus = VaultStatus.unlocked;
        await pumpLock(
          tester,
          dark: dark,
          home: const PrivacyShield(child: Text('secret')),
        );
        tester.binding
            .handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        await tester.pump();
        final shield = find.byKey(const ValueKey('privacy-shield'));
        expect(tester.getSize(shield), kDesignSize);
        expect(
          tester.widget<ColoredBox>(shield).color,
          lockGround(dark ? Brightness.dark : Brightness.light),
        );
        await saveShot(tester, dark ? 'shield_dark' : 'shield_light');
        tester.binding
            .handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pump();
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }
}
