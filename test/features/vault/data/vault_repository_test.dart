import 'dart:typed_data';

import 'package:drift/drift.dart' show ComparableExpr, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/settings/data/backup_service.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

VaultItemModel _model(String id) => VaultItemModel(
      id: id,
      type: VaultItemType.login,
      title: id,
      isFavorite: false,
      createdAt: 1,
      updatedAt: 1,
      useCount: 0,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late VaultRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = VaultRepository(
      db: db,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
    );
  });

  tearDown(() => db.close());

  Future<VaultItem> row(String id) => (db.select(db.vaultItems)
        ..where((t) => t.id.equals(id)))
      .getSingle();

  group('update', () {
    test('用旧快照保存时不回退使用统计和创建时间', () async {
      final created = await repo.create(_model('a'), '{}');
      final snapshot = created;

      await repo.recordUsage('a');
      await repo.recordUsage('a');
      final before = await row('a');

      await repo.update(snapshot.copyWith(title: 'renamed'), '{}');

      final after = await row('a');
      expect(after.title, 'renamed');
      expect(after.useCount, 2);
      expect(after.lastUsedAt, before.lastUsedAt);
      expect(after.createdAt, before.createdAt);
    });

    test('可以把副标题清空', () async {
      final created = await repo.create(
        _model('a').copyWith(subtitle: 'me'),
        '{}',
      );

      await repo.update(created.copyWith(subtitle: null), '{}');

      expect((await row('a')).subtitle, isNull);
    });
  });

  test('recordUsage 会通知列表 stream 刷新', () async {
    await repo.create(_model('a'), '{}');
    final counts = <int>[];
    final sub = repo.watchAll().listen((items) {
      counts.add(items.single.useCount);
    });
    await pumpEventQueue();

    await repo.recordUsage('a');
    await pumpEventQueue();
    await sub.cancel();

    expect(counts.last, 1);
  });

  group('purgeExpiredTrash', () {
    Future<void> trash(String id, Duration ago) async {
      await repo.create(_model(id), '{}');
      await (db.update(db.vaultItems)..where((t) => t.id.equals(id))).write(
        VaultItemsCompanion(
          deletedAt: Value(
            DateTime.now().subtract(ago).millisecondsSinceEpoch,
          ),
        ),
      );
    }

    test('只删除超过 30 天的废纸篓条目', () async {
      await repo.create(_model('active'), '{}');
      await trash('fresh', const Duration(days: 29));
      await trash('expired', const Duration(days: 31));
      var changed = 0;
      repo.onChanged = () => changed++;

      expect(await repo.purgeExpiredTrash(), 1);

      final remaining = await db.getAllVaultItemsIncludingTrash();
      expect(remaining.map((r) => r.id).toSet(), {'active', 'fresh'});
      expect(changed, 1);
    });

    test('清理途中被恢复的条目不会被删除', () async {
      const count = 100;
      for (var i = 0; i < count; i++) {
        await trash('x$i', const Duration(days: 31));
      }
      Future<List<VaultItem>> expired() => (db.select(db.vaultItems)
            ..where(
              (t) => t.deletedAt.isSmallerThanValue(
                DateTime.now()
                    .subtract(const Duration(days: 30))
                    .millisecondsSinceEpoch,
              ),
            ))
          .get();

      final purge = repo.purgeExpiredTrash();
      // 等清理开始删除，此时它手里已是完整的过期列表，最后一条排在最后才删
      var rows = await expired();
      while (rows.length == count) {
        rows = await expired();
      }
      final target = rows.last.id;
      await repo.restore(target);
      expect((await row(target)).deletedAt, isNull);

      expect(await purge, count - 1);
      expect((await row(target)).deletedAt, isNull);
    });

    test('没有过期条目时不触发备份', () async {
      await trash('fresh', const Duration(days: 1));
      var changed = 0;
      repo.onChanged = () => changed++;

      expect(await repo.purgeExpiredTrash(), 0);
      expect(changed, 0);
    });
  });

  group('备份', () {
    test('fieldKey 已被清零时拒绝生成备份', () async {
      await expectLater(
        BackupService.generateBackupBytes(
          repo,
          CategoryRepository(db: db),
          Uint8List(32),
        ),
        throwsStateError,
      );
    });

    test('非 UTF-8 文件报告为备份损坏，而不是抛 FormatException', () async {
      await expectLater(
        BackupService.import(
          Uint8List.fromList([0xFF, 0xFE, 0x00, 0x01]),
          'password',
          repo,
          CategoryRepository(db: db),
        ),
        throwsA(
          isA<VaultOperationException>()
              .having((e) => e.kind, 'kind', VaultErrorKind.backupCorrupted),
        ),
      );
    });
  });
}
