import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/core/theme/keys/key_art.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/health_report_screen.dart';
import 'package:password_vault/features/vault/presentation/trash_screen.dart';
import 'package:password_vault/features/vault/providers/password_health_provider.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/shot.dart';

VaultItemModel _item(
  String id,
  String title, {
  String? subtitle,
  String? brand,
  int? deletedDaysAgo,
}) =>
    VaultItemModel(
      id: id,
      type: VaultItemType.login,
      title: title,
      subtitle: subtitle,
      isFavorite: false,
      createdAt: 1,
      updatedAt: 1,
      useCount: 0,
      iconType: brand == null ? VaultIconType.auto : VaultIconType.preset,
      iconValue: brand,
      deletedAt: deletedDaysAgo == null
          ? null
          : DateTime.now()
              .subtract(Duration(days: deletedDaysAgo, minutes: 1))
              .millisecondsSinceEpoch,
    );

final _taobao = _item('a1', '淘宝', subtitle: 'linyi_88', brand: 'taobao');
final _bili = _item('a2', '哔哩哔哩', subtitle: 'linyi_88', brand: 'bilibili');
final _wechat = _item('a3', '微信', subtitle: 'linyi_88', brand: 'wechat');
final _long = _item(
  'a4',
  'A very long title for an entry that never fits',
  subtitle: 'someone.with.a.long.name@example.com',
);

final _report = PasswordHealthReport(
  weak: [_taobao],
  reusedGroups: [
    [_bili, _wechat],
  ],
  unreadable: const [],
  total: 21,
);

/// 三个统计、两组重复、既弱又重复都在
final _fullReport = PasswordHealthReport(
  weak: [_taobao, _long],
  reusedGroups: [
    [_long, _wechat],
    [_bili, _item('a5', 'GitHub', brand: 'github')],
  ],
  unreadable: [_item('a6', 'Notion', brand: 'notion')],
  total: 7,
);

final _trash = [
  _item('t1', 'Figma',
      subtitle: 'linyi@example.com', brand: 'figma', deletedDaysAgo: 27),
  _item('t2', '淘宝', subtitle: 'linyi_88', deletedDaysAgo: 18),
  _item('t3', '家里的 Wi‑Fi', deletedDaysAgo: 9),
  _item('t4', 'A very long title for a deleted entry',
      subtitle: 'someone.with.a.long.name@example.com', deletedDaysAgo: 2),
];

/// 密码健康和废纸篓的截图；不设 SHOT_DIR 时只检查不溢出和关键内容。
void main() {
  setUpAll(loadAppFonts);
  final zh = lookupAppLocalizations(const Locale('zh'));

  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    PasswordHealthReport report = PasswordHealthReport.empty,
    List<VaultItemModel> trash = const [],
    bool dark = false,
    Locale locale = const Locale('zh'),
    double textScale = 1,
    TextDirection? direction,
  }) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, __) => home),
        GoRoute(
          path: '/vault/:id',
          builder: (_, s) => Text('item ${s.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          passwordHealthReportProvider.overrideWith((_) async => report),
          trashListProvider.overrideWith((_) => Stream.value(trash)),
        ],
        child: MaterialApp.router(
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
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  group('密码健康', () {
    const home = HealthReportScreen();

    for (final dark in [false, true]) {
      testWidgets(dark ? '深色' : '浅色', (tester) async {
        useDesignScreen(tester);
        await pump(tester, home, report: _report, dark: dark);
        expect(tester.takeException(), isNull);
        await saveShot(tester, 'health_${dark ? 'dark' : 'light'}');
      });
    }

    testWidgets('没有问题', (tester) async {
      useDesignScreen(tester);
      await pump(
        tester,
        home,
        report: const PasswordHealthReport(
          weak: [],
          reusedGroups: [],
          unreadable: [],
          total: 42,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text(zh.vaultHealthAllClearSubtitle), findsOneWidget);
      await saveShot(tester, 'health_clear');
    });

    testWidgets('既弱又重复的标出弱密码，同组画同一把钥匙，点一行打开条目', (tester) async {
      useDesignScreen(tester, size: const Size(402, 1200));
      await pump(tester, home, report: _fullReport);
      expect(tester.takeException(), isNull);
      // 弱密码段的标题，加上重复组里那一条的标记
      expect(find.text(zh.vaultHealthKindWeak), findsNWidgets(2));
      expect(find.text(zh.vaultHealthKindReused), findsNWidgets(2));
      final chips = tester.widgetList<KeyChip>(find.byType(KeyChip)).toList();
      expect(
        chips.map((c) => c.itemId),
        ['a6', 'a1', 'a4', 'a4', 'a2', 'a2'],
      );
      await saveShot(tester, 'health_full');

      await tester.tap(find.text('微信'));
      await tester.pumpAndSettle();
      expect(find.text('item a3'), findsOneWidget);
    });

    testWidgets('英文 1.3 倍字号 375 宽，滚动后顶栏有小标题', (tester) async {
      useDesignScreen(tester, size: const Size(375, 812));
      await pump(
        tester,
        home,
        report: _fullReport,
        locale: const Locale('en'),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
      await saveShot(tester, 'health_en');
      await tester.drag(find.byType(ListView), const Offset(0, -420));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final en = lookupAppLocalizations(const Locale('en'));
      expect(find.text(en.vaultHealthTitle).hitTestable(), findsOneWidget);
      await saveShot(tester, 'health_en_scrolled');
    });

    testWidgets('从右往左', (tester) async {
      useDesignScreen(tester);
      await pump(
        tester,
        home,
        report: _report,
        direction: TextDirection.rtl,
      );
      expect(tester.takeException(), isNull);
      await saveShot(tester, 'health_rtl');
    });
  });

  group('废纸篓', () {
    const home = TrashScreen();

    for (final dark in [false, true]) {
      testWidgets(dark ? '深色' : '浅色', (tester) async {
        useDesignScreen(tester);
        await pump(tester, home, trash: _trash, dark: dark);
        expect(tester.takeException(), isNull);
        expect(find.text(zh.vaultTrashDaysLeft(3)), findsOneWidget);
        await saveShot(tester, 'trash_${dark ? 'dark' : 'light'}');
      });
    }

    testWidgets('操作菜单、彻底删除和清空都要先确认', (tester) async {
      useDesignScreen(tester);
      await pump(tester, home, trash: _trash);
      await tester.tap(find.byTooltip(zh.vaultTrashMenuTooltip).first);
      await tester.pumpAndSettle();
      expect(find.text(zh.vaultTrashMenuRestore), findsOneWidget);
      await tester.tap(find.text(zh.vaultTrashMenuDelete));
      await tester.pumpAndSettle();
      expect(
        find.text(zh.vaultTrashConfirmDeleteContent('Figma')),
        findsOneWidget,
      );
      await tester.tap(find.text(zh.commonCancel));
      await tester.pumpAndSettle();

      await tester.tap(find.text(zh.vaultTrashEmpty));
      await tester.pumpAndSettle();
      expect(find.text(zh.vaultTrashConfirmEmptyContent), findsOneWidget);
      expect(tester.takeException(), isNull);
      await saveShot(tester, 'trash_confirm');
    });

    testWidgets('空的时候没有清空按钮', (tester) async {
      useDesignScreen(tester);
      await pump(tester, home);
      expect(tester.takeException(), isNull);
      expect(find.text(zh.vaultTrashEmptyTitle), findsOneWidget);
      expect(find.text(zh.vaultTrashEmpty), findsNothing);
      await saveShot(tester, 'trash_empty');
    });

    testWidgets('英文 1.3 倍字号 375 宽', (tester) async {
      useDesignScreen(tester, size: const Size(375, 812));
      await pump(
        tester,
        home,
        trash: _trash,
        locale: const Locale('en'),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
      await saveShot(tester, 'trash_en');
    });

    testWidgets('从右往左', (tester) async {
      useDesignScreen(tester);
      await pump(tester, home, trash: _trash, direction: TextDirection.rtl);
      expect(tester.takeException(), isNull);
      await saveShot(tester, 'trash_rtl');
    });
  });
}
