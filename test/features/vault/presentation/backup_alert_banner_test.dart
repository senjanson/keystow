import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/features/settings/providers/backup_health_provider.dart';
import 'package:password_vault/features/vault/presentation/widgets/vault_home_extras.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

/// B6：备份连续失败达到阈值时首页提示，点一下去设置页。
void main() {
  final loc = lookupAppLocalizations(const Locale('zh'));

  Future<void> pump(WidgetTester tester, BackupHealth health) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const Scaffold(body: BackupAlertBanner()),
        ),
        GoRoute(
          path: '/settings',
          builder: (_, __) => const Scaffold(body: Text('settings page')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [backupHealthProvider.overrideWithValue(health)],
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

  testWidgets('失败次数没到阈值时不提示', (tester) async {
    await pump(
      tester,
      const BackupHealth(
        consecutiveFailures: kBackupFailureAlertThreshold - 1,
        localFailing: true,
      ),
    );
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('iCloud 空间不足好几天时说明原因', (tester) async {
    await pump(
      tester,
      BackupHealth(
        iCloudFullSince: DateTime.now().subtract(kICloudFullAlertAfter),
      ),
    );
    expect(find.text(loc.settingsICloudQuotaExceeded), findsOneWidget);
  });

  testWidgets('连续失败达到阈值时提示，点一下去设置页', (tester) async {
    await pump(
      tester,
      const BackupHealth(
        consecutiveFailures: kBackupFailureAlertThreshold,
        cloudFailing: true,
      ),
    );
    final text =
        loc.vaultListBackupFailingBanner(kBackupFailureAlertThreshold);
    expect(find.text(text), findsOneWidget);

    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
    expect(find.text('settings page'), findsOneWidget);
  });
}
