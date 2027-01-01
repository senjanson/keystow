import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/core/theme/glass.dart';
import 'package:password_vault/features/auth/presentation/setup_master_password_screen.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/biometrics.dart';
import '../../../support/duo.dart';
import '../../../support/shot.dart';

class _FakeSessionManager extends SessionManager {
  @override
  Future<void> initialize() async {}
}

/// iPhone Duo 各形态的建库页。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadAppFonts);
  final zh = lookupAppLocalizations(const Locale('zh'));

  const authChannel = MethodChannel('plugins.flutter.io/local_auth');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  setUp(mockAndroidBiometrics);
  setUp(
    () => messenger.setMockMethodCallHandler(
      authChannel,
      (call) async => switch (call.method) {
        'getAvailableBiometrics' => <String>['face'],
        'isDeviceSupported' => true,
        _ => null,
      },
    ),
  );
  tearDown(() => messenger.setMockMethodCallHandler(authChannel, null));

  Future<void> pump(
    WidgetTester tester,
    DuoPose pose, {
    bool dark = false,
    double textScale = 1,
  }) async {
    await setDuoPose(tester, pose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionManagerProvider.overrideWithValue(_FakeSessionManager()),
        ],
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
          home: const SetupMasterPasswordScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  final fields = find.byType(EditableText);
  final restore = find.byKey(const ValueKey('setup-restore-link'));
  final create = find.widgetWithText(KeyButton, zh.authSetupCreateButton);

  for (final (pose, dark) in [
    for (final p in DuoPose.values) (p, false),
    (DuoPose.open, true),
    (DuoPose.closed, true),
  ]) {
    testDuo('建库页 ${pose.name}${dark ? ' 深色' : ''}', (tester) async {
      await pump(tester, pose, dark: dark);
      await tester.enterText(fields.first, 'Tr0ub4dor');
      await tester.pump(const Duration(milliseconds: 300));
      final screen = Offset.zero & pose.size;
      for (final f in [create, restore]) {
        final rect = tester.getRect(f);
        expect(screen.expandToInclude(rect), screen, reason: '$f');
        for (final c in [...pose.covered, if (pose.fold != null) pose.fold!]) {
          expect(rect.overlaps(c), isFalse, reason: '$f');
        }
      }
      await saveShot(
        tester,
        'auth_setup_${dark ? 'dark_' : ''}${pose.name}',
      );
    });
  }

  for (final (pose, keyboard) in const [
    (DuoPose.closed, 330.0),
    (DuoPose.closedWide, 230.0),
    (DuoPose.open, 340.0),
    (DuoPose.laptop, 340.0),
  ]) {
    testDuo('建库页弹出键盘 ${pose.name}', (tester) async {
      await pump(tester, pose);
      for (final f in [fields.first, fields.last]) {
        await setDuoPose(tester, pose);
        await tester.ensureVisible(f);
        await tester.tap(f);
        await setDuoPose(tester, pose, keyboard: keyboard);
        await tester.enterText(f, 'Tr0ub4dor');
        await tester.pump(const Duration(milliseconds: 400));
        final input = tester.getRect(f);
        final button = tester.getRect(create);
        expect(input.top, greaterThanOrEqualTo(0));
        expect(input.bottom, lessThanOrEqualTo(button.top));
        expect(
          button.bottom,
          lessThanOrEqualTo(pose.size.height - keyboard),
        );
      }
      await saveShot(tester, 'auth_setup_kb_${pose.name}');
    });
  }

  testDuo('大字号不溢出', (tester) async {
    for (final pose in DuoPose.values) {
      await pump(tester, pose, textScale: 1.8);
      expect(tester.takeException(), isNull, reason: pose.name);
    }
  });

  testDuo('换遍所有形态：两个密码框、开关、焦点和校验提示都在', (tester) async {
    await pump(tester, DuoPose.closed);
    await tester.enterText(fields.first, 'half typed');
    await tester.enterText(fields.last, 'other');
    await tester.ensureVisible(find.byType(GlassSwitch));
    await tester.pump();
    await tester.tap(find.byType(GlassSwitch));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(create);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(zh.authSetupPasswordMismatch), findsOneWidget);
    await tester.showKeyboard(fields.last);
    for (final pose in [...DuoPose.values, DuoPose.closed]) {
      for (final keyboard in [0.0, 240.0]) {
        await setDuoPose(tester, pose, keyboard: keyboard);
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull, reason: pose.name);
        String text(Finder f) =>
            tester.widget<EditableText>(f).controller.text;
        expect(text(fields.first), 'half typed', reason: pose.name);
        expect(text(fields.last), 'other', reason: pose.name);
        expect(
          tester.widget<EditableText>(fields.last).focusNode.hasFocus,
          isTrue,
          reason: pose.name,
        );
        expect(find.text(zh.authSetupPasswordMismatch), findsOneWidget);
        expect(
          tester.widget<GlassSwitch>(find.byType(GlassSwitch)).value,
          isTrue,
          reason: pose.name,
        );
      }
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
