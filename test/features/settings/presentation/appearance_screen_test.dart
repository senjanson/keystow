import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/theme/glass.dart';
import 'package:password_vault/core/theme/skin_provider.dart';
import 'package:password_vault/features/settings/presentation/appearance_screen.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/shot.dart';

/// 和 app.dart 一样按 provider 切换明暗。
class _App extends ConsumerWidget {
  final Locale locale;
  final double textScale;
  final TextDirection? direction;
  const _App({
    this.locale = const Locale('zh'),
    this.textScale = 1,
    this.direction,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: shotLocalizations,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: shotTheme(dark: false),
      darkTheme: shotTheme(dark: true),
      themeMode: ref.watch(themeModeProvider),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: Directionality(
          textDirection: shotDirection(direction ?? Directionality.of(context)),
          child: child!,
        ),
      ),
      home: const AppearanceScreen(),
    );
  }
}

void main() {
  final loc = lookupAppLocalizations(const Locale('zh'));

  setUpAll(loadAppFonts);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    ThemeMode initial = ThemeMode.system,
    Size size = kDesignSize,
    _App app = const _App(),
  }) async {
    useDesignScreen(tester, size: size);
    final container = ProviderContainer(
      overrides: [
        initialSkinSettingsProvider
            .overrideWithValue(SkinSettings(themeMode: initial)),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: app),
    );
    await tester.pumpAndSettle();
    return container;
  }

  bool dark(WidgetTester tester) =>
      tester.element(find.byType(AppearanceScreen)).skin.isDark;
  GlassTapTarget card(WidgetTester tester, String label) => tester
      .widgetList<GlassTapTarget>(find.byType(GlassTapTarget))
      .firstWhere((w) => w.label == label);
  bool following(WidgetTester tester) =>
      tester.widget<GlassSwitch>(find.byType(GlassSwitch)).value;

  testWidgets('点浅色、深色立即生效并存下来', (tester) async {
    final container = await pump(tester);
    expect(following(tester), isTrue);

    await tester.tap(find.text(loc.themeModeDark));
    await tester.pumpAndSettle();
    expect(dark(tester), isTrue);
    expect(following(tester), isFalse);
    expect(card(tester, loc.themeModeDark).selected, isTrue);
    expect(card(tester, loc.themeModeLight).selected, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(SkinSettings.themeModeKey), 'dark');

    await tester.tap(find.text(loc.themeModeLight));
    await tester.pumpAndSettle();
    expect(dark(tester), isFalse);
    expect(container.read(themeModeProvider), ThemeMode.light);
  });

  testWidgets('跟随系统：跟着系统明暗变，关掉后停在当前明暗', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final container = await pump(tester, initial: ThemeMode.light);
    expect(dark(tester), isFalse);

    await tester.tap(find.text(loc.themeModeSystem));
    await tester.pumpAndSettle();
    expect(container.read(themeModeProvider), ThemeMode.system);
    expect(dark(tester), isTrue);
    expect(card(tester, loc.themeModeDark).selected, isTrue);

    await tester.tap(find.text(loc.themeModeSystem));
    await tester.pumpAndSettle();
    expect(container.read(themeModeProvider), ThemeMode.dark);
    expect(dark(tester), isTrue);
  });

  group('不溢出', () {
    for (final (name, mode, size, app) in [
      ('look_light', ThemeMode.light, kDesignSize, const _App()),
      ('look_dark', ThemeMode.dark, kDesignSize, const _App()),
      (
        'look_en_large',
        ThemeMode.light,
        const Size(375, 667),
        const _App(locale: Locale('en'), textScale: 1.3),
      ),
      (
        'look_rtl',
        ThemeMode.light,
        kDesignSize,
        const _App(direction: TextDirection.rtl),
      ),
    ]) {
      testWidgets(name, (tester) async {
        await pump(tester, initial: mode, size: size, app: app);
        expect(tester.takeException(), isNull);
        await saveShot(tester, name);
      });
    }
  });
}
