import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/core/crypto/field_encryptor.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/sync/domain/sync_models.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

import 'machines.dart';

void main() {
  late Machine mac;
  late Machine ios;
  Future<void> two(World w) async {
    mac = await w.machine('Mac');
    ios = await w.machine('手机', platform: DevicePlatform.ios);
  }

  Future<MergePreview> preview(World w) async {
    await ios.service.pairWithCode(await w.showCode(mac));
    await w.confirmScan(ios, mac);
    return (await ios.reaches<PairingPreview>()).preview;
  }

  Future<void> merge(World w) async {
    await ios.service.confirmMerge();
    await w.finish(ios, mac);
  }

  lanTest('四项全同的合成一条，部分相同的两条都留，数字和结果对得上', (w) async {
    await two(w);
    final early = await mac.add('GitHub', notes: '电脑上的备注');
    await mac.patch(early, const VaultItemsCompanion(createdAt: Value(1000)));
    final late = await ios.add(
      'GitHub',
      extra: {
        'passwordHistory': [
          {'password': '旧的', 'changedAt': 5},
        ],
        'totp': 'JBSWY3DPEHPK3PXP',
      },
    );
    await ios.patch(late, const VaultItemsCompanion(isFavorite: Value(1)));
    await mac.add('Gmail', password: '1');
    await ios.add('Gmail', password: '2');
    await mac.add('只在电脑');
    await ios.add('只在手机');
    final trashed = await ios.add('扔掉的');
    await ios.items.delete(trashed);

    final p = await preview(w);
    expect((p.localTotal, p.remoteTotal), (3, 3));
    expect((p.onlyLocal, p.onlyRemote, p.same, p.mergedTotal), (2, 2, 1, 5));
    expect(p.similar.single.title, 'Gmail');
    expect(p.similar.single.diff, SimilarDiff.password);

    await merge(w);
    expect(
      await mac.titles(),
      ['GitHub', 'Gmail', 'Gmail', '只在手机', '只在电脑'],
    );
    // 留下较早建的，另一条有的补进来
    for (final m in [mac, ios]) {
      expect(await m.row(late), isNull);
      final kept = await m.plain(early);
      expect(kept['notes'], '电脑上的备注');
      expect(kept['totp'], 'JBSWY3DPEHPK3PXP');
      expect((kept['passwordHistory']! as List).single, containsPair('password', '旧的'));
      expect((await m.row(early))!.isFavorite, 1);
    }
  });

  lanTest('备注不一样的不合，免得丢掉一份', (w) async {
    await two(w);
    await mac.add('A', notes: '一');
    await ios.add('A', notes: '二');
    final p = await preview(w);
    expect(p.same, 0);
    expect(p.similar.single.diff, SimilarDiff.other);
    await merge(w);
    expect(await mac.titles(), ['A', 'A']);
  });

  /// Mac 和手机有一条还没选的冲突（'LOSER' 没被采用），再配第三台
  Future<(String, Machine)> unresolvedThenThird(World w) async {
    await two(w);
    final id = await mac.add('A', password: '原来');
    await w.pairByScan(ios, mac);
    await w.clash(
      mac,
      ios,
      id,
      onA: {'password': 'LOSER'},
      onB: {'password': 'X'},
    );
    return (id, await w.machine('第三台'));
  }

  Future<void> pairMacWith(World w, Machine third) async {
    await mac.service.pairWithCode(await w.showCode(third));
    await w.confirmScan(mac, third);
    await mac.reaches<PairingPreview>();
    await mac.service.confirmMerge();
    await w.finish(mac, third);
  }

  Future<List<String>> unchosen(Machine m) async => [
        for (final c in await m.service.conflicts())
          c.other.fields.firstWhere((f) => f.key == 'password').value,
      ];

  for (final (name, createdAt) in [('较早', 1000), ('较晚', 9000000000000)]) {
    lanTest('还有冲突没选的条目不和重复的合，另一个密码留着（对方那条$name建）', (w) async {
      final (id, third) = await unresolvedThenThird(w);
      final same = await third.add('A', password: 'X');
      await third.patch(
        same,
        VaultItemsCompanion(createdAt: Value(createdAt)),
      );
      await pairMacWith(w, third);
      for (final m in [mac, ios, third]) {
        await until(() async => (await m.titles()).length == 2, '两条都在');
        await until(() => m.service.state.value.conflicts == 1, '冲突还在');
        expect(await unchosen(m), ['LOSER']);
        expect(await m.row(id), isNotNull);
      }
      expect(await mac.titles(), ['A', 'A']);
    });
  }

  lanTest('解除后对方把条目彻底删了，再配对时条目和没选的那份一起回来', (w) async {
    await two(w);
    final id = await mac.add('A', password: '原来');
    await w.pairByScan(ios, mac);
    await w.clash(
      mac,
      ios,
      id,
      onA: {'password': 'LOSER'},
      onB: {'password': 'X'},
    );
    await mac.service.removePeer(ios.id);
    await until(() => !ios.knows(mac), '手机也解除');
    await ios.items.delete(id);
    await ios.items.deletePermanently(id);
    await w.pairByScan(ios, mac);
    for (final m in [mac, ios]) {
      expect((await m.plain(id))['password'], 'X');
      await until(() => m.service.state.value.conflicts == 1, '冲突还在');
      expect(await unchosen(m), ['LOSER']);
    }
  });

  lanTest('解除后在一台上选过的冲突，再配对不会又冒出来', (w) async {
    await two(w);
    final id = await mac.add('A', password: '原来');
    await w.pairByScan(ios, mac);
    await w.clash(
      mac,
      ios,
      id,
      onA: {'password': 'LOSER'},
      onB: {'password': 'X'},
    );
    await mac.service.removePeer(ios.id);
    await until(() => !ios.knows(mac), '手机也解除');
    await ios.service.resolveConflict(
      (await ios.service.conflicts()).single,
      ConflictChoice.keepCurrent,
    );
    await w.pairByScan(ios, mac);
    for (final m in [mac, ios]) {
      await until(() => m.service.state.value.conflicts == 0, '没有冲突');
      expect('${(await m.plain(id))['passwordHistory']}', contains('LOSER'));
    }
  });

  lanTest('自己就有两条一样的，不会都并进对方那一条', (w) async {
    await two(w);
    await ios.add('A');
    await ios.add('A');
    await mac.add('A');
    final p = await preview(w);
    expect((p.same, p.onlyLocal, p.mergedTotal), (1, 1, 2));
    await merge(w);
    expect(await mac.titles(), ['A', 'A']);
  });

  lanTest('同名分类合成一个，条目跟着走', (w) async {
    await two(w);
    final a = await mac.addCategory('工作');
    final b = await ios.addCategory('工作');
    await ios.addCategory('生活');
    final x = await mac.add('x', category: a);
    final y = await ios.add('y', category: b);
    await preview(w);
    await merge(w);
    final names = [for (final c in await mac.db.getAllCategories()) c.name]
      ..sort();
    expect(names, ['工作', '生活']);
    expect(
      (await mac.row(x))!.categoryId,
      (await mac.row(y))!.categoryId,
    );
    expect((await mac.row(x))!.categoryId, isNotNull);
  });

  lanTest('合并写到一半出错：本机原样，两边都没配上', (w) async {
    await two(w);
    await mac.add('a');
    await ios.add('b');
    await preview(w);
    final before = await ios.dump();
    // 快照写进去之后、条目写进去时出错
    await ios.db.customStatement(
      'CREATE TRIGGER boom BEFORE INSERT ON vault_items '
      "BEGIN SELECT RAISE(ABORT, 'boom'); END",
    );
    await ios.service.confirmMerge();
    expect((await ios.reaches<PairingFailed>()).error, PairingError.failed);
    await mac.reaches<PairingFailed>();
    expect(await ios.dump(), before);
    expect(ios.service.state.value.peers, isEmpty);
    await until(() => mac.service.state.value.peers.isEmpty, '电脑也没留下');
    expect(ios.service.state.value.undoUntil, isNull);
    await until(() => mac.service.state.value.undoUntil == null, '快照清掉');
    await ios.db.customStatement('DROP TRIGGER boom');
  });

  group('撤销', () {
    lanTest('恢复成合并前；之后在本机新增、改过的留着', (w) async {
      await two(w);
      final same1 = await mac.add('同一条');
      await mac.patch(same1, const VaultItemsCompanion(createdAt: Value(1000)));
      final same2 = await ios.add('同一条');
      final own = await ios.add('原来的');
      final deleted = await ios.add('后来删的');
      final theirs = await mac.add('对方的');
      final theirsEdited = await mac.add('对方的，我改过');
      await preview(w);
      await merge(w);
      expect(ios.service.state.value.undoUntil, isNotNull);

      final added = await ios.add('合并后新增');
      await ios.edit(theirsEdited, change: {'password': '新'});
      await ios.items.delete(deleted);
      await ios.items.deletePermanently(deleted);
      // 对方改了我原来的：撤销后回到合并前
      await mac.edit(own, change: {'password': '对方改的'});
      await until(
        () async => (await ios.plain(own))['password'] == '对方改的',
        '对方的修改到手机',
      );

      await ios.service.undoFirstMerge();
      expect(ios.service.state.value.peers, isEmpty);
      expect(ios.service.state.value.undoUntil, isNull);
      expect(await ios.row(theirs), isNull);
      expect(await ios.row(same1), isNull);
      expect(await ios.row(same2), isNotNull);
      expect((await ios.plain(own))['password'], 'p');
      expect(await ios.row(added), isNotNull);
      expect((await ios.plain(theirsEdited))['password'], '新');
      expect((await ios.row(deleted))!.deletedAt, isNotNull);

      // 对方不受影响，而且也断开了
      await until(() => mac.service.state.value.peers.isEmpty, '电脑也解除');
      expect(await mac.row(theirs), isNotNull);
      expect((await mac.plain(own))['password'], '对方改的');
    });

    lanTest('电脑那边撤销也一样', (w) async {
      await two(w);
      await mac.add('电脑');
      final dup = await mac.add('重复');
      final first = await ios.add('重复');
      await ios.patch(first, const VaultItemsCompanion(createdAt: Value(1000)));
      await ios.add('手机');
      final before = await mac.dump();
      await preview(w);
      await merge(w);
      expect(await mac.row(dup), isNull);
      await mac.service.undoFirstMerge();
      expect(await mac.dump(), before);
    });

    lanTest('撤销后再配对，谁的都不丢', (w) async {
      await two(w);
      final shared = await ios.add('共同');
      final gone = await mac.add('电脑的');
      await preview(w);
      await merge(w);
      await mac.edit(shared, change: {'password': '电脑改的'});
      await until(
        () async => (await ios.plain(shared))['password'] == '电脑改的',
        '修改到手机',
      );
      await ios.service.undoFirstMerge();
      await until(() => mac.service.state.value.peers.isEmpty, '电脑也解除');
      await ios.edit(shared, change: {'password': '手机改的'});

      await preview(w);
      await merge(w);
      expect(await mac.row(gone), isNotNull);
      expect(await ios.row(gone), isNotNull);
      // 两个密码都还在：一个在条目里，一个等用户选
      final c = (await ios.service.conflicts()).single;
      final passwords = {
        for (final v in [c.current, c.other])
          v.fields.firstWhere((f) => f.key == 'password').value,
      };
      expect(passwords, {'电脑改的', '手机改的'});
    });

    lanTest('合并前就有的冲突还在；中间改过主密码也一样', (w) async {
      final (id, third) = await unresolvedThenThird(w);
      await pairMacWith(w, third);
      // 合并后又被对方改了：撤销时条目回到合并前，冲突也要对得上
      await third.edit(id, change: {'password': '第三台改的'});
      await until(
        () async => (await mac.plain(id))['password'] == '第三台改的',
        '到电脑',
      );
      await mac.vault.changeKey(
        Uint8List.fromList(List.filled(32, 7)),
        (old, key) async {
          Future<String> again(String data) async => FieldEncryptor.encrypt(
                await FieldEncryptor.decrypt(data, old),
                key,
              );
          final db = mac.db;
          for (final i in await db.getAllVaultItemsIncludingTrash()) {
            await db.reEncryptVaultItem(i.id, await again(i.encryptedData));
          }
          await db.reEncryptSyncData(
            conflicts: {
              for (final c in await db.select(db.syncConflicts).get())
                c.id: await again(c.encryptedData),
            },
            snapshots: {
              for (final s in await db.select(db.syncSnapshots).get())
                s.id: await again(s.encryptedData),
            },
          );
        },
      );
      await until(() => mac.service.state.value.undoUntil != null, '还能撤销');
      await mac.service.undoFirstMerge();
      expect((await mac.plain(id))['password'], 'X');
      expect(await unchosen(mac), ['LOSER']);
      expect(mac.service.state.value.conflicts, 1);
    });

    lanTest('合并后条目被彻底删掉：撤销时冲突跟着条目回来', (w) async {
      final (id, third) = await unresolvedThenThird(w);
      await pairMacWith(w, third);
      await mac.items.delete(id);
      await mac.items.deletePermanently(id);
      await mac.service.undoFirstMerge();
      expect((await mac.row(id))!.deletedAt, isNotNull);
      expect(await unchosen(mac), ['LOSER']);
    });

    lanTest('合并后在这台选过的冲突，撤销后不再出现', (w) async {
      final (id, third) = await unresolvedThenThird(w);
      await pairMacWith(w, third);
      await mac.service.resolveConflict(
        (await mac.service.conflicts()).single,
        ConflictChoice.useOther,
      );
      await mac.service.undoFirstMerge();
      expect(await unchosen(mac), isEmpty);
      expect((await mac.plain(id))['password'], 'LOSER');
      expect('${(await mac.plain(id))['passwordHistory']}', contains('X'));
    });

    lanTest('旧版本存的快照里没有冲突，也能撤销', (w) async {
      final (id, third) = await unresolvedThenThird(w);
      await pairMacWith(w, third);
      final key = mac.vault.fieldKey!;
      final row = (await mac.db.select(mac.db.syncSnapshots).get()).single;
      final json = jsonDecode(
        await FieldEncryptor.decrypt(row.encryptedData, key),
      ) as Map<String, dynamic>;
      expect(json.remove('conflicts'), hasLength(1));
      await mac.db.reEncryptSyncData(
        conflicts: const {},
        snapshots: {
          row.id: await FieldEncryptor.encrypt(jsonEncode(json), key),
        },
      );
      await mac.service.undoFirstMerge();
      expect((await mac.plain(id))['password'], 'X');
      expect(mac.service.state.value.undoUntil, isNull);
    });

    lanTest('过了 7 天就不能撤销，快照删掉', (w) async {
      await two(w);
      await mac.add('a');
      await preview(w);
      await merge(w);
      expect(ios.service.state.value.undoUntil, isNotNull);
      ios.skew = const Duration(days: 8);
      await ios.service.undoFirstMerge();
      expect(ios.service.state.value.undoUntil, isNull);
      expect(ios.service.state.value.peers, hasLength(1));
      expect(await ios.titles(), ['a']);
      expect(await ios.db.select(ios.db.syncSnapshots).get(), isEmpty);
    });
  });

  lanTest('自定义图标跟着过去，撤销时清掉不用的', (w) async {
    await two(w);
    final id = await mac.add('带图标');
    const name = 'a1b2c3d4-0000-4000-8000-000000000000.png';
    mac.icons.files[name] = tinyPng;
    await mac.patch(
      id,
      VaultItemsCompanion(
        iconType: Value(VaultIconType.custom.dbValue),
        iconValue: const Value(name),
      ),
    );
    await preview(w);
    await merge(w);
    await until(() => ios.icons.files.containsKey(name), '图标到手机');
    await ios.service.undoFirstMerge();
    expect(ios.icons.files, isEmpty);
    expect(mac.icons.files, hasLength(1));
  });
}
