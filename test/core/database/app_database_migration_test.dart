import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' show Database, sqlite3;

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/database/tables.dart';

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
    expect(check.userVersion, 4);
    check.dispose();
  });

  test('v3 的库升级到 v4：触发器生效，之后的改动都记下来', () async {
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
    'sync_peers',
    'sync_conflicts',
    'sync_snapshots',
  ]) {
    raw.execute('DROP TABLE $table');
  }
}
