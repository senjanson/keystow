import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/core/theme/glass.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/health_report_screen.dart';
import 'package:password_vault/features/vault/presentation/trash_screen.dart';
import 'package:password_vault/features/vault/providers/password_health_provider.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/duo.dart';
import '../../../support/shot.dart';

const _brands = ['taobao', 'bilibili', 'wechat', 'github', 'notion', 'figma'];

VaultItemModel _item(int i, {bool deleted = false}) => VaultItemModel(
      id: 'a$i',
      type: VaultItemType.login,
      title: 'Item $i',
      subtitle: 'linyi_$i@example.com',
      isFavorite: false,
      createdAt: 1,
      updatedAt: 1,
      useCount: 0,
      iconType: VaultIconType.preset,
      iconValue: _brands[i % _brands.length],
      deletedAt: deleted
          ? DateTime.now()
              .subtract(Duration(days: 28 - i % 28, minutes: 1))
              .millisecondsSinceEpoch
          : null,
    );

PasswordHealthReport _report(int n) => PasswordHealthReport(
      weak: [for (var i = 0; i < n; i++) _item(i)],
      reusedGroups: [
        [_item(100), _item(101), _item(102)],
      ],
      unreadable: const [],
      total: 60,
    );

/// iPhone Duo 各形态的密码健康和废纸篓。
void main() {
  setUpAll(loadAppFonts);
  final zh = lookupAppLocalizations(const Locale('zh'));

  Future<void> pump(
    WidgetTester tester,
    Widget home,
    DuoPose pose, {
    PasswordHealthReport report = PasswordHealthReport.empty,
    List<VaultItemModel> trash = const [],
    bool dark = false,
    double textScale = 1,
  }) async {
    await setDuoPose(tester, pose);
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, __) => home)],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          passwordHealthReportProvider.overrideWith((_) async => report),
          trashListProvider.overrideWith((_) => Stream.value(trash)),
        ],
        child: MaterialApp.router(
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
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull, reason: pose.name);
  }

  final poses = [
    for (final p in DuoPose.values) (p, false),
    (DuoPose.open, true),
    (DuoPose.closed, true),
  ];

  for (final (pose, dark) in poses) {
    final tag = '${dark ? 'dark_' : ''}${pose.name}';
    testDuo('密码健康 $tag', (tester) async {
      await pump(
        tester,
        const HealthReportScreen(),
        pose,
        report: _report(4),
        dark: dark,
      );
      await saveShot(tester, 'auth_health_$tag');
    });

    testDuo('废纸篓 $tag', (tester) async {
      await pump(
        tester,
        const TrashScreen(),
        pose,
        trash: [for (var i = 0; i < 7; i++) _item(i, deleted: true)],
        dark: dark,
      );
      final empty = tester.getRect(find.text(zh.vaultTrashEmpty));
      for (final c in [...pose.covered, if (pose.fold != null) pose.fold!]) {
        expect(empty.overlaps(c), isFalse);
      }
      await saveShot(tester, 'auth_trash_$tag');
    });
  }

  testDuo('没有问题、空废纸篓、大字号', (tester) async {
    const clear = PasswordHealthReport(
      weak: [],
      reusedGroups: [],
      unreadable: [],
      total: 42,
    );
    for (final pose in DuoPose.values) {
      await pump(tester, const HealthReportScreen(), pose, report: clear);
      if (pose == DuoPose.open) {
        await saveShot(tester, 'auth_health_clear_open');
      }
      await pump(tester, const TrashScreen(), pose);
      expect(find.text(zh.vaultTrashEmptyTitle), findsOneWidget);
      if (pose == DuoPose.open) await saveShot(tester, 'auth_trash_empty_open');
      await pump(
        tester,
        const HealthReportScreen(),
        pose,
        report: _report(4),
        textScale: 1.6,
      );
    }
  });

  /// 露在最上面的那一条
  int firstVisible(WidgetTester tester, double below) {
    final tops = <(double, int)>[];
    for (final e in find.textContaining(RegExp(r'^Item \d+$')).evaluate()) {
      final box = e.renderObject! as RenderBox;
      final y = box.localToGlobal(Offset.zero).dy;
      final n = int.parse((e.widget as Text).data!.substring(5));
      if (y >= below) tops.add((y, n));
    }
    tops.sort((a, b) => a.$1.compareTo(b.$1));
    return tops.first.$2;
  }

  for (final (name, home) in <(String, Widget)>[
    ('密码健康', const HealthReportScreen()),
    ('废纸篓', const TrashScreen()),
  ]) {
    testDuo('$name：换遍所有形态，列表停在原来那几行', (tester) async {
      await pump(
        tester,
        home,
        DuoPose.closed,
        report: _report(40),
        trash: [for (var i = 0; i < 40; i++) _item(i, deleted: true)],
      );
      final list = find.byType(Scrollable).last;
      await tester.drag(list, const Offset(0, -900));
      await tester.pumpAndSettle();
      final before = firstVisible(tester, 130);
      expect(before, greaterThan(5));
      for (final pose in [...DuoPose.values, DuoPose.closed]) {
        await setDuoPose(tester, pose);
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull, reason: pose.name);
        // 各形态列表顶边高低不同，差两三行以内算停住了
        expect(
          (firstVisible(tester, 130) - before).abs(),
          lessThanOrEqualTo(4),
          reason: pose.name,
        );
      }
      expect(firstVisible(tester, 130), before);
    });
  }

  testDuo('展开后左页的返回、刷新、清空都能点', (tester) async {
    await pump(
      tester,
      const TrashScreen(),
      DuoPose.open,
      trash: [_item(1, deleted: true)],
    );
    expect(find.byType(GlassIconButton), findsOneWidget);
    await tester.tap(find.text(zh.vaultTrashEmpty));
    await tester.pumpAndSettle();
    expect(find.text(zh.vaultTrashConfirmEmptyTitle), findsOneWidget);
    await tester.tap(find.text(zh.commonCancel));
    await tester.pumpAndSettle();
    expect(find.text(zh.vaultTrashConfirmEmptyTitle), findsNothing);
  });
}
