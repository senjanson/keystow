import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/features/settings/providers/backup_health_provider.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/widgets/vault_home_extras.dart';
import 'package:password_vault/features/vault/providers/password_health_provider.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

/// 首页附加块：提醒卡片（备份失败 / 密码健康）和「最近使用」横排。
void main() {
  final loc = lookupAppLocalizations(const Locale('zh'));

  VaultItemModel item(String id, {int? lastUsedAt}) => VaultItemModel(
        id: id,
        type: VaultItemType.login,
        title: 'title-$id',
        isFavorite: false,
        createdAt: 0,
        updatedAt: 0,
        lastUsedAt: lastUsedAt,
        useCount: lastUsedAt == null ? 0 : 1,
      );

  const failingBackup = BackupHealth(
    consecutiveFailures: kBackupFailureAlertThreshold,
    localFailing: true,
  );

  Future<void> pump(
    WidgetTester tester, {
    required Widget child,
    BackupHealth backup = const BackupHealth(),
    PasswordHealthReport report = PasswordHealthReport.empty,
    List<VaultItemModel> items = const [],
  }) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => Scaffold(
            body: Column(
              children: [
                child,
                const Text('below'),
              ],
            ),
          ),
        ),
        GoRoute(
          path: '/settings',
          builder: (_, __) => const Scaffold(body: Text('settings page')),
        ),
        GoRoute(
          path: '/health',
          builder: (_, __) => const Scaffold(body: Text('health page')),
        ),
        GoRoute(
          path: '/vault/:id',
          builder: (_, state) => Scaffold(
            body: Text('detail ${state.pathParameters['id']}'),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          backupHealthProvider.overrideWithValue(backup),
          passwordHealthReportProvider.overrideWith((ref) async => report),
          vaultListProvider.overrideWith((ref) => Stream.value(items)),
        ],
        child: MaterialApp.router(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('VaultAlertCard', () {
    testWidgets('没有健康问题且备份正常时整张卡不显示', (tester) async {
      await pump(tester, child: const VaultAlertCard());
      expect(find.byType(VaultAlertCard), findsOneWidget);
      expect(find.byType(InkWell), findsNothing);
      expect(find.byType(Divider), findsNothing);
      // 不留间距：下面的内容紧贴顶部
      expect(tester.getTopLeft(find.text('below')).dy, 0);
    });

    testWidgets('有弱密码和重复密码时显示健康行，点一下去健康页', (tester) async {
      await pump(
        tester,
        child: const VaultAlertCard(),
        report: PasswordHealthReport(
          weak: [item('w1'), item('w2')],
          reusedGroups: [
            [item('r1'), item('r2')],
          ],
          unreadable: const [],
          total: 4,
        ),
      );
      final text =
          '${loc.vaultListHealthWeak(2)} · ${loc.vaultListHealthReused(1)}';
      expect(find.text(text), findsOneWidget);
      expect(find.byType(Divider), findsNothing);

      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
      expect(find.text('health page'), findsOneWidget);
    });

    testWidgets('只有弱密码时只显示弱密码数', (tester) async {
      await pump(
        tester,
        child: const VaultAlertCard(),
        report: PasswordHealthReport(
          weak: [item('w1')],
          reusedGroups: const [],
          unreadable: const [],
          total: 1,
        ),
      );
      expect(find.text(loc.vaultListHealthWeak(1)), findsOneWidget);
      expect(find.textContaining(' · '), findsNothing);
    });

    testWidgets('备份失败且有健康问题时两行都在，中间有分割线', (tester) async {
      await pump(
        tester,
        child: const VaultAlertCard(),
        backup: failingBackup,
        report: PasswordHealthReport(
          weak: const [],
          reusedGroups: [
            [item('r1'), item('r2')],
            [item('r3'), item('r4')],
          ],
          unreadable: const [],
          total: 4,
        ),
      );
      final backupText =
          loc.vaultListBackupFailingBanner(kBackupFailureAlertThreshold);
      expect(find.text(backupText), findsOneWidget);
      expect(find.text(loc.vaultListHealthReused(2)), findsOneWidget);
      expect(find.byType(Divider), findsOneWidget);

      await tester.tap(find.text(backupText));
      await tester.pumpAndSettle();
      expect(find.text('settings page'), findsOneWidget);
    });

    testWidgets('只有备份失败时只显示备份行', (tester) async {
      await pump(tester, child: const VaultAlertCard(), backup: failingBackup);
      expect(
        find.text(
            loc.vaultListBackupFailingBanner(kBackupFailureAlertThreshold)),
        findsOneWidget,
      );
      expect(find.byType(InkWell), findsOneWidget);
    });
  });

  group('VaultRecentlyUsedRow', () {
    testWidgets('用过的条目少于 3 个时不显示', (tester) async {
      await pump(
        tester,
        child: const VaultRecentlyUsedRow(),
        items: [
          item('a', lastUsedAt: 10),
          item('b', lastUsedAt: 20),
          item('c'),
          item('d'),
        ],
      );
      expect(find.text(loc.vaultListRecentlyUsed), findsNothing);
      expect(find.textContaining('title-'), findsNothing);
      expect(tester.getTopLeft(find.text('below')).dy, 0);
    });

    testWidgets('按最近使用倒序显示最多 6 个，点一下进详情', (tester) async {
      await pump(
        tester,
        child: const VaultRecentlyUsedRow(),
        items: [
          for (var i = 1; i <= 7; i++) item('u$i', lastUsedAt: i * 100),
          item('never'),
        ],
      );
      expect(find.text(loc.vaultListRecentlyUsed), findsOneWidget);

      // 最旧的 u1 和没用过的不显示
      expect(find.text('title-u1'), findsNothing);
      expect(find.text('title-never'), findsNothing);

      final expected = [for (var i = 7; i >= 2; i--) 'title-u$i'];
      final xs = [
        for (final t in expected) tester.getTopLeft(find.text(t)).dx,
      ];
      for (var i = 1; i < xs.length; i++) {
        expect(xs[i], greaterThan(xs[i - 1]), reason: expected[i]);
      }

      await tester.tap(find.text('title-u7'));
      await tester.pumpAndSettle();
      expect(find.text('detail u7'), findsOneWidget);
    });

    testWidgets('每项带条目标题作为读屏标签', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(
        tester,
        child: const VaultRecentlyUsedRow(),
        items: [
          for (var i = 1; i <= 3; i++) item('u$i', lastUsedAt: i),
        ],
      );
      expect(find.bySemanticsLabel('title-u2'), findsOneWidget);
      handle.dispose();
    });
  });
}
