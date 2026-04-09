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
    onUpgrade: (m, from, to) async {
      // 后续 schema 升级统一在这里按版本追加迁移步骤，
      // 避免发布后因缺少 onUpgrade 导致数据库无法平滑升级。
      if (from < 1) {
        await m.createAll();
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON;');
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

  /// 在 title 和 subtitle 中搜索（支持 LIKE 通配符转义）
  Future<List<VaultItem>> searchItems(String query) {
    // 转义 LIKE 特殊字符，防止 % 和 _ 被误当作通配符
    final escaped = query
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
    final pattern = '%$escaped%';
    return customSelect(
      r"SELECT * FROM vault_items WHERE (title LIKE ? ESCAPE '\' OR subtitle LIKE ? ESCAPE '\') ORDER BY updated_at DESC",
      variables: [Variable.withString(pattern), Variable.withString(pattern)],
      readsFrom: {vaultItems},
    ).map((row) {
      return VaultItem(
        id: row.data['id'] as String,
        categoryId: row.data['category_id'] as String?,
        type: row.data['type'] as int,
        title: row.data['title'] as String,
        subtitle: row.data['subtitle'] as String?,
        isFavorite: row.data['is_favorite'] as int,
        encryptedData: row.data['encrypted_data'] as String,
        createdAt: row.data['created_at'] as int,
        updatedAt: row.data['updated_at'] as int,
        lastUsedAt: row.data['last_used_at'] as int?,
        useCount: row.data['use_count'] as int,
        sortOrder: row.data['sort_order'] as int,
      );
    }).get();
  }

  Future<int> insertVaultItem(VaultItemsCompanion entry) =>
      into(vaultItems).insert(entry);

  Future<bool> updateVaultItem(VaultItemsCompanion entry) =>
      update(vaultItems).replace(entry);

  Future<int> deleteVaultItem(String id) =>
      (delete(vaultItems)..where((t) => t.id.equals(id))).go();

  Future<int> reEncryptVaultItem(String id, String newEncryptedData) =>
      (update(vaultItems)..where((t) => t.id.equals(id)))
          .write(VaultItemsCompanion(encryptedData: Value(newEncryptedData)));

  Future<void> incrementUseCount(String id) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await customStatement(
      'UPDATE vault_items SET use_count = use_count + 1, last_used_at = ? WHERE id = ?',
      [now, id],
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
