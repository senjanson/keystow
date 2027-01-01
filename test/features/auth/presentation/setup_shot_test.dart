import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/core/theme/glass.dart';
import 'package:password_vault/core/theme/keys/key_art.dart';
import 'package:password_vault/features/auth/presentation/forgot_master_password_screen.dart';
import 'package:password_vault/features/auth/presentation/setup_master_password_screen.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/biometrics.dart';
import '../../../support/desktop.dart';
import '../../../support/shot.dart';

class _FakeSessionManager extends SessionManager {
  @override
  Future<void> initialize() async {}
}

/// 首次设置和忘记主密码的截图；不设 SHOT_DIR 时只检查不溢出、该够得着的都够得着。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadAppFonts);

  const authChannel = MethodChannel('plugins.flutter.io/local_auth');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final zh = lookupAppLocalizations(const Locale('zh'));

  setUp(() {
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
    WidgetTester tester, {
    Widget home = const SetupMasterPasswordScreen(),
    bool dark = false,
    Locale locale = const Locale('zh'),
    double textScale = 1,
    TextDirection? direction,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionManagerProvider.overrideWithValue(_FakeSessionManager()),
        ],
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
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> fill(WidgetTester tester, String a, [String? b]) async {
    await tester.enterText(find.byType(EditableText).first, a);
    if (b != null) await tester.enterText(find.byType(EditableText).last, b);
    await tester.pump(const Duration(milliseconds: 300));
  }

  void showKeyboard(WidgetTester tester, [double height = 336]) {
    tester.view
      ..viewInsets = FakeViewPadding(bottom: height * 2)
      ..padding = FakeViewPadding(top: tester.view.padding.top);
  }

  const strong = 'Correct-Horse-9-Battery';

  group('首次设置', () {
    for (final dark in [false, true]) {
      testWidgets(dark ? '深色' : '浅色', (tester) async {
        useDesignScreen(tester);
        await pump(tester, dark: dark);
        await fill(tester, 'kmzrvqtxB7', 'kmzrvqtxB7');
        // 开着生物识别
        await tester.tap(find.byType(GlassSwitch));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byIcon(Icons.check_rounded), findsOneWidget);
        for (final text in [
          zh.authSetupBiometricUnlock,
          zh.setupNoRecoveryBody,
          zh.authSetupCreateButton,
          zh.setupHaveBackup,
        ]) {
          expect(find.text(text).hitTestable(), findsOneWidget, reason: text);
        }
        await saveShot(tester, 'setup_${dark ? 'dark' : 'light'}');
      });
    }

    testWidgets('键盘弹起：两个输入框、强度和主按钮都露在键盘上方', (tester) async {
      useDesignScreen(tester);
      await pump(tester);
      await tester.showKeyboard(find.byType(EditableText).first);
      showKeyboard(tester);
      await tester.pumpAndSettle();
      await fill(tester, strong);
      expect(tester.takeException(), isNull);
      const bottom = 874 - 336;
      for (final f in [
        find.byType(EditableText).first,
        find.byType(EditableText).last,
        find.text(zh.authSetupStrengthVeryStrong),
        find.text(zh.authSetupCreateButton),
      ]) {
        expect(f.hitTestable(), findsOneWidget);
        expect(tester.getBottomLeft(f).dy, lessThan(bottom));
      }
      // 打字时看得到钥匙的齿在变
      expect(find.byType(KeyArt), findsWidgets);
      await saveShot(tester, 'setup_keyboard');
    });

    testWidgets('小屏弹起键盘：正在填的确认框和主按钮够得着', (tester) async {
      useDesignScreen(tester, size: const Size(402, 715));
      tester.view.padding = const FakeViewPadding(top: 21 * 2);
      tester.view.viewPadding = const FakeViewPadding(top: 21 * 2);
      await pump(tester);
      await fill(tester, strong);
      await tester.showKeyboard(find.byType(EditableText).last);
      showKeyboard(tester, 325);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(EditableText).last.hitTestable(), findsOneWidget);
      expect(
        find.text(zh.authSetupCreateButton).hitTestable(),
        findsOneWidget,
      );
      await saveShot(tester, 'setup_keyboard_small');
    });

    testWidgets('校验不通过、显示明文', (tester) async {
      useDesignScreen(tester);
      await pump(tester);
      await fill(tester, 'abc', 'abcd');
      await tester.tap(find.byIcon(Icons.visibility_outlined).first);
      await tester.tap(find.text(zh.authSetupCreateButton));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(zh.authSetupPasswordTooShort), findsOneWidget);
      expect(find.text(zh.authSetupPasswordMismatch), findsOneWidget);
      await saveShot(tester, 'setup_error');
    });

    testWidgets('英文 1.3 倍字号 375 宽', (tester) async {
      useDesignScreen(tester, size: const Size(375, 812));
      await pump(tester, locale: const Locale('en'), textScale: 1.3);
      await fill(tester, strong, strong);
      expect(tester.takeException(), isNull);
      await saveShot(tester, 'setup_en');
    });

    testWidgets('从右往左', (tester) async {
      useDesignScreen(tester);
      await pump(tester, direction: TextDirection.rtl);
      await fill(tester, '12345678', '12345678');
      expect(tester.takeException(), isNull);
      await saveShot(tester, 'setup_rtl');
    });

    testWidgets('钥匙只看强度等级：同一等级的不同密码画出来一样', (tester) async {
      useDesignScreen(tester);
      await pump(tester);
      List<KeyShape> shapes() => tester
          .widgetList<KeyArt>(find.byType(KeyArt))
          .map((k) => k.shape)
          .toList();
      final empty = shapes();
      await fill(tester, '12345678');
      final weak = shapes();
      await fill(tester, 'aaaaaaaa');
      expect(shapes(), weak);
      await fill(tester, strong);
      expect(shapes(), isNot(weak));
      expect(weak, isNot(empty));
    });
  });

  group('忘记主密码', () {
    const home = ForgotMasterPasswordScreen();
    for (final dark in [false, true]) {
      testWidgets(dark ? '深色' : '浅色', (tester) async {
        useDesignScreen(tester);
        await pump(tester, home: home, dark: dark);
        expect(tester.takeException(), isNull);
        expect(find.text(zh.lockForgotBack).hitTestable(), findsOneWidget);
        await saveShot(tester, 'forgot_${dark ? 'dark' : 'light'}');
      });
    }

    testWidgets('英文 1.3 倍字号 375 宽', (tester) async {
      useDesignScreen(tester, size: const Size(375, 812));
      await pump(
        tester,
        home: home,
        locale: const Locale('en'),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
      await saveShot(tester, 'forgot_en');
    });

    testWidgets(
      'iPhone：说明还能用面容取回，和先移走 Keystow 文件夹里的备份',
      (tester) async {
        useDesignScreen(tester, size: const Size(402, 1100));
        await pump(tester, home: home);
        expect(
          find.text(zh.lockForgotBiometricBody(zh.settingsExportJson)),
          findsOneWidget,
        );
        expect(find.text(zh.lockForgotRestoreIosBody), findsOneWidget);
        expect(find.text(zh.lockForgotDesktopBody), findsNothing);
        await saveShot(tester, 'forgot_ios');
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    for (final platform in [
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    ]) {
      testDesktop('电脑：教改文件夹名，给出位置 ${platform.name}', platform: platform,
          (tester) async {
        const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
        const folder = '/Users/me/Library/Application Support/keystow';
        messenger.setMockMethodCallHandler(pathProvider, (_) async => folder);
        addTearDown(
          () => messenger.setMockMethodCallHandler(pathProvider, null),
        );
        await setDesktopWindow(tester, kDesktopWindow);
        await pump(tester, home: home);
        await tester.pumpAndSettle();
        await saveShot(tester, 'forgot_${platform.name}');
        expect(find.text(zh.lockForgotDesktopBody), findsOneWidget);
        expect(
          tester.widget<SelectableText>(find.byType(SelectableText)).data,
          folder,
        );
        expect(find.text(zh.lockForgotRestoreBody), findsNothing);
        expect(
          find.text(zh.lockForgotBiometricBody(zh.settingsExportJson)),
          platform == TargetPlatform.macOS ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('从右往左', (tester) async {
      useDesignScreen(tester);
      await pump(tester, home: home, direction: TextDirection.rtl);
      expect(tester.takeException(), isNull);
      await saveShot(tester, 'forgot_rtl');
    });
  });
}
