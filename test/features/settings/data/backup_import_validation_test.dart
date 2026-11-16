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

  Uint8List zipOf(String dataJson) {
    final bytes = utf8.encode(dataJson);
    final archive = Archive()
      ..addFile(ArchiveFile('data.json', bytes.length, bytes));
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  Matcher isCorrupted() => isA<VaultOperationException>()
      .having((e) => e.kind, 'kind', VaultErrorKind.backupCorrupted);

  group('选到不是备份的文件时报“文件损坏”，不把类型错误显示给用户', () {
    final badHeaders = {
      'version 是字符串': '{"version":"1.0.0"}',
      'salt 不是字符串':
          '{"version":3,"pbkdf2SaltBase64":5,"encryptedPayload":"abc"}',
      'payload 不是字符串':
          '{"version":3,"pbkdf2SaltBase64":"$_salt","encryptedPayload":5}',
      'salt 不是 base64':
          '{"version":3,"pbkdf2SaltBase64":"!!!","encryptedPayload":"abc"}',
    };

    badHeaders.forEach((name, json) {
      test('zip：$name', () async {
        await expectLater(
          BackupService.import(zipOf(json), _password, repo, categoryRepo),
          throwsA(isCorrupted()),
        );
      });

      test('旧版 JSON：$name', () async {
        final legacy = json.replaceFirst('"version":3', '"version":1');
        await expectLater(
          BackupService.import(
            Uint8List.fromList(utf8.encode(legacy)),
            _password,
            repo,
            categoryRepo,
          ),
          throwsA(isCorrupted()),
        );
      });
    });
  });

  test('条目类型不认识时跳过并记错误，不写进数据库，列表还能读', () async {
    for (final id in ['good', 'bad']) {
      await repo.create(
        VaultItemModel(
          id: id,
          type: VaultItemType.login,
          title: id,
          isFavorite: false,
          createdAt: 1,
          updatedAt: 1,
          useCount: 0,
        ),
        jsonEncode(const LoginData(password: 'pw').toJson()),
      );
    }
    final backup = await BackupService.generateBackupBytes(
      repo,
      categoryRepo,
      repo.fieldKey,
    );

    // 模拟别的工具或更新版本写的备份：把其中一条的类型改成不认识的值
    final entry = ZipDecoder().decodeBytes(backup).findFile('data.json')!;
    final header = jsonDecode(utf8.decode(entry.content as List<int>))
        as Map<String, dynamic>;
    final payload = jsonDecode(
      await FieldEncryptor.decrypt(
        header['encryptedPayload'] as String,
        repo.fieldKey,
      ),
    ) as Map<String, dynamic>;
    for (final item in payload['items'] as List<dynamic>) {
      if ((item as Map<String, dynamic>)['id'] == 'bad') item['type'] = 99;
    }
    header['encryptedPayload'] =
        await FieldEncryptor.encrypt(jsonEncode(payload), repo.fieldKey);

    final otherDb = AppDatabase(NativeDatabase.memory());
    addTearDown(otherDb.close);
    final otherRepo = VaultRepository(db: otherDb, fieldKey: repo.fieldKey);
    final result = await BackupService.import(
      zipOf(jsonEncode(header)),
      _password,
      otherRepo,
      CategoryRepository(db: otherDb),
    );

    expect(result.imported, 1);
    expect(result.errors, hasLength(1));
    expect((await otherRepo.getAll()).map((m) => m.id), ['good']);
  });

  /// 生成一份备份，[edit] 可以改动解密后的 payload，再导入到一个空库。
  Future<(ImportResult, VaultRepository)> importEdited(
    void Function(List<dynamic> items) edit,
  ) async {
    final backup = await BackupService.generateBackupBytes(
      repo,
      categoryRepo,
      repo.fieldKey,
    );
    final entry = ZipDecoder().decodeBytes(backup).findFile('data.json')!;
    final header = jsonDecode(utf8.decode(entry.content as List<int>))
        as Map<String, dynamic>;
    final payload = jsonDecode(
      await FieldEncryptor.decrypt(
        header['encryptedPayload'] as String,
        repo.fieldKey,
      ),
    ) as Map<String, dynamic>;
    edit(payload['items'] as List<dynamic>);
    header['encryptedPayload'] =
        await FieldEncryptor.encrypt(jsonEncode(payload), repo.fieldKey);

    final otherDb = AppDatabase(NativeDatabase.memory());
    addTearDown(otherDb.close);
    final otherRepo = VaultRepository(db: otherDb, fieldKey: repo.fieldKey);
    final result = await BackupService.import(
      zipOf(jsonEncode(header)),
      _password,
      otherRepo,
      CategoryRepository(db: otherDb),
    );
    return (result, otherRepo);
  }

  Future<void> createLogin(String id) => repo.create(
        VaultItemModel(
          id: id,
          type: VaultItemType.login,
          title: id,
          isFavorite: false,
          createdAt: 1,
          updatedAt: 1,
          useCount: 0,
        ),
        jsonEncode(const LoginData(password: 'pw').toJson()),
      );

  test('内容解析不了的条目跳过并记错误，之后还能生成备份', () async {
    await createLogin('good');
    await createLogin('bad');

    final (result, otherRepo) = await importEdited((items) {
      for (final item in items) {
        if ((item as Map<String, dynamic>)['id'] == 'bad') {
          item['plainJson'] = '["not", "an", "object"]';
        }
      }
    });

    expect(result.imported, 1);
    expect(result.errors, hasLength(1));
    expect((await otherRepo.getAll()).map((m) => m.id), ['good']);
    // 写进去的话，这里解析全部条目时会抛异常
    await BackupService.generateBackupBytes(
      otherRepo,
      CategoryRepository(db: otherRepo.db),
      otherRepo.fieldKey,
    );
  });

  test('导入的废纸篓条目从导入时重新计 30 天，不会下次解锁就被清掉', () async {
    await createLogin('kept');
    await createLogin('trashed');
    final longAgo = DateTime.now()
        .subtract(const Duration(days: 90))
        .millisecondsSinceEpoch;

    final before = DateTime.now().millisecondsSinceEpoch;
    final (result, otherRepo) = await importEdited((items) {
      for (final item in items) {
        if ((item as Map<String, dynamic>)['id'] == 'trashed') {
          item['deletedAt'] = longAgo;
        }
      }
    });
    expect(result.imported, 2);

    expect(await otherRepo.purgeExpiredTrash(), 0);
    final rows = await otherRepo.db.getAllVaultItemsIncludingTrash();
    final trashed = rows.singleWhere((r) => r.id == 'trashed');
    expect(trashed.deletedAt, greaterThanOrEqualTo(before));
    expect(rows.singleWhere((r) => r.id == 'kept').deletedAt, isNull);
  });

  test('追加导入时“跳过”只算条目，不把分类算进去', () async {
    await categoryRepo.create(
      const CategoryModel(
        id: 'cat',
        name: 'Work',
        sortOrder: 0,
      ),
    );
    await repo.create(
      const VaultItemModel(
        id: 'item',
        type: VaultItemType.login,
        title: 'GitHub',
        isFavorite: false,
        createdAt: 1,
        updatedAt: 1,
        useCount: 0,
      ),
      jsonEncode(const LoginData(password: 'pw').toJson()),
    );
    final backup = await BackupService.generateBackupBytes(
      repo,
      categoryRepo,
      repo.fieldKey,
    );

    final result = await BackupService.import(
      backup,
      _password,
      repo,
      categoryRepo,
      mode: BackupImportMode.merge,
    );

    expect(result.imported, 0);
    expect(result.skipped, 1);
  });
}
