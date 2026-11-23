import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/settings/data/backup_listing.dart';
import 'package:password_vault/features/settings/data/vault_id.dart';
import 'package:password_vault/features/settings/presentation/restore_screen.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

const _pathProvider = MethodChannel('plugins.flutter.io/path_provider');

class _UnlockedManager extends SessionManager {
  final AppDatabase db;
  final Uint8List key = Uint8List.fromList(List<int>.filled(32, 5));

  _UnlockedManager(this.db);

  @override
  VaultStatus get status => VaultStatus.unlocked;

  @override
  AppDatabase? get database => db;

  @override
  Uint8List? get fieldKey => key;

  @override
  Future<void> initialize() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final loc = lookupAppLocalizations(const Locale('zh'));

  late Directory tmp;
  late Directory backupDir;
  late AppDatabase db;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('restore_screen_test');
    backupDir = Directory('${tmp.path}/backups')..createSync();
    SharedPreferences.setMockInitialValues({
      'auto_backup_directory': backupDir.path,
    });
    messenger.setMockMethodCallHandler(_pathProvider, (_) async => tmp.path);
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    messenger.setMockMethodCallHandler(_pathProvider, null);
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  testWidgets('列出备份目录里的备份，标出是不是当前密码库写的', (tester) async {
    await tester.runAsync(() async {
      await db.setSetting(vaultIdSettingKey, '0123456789ab');
      File('${backupDir.path}/'
              'pv_auto_u2026-11-01T08-00-00-000-0001_0123456789ab.pvbak')
          .writeAsStringSync('x');
      File('${backupDir.path}/'
              'pv_auto_u2026-10-01T08-00-00-000-0001_ba9876543210.pvbak')
          .writeAsStringSync('x');
    });
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionManagerProvider.overrideWithValue(_UnlockedManager(db)),
        ],
        child: const MaterialApp(
          locale: Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RestoreScreen(),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump();
    }

    expect(find.text(loc.restoreSectionLocal), findsOneWidget);
    expect(find.textContaining(loc.restoreThisVault), findsOneWidget);
    expect(find.textContaining(loc.restoreOtherVault), findsOneWidget);
    expect(find.text(loc.restorePickFile), findsOneWidget);
    expect(find.text(loc.restoreEmptyReinstallHint), findsNothing);
  });

  Future<void> pumpRestore(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionManagerProvider.overrideWithValue(_UnlockedManager(db)),
        ],
        child: const MaterialApp(
          locale: Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RestoreScreen(),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump();
    }
  }

  testWidgets('Android 用默认目录、列表为空时，提示重装后去下载目录里选', (tester) async {
    SharedPreferences.setMockInitialValues({});
    BackupListing.debugIsAndroidOverride = true;
    addTearDown(() => BackupListing.debugIsAndroidOverride = null);

    await pumpRestore(tester);

    expect(find.text(loc.restoreEmpty), findsOneWidget);
    expect(find.text(loc.restoreEmptyReinstallHint), findsOneWidget);
    expect(find.text(loc.restorePickFile), findsOneWidget);
  });

  testWidgets('自己选的备份目录是空的时，不提示去下载目录', (tester) async {
    BackupListing.debugIsAndroidOverride = true;
    addTearDown(() => BackupListing.debugIsAndroidOverride = null);

    await pumpRestore(tester);

    expect(find.text(loc.restoreEmpty), findsOneWidget);
    expect(find.text(loc.restoreEmptyReinstallHint), findsNothing);
  });

  testWidgets('不是 Android 时列表为空也不提示', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await pumpRestore(tester);

    expect(find.text(loc.restoreEmptyReinstallHint), findsNothing);
  });
}
