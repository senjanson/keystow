import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/core/crypto/field_encryptor.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/database/tables.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/domain/category_model.dart';
import 'package:password_vault/features/sync/data/sync_merge.dart';
import 'package:password_vault/features/sync/data/sync_store.dart';
import 'package:password_vault/features/sync/service/first_merge.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

/// 一台设备：自己的库、自己的字段密钥（主密码各不相同）
class Device {
  Device(this.name, int seed)
      : db = AppDatabase(NativeDatabase.memory()),
        key = Uint8List.fromList(List.generate(32, (i) => i * 7 + seed)) {
    store = SyncStore(db: db, fieldKey: key, deviceId: name);
    items = VaultRepository(db: db, fieldKey: key);
    categories = CategoryRepository(db: db);
  }
  final String name;
  final AppDatabase db;
  final Uint8List key;
  late SyncStore store;
  late final VaultRepository items;
  late final CategoryRepository categories;

  Future<String> add(String title, {String password = 'p', String? category}) async =>
      (await items.create(
        VaultItemModel(
          id: '', title: title, type: VaultItemType.login,
          categoryId: category, isFavorite: false, useCount: 0,
          createdAt: 0, updatedAt: 0,
        ),
        jsonEncode({'type': 'login', 'username': 'u', 'password': password}),
      )).id;

  Future<void> edit(String id, String password, {String? title, int? at}) async {
    final d = (await items.getDetail(id))!;
    await items.update(
      title == null ? d.item : d.item.copyWith(title: title),
      jsonEncode({'type': 'login', 'username': 'u', 'password': password}),
    );
    if (at != null) {
      await db.patchVaultItem(id, VaultItemsCompanion(updatedAt: Value(at)));
    }
  }

  Future<VaultItem?> row(String id) => (db.select(db.vaultItems)
        ..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<String?> password(String id) async {
    final r = await row(id);
    if (r == null) return null;
    return (jsonDecode(await FieldEncryptor.decrypt(r.encryptedData, key))
        as Map)['password'] as String;
  }

  Future<String> encrypt(String plain) => FieldEncryptor.encrypt(plain, key);

  Future<List<SyncConflict>> conflicts() => db.select(db.syncConflicts).get();

  /// 彻底删过
  Future<bool> purged(String id) async => (await store.exportAll())
      .any((s) => s.kind == SyncKinds.item && s.id == id && s.deleted);

  /// 看得到的全部密码：条目里的、历史里的、还没选的
  Future<Set<String>> visible({Set<String> without = const {}}) async {
    final out = <String>{};
    for (final i in await db.select(db.vaultItems).get()) {
      if (without.contains(i.id)) continue;
      final plain =
          jsonDecode(await FieldEncryptor.decrypt(i.encryptedData, key)) as Map;
      out.add(plain['password'] as String);
      for (final h in plain['passwordHistory'] as List? ?? const []) {
        out.add((h as Map)['password'] as String);
      }
    }
    for (final c in await conflicts()) {
      if (without.contains(c.itemId)) continue;
      out.add(await conflictPassword(c));
    }
    return out;
  }

  int _resets = 0;

  /// 解除配对后恢复了旧备份
  Future<void> forgetVersions() async {
    await store.resetHistory();
    store = SyncStore(db: db, fieldKey: key, deviceId: '$name-${++_resets}');
  }

  Future<String> conflictPassword(SyncConflict c) async {
    final saved = jsonDecode(await FieldEncryptor.decrypt(c.encryptedData, key)) as Map;
    return (jsonDecode(saved['plain'] as String) as Map)['password'] as String;
  }

  /// 能看到的全部数据，用来比两台设备是否一致
  Future<String> dump() async => canonicalJson([
        for (final s in (await store.export([
          for (final r in await store.summary()) (r.kind, r.id),
        ]))
          ..sort((a, b) => '${a.kind}${a.id}'.compareTo('${b.kind}${b.id}')))
          if (!s.deleted)
            [
              s.kind, s.id, s.meta,
              {for (final e in s.content!.entries) e.key: e.key == 'plain' ? jsonDecode(e.value! as String) : e.value},
            ],
      ]);
}

/// 走一遍 JSON，和真正经过网络时一样
Future<ApplyResult> pull(Device to, Device from) async {
  final wanted = await to.store.missingFrom(await from.store.summary());
  final data = await from.store.export(wanted);
  final wire = jsonEncode([for (final s in data) s.toJson()]);
  return to.store.apply([
    for (final j in jsonDecode(wire) as List)
      SyncRecordState.fromJson(j as Map<String, dynamic>),
  ]);
}

/// 在 [a] 上和 [b] 第一次合并，再同步到一致
Future<void> firstMerge(Device a, Device b) async {
  final remote = await b.store.exportAll();
  await a.db.transaction(
    () => applyFirstMerge(
      db: a.db,
      store: a.store,
      fieldKey: a.key,
      remote: remote,
    ),
  );
  await sync(a, b);
}

/// 双向同步到没有新数据为止
Future<void> sync(Device a, Device b) async {
  for (var i = 0; i < 6; i++) {
    final ab = await b.store.missingFrom(await a.store.summary());
    final ba = await a.store.missingFrom(await b.store.summary());
    if (ab.isEmpty && ba.isEmpty) return;
    await pull(b, a);
    await pull(a, b);
  }
  fail('来回同步停不下来');
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Device mac, phone, pc;
  setUp(() {
    mac = Device('mac', 1);
    phone = Device('phone', 2);
    pc = Device('pc', 3);
  });
  tearDown(() => Future.wait([mac.db.close(), phone.db.close(), pc.db.close()]));

  Future<void> expectSame(Iterable<Device> devices) async {
    final dumps = [for (final d in devices) await d.dump()];
    for (final d in dumps.skip(1)) {
      expect(d, dumps.first);
    }
  }

  test('新增、修改、收藏、分类传到对方，用对方自己的密钥加密', () async {
    final c = await mac.categories.create(const CategoryModel(id: '', name: '工作', sortOrder: 0));
    final id = await mac.add('GitHub', password: 'one', category: c.id);
    await sync(mac, phone);
    expect(await phone.password(id), 'one');
    expect((await phone.row(id))!.categoryId, c.id);
    expect((await phone.row(id))!.encryptedData,
        isNot((await mac.row(id))!.encryptedData));

    await phone.edit(id, 'two', title: 'GitHub 2');
    await phone.items.toggleFavorite((await phone.items.getDetail(id))!.item);
    await sync(mac, phone);
    expect(await mac.password(id), 'two');
    expect((await mac.row(id))!.title, 'GitHub 2');
    expect((await mac.row(id))!.isFavorite, 1);
    await expectSame([mac, phone]);
    expect(await mac.conflicts(), isEmpty);
  });

  test('没有改动时不再传数据；使用次数是本机的，不同步也不被覆盖', () async {
    final id = await mac.add('A');
    await sync(mac, phone);
    await phone.items.recordUsage(id);
    await phone.items.recordUsage(id);
    expect(await mac.store.missingFrom(await phone.store.summary()), isEmpty);
    await mac.edit(id, 'new');
    await sync(mac, phone);
    expect((await phone.row(id))!.useCount, 2);
    expect((await mac.row(id))!.useCount, 0);
  });

  test('废纸篓、恢复、彻底删除都传过去，删掉的不复活', () async {
    final id = await mac.add('A');
    await sync(mac, phone);
    await phone.items.delete(id);
    await sync(mac, phone);
    expect((await mac.row(id))!.deletedAt, isNotNull);
    await mac.items.restore(id);
    await sync(mac, phone);
    expect((await phone.row(id))!.deletedAt, isNull);
    await phone.items.delete(id);
    await phone.items.deletePermanently(id);
    await sync(mac, phone);
    expect(await mac.row(id), isNull);
    // 第三台只和 mac 同步，也不会把它带回来
    await sync(mac, pc);
    await sync(pc, phone);
    expect(await phone.row(id), isNull);
    expect(await pc.row(id), isNull);
  });

  test('两边都改密码：用较晚的，另一份两台都能找回；选完一台，另一台也消失', () async {
    final id = await mac.add('A', password: 'old');
    await sync(mac, phone);
    await mac.edit(id, 'from-mac', at: 2000);
    await phone.edit(id, 'from-phone', at: 1000);
    await sync(mac, phone);
    for (final d in [mac, phone]) {
      expect(await d.password(id), 'from-mac');
      final c = (await d.conflicts()).single;
      expect(await d.conflictPassword(c), 'from-phone');
      expect(c.editor, 'phone');
    }
    await expectSame([mac, phone]);

    await phone.db.delete(phone.db.syncConflicts).go();
    await sync(mac, phone);
    expect(await mac.conflicts(), isEmpty);
    await sync(mac, phone);
    expect(await mac.conflicts(), isEmpty);
  });

  test('刚选完，对方自己也生成的那份才到：不再冒出来', () async {
    final id = await mac.add('A', password: 'old');
    await sync(mac, phone);
    await mac.edit(id, 'from-mac', at: 2000);
    await phone.edit(id, 'from-phone', at: 1000);
    // 两边互不知道对方也生成了冲突副本
    final fromMac = await mac.store.export([(SyncKinds.item, id)]);
    await pull(mac, phone);
    await phone.store.apply(fromMac);
    expect(await mac.conflicts(), hasLength(1));
    expect(await phone.conflicts(), hasLength(1));

    await phone.db.delete(phone.db.syncConflicts).go();
    await pull(phone, mac);
    expect(await phone.conflicts(), isEmpty);
    await sync(mac, phone);
    expect(await mac.conflicts(), isEmpty);
  });

  test('忘掉版本后再合并：两边不一样的都留下，删过的不会带走对方的', () async {
    final a = await mac.add('A', password: 'old');
    final b = await mac.add('B');
    await sync(mac, phone);
    await phone.edit(a, 'newer', at: 9000000000000);
    await phone.items.delete(b);
    await phone.items.deletePermanently(b);
    await phone.store.resetHistory();
    final fresh = SyncStore(
      db: phone.db,
      fieldKey: phone.key,
      deviceId: 'phone-2',
    );
    await fresh.stamp();
    await sync(mac, phone);
    expect(await phone.row(b), isNotNull);
    expect(await mac.password(a), 'newer');
    expect(await mac.conflictPassword((await mac.conflicts()).single), 'old');
  });

  test('对方见过更大的“本机计数”：认得出本机的库是旧的', () async {
    final id = await mac.add('A');
    await sync(mac, phone);
    expect(await mac.store.behindOwnHistory(await phone.store.summary()), isFalse);
    await mac.edit(id, 'x');
    await sync(mac, phone);
    await mac.db.update(mac.db.syncRecords).write(
          const SyncRecordsCompanion(contentVersion: Value('{"mac":1}')),
        );
    expect(await mac.store.behindOwnHistory(await phone.store.summary()), isTrue);
  });

  test('时间不准也不误判：在对方基础上改的，时间更早照样采用', () async {
    final id = await mac.add('A', password: 'old');
    await mac.edit(id, 'v1', at: 9000);
    await sync(mac, phone);
    await phone.edit(id, 'v2', at: 5);
    await sync(mac, phone);
    expect(await mac.password(id), 'v2');
    expect(await mac.conflicts(), isEmpty);
  });

  test('两边改成一样的，不算冲突', () async {
    final id = await mac.add('A', password: 'old');
    await sync(mac, phone);
    await mac.edit(id, 'same');
    await phone.edit(id, 'same');
    await sync(mac, phone);
    expect(await mac.conflicts(), isEmpty);
    await expectSame([mac, phone]);
  });

  test('一边改密码，一边收藏、换分类：都保留，不算冲突', () async {
    final id = await mac.add('A', password: 'old');
    final c = await mac.categories.create(const CategoryModel(id: '', name: 'c', sortOrder: 0));
    await sync(mac, phone);
    await mac.edit(id, 'new');
    await phone.items.toggleFavorite((await phone.items.getDetail(id))!.item);
    await phone.db.patchVaultItem(id, VaultItemsCompanion(categoryId: Value(c.id)));
    await sync(mac, phone);
    expect(await phone.password(id), 'new');
    expect((await mac.row(id))!.isFavorite, 1);
    expect((await mac.row(id))!.categoryId, c.id);
    expect(await mac.conflicts(), isEmpty);
    await expectSame([mac, phone]);
  });

  test('一边删、一边改：保留改过的，不管是移入废纸篓还是彻底删除', () async {
    final a = await mac.add('A'), b = await mac.add('B');
    await sync(mac, phone);
    await mac.items.delete(a);
    await mac.items.delete(b);
    await mac.items.deletePermanently(b);
    await phone.edit(a, 'keep-a');
    await phone.edit(b, 'keep-b');
    await sync(mac, phone);
    for (final d in [mac, phone]) {
      expect(await d.password(a), 'keep-a');
      expect((await d.row(a))!.deletedAt, isNull);
      expect(await d.password(b), 'keep-b');
    }
    await sync(phone, pc);
    await expectSame([mac, phone, pc]);
  });

  test('对方已知在废纸篓里，正常删除不受影响', () async {
    final id = await mac.add('A');
    await sync(mac, phone);
    await mac.edit(id, 'x');
    await sync(mac, phone);
    await mac.items.delete(id);
    await sync(mac, phone);
    expect((await phone.row(id))!.deletedAt, isNotNull);
  });

  test('删掉的分类：对方正往里放条目，条目还在，变成无分类', () async {
    final c = await mac.categories.create(const CategoryModel(id: '', name: 'c', sortOrder: 0));
    await sync(mac, phone);
    await mac.categories.delete(c.id);
    final id = await phone.add('A', category: c.id);
    await sync(mac, phone);
    await expectSame([mac, phone]);
    expect((await mac.row(id))!.categoryId, isNull);
    expect(await phone.categories.getAll(), isEmpty);
  });

  test('彻底删除条目时，冲突副本一起删掉', () async {
    final id = await mac.add('A');
    await sync(mac, phone);
    await mac.edit(id, '1');
    await phone.edit(id, '2');
    await sync(mac, phone);
    expect(await phone.conflicts(), hasLength(1));
    await mac.items.delete(id);
    await mac.items.deletePermanently(id);
    await sync(mac, phone);
    expect(await phone.row(id), isNull);
    expect(await phone.conflicts(), isEmpty);
    expect(await mac.conflicts(), isEmpty);
  });

  test('修改主密码会重新加密全部条目，不算改动', () async {
    final id = await mac.add('A');
    await sync(mac, phone);
    await mac.db.reEncryptVaultItem(
        id, await FieldEncryptor.encrypt('{"type":"login"}', mac.key));
    expect(await phone.store.missingFrom(await mac.store.summary()), isEmpty);
  });

  test('合并中途出错，本机数据完全不变', () async {
    final id = await mac.add('A', password: 'old');
    await sync(mac, phone);
    await phone.edit(id, 'new');
    await phone.add('B');
    final data = await phone.store.export(
        await mac.store.missingFrom(await phone.store.summary()));
    final before = await mac.dump();
    final broken = SyncRecordState(
      kind: SyncKinds.item, id: 'z',
      contentVersion: data.first.contentVersion, metaVersion: data.first.metaVersion,
      content: const {'title': 1}, meta: const {},
    );
    await expectLater(mac.store.apply([...data, broken]), throwsA(anything));
    expect(await mac.dump(), before);
  });

  test('分类互相成了对方的上级，会断开', () async {
    final x = await mac.categories.create(const CategoryModel(id: 'x', name: 'x', sortOrder: 0));
    final y = await mac.categories.create(const CategoryModel(id: 'y', name: 'y', sortOrder: 0));
    await sync(mac, phone);
    Future<void> move(Device d, String id, String parent) =>
        (d.db.update(d.db.categories)..where((t) => t.id.equals(id)))
            .write(CategoriesCompanion(parentId: Value(parent)));
    await move(mac, x.id, y.id);
    await move(phone, y.id, x.id);
    await sync(mac, phone);
    await expectSame([mac, phone]);
    final parents = [for (final c in await mac.categories.getAll()) c.parentId];
    expect(parents, contains(null));
  });

  // 三台设备随机乱改、随机两两同步，最后必须一致，而且最后写入的密码一个都不丢
  for (var seed = 0; seed < 25; seed++) {
    test('随机操作 $seed', () async {
      final r = Random(seed);
      final devices = [mac, phone, pc];
      var n = 0;
      // 每个密码是在看到了哪些密码之后写的，被取代的才允许消失
      final written = <String, Set<String>>{};
      Future<Set<String>> visible(Device d) async => {
            for (final i in await d.db.select(d.db.vaultItems).get())
              (await d.password(i.id))!,
            for (final c in await d.conflicts()) await d.conflictPassword(c),
          };
      final purged = <String>{};
      for (var step = 0; step < 40; step++) {
        final d = devices[r.nextInt(3)];
        final rows = await d.db.select(d.db.vaultItems).get();
        final cats = await d.categories.getAll();
        final item = rows.isEmpty ? null : rows[r.nextInt(rows.length)];
        switch (r.nextInt(10)) {
          case 0:
            final p = 'n${n++}';
            await d.add('T', password: p,
                category: cats.isEmpty ? null : cats[r.nextInt(cats.length)].id);
            written[p] = {};
          case 1 || 2 || 3 when item != null:
            final p = 'n${n++}';
            written[p] = {(await d.password(item.id))!};
            await d.edit(item.id, p, at: r.nextInt(1000));
          case 4 when item != null:
            await d.items.toggleFavorite((await d.items.getDetail(item.id))!.item);
          case 5 when item != null:
            await (item.deletedAt == null
                ? d.items.delete(item.id) : d.items.restore(item.id));
          case 6 when item != null && item.deletedAt != null:
            purged.add((await d.password(item.id))!);
            for (final c in (await d.conflicts()).where((c) => c.itemId == item.id)) {
              purged.add(await d.conflictPassword(c));
            }
            await d.items.deletePermanently(item.id);
          case 7:
            await (cats.length > 2
                ? d.categories.delete(cats[r.nextInt(cats.length)].id)
                : d.categories.create(CategoryModel(id: '', name: 'c$step', sortOrder: 0)));
          default:
            final o = devices[(devices.indexOf(d) + 1 + r.nextInt(2)) % 3];
            r.nextBool() ? await sync(d, o) : await pull(d, o);
        }
      }
      for (var i = 0; i < 3; i++) {
        await sync(mac, phone);
        await sync(phone, pc);
        await sync(pc, mac);
      }
      await expectSame(devices);
      final replaced = {for (final s in written.values) ...s, ...purged};
      expect(await visible(mac), containsAll(written.keys.toSet().difference(replaced)));
    });
  }

  // 两台同步过、留着没选的冲突，解除后各改各的，其中一台还恢复了旧备份；再配对，然后
  // 又和一台有同样条目的配对。每一步之前看得到的密码，之后都还看得到
  for (var seed = 0; seed < 25; seed++) {
    test('随机：解除、恢复旧备份、再配对 $seed', () async {
      final r = Random(1000 + seed);
      var n = 0;
      Future<String?> pick(Device d) async {
        final rows = await d.db.select(d.db.vaultItems).get();
        return rows.isEmpty ? null : rows[r.nextInt(rows.length)].id;
      }

      Future<void> change(Device d) async {
        final id = await pick(d);
        switch (r.nextInt(7)) {
          case 0:
            await d.add('T', password: 'n${n++}');
          case 1 when id != null:
            await d.items.delete(id);
          case 2 when id != null:
            await d.items.deletePermanently(id);
          default:
            if (id != null) await d.edit(id, 'n${n++}', at: r.nextInt(1000));
        }
      }

      for (var i = 0; i < 6; i++) {
        await mac.add('T', password: 'n${n++}');
      }
      await sync(mac, phone);
      final backup = {
        for (final i in await mac.db.select(mac.db.vaultItems).get())
          i.id: (await mac.password(i.id))!,
      };
      for (var step = 0; step < 12; step++) {
        await change(r.nextBool() ? mac : phone);
        if (r.nextInt(4) == 0) await sync(mac, phone);
      }
      await sync(mac, phone);
      await expectSame([mac, phone]);

      // 解除之后
      for (final e in backup.entries) {
        if (await mac.row(e.key) == null) continue;
        await mac.edit(e.key, e.value, at: 5000 + r.nextInt(1000));
      }
      await mac.forgetVersions();
      for (var step = 0; step < 6; step++) {
        await change(r.nextBool() ? mac : phone);
      }
      // 一边彻底删了、另一边在废纸篓里的，两边都彻底删掉
      final gone = {
        for (final (a, b) in [(mac, phone), (phone, mac)])
          for (final s in await a.store.exportAll())
            if (s.meta?['deletedAt'] != null && await b.purged(s.id)) s.id,
      };
      final before = {
        ...await mac.visible(without: gone),
        ...await phone.visible(without: gone),
      };
      final flip = r.nextBool();
      await (flip ? firstMerge(mac, phone) : firstMerge(phone, mac));
      await expectSame([mac, phone]);
      expect(await mac.visible(), containsAll(before));
      for (final id in gone) {
        expect(await mac.row(id), isNull);
      }

      // 第三台有几条一样的，有的建得早、有的晚
      for (final i in await mac.db.select(mac.db.vaultItems).get()) {
        if (r.nextInt(3) == 0) continue;
        final id = await pc.add('T', password: (await mac.password(i.id))!);
        await pc.db.patchVaultItem(
          id,
          VaultItemsCompanion(
            createdAt: Value(r.nextBool() ? 1 : 9000000000000),
          ),
        );
      }
      final all = {...await mac.visible(), ...await pc.visible()};
      final unchosen = {
        for (final c in await mac.conflicts()) await mac.conflictPassword(c),
      };
      await (flip ? firstMerge(pc, mac) : firstMerge(mac, pc));
      await sync(mac, phone);
      await expectSame([mac, phone, pc]);
      expect(await phone.visible(), containsAll(all));
      expect(
        {for (final c in await phone.conflicts()) await phone.conflictPassword(c)},
        unchosen,
      );
    });
  }
}
