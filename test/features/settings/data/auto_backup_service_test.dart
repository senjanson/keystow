import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/providers/category_provider.dart';
import 'package:password_vault/features/settings/data/auto_backup_service.dart';
import 'package:password_vault/features/settings/data/backup_status.dart';
import 'package:password_vault/features/settings/data/bitwarden_importer.dart';
import 'package:password_vault/features/settings/data/cloud_backup_service.dart';
import 'package:password_vault/features/settings/data/vault_id.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';

const _pathProvider = MethodChannel('plugins.flutter.io/path_provider');
const _googleSignIn = MethodChannel('plugins.flutter.io/google_sign_in');

/// 记录同时有几个备份在读数据库。
class _CountingRepository extends VaultRepository {
  _CountingRepository({required super.db, required super.fieldKey});

  int active = 0;
  int maxActive = 0;

  @override
  Future<List<VaultItemDetail>> getAllDetails({
    bool includeTrash = false,
  }) async {
    active++;
    if (active > maxActive) maxActive = active;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    active--;
    return super.getAllDetails(includeTrash: includeTrash);
  }
}

class _FakeDriveApi extends Fake implements drive.DriveApi {
  _FakeDriveApi(this.files);

  @override
  final _FakeFiles files;
}

class _FakeFiles implements drive.FilesResource {
  int uploads = 0;
  bool trashed = false;
  Object? getError;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    switch (invocation.memberName) {
      case #get:
        // 出问题的只是备份文件，文件夹一直在
        final id = invocation.positionalArguments.first as String;
        if (id != 'folder' && getError != null) {
          return Future<Object>.error(getError!);
        }
        return Future<Object>.value(
          drive.File()
            ..id = id
            ..mimeType = 'application/vnd.google-apps.folder'
            ..trashed = id != 'folder' && trashed,
        );
      case #list:
        return Future.value(drive.FileList()..files = []);
      case #create:
        final upload = invocation.namedArguments[#uploadMedia] != null;
        if (upload) uploads++;
        return Future.value(drive.File()..id = upload ? 'backup' : 'folder');
    }
    return super.noSuchMethod(invocation);
  }
}

class _ClearOnlyPicker extends FilePicker {
  int cleared = 0;

  @override
  Future<bool?> clearTemporaryFiles() async {
    cleared++;
    return true;
  }
}

class _FakeSessionManager extends SessionManager {
  _FakeSessionManager(this.database, this.fieldKey);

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

  test('系统查不到“文档”文件夹（没装 xdg-user-dirs）时用用户目录下的 Documents', () async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_pathProvider, (_) async => null);
    addTearDown(() => messenger.setMockMethodCallHandler(_pathProvider, null));
    expect(
      await AutoBackupService.getDefaultBackupDirectory(),
      '${Platform.environment['HOME']}/Documents/PasswordVault Backups',
    );
  });

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final fieldKey = Uint8List.fromList(List<int>.filled(32, 5));

  late Directory root;
  late Directory backupDir;
  late Directory cacheDir;
  late AppDatabase db;
  late _CountingRepository repo;
  late CategoryRepository categoryRepo;

  List<String> backupNames() =>
      backupDir.listSync().map((e) => e.uri.pathSegments.last).toList();

  setUp(() async {
    // 测试跑在 macOS 上，那里不提供 Google Drive
    CloudBackupService.debugGDriveAvailableOverride = true;
    root = await Directory.systemTemp.createTemp('auto_backup_test');
    backupDir = await Directory('${root.path}/backups').create();
    cacheDir = await Directory('${root.path}/cache').create();
    SharedPreferences.setMockInitialValues({
      'vault_salt': 'MDEyMzQ1Njc4OWFiY2RlZg==',
      'auto_backup_directory': backupDir.path,
    });
    messenger.setMockMethodCallHandler(
      _pathProvider,
      (_) async => cacheDir.path,
    );
    db = AppDatabase(NativeDatabase.memory());
    repo = _CountingRepository(db: db, fieldKey: fieldKey);
    categoryRepo = CategoryRepository(db: db);
  });

  tearDown(() async {
    CloudBackupService.debugGDriveAvailableOverride = null;
    messenger.setMockMethodCallHandler(_pathProvider, null);
    messenger.setMockMethodCallHandler(_googleSignIn, null);
    await db.close();
    await root.delete(recursive: true);
  });

  test('文件名用 UTC 时间：往西跨时区后新备份不会排在旧备份前面被轮转删掉', () async {
    final before = DateTime.now().toUtc();

    expect(
      (await AutoBackupService.backupNow(repo, categoryRepo, fieldKey)).ok,
      isTrue,
    );

    final name = backupNames().single;
    final match =
        RegExp(r'^pv_auto_u(\d{4}-\d{2}-\d{2})T(\d{2})-(\d{2})-(\d{2})')
            .firstMatch(name)!;
    final stamp = DateTime.parse(
      '${match[1]}T${match[2]}:${match[3]}:${match[4]}Z',
    );
    expect(stamp.difference(before).inSeconds.abs(), lessThan(60));

    // 旧版本用本地时间命名。新名字要排在它们后面，否则升级后写完就被轮转删掉
    expect(
      name.compareTo('pv_auto_2099-12-31T23-59-59-999-9999.pvbak'),
      greaterThan(0),
    );
  });

  test('文件名和备份头带本库 ID；轮转不删别的库和旧命名的文件', () async {
    final otherVault = '${backupDir.path}/'
        'pv_auto_u2020-01-01T00-00-00-000-0001_ba9876543210.pvbak';
    final legacy =
        '${backupDir.path}/pv_auto_u2020-01-01T00-00-00-000-0001.pvbak';
    await File(otherVault).writeAsString('x');
    await File(legacy).writeAsString('x');

    final result =
        await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    expect(result.ok, isTrue);

    final vaultId = await db.getSetting(vaultIdSettingKey);
    expect(vaultId, matches(vaultIdPattern));
    final mine = backupNames().where((n) => n.contains('_$vaultId.')).toList();
    expect(mine, hasLength(1));
    expect(File(otherVault).existsSync(), isTrue);
    expect(File(legacy).existsSync(), isTrue);

    final archive = ZipDecoder().decodeBytes(
        File('${backupDir.path}/${mine.single}').readAsBytesSync());
    final header = jsonDecode(
      utf8.decode(archive.findFile('data.json')!.content as List<int>),
    ) as Map<String, dynamic>;
    expect(header['vaultId'], vaultId);
    // 新增字段不升版本号，旧版本 App 还能读
    expect(header['version'], 3);
  });

  test('导入密码后自动备份能完成，不会一直等导入用的事务', () async {
    // 和应用里一样用后台 isolate：在结束了的事务里查询会一直等，不会报错
    await db.close();
    db = AppDatabase(
      NativeDatabase.createInBackground(File('${root.path}/vault.db')),
    );
    final container = ProviderContainer(
      overrides: [
        sessionManagerProvider
            .overrideWithValue(_FakeSessionManager(db, fieldKey)),
      ],
    );
    addTearDown(container.dispose);

    final result = await BwImporter.importCsv(
      'name,url,username,password,note\n'
      'A,https://a.example,a,Pw-1,\n'
      'B,https://b.example,b,Pw-2,\n',
      container.read(vaultRepositoryProvider)!,
      categoryRepo: container.read(categoryRepositoryProvider),
    );
    expect(result.imported, 2);

    // 自动备份在最后一次改动 5 秒后开始
    await Future<void>.delayed(const Duration(seconds: 6));
    await AutoBackupService.waitForIdle().timeout(const Duration(seconds: 5));
    expect(backupNames(), hasLength(1));
    expect(await AutoBackupService.hasUnbackedChanges(), isFalse);
  });

  test('连点立即备份不会并发：在途备份结束后逐个执行', () async {
    final first = AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    await Future<void>.delayed(const Duration(milliseconds: 5));

    await Future.wait([
      first,
      AutoBackupService.backupNow(repo, categoryRepo, fieldKey),
      AutoBackupService.backupNow(repo, categoryRepo, fieldKey),
    ]);

    expect(repo.maxActive, 1);
  });

  test('云上传卡住时备份能结束，等待空闲也不会一直卡住', () async {
    final hung = Completer<Map<String, dynamic>?>();
    messenger.setMockMethodCallHandler(_googleSignIn, (call) {
      if (call.method == 'signInSilently') return hung.future;
      return Future.value();
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('cloud_gdrive_enabled', true);
    CloudBackupService.uploadTimeout = const Duration(milliseconds: 50);

    final result =
        await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    await AutoBackupService.waitForIdle().timeout(const Duration(seconds: 2));

    expect(result.ok, isFalse);
    expect(result.local, BackupTargetOutcome.success);
    expect(result.googleDrive, BackupTargetOutcome.failed);
    expect(backupNames(), hasLength(1), reason: '本地备份不受云上传影响');

    hung.complete(null);
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });

  test('有改动没备份时落盘标记，备份成功后才清掉；失败时留着等解锁后补做', () async {
    expect(await AutoBackupService.hasUnbackedChanges(), isFalse);

    // 目录已不存在：这次备份失败
    await AutoBackupService.setBackupDirectory('${root.path}/gone');
    AutoBackupService.scheduleBackup(repo, categoryRepo, fieldKey);
    expect(await AutoBackupService.hasUnbackedChanges(), isTrue);
    await AutoBackupService.waitForIdle();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(await AutoBackupService.hasUnbackedChanges(), isTrue);

    await AutoBackupService.setBackupDirectory(backupDir.path);
    AutoBackupService.scheduleBackup(repo, categoryRepo, fieldKey);
    await AutoBackupService.waitForIdle();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(await AutoBackupService.hasUnbackedChanges(), isFalse);
  });

  for (final cleared in [false, true]) {
    test('备份途中${cleared ? '停用' : '换'}了文件夹：旧文件夹的结果不算数', () async {
      final running = AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
      while (repo.active == 0) {
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
      final other = await Directory('${root.path}/other').create();
      await AutoBackupService.setBackupDirectory(cleared ? null : other.path);
      await running;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(await BackupStatusStore.fingerprint(BackupTarget.local), isNull);
      expect(await AutoBackupService.hasUnbackedChanges(), isTrue);
    });
  }

  test('立即备份失败后也留着标记，解锁后补做；成功后清掉', () async {
    await AutoBackupService.setBackupDirectory('${root.path}/gone');
    await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(await AutoBackupService.hasUnbackedChanges(), isTrue);

    await AutoBackupService.setBackupDirectory(backupDir.path);
    await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(await AutoBackupService.hasUnbackedChanges(), isFalse);
  });

  test('备份途中又点立即备份：先结束的那次成功了也不清标记', () async {
    final first = AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final second = AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    expect((await first).ok, isTrue);
    // 第二次读数据要 20 毫秒，这时还没完
    await Future<void>.delayed(const Duration(milliseconds: 5));
    expect(await AutoBackupService.hasUnbackedChanges(), isTrue);

    await second;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(await AutoBackupService.hasUnbackedChanges(), isFalse);
  });

  test('开了云备份但那里还没成功过，解锁后要补传；没开的不算', () async {
    expect(await AutoBackupService.cloudNeverBackedUp(), isFalse);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('cloud_gdrive_enabled', true);
    expect(await AutoBackupService.cloudNeverBackedUp(), isTrue);
    await BackupStatusStore.record(
      BackupTarget.googleDrive,
      BackupTargetOutcome.success,
      fingerprint: 'x',
    );
    expect(await AutoBackupService.cloudNeverBackedUp(), isFalse);
  });

  test('开了云备份但那里还没成功过时，解锁后自动补传', () async {
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sessionManagerProvider
            .overrideWithValue(_FakeSessionManager(db, fieldKey)),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(AutoBackupService.cancelPendingBackup);

    container.read(vaultRepositoryProvider);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(await AutoBackupService.hasUnbackedChanges(), isFalse);

    await prefs.setBool('cloud_gdrive_enabled', true);
    container.invalidate(vaultRepositoryProvider);
    container.read(vaultRepositoryProvider);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    // 排了一次备份
    expect(await AutoBackupService.hasUnbackedChanges(), isTrue);
  });

  test('Drive 上的备份被删后，点立即备份会重新上传；没网时不当成被删', () async {
    final files = _FakeFiles();
    CloudBackupService.debugDriveApiOverride = _FakeDriveApi(files);
    CloudBackupService.uploadTimeout = const Duration(seconds: 5);
    messenger.setMockMethodCallHandler(
      _googleSignIn,
      (call) async => switch (call.method) {
        'signInSilently' => {'email': 'a@example.com', 'id': '1'},
        'getTokens' => {'accessToken': 't'},
        _ => null,
      },
    );
    CloudBackupService.debugResetGoogleSignIn();
    addTearDown(() {
      CloudBackupService.debugDriveApiOverride = null;
      CloudBackupService.debugResetGoogleSignIn();
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('cloud_gdrive_enabled', true);
    Future<BackupTargetOutcome> backup() async =>
        (await AutoBackupService.backupNow(repo, categoryRepo, fieldKey))
            .googleDrive;

    expect(await backup(), BackupTargetOutcome.success);
    expect(await backup(), BackupTargetOutcome.upToDate);

    files.getError = const SocketException('x');
    expect(await backup(), BackupTargetOutcome.upToDate);
    expect(files.uploads, 1);

    files.getError = null;
    files.trashed = true;
    expect(await backup(), BackupTargetOutcome.success);
    expect(files.uploads, 2);
  });

  group('Mac 上选的文件夹', () {
    const channel = MethodChannel('com.sen.password_vault/backup_storage');
    late List<MethodCall> calls;
    late bool saves;
    String? opened;

    setUp(() {
      calls = [];
      saves = true;
      opened = backupDir.path;
      AutoBackupService.debugIsMacOverride = true;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return switch (call.method) {
          'macSaveBackupDirectory' => saves,
          'macOpenBackupDirectory' => opened,
          _ => null,
        };
      });
    });

    tearDown(() {
      AutoBackupService.debugIsMacOverride = null;
      messenger.setMockMethodCallHandler(channel, null);
    });

    test('备份前先恢复授权', () async {
      final result =
          await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
      expect(result.local, BackupTargetOutcome.success);
      expect(calls.first.method, 'macOpenBackupDirectory');
      expect(calls.first.arguments, {'path': backupDir.path});
    });

    test('文件夹改名后跟着走', () async {
      final renamed = await backupDir.rename('${root.path}/renamed');
      opened = renamed.path;
      expect(await AutoBackupService.getBackupDirectory(), renamed.path);
      await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
      expect(renamed.listSync(), hasLength(1));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('auto_backup_directory'), renamed.path);
    });

    test('授权恢复不了时说明要重新选，配置留着', () async {
      expect(await AutoBackupService.backupDirectoryLost(), isFalse);
      opened = null;
      expect(await AutoBackupService.backupDirectoryLost(), isTrue);
      expect(await AutoBackupService.getBackupDirectory(), backupDir.path);
    });

    test('存不下授权时不改原来的目录；清掉时也清授权', () async {
      saves = false;
      expect(await AutoBackupService.setBackupDirectory('/x'), isFalse);
      expect(await AutoBackupService.getBackupDirectory(), backupDir.path);

      saves = true;
      expect(await AutoBackupService.setBackupDirectory(null), isTrue);
      expect(calls.last.method, 'macSaveBackupDirectory');
      expect(calls.last.arguments, {'path': null});
      expect(await AutoBackupService.getBackupDirectory(), isNull);
      expect(await AutoBackupService.backupDirectoryLost(), isFalse);
    });
  });

  test('备份失败后留下记录，再次成功后清除', () async {
    expect(await AutoBackupService.lastBackupFailed(), isFalse);

    // 用户选的目录已不存在
    await AutoBackupService.setBackupDirectory('${root.path}/gone');
    expect(
      (await AutoBackupService.backupNow(repo, categoryRepo, fieldKey)).ok,
      isFalse,
    );
    expect(await AutoBackupService.lastBackupFailed(), isTrue);

    await AutoBackupService.setBackupDirectory(backupDir.path);
    expect(
      (await AutoBackupService.backupNow(repo, categoryRepo, fieldKey)).ok,
      isTrue,
    );
    expect(await AutoBackupService.lastBackupFailed(), isFalse);
  });

  Future<void> addItem(String title) => repo.create(
        VaultItemModel(
          id: title,
          type: VaultItemType.secureNote,
          title: title,
          isFavorite: false,
          createdAt: 0,
          updatedAt: 0,
          useCount: 0,
        ),
        '{"notes":"x"}',
      );

  test('内容没变就不写新备份；改了内容或换了目录才写', () async {
    await addItem('a');
    final first =
        await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    expect(first.local, BackupTargetOutcome.success);
    expect(backupNames(), hasLength(1));

    final again =
        await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    expect(again.local, BackupTargetOutcome.upToDate);
    expect(again.upToDate, isTrue);
    expect(again.ok, isTrue);
    expect(backupNames(), hasLength(1), reason: '加密后的字节每次都不同，不能比文件');

    await addItem('b');
    final changed =
        await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    expect(changed.local, BackupTargetOutcome.success);
    expect(backupNames(), hasLength(2));

    // 换了目录：新目录里还没有备份，内容没变也要写
    final otherDir = await Directory('${root.path}/other').create();
    await AutoBackupService.setBackupDirectory(otherDir.path);
    final moved =
        await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    expect(moved.local, BackupTargetOutcome.success);
    expect(otherDir.listSync(), hasLength(1));
  });

  test('备份文件被删掉后，内容没变也补写一份', () async {
    await addItem('a');
    await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    expect(await AutoBackupService.localBackupMissing(), isFalse);

    // 用户清空了备份目录
    File('${backupDir.path}/${backupNames().single}').deleteSync();
    expect(await AutoBackupService.localBackupMissing(), isTrue);

    final result =
        await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    expect(result.local, BackupTargetOutcome.success);
    expect(backupNames(), hasLength(1));
    expect(await AutoBackupService.localBackupMissing(), isFalse);
  });

  test('只删了最新那份、旧的还在，也算丢失', () async {
    await addItem('a');
    await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    final older = backupNames().single;
    await addItem('b');
    await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    final newest = backupNames().firstWhere((n) => n != older);

    File('${backupDir.path}/$newest').deleteSync();

    expect(await AutoBackupService.localBackupMissing(), isTrue);
  });

  test('用户选的目录暂时不在（外接盘没插上）不算丢失，不会每次解锁都记一次失败', () async {
    await addItem('a');
    await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);

    await backupDir.rename('${root.path}/unplugged');

    expect(await AutoBackupService.localBackupMissing(), isFalse);
    final result =
        await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    expect(result.local, BackupTargetOutcome.upToDate);
    expect(await AutoBackupService.lastBackupFailed(), isFalse);
  });

  test('从没成功备份过时不算丢失；旧版本没记文件名时补写一份', () async {
    expect(await AutoBackupService.localBackupMissing(), isFalse);

    await addItem('a');
    await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('backup_local_last_file');

    expect(await AutoBackupService.localBackupMissing(), isTrue);
    final result =
        await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    expect(result.local, BackupTargetOutcome.success);
    expect(await AutoBackupService.localBackupMissing(), isFalse);
  });

  test('改主密码后（salt 变了）内容没变也写新备份', () async {
    await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('vault_salt', 'ZmVkY2JhOTg3NjU0MzIxMA==');

    final result =
        await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);

    expect(result.local, BackupTargetOutcome.success);
    expect(backupNames(), hasLength(2));
  });

  test('本地和云端分开记录：云端一直失败时本地只写一次，失败次数累加，标记留着', () async {
    messenger.setMockMethodCallHandler(_googleSignIn, (call) async => null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('cloud_gdrive_enabled', true);
    final before = DateTime.now();

    for (var i = 0; i < 3; i++) {
      AutoBackupService.scheduleBackup(repo, categoryRepo, fieldKey);
      await AutoBackupService.waitForIdle();
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }

    expect(backupNames(), hasLength(1), reason: '内容没变，本地不重复写');
    final status = await BackupStatusStore.read();
    expect(status.local.consecutiveFailures, 0);
    expect(status.local.lastSuccessAt!.isBefore(before), isFalse);
    expect(status.googleDrive.consecutiveFailures, 3);
    expect(status.googleDrive.lastSuccessAt, isNull);
    expect(await AutoBackupService.lastBackupFailed(), isTrue);
    expect(await AutoBackupService.hasUnbackedChanges(), isTrue,
        reason: '云端还没备份上，解锁后要再试');

    // 关掉云备份后不再算失败
    await CloudBackupService.setGDriveEnabled(false);
    expect((await BackupStatusStore.read()).googleDrive.consecutiveFailures, 0);
    expect(await AutoBackupService.lastBackupFailed(), isFalse);
  });

  test('状态变化时通知刷新', () async {
    final before = BackupStatusStore.revision.value;
    await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    expect(BackupStatusStore.revision.value, greaterThan(before));
  });

  test('启动清理删除缓存里的明文 CSV / JSON 导出和备份副本，不碰别的文件', () async {
    final shareCache = await Directory('${cacheDir.path}/share_plus').create();
    final residue = [
      File('${cacheDir.path}/passwords_export_1.csv'),
      File('${shareCache.path}/passwords_export_1.csv'),
      File('${cacheDir.path}/passwords_export_2.json'),
      File('${shareCache.path}/passwords_export_2.json'),
      File('${cacheDir.path}/password_vault_backup_x_1.pvbak'),
      File('${shareCache.path}/password_vault_backup_x_1.pvbak'),
      File('${cacheDir.path}/cloud_1_pv_auto_x.pvbak'),
    ];
    for (final file in residue) {
      await file.writeAsString('x');
    }
    final unrelated = [
      File('${cacheDir.path}/image.png'),
      File('${cacheDir.path}/other.json'),
    ];
    for (final file in unrelated) {
      await file.writeAsString('x');
    }

    await AutoBackupService.cleanupStaleTempFiles();

    for (final file in residue) {
      expect(await file.exists(), isFalse, reason: file.path);
    }
    for (final file in unrelated) {
      expect(await file.exists(), isTrue, reason: file.path);
    }
  });

  test('启动时清掉文件选择器留下的副本', () async {
    final picker = _ClearOnlyPicker();
    FilePicker.platform = picker;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    await AutoBackupService.cleanupStaleTempFiles();

    expect(picker.cleared, 1);
  });

  test('启动清理在拿不到缓存目录时不抛异常', () async {
    messenger.setMockMethodCallHandler(_pathProvider, null);

    await expectLater(AutoBackupService.cleanupStaleTempFiles(), completes);
  });
  group('probeWritable（B12）', () {
    test('能写的目录返回 true，不留下试写文件', () async {
      final dir = Directory.systemTemp.createTempSync('probe_ok');
      addTearDown(() => dir.deleteSync(recursive: true));

      expect(await AutoBackupService.probeWritable(dir.path), isTrue);
      expect(dir.listSync(), isEmpty);
    });

    test('写不进去的位置返回 false', () async {
      final dir = Directory.systemTemp.createTempSync('probe_bad');
      addTearDown(() => dir.deleteSync(recursive: true));
      // 同名的是文件，不是目录：建不了目录也写不进去
      final file = File('${dir.path}/not_a_dir')..writeAsStringSync('x');

      expect(await AutoBackupService.probeWritable(file.path), isFalse);
    });
  });
}
