import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/settings/data/auto_backup_service.dart';
import 'package:password_vault/features/settings/data/cloud_backup_service.dart';
import 'package:password_vault/features/settings/data/vault_id.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
    messenger.setMockMethodCallHandler(_pathProvider, null);
    messenger.setMockMethodCallHandler(_googleSignIn, null);
    await db.close();
    await root.delete(recursive: true);
  });

  test('文件名用 UTC 时间：往西跨时区后新备份不会排在旧备份前面被轮转删掉', () async {
    final before = DateTime.now().toUtc();

    expect(await AutoBackupService.backupNow(repo, categoryRepo, fieldKey),
        isTrue);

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

    final ok = await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    expect(ok, isTrue);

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

    final ok = await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    await AutoBackupService.waitForIdle().timeout(const Duration(seconds: 2));

    expect(ok, isFalse);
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

  test('备份失败后留下记录，再次成功后清除', () async {
    expect(await AutoBackupService.lastBackupFailed(), isFalse);

    // 用户选的目录已不存在
    await AutoBackupService.setBackupDirectory('${root.path}/gone');
    expect(
      await AutoBackupService.backupNow(repo, categoryRepo, fieldKey),
      isFalse,
    );
    expect(await AutoBackupService.lastBackupFailed(), isTrue);

    await AutoBackupService.setBackupDirectory(backupDir.path);
    expect(
      await AutoBackupService.backupNow(repo, categoryRepo, fieldKey),
      isTrue,
    );
    expect(await AutoBackupService.lastBackupFailed(), isFalse);
  });

  test('启动清理删除缓存里的明文 CSV 和备份副本，不碰别的文件', () async {
    final shareCache = await Directory('${cacheDir.path}/share_plus').create();
    final residue = [
      File('${cacheDir.path}/passwords_export_1.csv'),
      File('${shareCache.path}/passwords_export_1.csv'),
      File('${cacheDir.path}/password_vault_backup_x_1.pvbak'),
      File('${shareCache.path}/password_vault_backup_x_1.pvbak'),
      File('${cacheDir.path}/cloud_1_pv_auto_x.pvbak'),
    ];
    for (final file in residue) {
      await file.writeAsString('x');
    }
    final unrelated = File('${cacheDir.path}/image.png');
    await unrelated.writeAsString('x');

    await AutoBackupService.cleanupStaleTempFiles();

    for (final file in residue) {
      expect(await file.exists(), isFalse, reason: file.path);
    }
    expect(await unrelated.exists(), isTrue);
  });

  test('启动清理在拿不到缓存目录时不抛异常', () async {
    messenger.setMockMethodCallHandler(_pathProvider, null);

    await expectLater(AutoBackupService.cleanupStaleTempFiles(), completes);
  });
}
