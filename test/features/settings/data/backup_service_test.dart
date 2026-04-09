import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/crypto/key_derivation.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/settings/data/backup_service.dart';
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

      final backupJson = await BackupService.generateBackupJson(
        sourceRepo,
        exportKeys.fieldKey,
      );
      await sourceDb.close();

      final restoreDb = AppDatabase(NativeDatabase.memory());
      final restoreRepo = VaultRepository(
        db: restoreDb,
        fieldKey: Uint8List.fromList(List<int>.filled(32, 7)),
      );

      final result = await BackupService.import(
        backupJson,
        password,
        restoreRepo,
      );

      final restoredRows = await restoreDb.getAllVaultItems();

      expect(result.imported, 1);
      expect(result.errors, isEmpty);
      expect(restoredRows, hasLength(1));
      expect(restoredRows.single.createdAt, createdAt);
      expect(restoredRows.single.updatedAt, updatedAt);
      expect(restoredRows.single.lastUsedAt, lastUsedAt);
      expect(restoredRows.single.useCount, useCount);
      expect(restoredRows.single.id, isNot('source-id'));

      await restoreDb.close();
    });
  });
}
