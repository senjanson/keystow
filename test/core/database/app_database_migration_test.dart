import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

import 'package:password_vault/core/database/app_database.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('pv_migrate'));
  tearDown(() => dir.delete(recursive: true));

  test('v2 的库升级到 v3：在事务里加上图标两列，已有条目还在', () async {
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
    raw.execute('ALTER TABLE vault_items DROP COLUMN icon_value');
    raw.execute('ALTER TABLE vault_items DROP COLUMN icon_type');
    raw.execute('PRAGMA user_version = 2');
    raw.dispose();

    final upgraded = AppDatabase(NativeDatabase(file));
    final rows = await upgraded.getAllVaultItems();
    expect(rows.single.title, 'GitHub');
    expect(rows.single.iconType, 0);
    expect(rows.single.iconValue, isNull);
    await upgraded.close();

    final check = sqlite3.open(file.path);
    expect(check.userVersion, 3);
    check.dispose();
  });
}
