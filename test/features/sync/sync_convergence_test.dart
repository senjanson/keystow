// 三台设备随机改、删、选冲突、删分类，随机两两同步：最后数据和版本都要一样，
// 也不能留下条目已经没了的冲突副本。
import 'dart:math';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/features/categories/domain/category_model.dart';
import 'package:password_vault/features/sync/domain/sync_models.dart';
import 'package:password_vault/features/sync/service/sync_conflict_service.dart';

import 'service/machines.dart' show MemoryIcons;
import 'sync_store_test.dart' show Device, pull, sync;

Future<void> _act(Device d, Random r, String next) async {
  final rows = await d.db.select(d.db.vaultItems).get();
  final cats = await d.categories.getAll();
  final item = rows.isEmpty ? null : rows[r.nextInt(rows.length)];
  String? category() => cats.isEmpty ? null : cats[r.nextInt(cats.length)].id;
  switch (r.nextInt(9)) {
    case 0:
      await d.add('T', password: next, category: category());
    case 1 || 2 || 3 when item != null:
      await d.edit(item.id, next, at: r.nextInt(1000));
    case 4 when item != null:
      // 在编辑页里只换分类，或者什么都没改
      final base = (await d.items.getDetail(item.id))!;
      await d.items.update(
        base.item.copyWith(categoryId: category()),
        base.toEncryptedJson(),
        base: base,
      );
    case 5 when item != null:
      await (item.deletedAt == null
          ? d.items.delete(item.id)
          : d.items.restore(item.id));
    case 6 when item != null:
      await d.items.delete(item.id);
      await d.items.deletePermanently(item.id);
    case 7:
      await (cats.length > 2
          ? d.categories.delete(category()!)
          : d.categories.create(
              CategoryModel(
                id: '',
                name: next,
                sortOrder: 0,
                parentId: category(),
              ),
            ));
    default:
      final service =
          SyncConflictService(db: d.db, fieldKey: d.key, icons: MemoryIcons());
      final list = await service
          .list((e) => (name: e, isSelf: false, platform: null));
      if (list.isEmpty) return;
      await service.resolve(
        list.first.id,
        list.first.revision,
        ConflictChoice.values[r.nextInt(3)],
        DateTime.now(),
      );
  }
}

Future<List<String>> _versions(Device d) async => [
      for (final s in await d.store.summary())
        '${s.kind} ${s.id} ${s.contentVersion} ${s.metaVersion}',
    ]..sort();

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  // 单数的只用几种密码，才碰得到“几台改成一样”
  for (var seed = 0; seed < 40; seed++) {
    test('随机操作后一致 $seed', () async {
      final r = Random(seed);
      final devices = [Device('mac', 1), Device('phone', 2), Device('pc', 3)];
      for (var step = 0; step < 60; step++) {
        final at = r.nextInt(3);
        if (r.nextInt(4) == 0) {
          final other = devices[(at + 1 + r.nextInt(2)) % 3];
          await (r.nextBool() ? sync : pull)(devices[at], other);
        } else {
          await _act(
            devices[at],
            r,
            seed.isEven ? 'n$step' : 'n${r.nextInt(3)}',
          );
        }
      }
      for (var i = 0; i < 3; i++) {
        await sync(devices[0], devices[1]);
        await sync(devices[1], devices[2]);
        await sync(devices[2], devices[0]);
      }
      final [first, ...rest] = devices;
      for (final d in rest) {
        expect(await d.dump(), await first.dump());
        expect(await _versions(d), await _versions(first));
      }
      for (final c in await first.conflicts()) {
        expect(await first.row(c.itemId), isNotNull);
      }
      for (final d in devices) {
        await d.db.close();
      }
    });
  }
}
