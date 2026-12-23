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

  testWidgets('底部导航和“+”有读屏标签，点击区至少 44', (tester) async {
    await pumpShell(tester);

    for (final label in ['Vault', 'Gen', 'Settings', 'New item']) {
      final finder = find.bySemanticsLabel(label);
      expect(finder, findsOneWidget, reason: label);
      final size = tester.getSize(finder);
      expect(size.width, greaterThanOrEqualTo(kMinTapTarget), reason: label);
      expect(size.height, greaterThanOrEqualTo(kMinTapTarget), reason: label);
    }
    expect(find.bySemanticsLabel('Health'), findsNothing);

    // “+” 是单独的 64 圆，点按区就是整个圆
    expect(
        tester.getSize(find.bySemanticsLabel('New item')), const Size(64, 64));
  });

  testWidgets('“+”在药丸右侧，和药丸等高对齐', (tester) async {
    await pumpShell(tester);

    final plus = tester.getRect(find.bySemanticsLabel('New item'));
    final settings = tester.getRect(find.bySemanticsLabel('Settings'));
    // 页签点按区占满药丸高度
    expect(settings.height, 64);
    expect(plus.top, settings.top);
    expect(plus.bottom, settings.bottom);
    // 页签条右内边距 5 + 间距 12
    expect(plus.left - settings.right, closeTo(17, 0.01));
    // 三个页签等宽
    final widths = [
      for (final l in ['Vault', 'Gen', 'Settings'])
        tester.getSize(find.bySemanticsLabel(l)).width,
    ];
    expect(widths[1], closeTo(widths[0], 0.01));
    expect(widths[2], closeTo(widths[0], 0.01));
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

    final icon = tester.getCenter(find.byIcon(Icons.tune_rounded));
    // 选中底板 54 高，往上 20 已经在底板外面，但还在 64 高的页签条里
    await tester.tapAt(icon + const Offset(0, -20));
    await tester.pumpAndSettle();
    expect(find.text('page /settings'), findsOneWidget);

    final plus = tester.getCenter(find.byIcon(Icons.add_rounded));
    // 点图标上方圆内的留白
    await tester.tapAt(plus + const Offset(0, -28));
    await tester.pumpAndSettle();
    expect(find.text('edit page'), findsOneWidget);
  });
}
