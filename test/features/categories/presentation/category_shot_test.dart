import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/features/categories/domain/category_model.dart';
import 'package:password_vault/features/categories/presentation/category_manage_screen.dart';
import 'package:password_vault/features/categories/providers/category_provider.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/shot.dart';

/// 分类管理在深浅色、语言、字号和方向下都能画出来、不溢出。
/// 设了 `SHOT_DIR` 时顺便存图，见 `test/support/shot.dart`。

const _names = ['工作', '家庭', '银行卡', '影音', '购物', '旅行', '健康', 'Side projects'];

void main() {
  setUpAll(loadAppFonts);

  Future<AppLocalizations> pump(
    WidgetTester tester, {
    bool dark = false,
    Locale locale = const Locale('zh'),
    double scale = 1,
    Size size = kDesignSize,
    bool rtl = false,
    List<String> names = _names,
  }) async {
    useDesignScreen(tester, size: size);
    final cats = [
      for (final (i, name) in names.indexed)
        CategoryModel(
          id: 'c$i',
          name: name,
          icon: kCategoryIcons.keys.elementAt((i + 1) % kCategoryIcons.length),
          colorValue: kCategoryColors[i % kCategoryColors.length].toARGB32(),
          sortOrder: i,
        ),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          categoryListProvider.overrideWith((_) => Stream.value(cats)),
          vaultListProvider.overrideWith((_) => Stream.value(const [])),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: shotTheme(dark: dark),
          locale: locale,
          localizationsDelegates: shotLocalizations,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
            ),
            child: Directionality(
              textDirection:
                  shotDirection(rtl ? TextDirection.rtl : TextDirection.ltr),
              child: child!,
            ),
          ),
          home: const CategoryManageScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
    return lookupAppLocalizations(locale);
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);
  }

  for (final dark in [false, true]) {
    final tag = dark ? 'dark' : 'light';
    testWidgets('列表、菜单、新建和编辑：$tag', (tester) async {
      final loc = await pump(tester, dark: dark);
      await saveShot(tester, 'cats_$tag');

      await tester.tap(find.byIcon(Icons.add_rounded));
      await settle(tester);
      await saveShot(tester, 'cats_new_$tag');
      await tester.tap(find.text(loc.commonCancel));
      await settle(tester);

      await tester.tap(find.byIcon(Icons.more_horiz_rounded).at(3));
      await settle(tester);
      await saveShot(tester, 'cats_menu_$tag');
      await tester.tap(find.text(loc.catDialogTitleEdit));
      await settle(tester);
      await saveShot(tester, 'cats_edit_$tag');
    });
  }

  testWidgets('空态', (tester) async {
    await pump(tester, names: const []);
    await saveShot(tester, 'cats_empty');
  });

  testWidgets('键盘弹起时能看到名称、错误和保存', (tester) async {
    final loc = await pump(tester);
    await tester.tap(find.byIcon(Icons.add_rounded));
    tester.view.viewInsets = const FakeViewPadding(bottom: 336 * 2);
    await settle(tester);
    await tester.tap(find.text(loc.commonSave));
    await settle(tester);
    expect(find.text(loc.catNameRequired).hitTestable(), findsOneWidget);
    await saveShot(tester, 'cats_keyboard');
  });

  testWidgets('英文 1.3 倍字号、375 宽', (tester) async {
    final loc = await pump(
      tester,
      locale: const Locale('en'),
      scale: 1.3,
      size: const Size(375, 812),
      names: const ['A very long category name for layout', 'Work', 'Finance'],
    );
    await saveShot(tester, 'cats_en_large');
    await tester.tap(find.byIcon(Icons.more_horiz_rounded).first);
    await settle(tester);
    await tester.tap(find.text(loc.catDialogTitleEdit));
    await settle(tester);
    await saveShot(tester, 'cats_edit_en_large');
  });

  testWidgets('从右往左', (tester) async {
    await pump(tester, rtl: true);
    await saveShot(tester, 'cats_rtl');
    await tester.tap(find.byIcon(Icons.add_rounded));
    await settle(tester);
    await saveShot(tester, 'cats_new_rtl');
  });

  testWidgets('横屏、键盘弹起不溢出', (tester) async {
    await pump(tester, size: const Size(874, 402));
    await tester.tap(find.byIcon(Icons.add_rounded));
    tester.view.viewInsets = const FakeViewPadding(bottom: 200 * 2);
    await settle(tester);
  });
}
