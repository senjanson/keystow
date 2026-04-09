import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Categories, VaultItems, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      // 写入验证块：用来验证主密码是否正确
      // 实际验证值由 SessionManager 在首次设置主密码时写入
    },
  );

  // ── Categories ──────────────────────────────────────────────────

  Future<List<Category>> getAllCategories() =>
      (select(categories)..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).get();

  Stream<List<Category>> watchAllCategories() =>
      (select(categories)..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).watch();

  Future<int> insertCategory(CategoriesCompanion entry) =>
      into(categories).insert(entry);

  Future<bool> updateCategory(CategoriesCompanion entry) =>
      update(categories).replace(entry);

  Future<int> deleteCategory(String id) =>
      (delete(categories)..where((t) => t.id.equals(id))).go();

  // ── VaultItems ───────────────────────────────────────────────────

  Future<List<VaultItem>> getAllVaultItems() =>
      (select(vaultItems)..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])).get();

  Stream<List<VaultItem>> watchAllVaultItems() =>
      (select(vaultItems)..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])).watch();

  Stream<List<VaultItem>> watchFavoriteItems() =>
      (select(vaultItems)
            ..where((t) => t.isFavorite.equals(1))
            ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
          .watch();

  Stream<List<VaultItem>> watchItemsByCategory(String categoryId) =>
      (select(vaultItems)
            ..where((t) => t.categoryId.equals(categoryId))
            ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
          .watch();

  /// 在 title 和 subtitle 中搜索（简单 LIKE 搜索）
  Future<List<VaultItem>> searchItems(String query) {
    final pattern = '%$query%';
    return (select(vaultItems)
          ..where(
            (t) => t.title.like(pattern) | t.subtitle.like(pattern),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
  }

  Future<int> insertVaultItem(VaultItemsCompanion entry) =>
      into(vaultItems).insert(entry);

  Future<bool> updateVaultItem(VaultItemsCompanion entry) =>
      update(vaultItems).replace(entry);

  Future<int> deleteVaultItem(String id) =>
      (delete(vaultItems)..where((t) => t.id.equals(id))).go();

  Future<void> incrementUseCount(String id) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await (update(vaultItems)..where((t) => t.id.equals(id))).write(
      VaultItemsCompanion(
        lastUsedAt: Value(now),
        useCount: const Value.absent(), // 通过原始 SQL 递增
      ),
    );
    await customStatement(
      'UPDATE vault_items SET use_count = use_count + 1 WHERE id = ?',
      [id],
    );
  }

  // ── Integrity Check ──────────────────────────────────────────────

  /// 运行 PRAGMA integrity_check，返回 true 表示数据库完整
  Future<bool> integrityCheck() async {
    final result = await customSelect('PRAGMA integrity_check').get();
    if (result.isEmpty) return false;
    final value = result.first.data['integrity_check'];
    return value == 'ok';
  }

  // ── AppSettings ───────────────────────────────────────────────────

  Future<String?> getSetting(String key) async {
    final row = await (select(appSettings)
          ..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> setSetting(String key, String value) async {
    await into(appSettings).insertOnConflictUpdate(
      AppSettingsCompanion(key: Value(key), value: Value(value)),
    );
  }
}

/// 用 SQLCipher 打开加密数据库
///
/// [dbKey] 来自 KeyDerivationService.deriveKeys() 的 32 bytes dbKey（hex 格式传入）
Future<AppDatabase> openEncryptedDatabase(String dbKeyHex) async {
  final dir = await getApplicationSupportDirectory();
  final dbPath = p.join(dir.path, 'vault.db');

  return AppDatabase(
    NativeDatabase.createInBackground(
      File(dbPath),
      setup: (db) {
        // 使用 PRAGMA key 解锁 SQLCipher 数据库
        db.execute("PRAGMA key = \"x'$dbKeyHex'\";");
        db.execute('PRAGMA cipher_page_size = 4096;');
        db.execute('PRAGMA kdf_iter = 256000;');
        db.execute('PRAGMA cipher_hmac_algorithm = HMAC_SHA512;');
        db.execute('PRAGMA cipher_kdf_algorithm = PBKDF2_HMAC_SHA512;');
      },
    ),
  );
}
