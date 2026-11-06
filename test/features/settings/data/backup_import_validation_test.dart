import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
