import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/core/router/main_shell.dart';
import 'package:password_vault/core/theme/glass.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

void main() {
  Future<GoRouter> pumpShell(
    WidgetTester tester, {
    Size physicalSize = const Size(1170, 2532),
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = physicalSize;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/vault',
      routes: [
        ShellRoute(
          builder: (_, __, child) => MainShell(child: child),
          routes: [
            for (final path in ['/vault', '/generator', '/settings'])
              GoRoute(path: path, builder: (_, __) => Text('page $path')),
          ],
        ),
        GoRoute(
          path: '/vault/edit',
          builder: (_, __) => const Text('edit page'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    return router;
  }

  testWidgets('底部导航和“+”有读屏标签，点击区至少 40', (tester) async {
    await pumpShell(tester);

    for (final label in ['Vault', 'Gen', 'Settings', 'New item']) {
      final finder = find.bySemanticsLabel(label);
      expect(finder, findsOneWidget, reason: label);
      final size = tester.getSize(finder);
      expect(size.width, greaterThanOrEqualTo(kMinTapTarget), reason: label);
      expect(size.height, greaterThanOrEqualTo(kMinTapTarget), reason: label);
    }
    expect(find.bySemanticsLabel('Health'), findsNothing);

    // “+” 是单独的 48 圆，点按区就是整个圆，图标 24
    expect(
        tester.getSize(find.bySemanticsLabel('New item')), const Size(48, 48));
    final plusIcon = tester.getRect(find.byIcon(Icons.add_rounded));
    expect(plusIcon.height, 24);
  });

  testWidgets('“+”在药丸右侧，和药丸等高对齐', (tester) async {
    await pumpShell(tester);

    final plus = tester.getRect(find.bySemanticsLabel('New item'));
    final settings = tester.getRect(find.bySemanticsLabel('Settings'));
    // 页签点按区占满药丸高度
    expect(settings.height, 48);
    expect(plus.top, settings.top);
    expect(plus.bottom, settings.bottom);
    // 药丸右内边距 4 + 间距 10
    expect(plus.left - settings.right, closeTo(14, 0.01));
  });

  testWidgets('未选中的页签也显示文字', (tester) async {
    await pumpShell(tester);

    for (final label in ['Vault', 'Gen', 'Settings']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    final selected = {
      for (final w in tester.widgetList<GlassTapTarget>(
        find.byType(GlassTapTarget),
      ))
        w.label: w.selected,
    };
    expect(selected['Vault'], isTrue);
    expect(selected['Gen'], isFalse);
    expect(selected['Settings'], isFalse);
  });

  for (final locale in const [Locale('en'), Locale('zh')]) {
    testWidgets('375 宽屏放得下 3 个页签和“+”，${locale.languageCode}', (tester) async {
      await pumpShell(
        tester,
        physicalSize: const Size(1125, 2436),
        locale: locale,
      );
      expect(tester.takeException(), isNull);

      final loc = lookupAppLocalizations(locale);
      final vault = tester.getRect(find.bySemanticsLabel(loc.navVault));
      final plus = tester.getRect(find.bySemanticsLabel(loc.vaultA11yNewItem));
      expect(vault.left, greaterThanOrEqualTo(kHPadding));
      expect(plus.right, lessThanOrEqualTo(375 - kHPadding));
      for (final label in [loc.navVault, loc.navGenerator, loc.navSettings]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
    });
  }

  testWidgets('点导航图标上下的留白也能切换页签', (tester) async {
    await pumpShell(tester);

    final icon = tester.getCenter(find.byIcon(Icons.settings_outlined));
    // 图标 18 高、选中底板 40 高，往下 22 已经在底板外面，但还在 48 高的药丸里
    await tester.tapAt(icon + const Offset(0, 22));
    await tester.pumpAndSettle();
    expect(find.text('page /settings'), findsOneWidget);

    final plus = tester.getCenter(find.byIcon(Icons.add_rounded));
    // 图标 24 高，点它上方圆内的留白
    await tester.tapAt(plus + const Offset(0, -21));
    await tester.pumpAndSettle();
    expect(find.text('edit page'), findsOneWidget);
  });
}
