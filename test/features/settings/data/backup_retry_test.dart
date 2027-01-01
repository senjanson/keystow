import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/settings/data/auto_backup_service.dart';
import 'package:password_vault/features/settings/data/backup_status.dart';
import 'package:password_vault/features/settings/data/cloud_backup_service.dart';
import 'package:password_vault/features/settings/providers/backup_health_provider.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';

const _storage = MethodChannel('com.sen.password_vault/backup_storage');
const _google = MethodChannel('plugins.flutter.io/google_sign_in');

class _Api extends Fake implements drive.DriveApi {
  _Api(this.files);
  @override
  final _Files files;
}

class _Files implements drive.FilesResource {
  int get uploads => uploadedTo.length;

  /// 每次上传时原生侧登录的账号
  final uploadedTo = <String?>[];
  String? Function() account = () => null;
  bool trashed = false;
  bool full = false;

  @override
  dynamic noSuchMethod(Invocation i) {
    switch (i.memberName) {
      case #get:
        final id = i.positionalArguments.first as String;
        return Future<Object>.value(drive.File()
          ..id = id
          ..mimeType = 'application/vnd.google-apps.folder'
          ..trashed = id != 'folder' && trashed);
      case #list:
        return Future.value(drive.FileList()..files = []);
      case #create:
        final upload = i.namedArguments[#uploadMedia] != null;
        if (upload && full) {
          return Future<drive.File>.error(const SocketException('full'));
        }
        if (upload) uploadedTo.add(account());
        return Future.value(drive.File()..id = upload ? 'backup' : 'folder');
    }
    return super.noSuchMethod(i);
  }
}

class _Session extends SessionManager {
  _Session(this.database, this.fieldKey);
  @override
  final AppDatabase database;
  @override
  final Uint8List fieldKey;
  @override
  VaultStatus get status => VaultStatus.unlocked;
  @override
  Future<void> initialize() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final key = Uint8List.fromList(List<int>.filled(32, 5));
  late Directory root;
  late AppDatabase db;
  late VaultRepository repo;
  late CategoryRepository categories;
  late _Files files;
  late SharedPreferences prefs;

  /// 原生侧现在登录的账号
  Map<String, String>? nativeAccount;

  /// 登录页上用户选的账号
  late Map<String, String> picked;

  /// iCloud 里那份备份的状态
  late String iCloudState;
  late int iCloudWrites;

  const a = {'email': 'a@example.com', 'id': '1'};
  const b = {'email': 'b@example.com', 'id': '2'};

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 50));

  setUp(() async {
    root = await Directory.systemTemp.createTemp('backup_retry');
    for (final d in ['docs', 'cache', 'custom']) {
      Directory('${root.path}/$d').createSync();
    }
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    nativeAccount = a;
    picked = b;
    iCloudState = 'uploaded';
    iCloudWrites = 0;
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (c) async => c.method == 'getApplicationDocumentsDirectory'
          ? '${root.path}/docs'
          : '${root.path}/cache',
    );
    messenger.setMockMethodCallHandler(_google, (c) async {
      switch (c.method) {
        case 'signInSilently':
          return nativeAccount;
        case 'signIn':
          // 插件还记着账号时直接返回它，不弹登录页
          return nativeAccount ??= picked;
        case 'signOut':
          nativeAccount = null;
          return null;
        case 'requestScopes':
          return true;
        case 'getTokens':
          return {'accessToken': 't'};
      }
      return null;
    });
    messenger.setMockMethodCallHandler(_storage, (c) async {
      switch (c.method) {
        case 'iosICloudWriteBackup':
          iCloudWrites++;
          iCloudState = 'uploaded';
          return true;
        case 'iosICloudUploadState':
          return iCloudState;
      }
      return null;
    });
    messenger.setMockMethodCallHandler(
      const MethodChannel('icloud_storage'),
      (c) async => c.method == 'gather' ? <Object>[] : null,
    );
    AutoBackupService.debugIsMacOverride = false;
    CloudBackupService.debugGDriveAvailableOverride = true;
    CloudBackupService.debugICloudAvailableOverride = true;
    CloudBackupService.debugNativeICloudOverride = true;
    CloudBackupService.uploadTimeout = const Duration(seconds: 5);
    files = _Files()..account = () => nativeAccount?['id'];
    CloudBackupService.debugDriveApiOverride = _Api(files);
    CloudBackupService.debugResetGoogleSignIn();
    db = AppDatabase(NativeDatabase.memory());
    repo = VaultRepository(db: db, fieldKey: key);
    categories = CategoryRepository(db: db);
    await repo.create(
      const VaultItemModel(
        id: '',
        title: 'A',
        type: VaultItemType.login,
        isFavorite: false,
        useCount: 0,
        createdAt: 0,
        updatedAt: 0,
      ),
      '{"type":"login","password":"p"}',
    );
  });

  tearDown(() async {
    AutoBackupService.cancelPendingBackup();
    AutoBackupService.debugIsMacOverride = null;
    CloudBackupService.debugDriveApiOverride = null;
    CloudBackupService.debugGDriveAvailableOverride = null;
    CloudBackupService.debugICloudAvailableOverride = null;
    CloudBackupService.debugNativeICloudOverride = null;
    CloudBackupService.debugResetGoogleSignIn();
    for (final c in [_google, _storage]) {
      messenger.setMockMethodCallHandler(c, null);
    }
    await db.close();
    await root.delete(recursive: true);
  });

  Future<BackupRunResult> backUp() async {
    final result = await AutoBackupService.backupNow(repo, categories, key);
    await settle();
    return result;
  }

  Future<void> autoBackUp() async {
    AutoBackupService.scheduleBackup(repo, categories, key);
    await AutoBackupService.waitForIdle();
    await settle();
  }

  /// 走一遍真正的解锁流程，返回有没有排上备份
  Future<bool> unlockSchedules() async {
    final container = ProviderContainer(overrides: [
      sessionManagerProvider.overrideWithValue(_Session(db, key)),
    ]);
    container.read(vaultRepositoryProvider);
    await Future<void>.delayed(const Duration(milliseconds: 150));
    final scheduled = await AutoBackupService.hasUnbackedChanges();
    AutoBackupService.cancelPendingBackup();
    container.dispose();
    return scheduled;
  }

  test('C15 停用一直写不进去的目录后，首页不再提示备份失败', () async {
    await AutoBackupService.setBackupDirectory('${root.path}/custom');
    for (var i = 0; i < 3; i++) {
      await BackupStatusStore.record(
        BackupTarget.local,
        BackupTargetOutcome.failed,
      );
    }
    await AutoBackupService.setBackupDirectory(null);
    final health = BackupHealth.fromStatus(await BackupStatusStore.read());
    expect(health.needsAttention, isFalse);
  });

  test('C16 Drive 备份被删、补传失败后，下次自动备份会再传', () async {
    await prefs.setBool('cloud_gdrive_enabled', true);
    await backUp();
    expect(files.uploads, 1);

    files
      ..trashed = true
      ..full = true;
    expect((await backUp()).googleDrive, BackupTargetOutcome.failed);

    files.full = false;
    await autoBackUp();
    expect(files.uploads, 2);
  });

  group('C52 在恢复页登录别的 Google 账号', () {
    Future<void> expireA() async {
      await prefs.setBool('cloud_gdrive_enabled', true);
      await backUp();
      expect(files.uploadedTo, ['1']);
      await prefs.setString('cloud_gdrive_issue', 'signInRequired');
      await repo.toggleFavorite((await repo.getAll()).first);
    }

    test('只用来恢复：不往它那里传，离开后备份仍属于原来的账号', () async {
      await expireA();
      expect(
        await CloudBackupService.signInGoogle(forRestore: true),
        GoogleSignInOutcome.success,
      );
      expect(CloudBackupService.restoreOnlyEmail, 'b@example.com');
      await CloudBackupService.listDriveBackups();

      expect((await backUp()).googleDrive, BackupTargetOutcome.failed);
      expect(files.uploadedTo, ['1']);

      await CloudBackupService.endRestoreSignIn();
      expect(nativeAccount, isNull);
      expect(
        await CloudBackupService.gDriveIssue(),
        GDriveIssue.signInRequired,
        reason: '要提示重新登录，不能悄悄停掉',
      );

      picked = a;
      await CloudBackupService.signInGoogle();
      await backUp();
      expect(files.uploadedTo, ['1', '1']);
    });

    test('同意以后也备份到它：新账号马上补一份完整的', () async {
      await expireA();
      await CloudBackupService.signInGoogle(forRestore: true);
      expect(await CloudBackupService.backUpToRestoreAccount(), isTrue);
      expect(CloudBackupService.restoreOnlyEmail, isNull);
      await backUp();
      expect(files.uploadedTo, ['1', '2']);

      await CloudBackupService.endRestoreSignIn();
      expect(nativeAccount, b, reason: '开着备份，不登出');
    });

    test('登录的就是原来的账号时不问，照常备份', () async {
      await expireA();
      picked = a;
      await CloudBackupService.signInGoogle(forRestore: true);
      expect(CloudBackupService.restoreOnlyEmail, isNull);
      await backUp();
      expect(files.uploadedTo, ['1', '1']);
    });

    test('看到一半 App 被关掉，重开后不会传到那个账号', () async {
      await expireA();
      await CloudBackupService.signInGoogle(forRestore: true);
      CloudBackupService.debugResetGoogleSignIn();
      await prefs.remove('cloud_gdrive_issue');
      expect(nativeAccount, b);

      expect((await backUp()).googleDrive, BackupTargetOutcome.failed);
      expect(files.uploadedTo, ['1']);
    });

    test('旧版本没记账号：更新后照常备份，并记下现在这个', () async {
      await prefs.setBool('cloud_gdrive_enabled', true);
      await backUp();
      expect(files.uploadedTo, ['1']);
      expect(prefs.getString('cloud_gdrive_account'), '1');
    });

    test('旧版本授权已过期：不知道原来是谁，登录后也要问', () async {
      await prefs.setBool('cloud_gdrive_enabled', true);
      await prefs.setString('cloud_gdrive_issue', 'signInRequired');
      await CloudBackupService.signInGoogle(forRestore: true);
      expect(CloudBackupService.restoreOnlyEmail, 'b@example.com');
      expect((await backUp()).googleDrive, BackupTargetOutcome.failed);
      expect(files.uploads, 0);
    });
  });

  test('B54 iCloud 里的备份被删后，解锁时补一份', () async {
    await prefs.setBool('cloud_icloud_enabled', true);
    await backUp();
    expect(iCloudWrites, 1);
    expect(await unlockSchedules(), isFalse, reason: '还在就不用补');

    iCloudState = 'missing';
    expect(await unlockSchedules(), isTrue);
    await autoBackUp();
    expect(iCloudWrites, 2);
  });
}
