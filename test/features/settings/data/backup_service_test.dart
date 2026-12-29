import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/crypto/field_encryptor.dart';
import 'package:password_vault/core/crypto/key_derivation.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/settings/data/backup_service.dart';
import 'package:password_vault/features/settings/data/bitwarden_importer.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BackupService.import', () {
    test('保留导入条目的时间戳和使用统计', () async {
      const password = 'correct horse battery staple';
      const salt = 'MDEyMzQ1Njc4OWFiY2RlZg==';
      const createdAt = 1710000000000;
      const updatedAt = 1710000001234;
      const lastUsedAt = 1710000005678;
      const useCount = 9;

      SharedPreferences.setMockInitialValues({'vault_salt': salt});
      final exportKeys = await KeyDerivationService.deriveKeys(
        password: password,
        saltBase64: salt,
      );

      final sourceDb = AppDatabase(NativeDatabase.memory());
      final sourceRepo = VaultRepository(
        db: sourceDb,
        fieldKey: exportKeys.fieldKey,
      );
      final sourceCategoryRepo = CategoryRepository(db: sourceDb);

      await sourceRepo.create(
        const VaultItemModel(
          id: 'source-id',
          categoryId: null,
          type: VaultItemType.login,
          title: 'GitHub',
          subtitle: 'octocat',
          isFavorite: true,
          createdAt: createdAt,
          updatedAt: updatedAt,
          lastUsedAt: lastUsedAt,
          useCount: useCount,
        ),
        jsonEncode({
          'urls': ['https://github.com'],
          'username': 'octocat',
          'password': 'secret',
        }),
        preserveMetadata: true,
      );

      final backupBytes = await BackupService.generateBackupBytes(
        sourceRepo,
        sourceCategoryRepo,
        exportKeys.fieldKey,
      );
      await sourceDb.close();

      final restoreDb = AppDatabase(NativeDatabase.memory());
      final restoreRepo = VaultRepository(
        db: restoreDb,
        fieldKey: Uint8List.fromList(List<int>.filled(32, 7)),
      );
      final restoreCategoryRepo = CategoryRepository(db: restoreDb);

      final result = await BackupService.import(
        backupBytes,
        password,
        restoreRepo,
        restoreCategoryRepo,
      );

      final restoredRows = await restoreDb.getAllVaultItems();

      expect(result.imported, 1);
      expect(result.errors, isEmpty);
      expect(restoredRows, hasLength(1));
      expect(restoredRows.single.createdAt, createdAt);
      expect(restoredRows.single.updatedAt, updatedAt);
      expect(restoredRows.single.lastUsedAt, lastUsedAt);
      expect(restoredRows.single.useCount, useCount);
      // 新版本保留原 id，支持幂等重复导入
      expect(restoredRows.single.id, 'source-id');

      // 再次导入同一份备份（merge 模式）：已有 id 应被跳过，支持幂等重复导入
      final duplicateResult = await BackupService.import(
        backupBytes,
        password,
        restoreRepo,
        restoreCategoryRepo,
        mode: BackupImportMode.merge,
      );
      expect(duplicateResult.imported, 0);
      expect(duplicateResult.skipped, 1);
      expect(duplicateResult.skippedInTrash, 0);
      expect(await restoreDb.getAllVaultItems(), hasLength(1));

      // 跳过的那条在废纸篓里，要能告诉用户
      await restoreRepo.delete('source-id');
      final trashed = await BackupService.import(
        backupBytes,
        password,
        restoreRepo,
        restoreCategoryRepo,
        mode: BackupImportMode.merge,
      );
      expect((trashed.skipped, trashed.skippedInTrash), (1, 1));

      await restoreDb.close();
    });

    test('遇到非法自定义图标文件名时降级为自动图标', () async {
      const password = 'correct horse battery staple';
      const salt = 'MDEyMzQ1Njc4OWFiY2RlZg==';

      final exportKeys = await KeyDerivationService.deriveKeys(
        password: password,
        saltBase64: salt,
      );
      final encryptedPayload = await FieldEncryptor.encrypt(
        jsonEncode({
          'items': [
            {
              'id': 'item-with-bad-icon',
              'categoryId': null,
              'type': VaultItemType.login.dbValue,
              'title': 'Bad Icon',
              'subtitle': 'octocat',
              'isFavorite': false,
              'createdAt': 1,
              'updatedAt': 1,
              'lastUsedAt': null,
              'useCount': 0,
              'deletedAt': null,
              'iconType': VaultIconType.custom.dbValue,
              'iconValue': '../escape.png',
              'plainJson': jsonEncode({
                'urls': ['https://example.com'],
                'username': 'octocat',
                'password': 'secret',
              }),
            },
          ],
          'categories': const [],
        }),
        exportKeys.fieldKey,
      );

      final dataJson = jsonEncode({
        'version': 3,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
        'pbkdf2SaltBase64': salt,
        'encryptedPayload': encryptedPayload,
      });
      final archive = Archive()
        ..addFile(
          ArchiveFile('data.json', dataJson.length, utf8.encode(dataJson)),
        );
      final backupBytes = Uint8List.fromList(ZipEncoder().encode(archive));

      final restoreDb = AppDatabase(NativeDatabase.memory());
      final restoreRepo = VaultRepository(
        db: restoreDb,
        fieldKey: Uint8List.fromList(List<int>.filled(32, 9)),
      );
      final restoreCategoryRepo = CategoryRepository(db: restoreDb);

      final result = await BackupService.import(
        backupBytes,
        password,
        restoreRepo,
        restoreCategoryRepo,
      );
      final restored = await restoreDb.getAllVaultItems();

      // 条目照常导入，只是换成默认图标：不能既算新增又算失败
      expect(result.imported, 1);
      expect(result.errors, isEmpty);
      expect(restored.single.iconType, VaultIconType.auto.dbValue);
      expect(restored.single.iconValue, isNull);

      await restoreDb.close();
    });
  });
}
