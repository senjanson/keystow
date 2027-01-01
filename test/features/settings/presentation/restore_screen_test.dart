import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/settings/data/auto_backup_service.dart';
import 'package:password_vault/features/settings/data/backup_listing.dart';
import 'package:password_vault/features/settings/data/cloud_backup_service.dart';
import 'package:password_vault/features/settings/data/vault_id.dart';
import 'package:password_vault/features/settings/presentation/restore_screen.dart';
import 'package:password_vault/features/settings/presentation/settings_screen.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

const _pathProvider = MethodChannel('plugins.flutter.io/path_provider');
const _googleSignIn = MethodChannel('plugins.flutter.io/google_sign_in');
const _iCloudPlugin = MethodChannel('icloud_storage');

/// 云盘里有一个备份文件夹，里面有一个备份。
class _FakeDriveApi extends Fake implements drive.DriveApi {
  @override
  final drive.FilesResource files = _FakeFiles();
}

class _FakeFiles extends Fake implements drive.FilesResource {
  @override
  Future<drive.FileList> list(
          {String? corpora,
          String? corpus,
          String? driveId,
          bool? includeItemsFromAllDrives,
          String? includeLabels,
          String? includePermissionsForView,
          bool? includeTeamDriveItems,
          String? orderBy,
          int? pageSize,
          String? pageToken,
          String? q,
          String? spaces,
          bool? supportsAllDrives,
          bool? supportsTeamDrives,
          String? teamDriveId,
          String? $fields}) async =>
      drive.FileList()
        ..files = [
          drive.File()
            ..id = '1'
            ..name = 'from-drive.pvbak',
        ];
}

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
    AutoBackupService.debugIsMacOverride = false;
    tmp = Directory.systemTemp.createTempSync('restore_screen_test');
    backupDir = Directory('${tmp.path}/backups')..createSync();
    SharedPreferences.setMockInitialValues({
      'auto_backup_directory': backupDir.path,
    });
    messenger.setMockMethodCallHandler(_pathProvider, (_) async => tmp.path);
    db = AppDatabase(NativeDatabase.memory());
    CloudBackupService.debugICloudAvailableOverride = true;
  });

  tearDown(() async {
    AutoBackupService.debugIsMacOverride = null;
    messenger.setMockMethodCallHandler(_pathProvider, null);
    CloudBackupService.debugICloudAvailableOverride = null;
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

  testWidgets('没开 iCloud 备份，iCloud 能用时也列出里面的备份', (tester) async {
    CloudBackupService.debugICloudUsableOverride = () async => true;
    messenger.setMockMethodCallHandler(
      _iCloudPlugin,
      (_) async => [
        {
          'relativePath': 'Documents/backups/from-icloud.pvbak',
          'sizeInBytes': 3,
          'creationDate': 1.0,
          'contentChangeDate': 1.0,
          'isDownloading': false,
          'downloadStatus': 'NSMetadataUbiquitousItemDownloadingStatusCurrent',
          'isUploading': false,
          'isUploaded': true,
          'hasUnresolvedConflicts': false,
        },
      ],
    );
    addTearDown(() {
      CloudBackupService.debugICloudUsableOverride = null;
      messenger.setMockMethodCallHandler(_iCloudPlugin, null);
    });

    await pumpRestore(tester);

    expect(find.text('iCloud Drive'), findsOneWidget);
    expect(find.textContaining('from-icloud.pvbak'), findsWidgets);
  });

  testWidgets('读取备份时可以取消，取消后不再继续恢复', (tester) async {
    final download = Completer<Object?>();
    CloudBackupService.debugICloudUsableOverride = () async => true;
    messenger.setMockMethodCallHandler(_iCloudPlugin, (call) {
      if (call.method != 'gather') return download.future;
      return Future.value([
        {
          'relativePath': 'Documents/backups/from-icloud.pvbak',
          'sizeInBytes': 3,
          'creationDate': 1.0,
          'contentChangeDate': 1.0,
          'isDownloading': false,
          'downloadStatus': 'NSMetadataUbiquitousItemDownloadingStatusCurrent',
          'isUploading': false,
          'isUploaded': true,
          'hasUnresolvedConflicts': false,
        },
      ]);
    });
    addTearDown(() {
      CloudBackupService.debugICloudUsableOverride = null;
      messenger.setMockMethodCallHandler(_iCloudPlugin, null);
    });
    await pumpRestore(tester);

    await tester.tap(find.textContaining('from-icloud.pvbak').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    await tester.tap(find.text(loc.commonCancel));
    await tester.pumpAndSettle();
    expect(find.byType(LinearProgressIndicator), findsNothing);

    // 之后读取才出错，也不弹提示
    download.completeError(PlatformException(code: 'x'));
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump();
    }
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(TextField), findsNothing);
    expect(find.text(loc.restorePickFile), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('没开 Google 备份：点登录前不联系 Google，登录后列出备份，离开时登出', (tester) async {
    final calls = <String>[];
    Object? signedIn;
    messenger.setMockMethodCallHandler(_googleSignIn, (call) async {
      calls.add(call.method);
      return switch (call.method) {
        'signIn' => signedIn,
        'requestScopes' => true,
        'getTokens' => {'accessToken': 't'},
        _ => null,
      };
    });
    CloudBackupService.debugGDriveAvailableOverride = true;
    CloudBackupService.debugDriveApiOverride = _FakeDriveApi();
    CloudBackupService.debugResetGoogleSignIn();
    addTearDown(() {
      messenger.setMockMethodCallHandler(_googleSignIn, null);
      CloudBackupService.debugGDriveAvailableOverride = null;
      CloudBackupService.debugDriveApiOverride = null;
      CloudBackupService.debugResetGoogleSignIn();
    });
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump();
      }
    }

    await pumpRestore(tester);
    expect(calls, isEmpty);

    // 关掉登录页：说一声，还能再点
    await tester.tap(find.text(loc.restoreGoogleSignIn));
    await settle();
    expect(find.text(loc.settingsGDriveSignInCanceled), findsOneWidget);

    signedIn = {'email': 'a@example.com', 'id': '1'};
    await tester.tap(find.text(loc.restoreGoogleSignIn));
    await settle();
    expect(find.textContaining('from-drive.pvbak'), findsWidgets);
    expect(calls, isNot(contains('signOut')));

    await tester.pumpWidget(const SizedBox());
    await settle();
    expect(calls, contains('signOut'));
  });

  testWidgets('没登录 iCloud 时也显示入口并说明，登录后回到 App 自动列出', (tester) async {
    var usable = false;
    CloudBackupService.debugICloudUsableOverride = () async => usable;
    messenger.setMockMethodCallHandler(
      _iCloudPlugin,
      (_) async => [
        {
          'relativePath': 'Documents/backups/from-icloud.pvbak',
          'sizeInBytes': 3,
          'creationDate': 1.0,
          'contentChangeDate': 1.0,
          'isDownloading': false,
          'downloadStatus': 'NSMetadataUbiquitousItemDownloadingStatusCurrent',
          'isUploading': false,
          'isUploaded': true,
          'hasUnresolvedConflicts': false,
        },
      ],
    );
    final supported = SettingsScreen.iCloudSupported;
    SettingsScreen.iCloudSupported = () => true;
    addTearDown(() {
      SettingsScreen.iCloudSupported = supported;
      CloudBackupService.debugICloudUsableOverride = null;
      messenger.setMockMethodCallHandler(_iCloudPlugin, null);
    });

    await pumpRestore(tester);
    expect(find.text(loc.restoreICloudSignIn), findsOneWidget);
    expect(find.text(loc.restoreICloudSignInHint), findsOneWidget);

    usable = true;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump();
    }
    expect(find.text(loc.restoreICloudSignIn), findsNothing);
    expect(find.textContaining('from-icloud.pvbak'), findsWidgets);
  });

  for (final keep in [true, false]) {
    testWidgets('登录的不是备份用的账号：先问一句，选了${keep ? '只用来恢复' : '备份到它'}',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        'auto_backup_directory': backupDir.path,
        'cloud_gdrive_enabled': true,
        'cloud_gdrive_account': '1',
        'cloud_gdrive_issue': 'signInRequired',
      });
      final calls = <String>[];
      messenger.setMockMethodCallHandler(_googleSignIn, (call) async {
        calls.add(call.method);
        return switch (call.method) {
          'signIn' => {'email': 'b@example.com', 'id': '2'},
          'requestScopes' => true,
          'getTokens' => {'accessToken': 't'},
          _ => null,
        };
      });
      CloudBackupService.debugGDriveAvailableOverride = true;
      CloudBackupService.debugDriveApiOverride = _FakeDriveApi();
      CloudBackupService.debugResetGoogleSignIn();
      addTearDown(() {
        messenger.setMockMethodCallHandler(_googleSignIn, null);
        CloudBackupService.debugGDriveAvailableOverride = null;
        CloudBackupService.debugDriveApiOverride = null;
        CloudBackupService.debugResetGoogleSignIn();
        AutoBackupService.cancelPendingBackup();
      });
      Future<void> settle() async {
        for (var i = 0; i < 12; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 30)),
          );
          await tester.pump(const Duration(milliseconds: 60));
        }
      }

      await pumpRestore(tester);
      await settle();
      await tester.tap(find.text(loc.restoreTapToSignIn));
      await settle();
      expect(find.text(loc.restoreSwitchAccountTitle), findsOneWidget);
      expect(find.textContaining('b@example.com'), findsOneWidget);

      calls.clear();
      await tester.tap(
        find.text(
          keep ? loc.restoreSwitchAccountKeep : loc.restoreSwitchAccountUse,
        ),
      );
      await settle();
      expect(find.textContaining('from-drive.pvbak'), findsWidgets);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('cloud_gdrive_account'), keep ? '1' : '2');

      AutoBackupService.cancelPendingBackup();
      await tester.pumpWidget(const SizedBox());
      await settle();
      expect(calls.contains('signOut'), keep);
    });
  }
}
