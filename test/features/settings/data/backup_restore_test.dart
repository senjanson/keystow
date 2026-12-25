import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/crypto/field_encryptor.dart';
import 'package:password_vault/core/crypto/key_derivation.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/domain/category_model.dart';
import 'package:password_vault/features/settings/data/backup_service.dart';
import 'package:password_vault/features/settings/data/bitwarden_importer.dart';
import 'package:password_vault/features/settings/data/vault_id.dart';
import 'package:password_vault/features/sync/data/sync_pause.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

const _salt = 'MDEyMzQ1Njc4OWFiY2RlZg==';
const _password = 'correct horse battery staple';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late VaultRepository repo;
  late CategoryRepository categoryRepo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'vault_salt': _salt});
    final keys = await KeyDerivationService.deriveKeys(
      password: _password,
      saltBase64: _salt,
    );
    db = AppDatabase(NativeDatabase.memory());
    repo = VaultRepository(db: db, fieldKey: keys.fieldKey);
    categoryRepo = CategoryRepository(db: db);
  });

  tearDown(() => db.close());

  Uint8List zipOf(Map<String, dynamic> header) {
    final bytes = utf8.encode(jsonEncode(header));
    final archive = Archive()
      ..addFile(ArchiveFile('data.json', bytes.length, bytes));
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  Map<String, dynamic> headerOf(Uint8List backup) {
    final entry = ZipDecoder().decodeBytes(backup).findFile('data.json')!;
    return jsonDecode(utf8.decode(entry.content as List<int>))
        as Map<String, dynamic>;
  }

  Matcher kind(VaultErrorKind k) => throwsA(
        isA<VaultOperationException>().having((e) => e.kind, 'kind', k),
      );

  Future<void> createLogin(
    String id, {
    String password = 'pw',
    String? categoryId,
    String? title,
  }) =>
      repo.create(
        VaultItemModel(
          id: id,
          categoryId: categoryId,
          type: VaultItemType.login,
          title: title ?? id,
          isFavorite: false,
          createdAt: 1,
          updatedAt: 1,
          useCount: 0,
        ),
        jsonEncode(LoginData(password: password).toJson()),
        preserveMetadata: true,
      );

  /// 改动解密后的 payload，重新加密打包。
  Future<Uint8List> editBackup(
    Uint8List backup,
    void Function(Map<String, dynamic> payload) edit,
  ) async {
    final header = headerOf(backup);
    final payload = jsonDecode(
      await FieldEncryptor.decrypt(
        header['encryptedPayload'] as String,
        repo.fieldKey,
      ),
    ) as Map<String, dynamic>;
    edit(payload);
    header['encryptedPayload'] =
        await FieldEncryptor.encrypt(jsonEncode(payload), repo.fieldKey);
    return zipOf(header);
  }

  group('失败提示分三种', () {
    test('密码错时报“密码错误”，可以直接用对的密码重试', () async {
      await createLogin('a');
      final backup = await BackupService.generateBackupBytes(
          repo, categoryRepo, repo.fieldKey);

      await expectLater(
        BackupService.decrypt(backup, 'wrong password'),
        kind(VaultErrorKind.backupWrongPassword),
      );
      final ok = await BackupService.decrypt(backup, _password);
      expect(ok.itemCount, 1);
    });

    test('版本号比 App 支持的高时报“版本更新”，不报损坏', () async {
      final backup = await BackupService.generateBackupBytes(
          repo, categoryRepo, repo.fieldKey);
      final header = headerOf(backup)
        ..['version'] = kMaxSupportedBackupVersion + 1;

      expect(
        () => BackupService.readHeader(zipOf(header)),
        throwsA(isA<VaultOperationException>()
            .having((e) => e.kind, 'kind', VaultErrorKind.backupNewerVersion)),
      );
      await expectLater(
        BackupService.import(zipOf(header), _password, repo, categoryRepo),
        kind(VaultErrorKind.backupNewerVersion),
      );

      final legacy = Uint8List.fromList(utf8.encode(jsonEncode({
        'version': 9,
        'pbkdf2SaltBase64': _salt,
        'encryptedPayload': 'abc',
      })));
      expect(
        () => BackupService.readHeader(legacy),
        throwsA(isA<VaultOperationException>()
            .having((e) => e.kind, 'kind', VaultErrorKind.backupNewerVersion)),
      );
    });

    test('文件损坏时报“损坏”', () async {
      expect(
        () => BackupService.readHeader(Uint8List.fromList([0x50, 0x4B, 1, 2])),
        throwsA(isA<VaultOperationException>()
            .having((e) => e.kind, 'kind', VaultErrorKind.backupCorrupted)),
      );
      // 密文不是合法的 base64：不是密码的问题
      await expectLater(
        BackupService.decrypt(
          zipOf({
            'version': 3,
            'pbkdf2SaltBase64': _salt,
            'encryptedPayload': '%%%',
          }),
          _password,
        ),
        kind(VaultErrorKind.backupCorrupted),
      );
    });
  });

  test('不用密码就能读到备份时间和库 ID；解开后知道条数', () async {
    await createLogin('a');
    await createLogin('b');
    final before = DateTime.now().subtract(const Duration(seconds: 1));
    final backup = await BackupService.generateBackupBytes(
        repo, categoryRepo, repo.fieldKey);

    final header = BackupService.readHeader(backup);
    expect(header.version, 3);
    expect(header.createdAt!.isAfter(before), isTrue);
    expect(header.vaultId, await db.getSetting(vaultIdSettingKey));

    final decrypted = await BackupService.decrypt(backup, _password);
    expect(decrypted.itemCount, 2);
    expect(decrypted.trashCount, 0);
  });

  test('没有库 ID 和创建时间的旧备份照样能导入', () async {
    await createLogin('a');
    final backup = await BackupService.generateBackupBytes(
        repo, categoryRepo, repo.fieldKey);
    final header = headerOf(backup)
      ..remove('vaultId')
      ..remove('createdAt');

    final parsed = BackupService.readHeader(zipOf(header));
    expect(parsed.vaultId, isNull);
    expect(parsed.createdAt, isNull);

    final otherDb = AppDatabase(NativeDatabase.memory());
    addTearDown(otherDb.close);
    final result = await BackupService.import(
      zipOf(header),
      _password,
      VaultRepository(db: otherDb, fieldKey: repo.fieldKey),
      CategoryRepository(db: otherDb),
    );
    expect(result.imported, 1);
  });

  test('结果里列出失败条目的标题', () async {
    await createLogin('good');
    await createLogin('bad', title: 'Broken entry');
    final backup = await editBackup(
      await BackupService.generateBackupBytes(
          repo, categoryRepo, repo.fieldKey),
      (payload) {
        for (final item in payload['items'] as List<dynamic>) {
          if ((item as Map<String, dynamic>)['id'] == 'bad') item['type'] = 99;
        }
      },
    );

    final otherDb = AppDatabase(NativeDatabase.memory());
    addTearDown(otherDb.close);
    final result = await BackupService.import(
      backup,
      _password,
      VaultRepository(db: otherDb, fieldKey: repo.fieldKey),
      CategoryRepository(db: otherDb),
    );

    expect(result.imported, 1);
    expect(result.failedTitles, ['Broken entry']);
  });

  test('图标文件名非法的条目照常导入、换成默认图标，不算失败', () async {
    await createLogin('a');
    final backup = await editBackup(
      await BackupService.generateBackupBytes(
          repo, categoryRepo, repo.fieldKey),
      (payload) {
        final item =
            (payload['items'] as List<dynamic>).single as Map<String, dynamic>;
        item['iconType'] = VaultIconType.custom.dbValue;
        item['iconValue'] = '../../evil.png';
      },
    );

    final otherDb = AppDatabase(NativeDatabase.memory());
    addTearDown(otherDb.close);
    final otherRepo = VaultRepository(db: otherDb, fieldKey: repo.fieldKey);
    final result = await BackupService.import(
      backup,
      _password,
      otherRepo,
      CategoryRepository(db: otherDb),
    );

    expect(result.imported, 1);
    expect(result.errors, isEmpty);
    expect(result.failedTitles, isEmpty);
    final item = (await otherRepo.getAll()).single;
    expect(item.iconType, VaultIconType.auto);
    expect(item.iconValue, isNull);
  });

  group('覆盖恢复（BackupImportMode.overwrite）', () {
    test('备份里有的条目和分类回到备份时的内容，当前库独有的保留', () async {
      final work = await categoryRepo.create(const CategoryModel(
        id: '',
        name: 'Work',
        icon: 'folder',
        colorValue: 0xFF000000,
        sortOrder: 0,
      ));
      await createLogin('shared', password: 'old-secret', categoryId: work.id);
      await createLogin('kept', password: 'kept-secret');
      final backup = await BackupService.generateBackupBytes(
        repo,
        categoryRepo,
        repo.fieldKey,
      );

      // 备份之后又改了：条目密码、标题、分类名都变了，还新加了一条
      final edited = (await repo.getDetail('shared'))!;
      await repo.update(
        edited.item.copyWith(title: 'renamed'),
        jsonEncode(const LoginData(password: 'new-secret').toJson()),
      );
      await categoryRepo.update(work.copyWith(name: 'Renamed'));
      await createLogin('only-now', password: 'x');

      final result = await BackupService.import(
        backup,
        _password,
        repo,
        categoryRepo,
        mode: BackupImportMode.overwrite,
      );

      // 旧内容先不推给其他设备，等用户选
      expect(await isSyncPaused(db), isTrue);

      expect(result.replaced, 2);
      expect(result.imported, 0);
      expect(result.skipped, 0);
      expect(result.errors, isEmpty);

      final restored = (await repo.getDetail('shared'))!;
      expect(restored.item.title, 'shared');
      expect(restored.loginData!.password, 'old-secret');
      expect(restored.item.categoryId, work.id);
      expect((await categoryRepo.getAll()).single.name, 'Work');

      final ids = (await repo.getAll()).map((m) => m.id).toSet();
      expect(ids, {'shared', 'kept', 'only-now'});
    });

    test('合并模式下同 id 的条目保持当前内容', () async {
      await createLogin('shared', password: 'old-secret');
      final backup = await BackupService.generateBackupBytes(
        repo,
        categoryRepo,
        repo.fieldKey,
      );
      final edited = (await repo.getDetail('shared'))!;
      await repo.update(
        edited.item,
        jsonEncode(const LoginData(password: 'new-secret').toJson()),
      );

      final result = await BackupService.import(
        backup,
        _password,
        repo,
        categoryRepo,
        mode: BackupImportMode.merge,
      );

      expect(await isSyncPaused(db), isFalse);
      expect(result.skipped, 1);
      expect(result.replaced, 0);
      expect(
          (await repo.getDetail('shared'))!.loginData!.password, 'new-secret');
    });

    test('覆盖恢复后废纸篓里的条目重新计时，不会马上被清理', () async {
      await createLogin('trashed');
      await repo.delete('trashed');
      final backup = await BackupService.generateBackupBytes(
        repo,
        categoryRepo,
        repo.fieldKey,
      );
      final decrypted = await BackupService.decrypt(backup, _password);
      expect(decrypted.trashCount, 1);

      final before = DateTime.now().millisecondsSinceEpoch;
      final result = await BackupService.importDecrypted(
        decrypted,
        repo,
        categoryRepo,
        mode: BackupImportMode.overwrite,
      );

      expect(result.replaced, 1);
      final row = (await repo.getAllDetails(includeTrash: true)).single.item;
      expect(row.deletedAt, greaterThanOrEqualTo(before));
    });
  });
}
