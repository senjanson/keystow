import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/core/router/main_shell.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

void main() {
  Future<GoRouter> pumpShell(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/vault',
      routes: [
        ShellRoute(
          builder: (_, __, child) => MainShell(child: child),
          routes: [
            for (final path in ['/vault', '/generator', '/health', '/settings'])
              GoRoute(path: path, builder: (_, __) => Text('page $path')),
          ],
        ),
        GoRoute(
          path: '/vault/edit',
          builder: (_, __) => const Text('edit page'),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    return router;
  }

  testWidgets('底部导航和“+”有读屏标签，点击区至少 40', (tester) async {
    await pumpShell(tester);

    for (final label in ['Vault', 'Gen', 'Health', 'Settings', 'New item']) {
      final finder = find.bySemanticsLabel(label);
      expect(finder, findsOneWidget, reason: label);
      final size = tester.getSize(finder);
      expect(size.width, greaterThanOrEqualTo(40), reason: label);
      expect(size.height, greaterThanOrEqualTo(40), reason: label);
    }

    // “+” 的圆还是 36，点按区比它大
    final plusIcon = tester.getRect(find.byIcon(Icons.add_rounded));
    expect(plusIcon.height, 20);
  });

  testWidgets('点导航图标上下的留白也能切换页签', (tester) async {
    await pumpShell(tester);

    final icon = tester.getCenter(find.byIcon(Icons.settings_outlined));
    // 图标 18 高，往下 19 已经在原来的 34 高药丸外面
    await tester.tapAt(icon + const Offset(0, 19));
    await tester.pumpAndSettle();
    expect(find.text('page /settings'), findsOneWidget);

    final plus = tester.getCenter(find.byIcon(Icons.add_rounded));
    await tester.tapAt(plus + const Offset(0, -21));
    await tester.pumpAndSettle();
    expect(find.text('edit page'), findsOneWidget);
  });
}
