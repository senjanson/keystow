// 同步时不该丢数据、也不该让删掉的东西回来的几种情况。用真实的触发器和合并代码。
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:password_vault/core/crypto/key_derivation.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/database/tables.dart';
import 'package:password_vault/features/categories/domain/category_model.dart';
import 'package:password_vault/features/settings/data/backup_service.dart';
import 'package:password_vault/features/settings/data/bitwarden_importer.dart'
    show BackupImportMode, ImportResult;
import 'package:password_vault/features/sync/data/sync_merge.dart';
import 'package:password_vault/features/sync/data/sync_pause.dart';
import 'package:password_vault/features/sync/data/sync_store.dart';
import 'package:password_vault/features/sync/data/version_vector.dart';
import 'package:password_vault/features/sync/domain/sync_models.dart';
import 'package:password_vault/features/sync/presentation/conflict/conflict_widgets.dart';
import 'package:password_vault/features/sync/service/sync_conflict_service.dart';
import 'package:password_vault/features/sync/service/vault_snapshot.dart';
import 'package:password_vault/features/sync/service/wire.dart';
import 'package:password_vault/features/vault/data/icon_storage.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'service/machines.dart' show MemoryIcons;
import 'sync_store_test.dart' show Device, firstMerge, pull, sync;

const _day = 86400000;

int _ago(int days) => DateTime.now().millisecondsSinceEpoch - days * _day;

Future<void> _gap() => Future<void>.delayed(const Duration(milliseconds: 5));

SyncConflictService _conflicts(Device d) =>
    SyncConflictService(db: d.db, fieldKey: d.key, icons: MemoryIcons());

Future<List<ItemConflict>> _listed(Device d) => _conflicts(d)
    .list((e) => (name: e, isSelf: e == d.name, platform: null));

Future<void> _choose(Device d, ConflictChoice choice) async {
  final c = (await _listed(d)).single;
  expect(
    await _conflicts(d).resolve(c.id, c.revision, choice, DateTime.now()),
    isTrue,
  );
}

Future<Map<String, Object?>> _plain(Device d, String id) async =>
    jsonDecode((await d.items.getDetail(id))!.toEncryptedJson())
        as Map<String, Object?>;

/// 和编辑页保存一样：先取完整内容当 base，再整份交给 update
Future<VaultItemModel?> _save(
  Device d,
  String id, {
  VaultItemDetail? base,
  VaultItemModel Function(VaultItemModel)? item,
  Map<String, Object?> change = const {},
}) async {
  final b = base ?? (await d.items.getDetail(id))!;
  final plain = jsonDecode(b.toEncryptedJson()) as Map<String, Object?>;
  return d.items.update(
    item == null ? b.item : item(b.item),
    jsonEncode({...plain, ...change}),
    base: b,
  );
}

Future<String> _note(Device d, String text) async => (await d.items.create(
      const VaultItemModel(
        id: '',
        title: '笔记',
        type: VaultItemType.secureNote,
        isFavorite: false,
        useCount: 0,
        createdAt: 0,
        updatedAt: 0,
      ),
      jsonEncode({'notes': text}),
    ))
        .id;

/// [itemId] 有一份没选的，用的是自定义图标 [icon]
Future<void> _insertCopy(Device d, String itemId, String icon) async =>
    d.db.into(d.db.syncConflicts).insert(
          SyncConflictsCompanion.insert(
            id: 'copy-$icon',
            itemId: itemId,
            encryptedData: await d.encrypt(
              jsonEncode({
                'type': 0,
                'title': 'A',
                'subtitle': null,
                'iconType': VaultIconType.custom.dbValue,
                'iconValue': icon,
                'createdAt': 1,
                'updatedAt': 1,
                'plain': '{"password":"另一个"}',
              }),
            ),
            updatedAt: 1,
          ),
        );

Future<void> _purge(Device d, String id) async {
  await d.items.delete(id);
  expect(await d.items.deletePermanently(id), isTrue);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Device mac, phone, pc;
  setUp(() {
    mac = Device('mac', 1);
    phone = Device('phone', 2);
    pc = Device('pc', 3);
  });
  tearDown(() => Future.wait([mac.db.close(), phone.db.close(), pc.db.close()]));

  Future<void> expectSame(List<Device> devices) async {
    final first = await devices.first.dump();
    for (final d in devices.skip(1)) {
      expect(await d.dump(), first);
    }
  }

  group('没选的冲突和彻底删除', () {
    /// 两台都有同一份没选的冲突：在用 B，没选的是 A
    Future<String> clash() async {
      final id = await mac.add('争用', password: '原来');
      await sync(mac, phone);
      await mac.edit(id, 'A', at: 100);
      await phone.edit(id, 'B', at: 200);
      await sync(mac, phone);
      expect(await mac.conflicts(), hasLength(1));
      expect(await phone.conflicts(), hasLength(1));
      return id;
    }

    test('B1 一台彻底删除、另一台改过：条目留下，没选的那份也留下', () async {
      final id = await clash();
      await phone.edit(id, 'C', at: 300);
      await _purge(mac, id);
      await sync(mac, phone);
      for (final d in [mac, phone]) {
        expect(await d.password(id), 'C');
        expect(await d.visible(), contains('A'));
        expect(await _listed(d), hasLength(1));
      }
      await expectSame([mac, phone]);
      // 再选一次，两台都消失
      await _choose(mac, ConflictChoice.keepCurrent);
      await sync(mac, phone);
      expect(await mac.conflicts(), isEmpty);
      expect(await phone.conflicts(), isEmpty);
    });

    test('B1 两台各自生成的副本还没互相见过，也一样', () async {
      final id = await mac.add('争用', password: '原来');
      await sync(mac, phone);
      await mac.edit(id, 'A', at: 100);
      await phone.edit(id, 'B', at: 200);
      final fromMac = await mac.store.exportAll();
      final fromPhone = await phone.store.exportAll();
      await mac.store.apply(fromPhone);
      await phone.store.apply(fromMac);
      await phone.edit(id, 'C', at: 300);
      await _purge(mac, id);
      await sync(mac, phone);
      for (final d in [mac, phone]) {
        expect(await d.visible(), contains('A'));
      }
    });

    test('B1 旧版本的库里彻底删除过：再配对时两份都回来', () async {
      final id = await clash();
      await _purge(mac, id);
      // v4 不分是选过了还是跟着条目删的，一律记成 1
      await mac.db.customStatement(
        'UPDATE sync_records SET deleted = 1 WHERE deleted = 2',
      );
      await firstMerge(mac, phone);
      for (final d in [mac, phone]) {
        expect(await d.password(id), 'B');
        expect(await d.visible(), {'A', 'B'});
      }
    });

    test('B1 第三台先收到删除，最后也一样', () async {
      final id = await clash();
      await sync(mac, pc);
      await phone.edit(id, 'C', at: 300);
      await _purge(mac, id);
      await sync(mac, pc);
      expect(await pc.row(id), isNull);
      expect(await pc.conflicts(), isEmpty);
      await sync(mac, phone);
      await sync(mac, pc);
      await sync(pc, phone);
      await expectSame([mac, phone, pc]);
      for (final d in [mac, phone, pc]) {
        expect(await d.visible(), containsAll(['A', 'C']));
      }
    });

    test('B1 已经选过的，条目活下来也不再冒出来', () async {
      final id = await clash();
      await sync(mac, pc);
      await _choose(mac, ConflictChoice.keepCurrent);
      await _purge(mac, id);
      await phone.edit(id, 'C', at: 300);
      await sync(mac, phone);
      await sync(phone, pc);
      for (final d in [mac, phone, pc]) {
        expect(await d.password(id), 'C');
        expect(await d.conflicts(), isEmpty);
      }
    });

    test('B1 没人改过的彻底删除照样清干净', () async {
      final id = await clash();
      await _purge(mac, id);
      await sync(mac, phone);
      for (final d in [mac, phone]) {
        expect(await d.row(id), isNull);
        expect(await d.conflicts(), isEmpty);
      }
    });

    test('B1 条目已经没了的副本不发给别的设备', () async {
      final id = await clash();
      // 以前的版本可能留下这样的副本
      final copy = (await mac.conflicts()).single;
      await _purge(mac, id);
      await mac.db.into(mac.db.syncConflicts).insert(copy);
      final sent = await mac.store.exportAll();
      expect(
        sent.where((s) => s.kind == SyncKinds.conflict && !s.deleted),
        isEmpty,
      );
      expect(await mac.conflicts(), isEmpty);
    });
  });

  group('密码历史', () {
    Map<String, Object?> changed(String old, int at, [String? extra]) => {
          'password': '新',
          'passwordHistory': [
            {'password': old, 'changedAt': at},
            if (extra != null) {'password': extra, 'changedAt': 1},
          ],
        };

    Future<void> write(Device d, String id, Map<String, Object?> change) async =>
        d.items.update(
          (await d.items.getDetail(id))!.item,
          jsonEncode({...await _plain(d, id), ...change}),
        );

    test('B3 两边改成同样的密码：不留副本，两边的历史合在一起', () async {
      final id = await mac.add('A', password: '旧');
      await sync(mac, phone);
      await write(mac, id, changed('旧', 1000, '只有电脑有'));
      await _gap();
      await write(phone, id, changed('旧', 2000, '只有手机有'));
      await sync(mac, phone);
      await expectSame([mac, phone]);
      for (final d in [mac, phone]) {
        expect(await d.conflicts(), isEmpty);
        expect((await _plain(d, id))['passwordHistory'], [
          {'password': '旧', 'changedAt': 2000},
          {'password': '只有手机有', 'changedAt': 1},
          {'password': '只有电脑有', 'changedAt': 1},
        ]);
      }
      await _save(mac, id, change: {'notes': '后来写的备注'});
      await sync(mac, phone);
      expect(await _listed(mac), isEmpty);
      expect(await _listed(phone), isEmpty);
    });
  });

  group('选“两份都留”', () {
    for (final later in ['两份都留', '改用另一份']) {
      test('B64 另一台选了“改用另一份”，较晚选的是$later：两份备注都还在', () async {
        final id = await _note(mac, '原来');
        await sync(mac, phone);
        await _save(mac, id, change: {'notes': '乙'});
        await _gap();
        await _save(phone, id, change: {'notes': '甲'});
        await sync(mac, phone);
        if (later == '两份都留') {
          await _choose(phone, ConflictChoice.useOther);
          await _gap();
          await _choose(mac, ConflictChoice.keepBoth);
        } else {
          await _choose(mac, ConflictChoice.keepBoth);
          await _gap();
          await _choose(phone, ConflictChoice.useOther);
        }
        await sync(mac, phone);
        await expectSame([mac, phone]);
        for (final d in [mac, phone]) {
          final seen = {
            for (final x in await d.items.getAllDetails())
              x.secureNoteData!.notes,
            for (final c in await _listed(d))
              for (final f in c.other.fields) f.value,
          };
          expect(seen, {'甲', '乙'});
        }
      });
    }

    test('B3 三台：合并的先后不同，密码历史也一样', () async {
      final id = await mac.add('A', password: '原来');
      await sync(mac, phone);
      await sync(mac, pc);
      Future<void> change(Device d, String password, String old, int at) async {
        final item = (await d.items.getDetail(id))!.item;
        await d.items.update(
          item,
          jsonEncode({
            'username': 'u',
            'password': password,
            'passwordHistory': [
              {'password': old, 'changedAt': at},
            ],
          }),
        );
        await d.db.patchVaultItem(id, VaultItemsCompanion(updatedAt: Value(at)));
      }

      await change(mac, 'SAME', 'onlyA', 100);
      await change(phone, 'OTHER', 'onlyB', 200);
      await change(pc, 'SAME', 'onlyC', 300);
      await pull(pc, phone);
      await pull(phone, mac);
      await pull(phone, pc);
      await pull(pc, mac);
      for (var i = 0; i < 2; i++) {
        await sync(mac, phone);
        await sync(phone, pc);
        await sync(pc, mac);
      }
      await expectSame([mac, phone, pc]);
      for (final d in [mac, phone, pc]) {
        expect(await d.visible(), {'SAME', 'OTHER', 'onlyA', 'onlyB', 'onlyC'});
      }
    });

    /// 在 [d] 上放一份没选的，内容和条目一样、历史里多一个 [old]
    Future<void> addCopy(Device d, String id, {required String old}) async {
      // 要和存着的一模一样，才算“内容相同”
      final content = (await d.store.exportAll())
          .singleWhere((s) => s.kind == SyncKinds.item && s.id == id)
          .content!;
      await d.db.into(d.db.syncConflicts).insert(
            SyncConflictsCompanion.insert(
              id: 'copy',
              itemId: id,
              updatedAt: 50,
              encryptedData: await d.encrypt(
                jsonEncode({
                  ...content,
                  'updatedAt': 50,
                  'plain': jsonEncode({
                    ...jsonDecode(content['plain']! as String) as Map,
                    'passwordHistory': [
                      {'password': old, 'changedAt': 40},
                    ],
                  }),
                }),
              ),
            ),
          );
    }

    test('B3 旧版本留下的副本里有独有的历史密码：不清掉', () async {
      final id = await mac.add('A', password: 'W');
      await addCopy(mac, id, old: 'Q');
      await sync(mac, phone);
      await phone.db.patchVaultItem(
        id,
        const VaultItemsCompanion(isFavorite: Value(1)),
      );
      await sync(mac, phone);
      for (final d in [mac, phone]) {
        expect((await d.row(id))!.isFavorite, 1);
        expect(await d.conflicts(), hasLength(1));
      }
    });

    test('B3 条目在本机解不开：只收到它的冲突，别的照样同步', () async {
      final id = await mac.add('A', password: 'W');
      await sync(mac, phone);
      await mac.db.customStatement(
        'UPDATE vault_items SET encrypted_data = ?',
        [await phone.encrypt('{}')],
      );
      await addCopy(phone, id, old: 'Q');
      final other = await phone.add('好的', password: 'GOOD');
      await pull(mac, phone);
      expect(await mac.password(other), 'GOOD');
    });

    test('B3 三台：编辑时留下的和合并时留下的是同一份，只问一次', () async {
      final id = await mac.add('A');
      await sync(mac, phone);
      await sync(mac, pc);
      final opened = (await phone.items.getDetail(id))!;
      await _save(mac, id, change: {'notes': 'FROM_A'});
      await sync(mac, phone);
      await _gap();
      await _save(phone, id, base: opened, change: {'notes': 'FROM_B'});
      await _gap();
      await _save(pc, id, change: {'notes': 'FROM_C'});
      await sync(mac, pc);
      await sync(mac, phone);
      await sync(phone, pc);
      await sync(mac, pc);
      for (final d in [mac, phone, pc]) {
        final notes = [
          for (final c in await _listed(d))
            for (final f in c.other.fields)
              if (f.key == 'notes') f.value,
        ];
        expect(notes.where((n) => n == 'FROM_A'), hasLength(1));
      }
    });

    test('B3 三台：和现在一样的那份不留着，改了备注也不会冒出来', () async {
      final id = await mac.add('A', password: '原来');
      await sync(mac, phone);
      await sync(mac, pc);
      await mac.edit(id, 'SAME', at: 100);
      await phone.edit(id, 'OTHER', at: 200);
      await pc.edit(id, 'SAME', at: 300);
      await sync(mac, phone);
      await sync(mac, pc);
      await sync(phone, pc);
      await sync(mac, phone);
      await _choose(mac, ConflictChoice.keepCurrent);
      await _save(mac, id, change: {'notes': '新备注'});
      await sync(mac, phone);
      await sync(mac, pc);
      for (final d in [mac, phone, pc]) {
        expect(await d.conflicts(), isEmpty);
        expect(await d.password(id), 'SAME');
        expect(await d.visible(), contains('OTHER'));
      }
      await expectSame([mac, phone, pc]);
    });

    test('B64 两台都选“两份都留”：不再冒出冲突', () async {
      final id = await _note(mac, '原来');
      await sync(mac, phone);
      await _save(mac, id, change: {'notes': '乙'});
      await _gap();
      await _save(phone, id, change: {'notes': '甲'});
      await sync(mac, phone);
      await _choose(mac, ConflictChoice.keepBoth);
      await _gap();
      await _choose(phone, ConflictChoice.keepBoth);
      await sync(mac, phone);
      await expectSame([mac, phone]);
      expect(await mac.conflicts(), isEmpty);
      expect(await mac.items.getAllDetails(), hasLength(2));
    });
  });

  test('联动计数和“跟着条目删的”标记能过协议校验，别的写法不收', () {
    Map<String, Object?> record(String counter, [Object? gone]) => {
          'k': SyncKinds.conflict,
          'id': 'x',
          'cv': {'0123456789abcdef': 1},
          'mv': {counter: 1},
          if (gone != null) 'd': gone,
        };
    for (final ok in ['0123456789abcdef-c', '0123456789abcdef-01234567-c']) {
      final s = parseRecords([record(ok, 2)]).single;
      expect(s.withItem, isTrue);
      expect(s.toJson(), record(ok, 2));
      expect(parseRecords([record(ok)]).single.withItem, isFalse);
    }
    for (final bad in [
      record('0123456789abcdef-d'),
      record('0123456789abcdef-c-c'),
      record('0123456789abcdef', 1),
      record('0123456789abcdef', '2'),
      {
        ...record('0123456789abcdef', 2),
        'c': <String, Object?>{},
        'm': <String, Object?>{},
      },
    ]) {
      expect(() => parseRecords([bad]), throwsA(isA<WireException>()));
    }
  });

  group('编辑页保存', () {
    test('B70 只换了分类：另一台的新密码不受影响', () async {
      final cat = await mac.categories
          .create(const CategoryModel(id: '', name: '工作', sortOrder: 0));
      final id = await mac.add('A', password: 'OLD');
      await sync(mac, phone);
      await _save(mac, id, change: {'password': 'NEW'});
      await _gap();
      final saved =
          await _save(phone, id, item: (i) => i.copyWith(categoryId: cat.id));
      expect(saved!.categoryId, cat.id);
      await sync(mac, phone);
      await expectSame([mac, phone]);
      for (final d in [mac, phone]) {
        expect(await d.password(id), 'NEW');
        expect((await d.row(id))!.categoryId, cat.id);
        expect(await d.conflicts(), isEmpty);
      }
    });

    test('B70 什么都没改就保存：不算改过', () async {
      final id = await mac.add('A', password: 'OLD');
      await sync(mac, phone);
      await _save(mac, id, change: {'password': 'NEW'});
      await _gap();
      final before = await phone.row(id);
      await _save(phone, id);
      expect(await phone.row(id), before);
      await sync(mac, phone);
      for (final d in [mac, phone]) {
        expect(await d.password(id), 'NEW');
        expect(await d.conflicts(), isEmpty);
      }
    });

    test('B70 改了密码或备注，照样算改过', () async {
      final id = await mac.add('A', password: 'OLD');
      await sync(mac, phone);
      await _save(mac, id, change: {'notes': '备注'});
      await sync(mac, phone);
      expect((await _plain(phone, id))['notes'], '备注');
    });

    test('B71 没改就保存，不会找回另一台彻底删除的', () async {
      final id = await mac.add('A');
      await sync(mac, phone);
      final opened = (await mac.items.getDetail(id))!;
      await _purge(phone, id);
      await sync(mac, phone);
      expect(await _save(mac, id, base: opened), isNull);
      await sync(mac, phone);
      expect(await mac.row(id), isNull);
      expect(await phone.row(id), isNull);
    });

    test('B71 没改就保存，不会把废纸篓里的拿出来；改过的照旧拿出来', () async {
      final id = await mac.add('A');
      await sync(mac, phone);
      final opened = (await mac.items.getDetail(id))!;
      await phone.items.delete(id);
      await sync(mac, phone);
      await _save(mac, id, base: opened);
      expect((await mac.row(id))!.deletedAt, isNotNull);
      await _save(mac, id, base: opened, change: {'notes': 'x'});
      expect((await mac.row(id))!.deletedAt, isNull);
    });
  });

  group('彻底删除和删分类', () {
    test('D16 另一台只删了分类，彻底删除的登录不回来', () async {
      final cat = await mac.categories
          .create(const CategoryModel(id: '', name: '工作', sortOrder: 0));
      final id = await mac.add('A', category: cat.id);
      await sync(mac, phone);
      await _purge(mac, id);
      await phone.categories.delete(cat.id);
      await sync(mac, phone);
      expect(await mac.row(id), isNull);
      expect(await phone.row(id), isNull);
    });

    test('D16 分类是从别的设备同步来时删的，也一样', () async {
      final cat = await mac.categories
          .create(const CategoryModel(id: '', name: '工作', sortOrder: 0));
      final id = await mac.add('A', category: cat.id);
      await sync(mac, phone);
      await sync(mac, pc);
      await _purge(mac, id);
      await phone.categories.delete(cat.id);
      await sync(phone, pc);
      await sync(pc, mac);
      await sync(mac, phone);
      for (final d in [mac, phone, pc]) {
        expect(await d.row(id), isNull);
      }
    });

    test('D16 上级分类被删，不会让彻底删除的子分类回来', () async {
      final top = await mac.categories
          .create(const CategoryModel(id: '', name: '上', sortOrder: 0));
      final sub = await mac.categories.create(
        CategoryModel(id: '', name: '下', sortOrder: 0, parentId: top.id),
      );
      await sync(mac, phone);
      await mac.categories.delete(sub.id);
      await phone.categories.delete(top.id);
      await sync(mac, phone);
      expect(await mac.categories.getAll(), isEmpty);
      expect(await phone.categories.getAll(), isEmpty);
    });

    test('D16 自己动过状态的照旧留下', () async {
      final cat = await mac.categories
          .create(const CategoryModel(id: '', name: '工作', sortOrder: 0));
      final id = await mac.add('A', category: cat.id);
      await sync(mac, phone);
      await _purge(mac, id);
      await phone.categories.delete(cat.id);
      await phone.items
          .toggleFavorite((await phone.items.getDetail(id))!.item);
      await sync(mac, phone);
      await expectSame([mac, phone]);
      expect((await mac.row(id))!.isFavorite, 1);
    });
  });

  test('D18 两台先后删除，按较晚的一次算', () async {
    final id = await mac.add('A', password: '旧');
    await sync(mac, phone);
    await mac.db
        .patchVaultItem(id, VaultItemsCompanion(deletedAt: Value(_ago(29))));
    await phone.edit(id, '新');
    final late = _ago(1);
    await phone.db
        .patchVaultItem(id, VaultItemsCompanion(deletedAt: Value(late)));
    await sync(mac, phone);
    for (final d in [mac, phone]) {
      expect((await d.row(id))!.deletedAt, late);
    }
  });

  group('备份和恢复', () {
    final salt = base64Encode(List.filled(16, 7));
    // 图标目录只取一次，整组共用一个
    const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
    late Directory iconDir;
    setUpAll(() async {
      iconDir = await Directory.systemTemp.createTemp('pv_backup_icons');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(pathChannel, (_) async => iconDir.path);
    });
    tearDownAll(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(pathChannel, null);
      await iconDir.delete(recursive: true);
    });
    setUp(() async {
      SharedPreferences.setMockInitialValues({'vault_salt': salt});
      final keys =
          await KeyDerivationService.deriveKeys(password: 'pw', saltBase64: salt);
      // 库的字段密钥要等于主密码派生的，备份才能用主密码解开
      mac.key.setAll(0, keys.fieldKey);
    });

    Future<Uint8List> backup() =>
        BackupService.generateBackupBytes(mac.items, mac.categories, mac.key);
    Future<ImportResult> restore(
      Uint8List bytes,
      Device to, [
      BackupImportMode mode = BackupImportMode.overwrite,
    ]) =>
        BackupService.import(bytes, 'pw', to.items, to.categories, mode: mode);

    for (final mode in BackupImportMode.values) {
      test('C19 没选的那份也在备份里，恢复后还能选（${mode.name}）', () async {
        final id = await mac.add('A', password: 'old');
        await sync(mac, phone);
        await mac.edit(id, 'MAC', at: 100);
        await phone.edit(id, 'PHONE', at: 200);
        await sync(mac, phone);
        final r = await restore(await backup(), pc, mode);
        expect(r.errors, isEmpty);
        expect(await pc.visible(), containsAll(['MAC', 'PHONE']));
        expect(await _listed(pc), hasLength(1));
        await _choose(pc, ConflictChoice.useOther);
        expect(await pc.password(id), 'MAC');
      });
    }

    test('C19 冲突变了，指纹也跟着变；没有冲突时内容和以前一样', () async {
      Future<PreparedBackup> prepare() =>
          BackupService.prepareBackup(mac.items, mac.categories, mac.key);
      final id = await mac.add('A', password: 'old');
      await sync(mac, phone);
      expect((jsonDecode((await prepare()).payload) as Map).keys,
          ['items', 'categories']);
      await mac.edit(id, 'MAC', at: 100);
      await phone.edit(id, 'PHONE', at: 200);
      await sync(mac, phone);
      final before = (await prepare()).fingerprint;
      await mac.db.delete(mac.db.syncConflicts).go();
      expect((await prepare()).fingerprint, isNot(before));
    });

    test('C19 没选的那份用的自定义图标也在备份里', () async {
      await IconStorage.saveImage(
        img.encodePng(img.Image(width: 2, height: 2)),
        'other.png',
      );
      final id = await mac.add('A');
      await mac.db.into(mac.db.syncConflicts).insert(
            SyncConflictsCompanion.insert(
              id: 'x',
              itemId: id,
              encryptedData: await mac.encrypt(
                jsonEncode({
                  'type': 0,
                  'title': 'A',
                  'subtitle': null,
                  'iconType': VaultIconType.custom.dbValue,
                  'iconValue': 'other.png',
                  'createdAt': 1,
                  'updatedAt': 1,
                  'plain': '{"password":"另一个"}',
                }),
              ),
              updatedAt: 1,
            ),
          );
      final bytes = await backup();
      final file = await IconStorage.getFile('other.png');
      await file.delete();
      await restore(bytes, pc);
      expect(await pc.conflicts(), hasLength(1));
      expect(await file.exists(), isTrue);
    });

    test('C19 读备份内容的途中选了“两份都留”，也不会漏掉一份', () async {
      final id = await mac.add('A', password: 'old');
      await sync(mac, phone);
      await mac.edit(id, 'MAC', at: 100);
      await phone.edit(id, 'PHONE', at: 200);
      await sync(mac, phone);
      final prepared = await BackupService.prepareBackup(
        _ChoosingRepository(mac),
        mac.categories,
        mac.key,
      );
      expect(await mac.conflicts(), isEmpty);
      expect(prepared.payload, allOf(contains('MAC'), contains('PHONE')));
    });

    test('C19 备份里坏掉的冲突跳过，条目照常恢复', () async {
      final id = await mac.add('A');
      for (final (i, plain) in ['不是 JSON', '[]', '{"type":9}'].indexed) {
        await mac.db.into(mac.db.syncConflicts).insert(
              SyncConflictsCompanion.insert(
                id: 'bad$i',
                itemId: id,
                encryptedData: await mac.encrypt(plain),
                updatedAt: 1,
              ),
            );
      }
      await mac.db.into(mac.db.syncConflicts).insert(
            SyncConflictsCompanion.insert(
              id: 'unreadable',
              itemId: id,
              encryptedData: 'z',
              updatedAt: 1,
            ),
          );
      expect(
        await _conflicts(mac).referencedIcons(skipUnreadable: true),
        isEmpty,
      );
      final r = await restore(await backup(), pc);
      expect(r.imported, 1);
      expect(await pc.conflicts(), isEmpty);
    });

    test('C20 追加时找回了同步过又彻底删除的：先停下来问', () async {
      final id = await mac.add('A', password: 'OLD');
      await sync(mac, phone);
      final bytes = await backup();
      await restore(bytes, mac, BackupImportMode.merge);
      expect(await isSyncPaused(mac.db), isFalse, reason: '都还在，没有写入');
      await _purge(mac, id);
      await restore(bytes, mac, BackupImportMode.merge);
      expect(await mac.password(id), 'OLD');
      expect(await isSyncPaused(mac.db), isTrue);
    });

    test('C20 停不下来时不写入', () async {
      final id = await mac.add('A', password: 'OLD');
      await sync(mac, phone);
      final bytes = await backup();
      await _purge(mac, id);
      await mac.db.customStatement(
        'CREATE TRIGGER no_pause BEFORE INSERT ON app_settings '
        "BEGIN SELECT RAISE(ABORT, 'x'); END",
      );
      final r = await restore(bytes, mac, BackupImportMode.merge);
      expect((r.imported, r.errors.length), (0, 1));
      expect(await mac.row(id), isNull);
    });

    test('C19 恢复后再选一次“两份都留”：上次拆出来的改过了，也不丢这一份', () async {
      final id = await _note(mac, '原来');
      await sync(mac, phone);
      await _save(mac, id, change: {'notes': '乙'});
      await _gap();
      await _save(phone, id, change: {'notes': '甲'});
      await sync(mac, phone);
      final bytes = await backup();
      Future<List<String>> notes() async => [
            for (final d in await mac.items.getAllDetails())
              d.secureNoteData!.notes,
          ]..sort();

      await _choose(mac, ConflictChoice.keepBoth);
      await restore(bytes, mac);
      await _choose(mac, ConflictChoice.keepBoth);
      expect(await notes(), ['乙', '甲']..sort(), reason: '没改过的不多出一条');

      final split = (await mac.items.getAllDetails())
          .singleWhere((d) => d.item.id != id)
          .item
          .id;
      await _save(mac, split, change: {'notes': '丙'});
      await restore(bytes, mac);
      await _choose(mac, ConflictChoice.keepBoth);
      expect(await notes(), ['丙', '乙', '甲']..sort());
    });

    test('上次拆出来的那条在废纸篓里，再选一次“两份都留”会放回来', () async {
      final id = await _note(mac, '原来');
      await sync(mac, phone);
      await _save(mac, id, change: {'notes': '乙'});
      await _gap();
      await _save(phone, id, change: {'notes': '甲'});
      await sync(mac, phone);
      final bytes = await backup();
      await _choose(mac, ConflictChoice.keepBoth);
      final split = (await mac.items.getAllDetails())
          .singleWhere((d) => d.item.id != id)
          .item
          .id;
      await mac.items.delete(split);
      await restore(bytes, mac);
      await _choose(mac, ConflictChoice.keepBoth);
      expect((await mac.row(split))!.deletedAt, isNull);
      expect(await mac.conflicts(), isEmpty);
    });

    test('恢复时换掉的图标，没选的那份还在用就不删', () async {
      for (final name in ['used.png', 'free.png']) {
        await IconStorage.saveImage(
          img.encodePng(img.Image(width: 2, height: 2)),
          name,
        );
      }
      final a = await mac.add('A');
      final b = await mac.add('B');
      final bytes = await backup();
      for (final (id, icon) in [(a, 'used.png'), (b, 'free.png')]) {
        await mac.db.patchVaultItem(
          id,
          VaultItemsCompanion(
            iconType: Value(VaultIconType.custom.dbValue),
            iconValue: Value(icon),
          ),
        );
      }
      await _insertCopy(mac, a, 'used.png');
      await restore(bytes, mac);
      expect((await mac.row(a))!.iconValue, isNull);
      expect(await (await IconStorage.getFile('used.png')).exists(), isTrue);
      expect(await (await IconStorage.getFile('free.png')).exists(), isFalse);
    });

    test('C20 追加的都是没同步过的：不用停', () async {
      await mac.add('A');
      await restore(await backup(), pc, BackupImportMode.merge);
      expect(await isSyncPaused(pc.db), isFalse);
    });

    for (final trash in [false, true]) {
      test('D17 恢复后更新其他设备：对方${trash ? '删进废纸篓' : '彻底删除'}的也回来', () async {
        final id = await mac.add('A', password: 'p1');
        await sync(mac, phone);
        final bytes = await backup();
        await (trash ? phone.items.delete(id) : _purge(phone, id));
        await restore(bytes, mac);
        await sync(mac, phone);
        await expectSame([mac, phone]);
        for (final d in [mac, phone]) {
          expect(await d.password(id), 'p1');
          expect((await d.row(id))!.deletedAt, isNull);
        }
      });
    }
  });

  group('不认识的字段', () {
    const future = {
      'username': 'u',
      'password': 'p',
      'passkey': {'id': 1},
      'customFields': [
        {'name': '问题', 'value': '答案', 'hidden': false, 'kind': 'date'},
        {'name': '另一个', 'value': 'x', 'hidden': false},
      ],
      'passwordHistory': [
        {'password': '旧', 'changedAt': 5, 'by': 'mac'},
      ],
    };

    Future<String> add() async => (await mac.items.create(
          const VaultItemModel(
            id: '',
            title: 'A',
            type: VaultItemType.login,
            isFavorite: false,
            useCount: 0,
            createdAt: 0,
            updatedAt: 0,
          ),
          jsonEncode(future),
        ))
            .id;

    test('D20 编辑页改标题和自定义字段后都还在', () async {
      final id = await add();
      final base = (await mac.items.getDetail(id))!;
      // 表单只知道自己有的字段
      Future<void> save(String title, List<CustomField> fields) async =>
          mac.items.update(
            base.item.copyWith(title: title),
            jsonEncode(LoginData(
              username: 'u',
              password: '新',
              customFields: fields,
            ).toJson()),
            base: base,
          );
      await save('B', const [
        CustomField(name: '问题', value: '改了'),
        CustomField(name: '另一个', value: 'x'),
      ]);
      final plain = await _plain(mac, id);
      expect((await mac.row(id))!.title, 'B');
      expect(plain['passkey'], {'id': 1});
      expect(plain['customFields'], [
        {'name': '问题', 'value': '改了', 'hidden': false, 'kind': 'date'},
        {'name': '另一个', 'value': 'x', 'hidden': false},
      ]);
      expect((plain['passwordHistory']! as List).last,
          {'password': '旧', 'changedAt': 5, 'by': 'mac'});
    });

    test('D20 表单什么都没改，不会因为不认识的字段算成改过', () async {
      final id = await add();
      final base = (await mac.items.getDetail(id))!;
      final before = await mac.row(id);
      await mac.items.update(
        base.item,
        jsonEncode(const LoginData(
          username: 'u',
          password: 'p',
          customFields: [
            CustomField(name: '问题', value: '答案'),
            CustomField(name: '另一个', value: 'x'),
          ],
        ).toJson()),
        base: base,
      );
      expect(await mac.row(id), before);
    });

    test('D20 备份里也有', () async {
      SharedPreferences.setMockInitialValues({'vault_salt': 'x'});
      await add();
      final prepared =
          await BackupService.prepareBackup(mac.items, mac.categories, mac.key);
      final item = ((jsonDecode(prepared.payload) as Map)['items'] as List).single
          as Map;
      expect(jsonDecode(item['plainJson'] as String), containsPair('passkey', {'id': 1}));
    });

    test('D20 四种类型都留着', () {
      for (final type in VaultItemType.values) {
        final detail = VaultItemDetail.fromDecryptedJson(
          VaultItemModel(
            id: '',
            title: '',
            type: type,
            isFavorite: false,
            useCount: 0,
            createdAt: 0,
            updatedAt: 0,
          ),
          '{"notes":"n","later":[1]}',
        );
        final out = jsonDecode(detail.toEncryptedJson()) as Map;
        expect(out['later'], [1], reason: type.name);
        expect(out['notes'], 'n');
      }
    });

    test('D23 冲突页默认遮住，认识的照旧', () {
      expect(isSecretField('pin'), isTrue);
      expect(isSecretField('password'), isTrue);
      expect(isSecretField('hidden:口令'), isTrue);
      for (final key in ['title', 'username', 'urls', 'notes', 'email', 'icon',
          'expMonth', 'custom:问题']) {
        expect(isSecretField(key), isFalse, reason: key);
      }
    });
  });

  test('看着冲突时条目被扔进废纸篓：不算选过，也不多出一条', () async {
    for (final choice in ConflictChoice.values) {
      final id = await mac.add('A', password: '原来');
      await sync(mac, phone);
      await mac.edit(id, 'MAC', at: 100);
      await phone.edit(id, 'PHONE', at: 200);
      await sync(mac, phone);
      final shown = (await _listed(mac)).single;
      final before = (await mac.db.select(mac.db.vaultItems).get()).length;
      await mac.items.delete(id);
      expect(
        await _conflicts(mac)
            .resolve(shown.id, shown.revision, choice, DateTime.now()),
        isFalse,
      );
      expect(await mac.db.select(mac.db.vaultItems).get(), hasLength(before));
      await mac.items.restore(id);
      expect((await _listed(mac)).single.id, shown.id);
      await _choose(mac, ConflictChoice.keepCurrent);
    }
  });

  group('撤销时没选的那份的图标', () {
    late MemoryIcons icons;
    late VaultSnapshots snapshots;
    final now = DateTime.now();
    setUp(() {
      icons = MemoryIcons();
      snapshots = VaultSnapshots(
        db: mac.db,
        fieldKey: mac.key,
        store: mac.store,
        icons: icons,
      );
    });
    Future<Set<String>> undo() =>
        snapshots.restore(selfId: 'mac', now: now);

    test('条目和图标都没了，撤销后一起回来', () async {
      final id = await mac.add('A');
      await _insertCopy(mac, id, 'copy.png');
      icons.files['copy.png'] = Uint8List.fromList([1, 2]);
      await snapshots.take(peerId: 'p', selfId: 'mac', now: now);
      await snapshots.markMerged();
      await _purge(mac, id);
      icons.files.clear();
      await undo();
      expect(await mac.conflicts(), hasLength(1));
      expect(icons.files['copy.png'], [1, 2]);
    });

    test('合并带进来的那份撤销后没了，图标也交出去清理', () async {
      final id = await mac.add('A');
      await snapshots.take(peerId: 'p', selfId: 'mac', now: now);
      await _insertCopy(mac, id, 'theirs.png');
      await snapshots.markMerged();
      expect(await undo(), {'theirs.png'});
      expect(await mac.conflicts(), isEmpty);
    });
  });

  test('三台同一时刻改的：合并的先后不同，最后选中的也一样', () {
    SyncRecordState state(String device, String title, String password,
            [List<String> history = const []]) =>
        SyncRecordState(
          kind: SyncKinds.item,
          id: 'x',
          contentVersion: VersionVector({device: 1}),
          metaVersion: VersionVector({device: 1}),
          content: {
            'type': 0,
            'title': title,
            'subtitle': null,
            'iconType': 0,
            'iconValue': null,
            'createdAt': 1,
            'updatedAt': 5,
            'plain': canonicalJson({
              'password': password,
              if (history.isNotEmpty)
                'passwordHistory': [
                  for (final h in history) {'password': h, 'changedAt': 1},
                ],
            }),
          },
          meta: const {'deletedAt': null},
          editor: device,
        );
    final all = [
      state('mac', '2', 'z'),
      state('phone', '1', 'z'),
      state('pc', '3', 'a', ['旧']),
    ];
    final results = {
      for (final [a, b, c] in const [
        [0, 1, 2], [0, 2, 1], [1, 2, 0], [2, 1, 0], [1, 0, 2], [2, 0, 1],
      ])
        canonicalJson(
          mergeRecord(mergeRecord(all[a], all[b]).state, all[c]).state.toJson(),
        ),
    };
    expect(results, hasLength(1));
  });

  test('D24 看撤销期限时不读整份快照', () async {
    final seen = <String>[];
    final db = AppDatabase(
      NativeDatabase.memory().interceptWith(_Statements(seen)),
    );
    addTearDown(db.close);
    final key = Uint8List.fromList(List.filled(32, 1));
    final snapshots = VaultSnapshots(
      db: db,
      fieldKey: key,
      store: SyncStore(db: db, fieldKey: key, deviceId: 'mac'),
      icons: MemoryIcons(),
    );
    final now = DateTime.now();
    expect(await snapshots.undoUntil(now), isNull);
    await snapshots.take(peerId: 'p', selfId: 'mac', now: now);
    seen.clear();
    expect(
      await snapshots.undoUntil(now),
      DateTime.fromMillisecondsSinceEpoch(now.millisecondsSinceEpoch)
          .add(snapshotLifetime),
    );
    expect(seen, isNotEmpty);
    for (final sql in seen) {
      expect(sql, isNot(anyOf(contains('*'), contains('encrypted_data'))));
    }
  });
}

/// 读完条目时，用户刚好选了“两份都留”
class _ChoosingRepository extends VaultRepository {
  _ChoosingRepository(this.device)
      : super(db: device.db, fieldKey: device.key);
  final Device device;

  @override
  Future<List<VaultItemDetail>> getAllDetails({
    bool includeTrash = false,
  }) async {
    final details = await super.getAllDetails(includeTrash: includeTrash);
    await _choose(device, ConflictChoice.keepBoth);
    return details;
  }
}

class _Statements extends QueryInterceptor {
  _Statements(this.seen);
  final List<String> seen;

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    seen.add(statement);
    return super.runSelect(executor, statement, args);
  }
}
