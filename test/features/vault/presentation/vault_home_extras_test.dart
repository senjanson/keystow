import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/core/theme/glass.dart';
import 'package:password_vault/core/theme/keys/key_art.dart';
import 'package:password_vault/features/settings/providers/backup_health_provider.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/widgets/vault_home_extras.dart';
import 'package:password_vault/features/vault/providers/password_health_provider.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

/// 首页附加块：提醒卡片（备份失败 / 密码健康）和「最近使用」色板。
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
    testWidgets('没有用过的条目时不显示、不占位置', (tester) async {
      await pump(
        tester,
        child: const VaultRecentlyUsedRow(),
        items: [item('c'), item('d')],
      );
      expect(find.byType(KeyArt), findsNothing);
      expect(find.textContaining('title-'), findsNothing);
      expect(tester.getTopLeft(find.text('below')).dy, 0);
    });

    testWidgets('按最近使用倒序显示最多 3 个，最近的占左边两行，点一下进详情', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(
        tester,
        child: const VaultRecentlyUsedRow(),
        items: [
          for (var i = 1; i <= 7; i++) item('u$i', lastUsedAt: i * 100),
          item('never'),
        ],
      );
      expect(find.bySemanticsLabel(loc.vaultListRecentlyUsed), findsOneWidget);
      expect(find.textContaining('title-'), findsNWidgets(3));
      expect(find.text('title-never'), findsNothing);

      Rect tile(String id) =>
          tester.getRect(find.bySemanticsLabel('title-$id'));
      final (big, top, bottom) = (tile('u7'), tile('u6'), tile('u5'));
      expect(big.right, lessThan(top.left));
      expect(top.bottom, lessThan(bottom.top));
      expect(big.top, top.top);
      expect(big.bottom, bottom.bottom);
      handle.dispose();

      await tester.tap(find.text('title-u7'));
      await tester.pumpAndSettle();
      expect(find.text('detail u7'), findsOneWidget);
    });

    testWidgets('2 个并排等高，1 个占满一行', (tester) async {
      final handle = tester.ensureSemantics();
      Rect tile(String id) =>
          tester.getRect(find.bySemanticsLabel('title-$id'));

      await pump(
        tester,
        child: const VaultRecentlyUsedRow(),
        items: [item('a', lastUsedAt: 10), item('b', lastUsedAt: 20)],
      );
      expect(tile('b').right, lessThan(tile('a').left));
      expect(tile('b').size, tile('a').size);

      await tester.pumpWidget(const SizedBox.shrink());
      await pump(
        tester,
        child: const VaultRecentlyUsedRow(),
        items: [item('a', lastUsedAt: 10), item('c')],
      );
      expect(tile('a').left, kHPadding);
      expect(tile('a').width, 800 - kHPadding * 2);
      handle.dispose();
    });

    testWidgets('银行卡显示尾号，其他条目显示上次使用的时间', (tester) async {
      final now = DateTime.now().millisecondsSinceEpoch;
      await pump(
        tester,
        child: const VaultRecentlyUsedRow(),
        items: [
          item('a', lastUsedAt: now - 5 * 60000),
          item('b', lastUsedAt: now).copyWith(
            type: VaultItemType.card,
            subtitle: '尾号 6411',
          ),
        ],
      );
      expect(find.text(loc.vaultDetailTimeMinutesAgo(5)), findsOneWidget);
      expect(find.text('尾号 6411'), findsOneWidget);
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
