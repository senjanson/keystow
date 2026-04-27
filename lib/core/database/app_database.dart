import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import 'package:sqlite3/open.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Categories, VaultItems, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      // 写入验证块：用来验证主密码是否正确
      // 实际验证值由 SessionManager 在首次设置主密码时写入
    },
    onUpgrade: (m, from, to) async {
      if (from < 1) {
        await m.createAll();
      }
      if (from < 2) {
        await m.addColumn(vaultItems, vaultItems.deletedAt);
      }
      if (from < 3) {
        await customStatement(
          'ALTER TABLE vault_items ADD COLUMN icon_type INTEGER NOT NULL DEFAULT 0',
        );
        await customStatement(
          'ALTER TABLE vault_items ADD COLUMN icon_value TEXT',
        );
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
      (select(vaultItems)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
          .get();

  /// 读取全部条目（含废纸篓），供备份导出使用。
  Future<List<VaultItem>> getAllVaultItemsIncludingTrash() =>
      (select(vaultItems)
            ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
          .get();

  Stream<List<VaultItem>> watchAllVaultItems() =>
      (select(vaultItems)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
          .watch();

  VaultItem _rowToVaultItem(Map<String, dynamic> d) => VaultItem(
        id: d['id'] as String,
        categoryId: d['category_id'] as String?,
        type: d['type'] as int,
        title: d['title'] as String,
        subtitle: d['subtitle'] as String?,
        isFavorite: d['is_favorite'] as int,
        encryptedData: d['encrypted_data'] as String,
        createdAt: d['created_at'] as int,
        updatedAt: d['updated_at'] as int,
        lastUsedAt: d['last_used_at'] as int?,
        useCount: d['use_count'] as int,
        sortOrder: d['sort_order'] as int,
        deletedAt: d['deleted_at'] as int?,
        iconType: d['icon_type'] as int? ?? 0,
        iconValue: d['icon_value'] as String?,
      );

  /// 在 title 和 subtitle 中搜索（支持 LIKE 通配符转义），排除废纸篓条目
  Future<List<VaultItem>> searchItems(String query) {
    // 转义 LIKE 特殊字符，防止 % 和 _ 被误当作通配符
    final escaped = query
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
    final pattern = '%$escaped%';
    return customSelect(
      r"SELECT * FROM vault_items WHERE deleted_at IS NULL AND (title LIKE ? ESCAPE '\' OR subtitle LIKE ? ESCAPE '\') ORDER BY updated_at DESC",
      variables: [Variable.withString(pattern), Variable.withString(pattern)],
      readsFrom: {vaultItems},
    ).map((row) => _rowToVaultItem(row.data)).get();
  }

  Future<int> insertVaultItem(VaultItemsCompanion entry) =>
      into(vaultItems).insert(entry);

  Future<bool> updateVaultItem(VaultItemsCompanion entry) =>
      update(vaultItems).replace(entry);

  /// 硬删除（彻底删除，仅废纸篓清空时使用）
  Future<int> deleteVaultItem(String id) =>
      (delete(vaultItems)..where((t) => t.id.equals(id))).go();

  /// 软删除：移入废纸篓
  Future<int> softDeleteVaultItem(String id) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return (update(vaultItems)..where((t) => t.id.equals(id)))
        .write(VaultItemsCompanion(deletedAt: Value(now)));
  }

  /// 从废纸篓恢复
  Future<int> restoreVaultItem(String id) =>
      (update(vaultItems)..where((t) => t.id.equals(id)))
          .write(const VaultItemsCompanion(deletedAt: Value(null)));

  /// 监听废纸篓（deletedAt 非 null 的条目）
  Stream<List<VaultItem>> watchTrashedItems() =>
      (select(vaultItems)
            ..where((t) => t.deletedAt.isNotNull())
            ..orderBy([(t) => OrderingTerm.desc(t.deletedAt)]))
          .watch();

  /// 彻底清空废纸篓
  Future<int> emptyTrash() =>
      (delete(vaultItems)..where((t) => t.deletedAt.isNotNull())).go();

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

/// 删除加密数据库文件及相关 WAL/SHM/journal 附属文件
///
/// 供 [SessionManager.setupMasterPassword] 在初始化失败时调用，
/// 避免遗留一个用过期 key 加密的空库，导致下次设置主密码时文件冲突。
Future<void> deleteEncryptedDatabaseFile() async {
  final dir = await getApplicationSupportDirectory();
  final dbPath = p.join(dir.path, 'vault.db');
  for (final suffix in ['', '-wal', '-shm', '-journal']) {
    final f = File('$dbPath$suffix');
    if (await f.exists()) {
      try {
        await f.delete();
      } catch (_) {
        // 忽略个别附属文件删除失败，主文件已被删即可
      }
    }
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
      isolateSetup: () async {
        // 后台 isolate 里也要把 open 重定向到 SQLCipher，否则 drift 仍会尝试
        // 加载不存在的 libsqlite3.so（主 isolate 设置的 override 不会传过来）。
        if (Platform.isAndroid) {
          await applyWorkaroundToOpenSqlCipherOnOldAndroidVersions();
          open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
        }
      },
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
