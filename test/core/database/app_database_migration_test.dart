import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' show Database, sqlite3;

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/database/tables.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('pv_migrate'));
  tearDown(() => dir.delete(recursive: true));

  test('v2 的库升级到最新：在事务里加上图标两列和同步的表，已有条目还在', () async {
    final file = File('${dir.path}/vault.db');

    // 先建一个当前版本的库，再退回 v2 的结构
    final current = AppDatabase(NativeDatabase(file));
    await current.insertVaultItem(
      VaultItemsCompanion.insert(
        id: 'a',
        title: 'GitHub',
        encryptedData: 'x',
        createdAt: 1,
        updatedAt: 1,
      ),
    );
    await current.close();
    final raw = sqlite3.open(file.path);
    _dropSyncSchema(raw);
    raw.execute('ALTER TABLE vault_items DROP COLUMN icon_value');
    raw.execute('ALTER TABLE vault_items DROP COLUMN icon_type');
    raw.execute('PRAGMA user_version = 2');
    raw.dispose();

    final upgraded = AppDatabase(NativeDatabase(file));
    final rows = await upgraded.getAllVaultItems();
    expect(rows.single.title, 'GitHub');
    expect(rows.single.iconType, 0);
    expect(rows.single.iconValue, isNull);
    // 已有条目也要有同步记录，否则第一次同步会漏掉它们
    final record = await upgraded.select(upgraded.syncRecords).getSingle();
    expect((record.kind, record.id, record.dirty), (SyncKinds.item, 'a', 3));
    await upgraded.close();

    final check = sqlite3.open(file.path);
    expect(check.userVersion, 5);
    check.dispose();
  });

  test('v3 的库升级到最新：触发器生效，之后的改动都记下来', () async {
    final file = File('${dir.path}/vault.db');
    final current = AppDatabase(NativeDatabase(file));
    await current.insertCategory(
      CategoriesCompanion.insert(id: 'c', name: '工作', createdAt: 1, updatedAt: 1),
    );
    await current.close();
    final raw = sqlite3.open(file.path);
    _dropSyncSchema(raw);
    raw.execute('PRAGMA user_version = 3');
    raw.dispose();

    final upgraded = AppDatabase(NativeDatabase(file));
    await upgraded.deleteCategory('c');
    final record = await upgraded.select(upgraded.syncRecords).getSingle();
    expect((record.kind, record.id, record.deleted), (SyncKinds.category, 'c', 1));
    await upgraded.close();
  });

  test('v4 的库升级到 v5：触发器换成新的，数据和版本不变', () async {
    final file = File('${dir.path}/vault.db');
    _createV3(file);
    await _expectUpgraded(AppDatabase(NativeDatabase(file)));
    // v4 的这两个触发器分不出“跟着分类变的”和“跟着条目删的”
    sqlite3.open(file.path)
      ..execute('''
DROP TRIGGER sync_vault_items_update;
CREATE TRIGGER sync_vault_items_update AFTER UPDATE OF category_id ON vault_items BEGIN
  UPDATE sync_records SET dirty = dirty | 2 WHERE kind = 0 AND id = NEW.id;
END;
DROP TRIGGER sync_sync_conflicts_delete;
CREATE TRIGGER sync_sync_conflicts_delete AFTER DELETE ON sync_conflicts BEGIN
  UPDATE sync_records SET dirty = 3, deleted = 1 WHERE kind = 2 AND id = OLD.id;
END;
INSERT INTO sync_conflicts (id, item_id, encrypted_data, updated_at) VALUES ('x', 'a', 'z', 1);
UPDATE sync_records SET dirty = 0, content_version = '{"m":1}';
PRAGMA user_version = 4;
''')
      ..dispose();

    final upgraded = AppDatabase(NativeDatabase(file));
    Future<Map<String, (int, int, String)>> records() async => {
          for (final r in await upgraded.select(upgraded.syncRecords).get())
            r.id: (r.dirty, r.deleted, r.contentVersion),
        };
    const same = (0, 0, '{"m":1}');
    expect(await records(), {'a': same, 'b': same, 'c': same, 'x': same});
    await CategoryRepository(db: upgraded).delete('c');
    expect((await records())['a'], (4, 0, '{"m":1}'));
    await upgraded.deleteVaultItem('a');
    expect((await records())['x'], (3, 2, '{"m":1}'));
    await upgraded.close();
    final check = sqlite3.open(file.path);
    expect(check.userVersion, 5);
    check.dispose();
  });

  test('第 3 版的库升级时在任何一步被杀，再打开都能接着升完，数据不丢', () async {
    final file = File('${dir.path}/vault.db');
    _createV3(file);
    final killed = <Directory>[];
    // 每执行一步之前把库文件和回滚日志原样拷走，就是这时被杀掉后留在磁盘上的样子
    final db = _WatchedDatabase(NativeDatabase(file), () {
      final at = Directory('${dir.path}/killed${killed.length}')..createSync();
      for (final suffix in ['', '-journal']) {
        final f = File('${file.path}$suffix');
        if (f.existsSync()) f.copySync('${at.path}/vault.db$suffix');
      }
      killed.add(at);
    });
    await _expectUpgraded(db);

    // 9 个触发器、2 句补记录、写版本号，最后一份是事务提交后、drift 写版本号之前
    expect(killed.length, greaterThanOrEqualTo(12));
    for (final at in killed) {
      await _expectUpgraded(
        AppDatabase(NativeDatabase(File('${at.path}/vault.db'))),
      );
      final check = sqlite3.open('${at.path}/vault.db');
      expect(check.userVersion, 5);
      check.dispose();
    }
  });

  for (final version in [1, 2, 3]) {
    test('结构已经是最新、版本号停在 $version 的库也能打开', () async {
      final file = File('${dir.path}/vault.db');
      _createV3(file);
      await _expectUpgraded(AppDatabase(NativeDatabase(file)));
      sqlite3.open(file.path)
        ..execute('PRAGMA user_version = $version')
        ..dispose();

      await _expectUpgraded(AppDatabase(NativeDatabase(file)));
      final check = sqlite3.open(file.path);
      expect(check.userVersion, 5);
      check.dispose();
    });
  }

  test('建库建到一半被杀，再打开能接着建完', () async {
    final file = File('${dir.path}/vault.db');
    final current = AppDatabase(NativeDatabase(file));
    await current.setSetting('a', 'b');
    await current.close();
    sqlite3.open(file.path)
      ..execute('PRAGMA user_version = 0')
      ..dispose();

    final again = AppDatabase(NativeDatabase(file));
    expect(await again.getSetting('a'), 'b');
    await again.close();
  });
}

/// 已发布的 1.2.0 建出来的库：建表语句是用那一版的代码建库后，从 sqlite_master 里抄的
void _createV3(File file) {
  sqlite3.open(file.path)
    ..execute('''
CREATE TABLE "categories" ("id" TEXT NOT NULL, "name" TEXT NOT NULL, "icon" TEXT NULL, "color_value" INTEGER NULL, "sort_order" INTEGER NOT NULL DEFAULT 0, "parent_id" TEXT NULL REFERENCES categories (id), "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, PRIMARY KEY ("id"));
CREATE TABLE "vault_items" ("id" TEXT NOT NULL, "category_id" TEXT NULL REFERENCES categories (id), "type" INTEGER NOT NULL DEFAULT 0, "title" TEXT NOT NULL, "subtitle" TEXT NULL, "is_favorite" INTEGER NOT NULL DEFAULT 0, "encrypted_data" TEXT NOT NULL, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "last_used_at" INTEGER NULL, "use_count" INTEGER NOT NULL DEFAULT 0, "sort_order" INTEGER NOT NULL DEFAULT 0, "deleted_at" INTEGER NULL, "icon_type" INTEGER NOT NULL DEFAULT 0, "icon_value" TEXT NULL, PRIMARY KEY ("id"));
CREATE TABLE "app_settings" ("key" TEXT NOT NULL, "value" TEXT NOT NULL, PRIMARY KEY ("key"));
INSERT INTO categories (id, name, created_at, updated_at) VALUES ('c', '工作', 1, 1);
INSERT INTO vault_items (id, category_id, title, encrypted_data, created_at, updated_at, icon_type, icon_value) VALUES ('a', 'c', 'GitHub', 'x', 1, 1, 1, 'github');
INSERT INTO vault_items (id, title, encrypted_data, created_at, updated_at, deleted_at) VALUES ('b', '旧的', 'y', 1, 1, 9);
INSERT INTO app_settings VALUES ('lockTimeout', '60');
PRAGMA user_version = 3;
''')
    ..dispose();
}

/// 数据都在，同步记录补齐，触发器能用。会关掉 [db]
Future<void> _expectUpgraded(AppDatabase db) async {
  final items = await db.getAllVaultItemsIncludingTrash();
  expect({for (final i in items) (i.id, i.title, i.iconValue, i.deletedAt)}, {
    ('a', 'GitHub', 'github', null),
    ('b', '旧的', null, 9),
  });
  expect((await db.getAllCategories()).single.name, '工作');
  expect(await db.getSetting('lockTimeout'), '60');
  final records = await db.select(db.syncRecords).get();
  expect({for (final r in records) (r.kind, r.id, r.dirty)}, {
    (SyncKinds.item, 'a', 3),
    (SyncKinds.item, 'b', 3),
    (SyncKinds.category, 'c', 3),
  });
  final triggers = await db
      .customSelect("SELECT name FROM sqlite_master WHERE type = 'trigger'")
      .get();
  expect(triggers, hasLength(9));
  await db.close();
}

/// 升级的每一步之前、升级事务提交之后，都调一下 [onStep]
class _WatchedDatabase extends AppDatabase {
  _WatchedDatabase(super.e, this.onStep);
  final void Function() onStep;

  @override
  Future<void> customStatement(String statement, [List<dynamic>? args]) {
    onStep();
    return super.customStatement(statement, args);
  }
}

/// 退回第 3 版：去掉同步的触发器和表
void _dropSyncSchema(Database raw) {
  for (final row in raw.select(
    "SELECT name FROM sqlite_master WHERE type = 'trigger'",
  )) {
    raw.execute('DROP TRIGGER ${row['name']}');
  }
  for (final table in [
    'sync_records',
    'sync_conflicts',
    'sync_snapshots',
  ]) {
    raw.execute('DROP TABLE $table');
  }
}
