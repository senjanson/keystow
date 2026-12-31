import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/features/settings/presentation/import_progress_dialog.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

void main() {
  late BuildContext pageContext;
  late GoRouter router;

  final progressBar = find.byType(LinearProgressIndicator);

  /// 和 app_router 一样：设置页在 ShellRoute 里，锁屏页在 Shell 外面。
  Future<void> pumpApp(WidgetTester tester) async {
    router = GoRouter(
      initialLocation: '/settings',
      routes: [
        GoRoute(
          path: '/lock',
          builder: (_, __) => const Scaffold(body: Text('lock-page')),
        ),
        ShellRoute(
          builder: (_, __, child) => child,
          routes: [
            GoRoute(
              path: '/settings',
              builder: (context, __) {
                pageContext = context;
                return const Scaffold(body: Text('settings-page'));
              },
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('关闭时只移除进度框，留在设置页', (tester) async {
    await pumpApp(tester);

    final close = showImportProgressDialog(
      pageContext,
      AppLocalizations.of(pageContext),
    );
    // 进度条一直在动，这里不能用 pumpAndSettle
    await tester.pump(const Duration(milliseconds: 300));
    expect(progressBar, findsOneWidget);

    close();
    await tester.pumpAndSettle();

    expect(progressBar, findsNothing);
    expect(find.text('settings-page'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('给了取消回调才有“取消”按钮，点了关掉并只通知一次', (tester) async {
    await pumpApp(tester);
    final loc = AppLocalizations.of(pageContext);
    showImportProgressDialog(pageContext, loc)();
    await tester.pumpAndSettle();
    var canceled = 0;

    final close =
        showImportProgressDialog(pageContext, loc, onCancel: () => canceled++);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text(loc.commonCancel));
    await tester.pumpAndSettle();
    close();

    expect(canceled, 1);
    expect(progressBar, findsNothing);
    expect(find.text('settings-page'), findsOneWidget);

    showImportProgressDialog(pageContext, loc);
    await tester.pump(const Duration(milliseconds: 300));
    expect(progressBar, findsOneWidget);
    expect(find.text(loc.commonCancel), findsNothing);
  });

  testWidgets('导入途中被锁定离开设置页后，关闭不影响锁屏页', (tester) async {
    await pumpApp(tester);

    final close = showImportProgressDialog(
      pageContext,
      AppLocalizations.of(pageContext),
    );
    await tester.pump(const Duration(milliseconds: 300));

    router.go('/lock');
    await tester.pump(const Duration(milliseconds: 300));

    close();
    close();
    await tester.pumpAndSettle();

    expect(progressBar, findsNothing);
    expect(find.text('lock-page'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
