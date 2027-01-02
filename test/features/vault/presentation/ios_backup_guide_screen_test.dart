import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/providers/category_provider.dart';
import 'package:password_vault/features/settings/data/auto_backup_service.dart';
import 'package:password_vault/features/settings/data/cloud_backup_service.dart';
import 'package:password_vault/features/settings/data/ios_backup_guide.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/presentation/vault_list_screen.dart';
import 'package:password_vault/features/vault/providers/password_health_provider.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 点过“稍后再说”满一周：首页再弹一次引导，再点就不弹了。
/// 引导每次启动最多弹一次（静态变量），所以这里只放一个用例。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final loc = lookupAppLocalizations(const Locale('zh'));

  testWidgets('点了稍后再说，满一周后首页再提醒一次，中间没重开过 App 也一样', (tester) async {
    const channel = MethodChannel('com.sen.password_vault/backup_storage');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      channel,
      (call) async => call.method == 'iosHasBackupDirectory' ? false : null,
    );
    AutoBackupService.debugIsIosOverride = true;
    CloudBackupService.debugICloudUsableOverride = () async => false;
    addTearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
      AutoBackupService.debugIsIosOverride = null;
      CloudBackupService.debugICloudUsableOverride = null;
    });
    SharedPreferences.setMockInitialValues({});

    final db = AppDatabase(NativeDatabase.memory());
    final repo = VaultRepository(
      db: db,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
    );
    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump(const Duration(milliseconds: 60));
      }
    }

    Future<void> open() => tester.pumpWidget(
      ProviderScope(
        overrides: [
          vaultRepositoryProvider.overrideWithValue(repo),
          categoryRepositoryProvider.overrideWithValue(
            CategoryRepository(db: db),
          ),
          passwordHealthReportProvider
              .overrideWith((ref) => PasswordHealthReport.empty),
        ],
        child: const MaterialApp(
          locale: Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: VaultListScreen(),
        ),
      ),
    );
    await open();
    await settle();
    expect(find.text(loc.vaultListIosBackupTitle), findsOneWidget);
    await tester.tap(find.text(loc.vaultListIosBackupLater));
    await settle();

    // 锁定再解锁会重建首页
    Future<void> reopen() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
      await open();
      await settle();
    }

    await reopen();
    expect(find.text(loc.vaultListIosBackupTitle), findsNothing);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      'ios_backup_guide_later_at',
      DateTime.now().subtract(const Duration(days: 8)).millisecondsSinceEpoch,
    );
    await reopen();
    expect(find.text(loc.vaultListIosBackupTitle), findsOneWidget);

    await tester.tap(find.text(loc.vaultListIosBackupLater));
    await settle();
    expect(find.text(loc.vaultListIosBackupTitle), findsNothing);
    expect(
      await IosBackupGuide.shouldShow(
        itemCount: () async => 100,
        now: DateTime.now().add(const Duration(days: 365)),
      ),
      isFalse,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    await tester.runAsync(db.close);
  });
}
