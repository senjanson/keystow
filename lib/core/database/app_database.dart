import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart'
    show debugPrint, kDebugMode, visibleForTesting;
import 'package:path/path.dart' as p;
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import 'package:sqlite3/open.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

import '../storage/vault_data_directory.dart';
import 'sync_triggers.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Categories,
    VaultItems,
    AppSettings,
    SyncRecords,
    SyncConflicts,
    SyncSnapshots,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createSyncTriggers();
      // 写入验证块：用来验证主密码是否正确
      // 实际验证值由 SessionManager 在首次设置主密码时写入
    },
    // 结构和版本号在同一个事务里提交。drift 自己写 user_version 是在事务提交之后，
    // 中间被杀的话，下次会拿新结构从旧版本号再升级一遍。
    // 每一步都先看有没有再做：已经停在“结构是新的、版本号是旧的”的库也要能打开。
    onUpgrade: (m, from, to) => transaction(() async {
      if (from < 1) {
        await m.createAll();
      }
      if (from < 2) {
        await _addColumnIfMissing('deleted_at', 'INTEGER');
      }
      if (from < 3) {
        await _addColumnIfMissing(
            'icon_type', 'INTEGER NOT NULL DEFAULT 0');
        await _addColumnIfMissing('icon_value', 'TEXT');
      }
      if (from < 4) {
        // createTable 自带 IF NOT EXISTS
        await m.createTable(syncRecords);
        await m.createTable(syncConflicts);
        await m.createTable(syncSnapshots);
        await _createSyncTriggers();
        for (final sql in syncBackfillStatements) {
          await customStatement(sql);
        }
      }
      if (from < 5) {
        for (final sql in syncTriggerDropStatements) {
          await customStatement(sql);
        }
        await _createSyncTriggers();
      }
      await customStatement('PRAGMA user_version = $to');
    }),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON;');
    },
  );

  Future<void> _addColumnIfMissing(String column, String type) async {
    final columns = await customSelect(
      "SELECT name FROM pragma_table_info('vault_items')",
    ).get();
    if (columns.any((row) => row.data['name'] == column)) return;
    await customStatement('ALTER TABLE vault_items ADD COLUMN $column $type');
  }

  Future<void> _createSyncTriggers() async {
    for (final sql in syncTriggerStatements) {
      await customStatement(sql);
    }
  }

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

  /// 只写 [entry] 里给出的列。`replace` 会把没给的列重置为默认值，
  /// 编辑条目时不能用它，否则使用次数等统计会被清零。
  Future<int> patchVaultItem(String id, VaultItemsCompanion entry) =>
      (update(vaultItems)..where((t) => t.id.equals(id))).write(entry);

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

  Future<void> reEncryptSyncData({
    required Map<String, String> conflicts,
    required Map<int, String> snapshots,
  }) async {
    for (final e in conflicts.entries) {
      await (update(syncConflicts)..where((t) => t.id.equals(e.key)))
          .write(SyncConflictsCompanion(encryptedData: Value(e.value)));
    }
    for (final e in snapshots.entries) {
      await (update(syncSnapshots)..where((t) => t.id.equals(e.key)))
          .write(SyncSnapshotsCompanion(encryptedData: Value(e.value)));
    }
  }

  /// 更换数据库密钥。
  ///
  /// SQLite 的异常文本带完整语句，也就是新密钥，而调用方会把异常写进日志
  /// （debugPrint 在 release 下也输出），所以不能原样抛出。
  Future<void> rekey(String dbKeyHex) async {
    try {
      await customStatement("PRAGMA rekey = \"x'$dbKeyHex'\";");
    } catch (e) {
      throw StateError(
        'PRAGMA rekey failed: ${e.toString().replaceAll(dbKeyHex, '<key>')}',
      );
    }
  }

  Future<void> incrementUseCount(String id) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    // customStatement 不会通知 drift 的 stream，“最近使用”排序会一直不刷新
    await customUpdate(
      'UPDATE vault_items SET use_count = use_count + 1, last_used_at = ? WHERE id = ?',
      variables: [Variable.withInt(now), Variable.withString(id)],
      updates: {vaultItems},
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

/// 生成器历史在 app_settings 里的 key。值用 fieldKey 加密，修改主密码时要跟着重新
/// 加密（见 SessionManager.changeMasterPassword）。旧版本存的是明文 JSON 数组。
const generatorHistorySettingKey = 'generatorHistory';

/// iOS 上在 App Group 容器里，见 [vaultDataDirectory]。
Future<String> _encryptedDatabasePath() async {
  final dir = await vaultDataDirectory();
  return p.join(dir.path, vaultDatabaseFileName);
}

/// 数据库文件还是旧版本留下的明文库，打开时要先转成加密库。
///
/// 转换要用主密码推出的密钥：生物识别存的数据库密钥没有校验块，万一和字段
/// 密钥错配，会用错的密钥把库锁死。
Future<bool> plainDatabaseNeedsMigration() async =>
    !debugAllowPlainSqlite &&
    await _isPlainSqliteFile(await _encryptedDatabasePath());

/// 加密数据库文件是否存在。
Future<bool> encryptedDatabaseExists() async =>
    File(await _encryptedDatabasePath()).exists();

/// 数据库文件不见了，或者变成了空文件（断电、磁盘出错、被别的程序清掉）。
///
/// SQLCipher 会把它当成新库打开，什么错都不报，用户只看到密码库空了。
Future<bool> encryptedDatabaseLost() async {
  final file = File(await _encryptedDatabasePath());
  return !await file.exists() || await file.length() == 0;
}

/// 删除加密数据库文件及相关 WAL/SHM/journal 附属文件和修改主密码的恢复记录
///
/// 供 [SessionManager.setupMasterPassword] 在初始化失败时调用，
/// 避免遗留一个用过期 key 加密的空库，导致下次设置主密码时文件冲突。
Future<void> deleteEncryptedDatabaseFile() async {
  final dbPath = await _encryptedDatabasePath();
  for (final suffix in [
    '',
    '-wal',
    '-shm',
    '-journal',
    '.change',
    '.change.tmp',
    '.enc.tmp',
  ]) {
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

/// 把当前数据库文件快照到 `vault.db.bak`，供修改主密码中断时恢复。
///
/// 先写临时文件并落盘，再 rename，保证 `.bak` 只要存在就是完整的。
Future<void> snapshotEncryptedDatabase() async {
  final dbPath = await _encryptedDatabasePath();
  final tmp = File('$dbPath.bak.tmp');
  await File(dbPath).copy(tmp.path);
  final raf = await tmp.open(mode: FileMode.append);
  try {
    await raf.flush();
  } finally {
    await raf.close();
  }
  await tmp.rename('$dbPath.bak');
}

/// 用快照覆盖数据库文件。调用前必须已关闭所有连接。
///
/// 可重复执行：`.bak` 已不存在说明上一次恢复已完成，直接返回。
Future<void> restoreEncryptedDatabaseSnapshot() async {
  final dbPath = await _encryptedDatabasePath();
  final snapshot = File('$dbPath.bak');
  if (!await snapshot.exists()) return;
  // 必须先删 journal：残留的回滚日志会被 SQLite 重放到恢复后的文件上，把它写坏
  for (final suffix in ['-wal', '-shm', '-journal']) {
    final f = File('$dbPath$suffix');
    if (await f.exists()) await f.delete();
  }
  await snapshot.rename(dbPath);
}

/// 删掉 iOS 自动填充扩展记的指纹、面容录入状态（ios/AutofillExtension/BiometricKeys.swift），
/// 让它重新确认。
Future<void> deleteAutofillEnrollment() async {
  final file = File('${await _encryptedDatabasePath()}.biometry');
  if (await file.exists()) await file.delete();
}

/// 修改主密码时留的快照还在不在。
Future<bool> encryptedDatabaseSnapshotExists() async =>
    File('${await _encryptedDatabasePath()}.bak').exists();

/// 删除数据库快照及其临时文件。
Future<void> deleteEncryptedDatabaseSnapshot() async {
  final dbPath = await _encryptedDatabasePath();
  for (final suffix in ['.bak', '.bak.tmp']) {
    final f = File('$dbPath$suffix');
    if (await f.exists()) await f.delete();
  }
}

/// 原子地写入密钥记录（`vault.db.change`）。
///
/// 内容是 JSON：`{"pending": bool, "salt": base64, "verify": base64}`。建库时就写，
/// 之后每次修改主密码更新；`pending` 为 true 表示修改主密码还没走到提交点，数据库
/// 可能写了一半，这时 salt 和验证块要等恢复快照后才和数据库配套。
///
/// 它和数据库在同一个目录，iOS 上就是 App Group 容器：自动填充扩展读不到主 App 的
/// UserDefaults，靠这个文件拿 salt 和验证块；`pending` 为 true 或文件不存在时扩展
/// 不能解锁，要让用户先打开主 App。
///
/// 记录必须放文件：写临时文件、fsync、再 rename，返回时已落盘，崩溃后要么是旧内容
/// 要么是新内容。iOS/macOS 的 UserDefaults 不保证写入在 Future 完成前落盘。
/// Dart 不能 fsync 目录，rename 的持久化靠文件系统日志按序提交（APFS、ext4、f2fs）。
Future<void> writePasswordChangeRecord(String contents) async {
  final path = '${await _encryptedDatabasePath()}.change';
  final tmp = File('$path.tmp');
  await tmp.writeAsString(contents, flush: true);
  await tmp.rename(path);
}

/// 读取密钥记录，没有时返回 null（旧版本建的库在改主密码之前没有这个文件）。
///
/// 内容坏了也照样返回，由调用方判断；抛异常只表示文件读不了。
Future<String?> readPasswordChangeRecord() async {
  final file = File('${await _encryptedDatabasePath()}.change');
  if (!await file.exists()) return null;
  return utf8.decode(await file.readAsBytes(), allowMalformed: true);
}

/// 把坏掉的密钥记录改名留底。
Future<void> setAsideBrokenKeyRecord() async =>
    _setAside('${await _encryptedDatabasePath()}.change');

/// 有数据库却没有能用的 salt，打不开：改名留底，给新的密码库让位。
Future<void> setAsideBrokenVault() async {
  final dbPath = await _encryptedDatabasePath();
  // 日志里可能有还没写回主文件的内容，跟着主文件一起改名
  await _setAside(dbPath, attachments: ['-journal', '-wal']);
  await setAsideBrokenKeyRecord();
}

Future<void> _setAside(String path,
    {List<String> attachments = const []}) async {
  final file = File(path);
  if (!await file.exists()) return;
  if (await file.length() == 0) {
    await file.delete();
    return;
  }
  // 不覆盖以前留的
  var target = '$path.broken';
  for (var i = 2; await File(target).exists(); i++) {
    target = '$path.broken$i';
  }
  await file.rename(target);
  for (final suffix in attachments) {
    final attachment = File('$path$suffix');
    if (await attachment.exists()) await attachment.rename('$target$suffix');
  }
}

/// 测试专用：host 上的 sqlite3 没有 SQLCipher，放行后只记日志。
@visibleForTesting
bool debugAllowPlainSqlite = false;

/// 让 sqlite3 包加载 SQLCipher 而不是系统自带的 sqlite3。
///
/// override 不跨 isolate，每个要打开数据库的 isolate 都要调一次。
///
/// iOS：sqlite3 包默认在进程里按符号名找，而 MLKit 让 Runner 直接链接了系统的
/// libsqlite3，找到的是它，`PRAGMA key` 被静默忽略，数据库是明文。Podfile 把
/// SQLCipher 编成动态 framework，这里按路径加载它。
Future<void> useSqlCipher() async {
  if (Platform.isAndroid) {
    // Drift 默认会去加载 libsqlite3.so，而 sqlcipher_flutter_libs 只提供
    // libsqlcipher.so，不重定向会报 "libsqlite3.so not found"。
    await applyWorkaroundToOpenSqlCipherOnOldAndroidVersions();
    open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
  } else if (Platform.isIOS) {
    open.overrideFor(OperatingSystem.iOS, _openCipherOnIOS);
  }
}

DynamicLibrary _openCipherOnIOS() {
  try {
    return DynamicLibrary.open('SQLCipher.framework/SQLCipher');
    // 加载失败只会抛 ArgumentError
    // ignore: avoid_catching_errors
  } on ArgumentError {
    // 回退到进程内查找。拿到的若不是 SQLCipher，打开数据库时的 cipher_version
    // 检查会发现。
    return DynamicLibrary.process();
  }
}

const _plainSqliteHeader = 'SQLite format 3\u0000';

Future<bool> _isPlainSqliteFile(String path) async {
  final file = File(path);
  if (!await file.exists()) return false;
  final raf = await file.open();
  try {
    final header = await raf.read(_plainSqliteHeader.length);
    return String.fromCharCodes(header) == _plainSqliteHeader;
  } finally {
    await raf.close();
  }
}

/// 把旧版本留下的明文数据库转成加密库。
///
/// 旧的 iOS 构建没加载到 SQLCipher，vault.db 是明文；现在带着密钥打不开明文库。
/// 导出到临时文件、核对表数量后再 rename 覆盖，中途失败原文件不变。当前链接的
/// 不是 SQLCipher 时什么都不做。
///
/// [dbKeyHex] 必须已经核对过属于这个密码库，否则会用错的密钥把库锁死。
Future<void> _encryptPlainDatabase(String dbPath, String dbKeyHex) async {
  final tmpPath = '$dbPath.enc.tmp';
  final converted = await Isolate.run(() async {
    await useSqlCipher();
    final tmp = File(tmpPath);
    if (tmp.existsSync()) tmp.deleteSync();

    final plain = sqlite3.open(dbPath);
    final int tables;
    try {
      if (plain.select('PRAGMA cipher_version;').isEmpty) return false;
      tables = plain
          .select('SELECT count(*) AS c FROM sqlite_master')
          .first['c'] as int;
      final version = plain.userVersion;
      try {
        plain.execute(
          "ATTACH DATABASE '${tmpPath.replaceAll("'", "''")}' AS encrypted "
          "KEY \"x'$dbKeyHex'\";",
        );
      } catch (e) {
        throw StateError(
          'ATTACH failed: ${e.toString().replaceAll(dbKeyHex, '<key>')}',
        );
      }
      plain.execute("SELECT sqlcipher_export('encrypted');");
      // sqlcipher_export 不带 user_version，drift 靠它判断 schema 版本
      plain.execute('PRAGMA encrypted.user_version = $version;');
      plain.execute('DETACH DATABASE encrypted;');
    } finally {
      plain.dispose();
    }

    final encrypted = sqlite3.open(tmpPath);
    try {
      encrypted.execute("PRAGMA key = \"x'$dbKeyHex'\";");
      final copied = encrypted
          .select('SELECT count(*) AS c FROM sqlite_master')
          .first['c'] as int;
      if (copied != tables) {
        throw StateError('Encrypted copy has $copied tables, expected $tables');
      }
    } catch (e) {
      throw StateError(
        'Verify encrypted copy failed: '
        '${e.toString().replaceAll(dbKeyHex, '<key>')}',
      );
    } finally {
      encrypted.dispose();
    }
    return true;
  });
  if (!converted) return;

  final tmp = File(tmpPath);
  final raf = await tmp.open(mode: FileMode.append);
  try {
    await raf.flush();
  } finally {
    await raf.close();
  }
  // 明文库的回滚日志不能留给加密库
  for (final suffix in ['-wal', '-shm', '-journal']) {
    final f = File('$dbPath$suffix');
    if (await f.exists()) await f.delete();
  }
  await tmp.rename(dbPath);
  debugPrint('[DB] 明文数据库已转成加密库');
}

/// 迁移排队执行：两次打开同时迁移会操作同一个临时文件。排到后重新看文件头，
/// 前一次已经转好就不再转。
Future<void> _plainMigrationQueue = Future.value();

Future<void> _migratePlainDatabaseOnce(String dbPath, String dbKeyHex) {
  final result = _plainMigrationQueue.then((_) async {
    if (await _isPlainSqliteFile(dbPath)) {
      await _encryptPlainDatabase(dbPath, dbKeyHex);
    }
  });
  _plainMigrationQueue = result.then((_) {}, onError: (_) {});
  return result;
}

/// 用 SQLCipher 打开加密数据库
///
/// [dbKey] 来自 KeyDerivationService.deriveKeys() 的 32 bytes dbKey（hex 格式传入）
///
/// 普通 sqlite3 会静默忽略 `PRAGMA key`，数据就以明文落盘，所以这里检查
/// `cipher_version`。[requireCipher] 为 true（新建密码库，或密码还没核对过）时
/// 直接失败；打开已有密码库时只记错误日志，否则旧版本写下的库会完全打不开。
///
/// [requireCipher] 为 false 表示 [dbKeyHex] 已经核对过，遇到旧版本留下的明文库
/// 会先把它转成加密库。[migratePlain] 为 false 时不转换（生物识别解锁用，见
/// [plainDatabaseNeedsMigration]）。
Future<AppDatabase> openEncryptedDatabase(
  String dbKeyHex, {
  bool requireCipher = false,
  bool migratePlain = true,
}) async {
  final dbPath = await _encryptedDatabasePath();
  final enforceCipher = requireCipher && !debugAllowPlainSqlite;

  if (!requireCipher && migratePlain && !debugAllowPlainSqlite) {
    await _migratePlainDatabaseOnce(dbPath, dbKeyHex);
  }

  return AppDatabase(
    NativeDatabase.createInBackground(
      File(dbPath),
      // 后台 isolate 里也要重定向（主 isolate 设置的 override 不会传过来）
      isolateSetup: useSqlCipher,
      setup: (db) {
        final cipherVersion = db.select('PRAGMA cipher_version;');
        if (cipherVersion.isEmpty) {
          debugPrint('[DB] 当前链接的不是 SQLCipher，数据库不会被加密');
          if (enforceCipher) {
            throw StateError('SQLCipher library is not available');
          }
        } else if (kDebugMode) {
          debugPrint('[DB] SQLCipher ${cipherVersion.first.values.first}');
        }
        // 使用 PRAGMA key 解锁 SQLCipher 数据库
        // SQLite 的异常文本带完整语句，也就是密钥，调用方会把异常写进日志
        try {
          db.execute("PRAGMA key = \"x'$dbKeyHex'\";");
        } catch (e) {
          throw StateError(
            'PRAGMA key failed: ${e.toString().replaceAll(dbKeyHex, '<key>')}',
          );
        }
        db.execute('PRAGMA cipher_page_size = 4096;');
        db.execute('PRAGMA kdf_iter = 256000;');
        db.execute('PRAGMA cipher_hmac_algorithm = HMAC_SHA512;');
        db.execute('PRAGMA cipher_kdf_algorithm = PBKDF2_HMAC_SHA512;');
      },
    ),
  );
}
