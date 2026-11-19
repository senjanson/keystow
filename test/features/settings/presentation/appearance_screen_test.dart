import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/theme/app_theme.dart';
import 'package:password_vault/core/theme/glass.dart';
import 'package:password_vault/core/theme/skin_provider.dart';
import 'package:password_vault/core/theme/skins/aurora_skin.dart';
import 'package:password_vault/core/theme/skins/paper_skin.dart';
import 'package:password_vault/core/theme/skins/vault_night_skin.dart';
import 'package:password_vault/features/settings/presentation/appearance_screen.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

/// 和 app.dart 一样按 provider 生成 theme / darkTheme / themeMode。
class _App extends ConsumerWidget {
  const _App();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(skinProvider);
    final mode = ref.watch(themeModeProvider);
    return MaterialApp(
      locale: const Locale('zh'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.fromSkin(id.light),
      darkTheme: AppTheme.fromSkin(id.dark),
      themeMode: id.darkOnly ? ThemeMode.dark : mode,
      home: const AppearanceScreen(),
    );
  }
}

void main() {
  // 测试字体的字符是方块，英文会被算宽，用中文更接近真实宽度
  final loc = lookupAppLocalizations(const Locale('zh'));

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    SkinSettings initial = const SkinSettings(),
    Size size = const Size(375, 812),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [initialSkinSettingsProvider.overrideWithValue(initial)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const _App()),
    );
    await tester.pumpAndSettle();
    return container;
  }

  AppSkin currentSkin(WidgetTester tester) => Theme.of(
        tester.element(find.byType(AppearanceScreen)),
      ).extension<AppSkin>()!;

  GlassRow modeRow(WidgetTester tester, String label) =>
      tester.widget<GlassRow>(find.widgetWithText(GlassRow, label));

  testWidgets('结构：皮肤三张卡按顺序横排等宽，明暗三行', (tester) async {
    await pump(tester);

    final names = [loc.skinAurora, loc.skinPaper, loc.skinVaultNight];
    final cards = [
      for (final n in names)
        find.ancestor(of: find.text(n), matching: find.byType(GlassTapTarget)),
    ];
    final rects = [for (final c in cards) tester.getRect(c)];
    for (var i = 1; i < rects.length; i++) {
      expect(rects[i].left, greaterThan(rects[i - 1].right));
      expect(rects[i].width, moreOrLessEquals(rects[0].width));
      expect(rects[i].top, rects[0].top);
    }
    // 左右各留 16
    expect(rects.first.left, kHPadding);
    expect(rects.last.right, 375 - kHPadding);

    for (final label in [
      loc.themeModeSystem,
      loc.themeModeLight,
      loc.themeModeDark,
    ]) {
      expect(find.widgetWithText(GlassRow, label), findsOneWidget);
    }
    expect(find.text(loc.appearanceDarkOnlyHint), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('选中的皮肤卡读屏为皮肤名且是选中状态', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);

    expect(
      tester.getSemantics(find.bySemanticsLabel(loc.skinAurora)),
      isSemantics(
        label: loc.skinAurora,
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel(loc.skinPaper)),
      isSemantics(
        label: loc.skinPaper,
        isButton: true,
        hasSelectedState: true,
        isSelected: false,
      ),
    );
    handle.dispose();
  });

  testWidgets('点「暖调纸感」立即换成纸感并写 prefs', (tester) async {
    final container = await pump(tester);
    expect(currentSkin(tester).bgTop, auroraLight.bgTop);

    await tester.tap(find.text(loc.skinPaper));
    await tester.pumpAndSettle();

    expect(container.read(skinProvider), AppSkinId.paper);
    expect(currentSkin(tester).bgTop, paperLight.bgTop);
    expect(currentSkin(tester).accent, paperLight.accent);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(SkinSettings.skinKey), 'a');
  });

  testWidgets('选深夜保险库：明暗三行不可点并显示说明', (tester) async {
    final container = await pump(tester);

    await tester.tap(find.text(loc.skinVaultNight));
    await tester.pumpAndSettle();

    expect(currentSkin(tester).bgTop, vaultNightDark.bgTop);
    expect(find.text(loc.appearanceDarkOnlyHint), findsOneWidget);
    for (final label in [
      loc.themeModeSystem,
      loc.themeModeLight,
      loc.themeModeDark,
    ]) {
      expect(modeRow(tester, label).onTap, isNull, reason: label);
    }
    // 点了也不改明暗
    await tester.tap(find.text(loc.themeModeLight), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(container.read(themeModeProvider), ThemeMode.system);
    expect(currentSkin(tester).bgTop, vaultNightDark.bgTop);
    expect(tester.takeException(), isNull);
  });

  testWidgets('从深夜保险库切回极光，点「深色」生效', (tester) async {
    final container = await pump(
      tester,
      initial: const SkinSettings(skin: AppSkinId.vaultNight),
    );
    expect(find.text(loc.appearanceDarkOnlyHint), findsOneWidget);

    await tester.tap(find.text(loc.skinAurora));
    await tester.pumpAndSettle();
    expect(find.text(loc.appearanceDarkOnlyHint), findsNothing);
    expect(currentSkin(tester).bgTop, auroraLight.bgTop);
    expect(modeRow(tester, loc.themeModeDark).onTap, isNotNull);

    await tester.tap(find.text(loc.themeModeDark));
    await tester.pumpAndSettle();

    expect(container.read(themeModeProvider), ThemeMode.dark);
    expect(currentSkin(tester).bgTop, auroraDark.bgTop);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(SkinSettings.themeModeKey), 'dark');
    expect(prefs.getString(SkinSettings.skinKey), 'c');
  });

  testWidgets('预览按当前生效的明暗画：跟随系统时看系统明暗', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pump(tester);

    // 极光预览里用的是深色皮肤
    final preview = find.descendant(
      of: find.ancestor(
        of: find.text(loc.skinAurora),
        matching: find.byType(GlassTapTarget),
      ),
      matching: find.byType(GlassBackground),
    );
    expect(tester.element(preview).skin.bgTop, auroraDark.bgTop);
  });

  for (final (name, initial, expected) in [
    (
      'auroraDark',
      const SkinSettings(themeMode: ThemeMode.dark),
      auroraDark.bgTop,
    ),
    (
      'vaultNightDark',
      const SkinSettings(skin: AppSkinId.vaultNight),
      vaultNightDark.bgTop,
    ),
    (
      'paperLight',
      const SkinSettings(skin: AppSkinId.paper, themeMode: ThemeMode.light),
      paperLight.bgTop,
    ),
  ]) {
    testWidgets('$name 下外观页 375 宽不溢出', (tester) async {
      await pump(tester, initial: initial, size: const Size(375, 667));
      expect(currentSkin(tester).bgTop, expected);
      expect(tester.takeException(), isNull);
      // 三张预览都画出来了
      expect(
        find.descendant(
          of: find.byType(GlassTapTarget),
          matching: find.byType(GlassBackground),
        ),
        findsNWidgets(3),
      );
    });
  }
}
