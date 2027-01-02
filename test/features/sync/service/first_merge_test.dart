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
    expect((p.onlyLocal, p.onlyRemote, p.same, p.counts().total), (2, 2, 1, 5));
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

  group('重新配对，之前一边删过的（D44）', () {
    /// 配过对、又解除了；两边都有同样的几条
    Future<Map<String, String>> unpaired(World w, List<String> titles) async {
      await two(w);
      final ids = {
        for (final t in titles)
          t: await mac.add(t, username: '$t@a.com', url: 'https://$t.com'),
      };
      await w.pairByScan(ios, mac);
      await ios.service.removePeer(mac.id);
      await until(() => !mac.knows(ios), '电脑也解除');
      return ids;
    }

    lanTest('预览列出一边删过、一边还在用的，说得出在哪边删的', (w) async {
      final ids = await unpaired(w, ['手机扔', '电脑扔', '手机彻底删', '都扔', '没动']);
      await ios.items.delete(ids['手机扔']!);
      await mac.items.delete(ids['电脑扔']!);
      await ios.items.delete(ids['手机彻底删']!);
      await ios.items.deletePermanently(ids['手机彻底删']!);
      await ios.items.delete(ids['都扔']!);
      await mac.items.delete(ids['都扔']!);
      await ios.add('新的', username: 'n');

      final p = await preview(w);
      expect(
        {for (final r in p.removed) r.title: r.here},
        {'手机扔': true, '电脑扔': false, '手机彻底删': true},
      );
      expect((p.localTotal, p.remoteTotal), (3, 3));
      expect((p.same, p.onlyLocal, p.onlyRemote), (1, 1, 0));
      expect(p.counts(), (gainLocal: 2, gainRemote: 2, total: 5));
      expect(
        p.counts({ids['手机扔']!, ids['电脑扔']!}),
        (gainLocal: 1, gainRemote: 1, total: 3),
      );
      expect(p.similar, isEmpty);
    });

    lanTest('默认都保留，两边都在正常列表里', (w) async {
      final ids = await unpaired(w, ['手机扔', '电脑扔', '手机彻底删', '电脑彻底删']);
      await ios.items.delete(ids['手机扔']!);
      await mac.items.delete(ids['电脑扔']!);
      await ios.items.delete(ids['手机彻底删']!);
      await ios.items.deletePermanently(ids['手机彻底删']!);
      await mac.items.delete(ids['电脑彻底删']!);
      await mac.items.deletePermanently(ids['电脑彻底删']!);
      final p = await preview(w);
      await merge(w);
      for (final m in [mac, ios]) {
        expect(await m.titles(), ids.keys.toList()..sort());
        expect(await m.titles(), hasLength(p.counts().total));
      }
    });

    lanTest('选了删除的，不管原来怎么删的，都放进两边的废纸篓', (w) async {
      final ids = await unpaired(w, ['手机扔', '电脑扔', '手机彻底删', '电脑彻底删', '留']);
      await ios.items.delete(ids['手机扔']!);
      // 很久以前扔的，从现在起重新算 30 天
      await ios.patch(
        ids['手机扔']!,
        const VaultItemsCompanion(deletedAt: Value(1000)),
      );
      await mac.items.delete(ids['电脑扔']!);
      await ios.items.delete(ids['手机彻底删']!);
      await ios.items.deletePermanently(ids['手机彻底删']!);
      await mac.items.delete(ids['电脑彻底删']!);
      await mac.items.deletePermanently(ids['电脑彻底删']!);
      await ios.items.delete(ids['留']!);

      final p = await preview(w);
      final delete = {
        for (final e in ids.entries)
          if (e.key != '留') e.value,
      };
      expect(p.counts(delete).total, 1);
      await ios.service.confirmMerge(delete: delete);
      await w.finish(ios, mac);
      for (final m in [mac, ios]) {
        expect(await m.titles(), ['留']);
        for (final id in delete) {
          final at = (await m.row(id))!.deletedAt!;
          expect(
            DateTime.now().millisecondsSinceEpoch - at,
            lessThan(60 * 1000),
          );
        }
      }
    });

    lanTest('一边彻底删了、另一边在废纸篓里：两边都彻底删，不问', (w) async {
      final ids = await unpaired(w, ['甲', '乙']);
      await ios.items.delete(ids['甲']!);
      await ios.items.deletePermanently(ids['甲']!);
      await mac.items.delete(ids['甲']!);
      await mac.items.delete(ids['乙']!);
      await mac.items.deletePermanently(ids['乙']!);
      await ios.items.delete(ids['乙']!);
      final p = await preview(w);
      expect(p.removed, isEmpty);
      expect(p.counts().total, 0);
      await merge(w);
      for (final m in [mac, ios]) {
        expect(await m.row(ids['甲']!), isNull);
        expect(await m.row(ids['乙']!), isNull);
      }
      // 之后照常同步，不会又回来
      await mac.add('后来的');
      await until(() async => (await ios.titles()).length == 1, '后来的到手机');
      expect(await ios.row(ids['甲']!), isNull);
    });

    for (final purge in [false, true]) {
      lanTest('选了删除的，不再提示“两边都改过”，恢复后还能选（${purge ? '彻底删过' : '在废纸篓里'}）',
          (w) async {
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
        await ios.service.removePeer(mac.id);
        await until(() => !mac.knows(ios), '电脑也解除');
        await ios.items.delete(id);
        if (purge) await ios.items.deletePermanently(id);
        final p = await preview(w);
        expect([for (final r in p.removed) r.id], [id]);
        await ios.service.confirmMerge(delete: {id});
        await w.finish(ios, mac);
        await w.settled(mac, ios);
        for (final m in [mac, ios]) {
          expect((await m.row(id))!.deletedAt, isNotNull);
          expect(await m.service.conflicts(), isEmpty);
          await until(() => m.service.state.value.conflicts == 0, '不提示');
        }
        await mac.items.restore(id);
        for (final m in [mac, ios]) {
          await until(() => m.service.state.value.conflicts == 1, '又能选了');
          expect(await unchosen(m), ['LOSER']);
        }
      });
    }

    lanTest('两边都彻底删时，里面还没选的那份密码也不留', (w) async {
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
      await ios.service.removePeer(mac.id);
      await until(() => !mac.knows(ios), '电脑也解除');
      await ios.items.delete(id);
      await ios.items.deletePermanently(id);
      await mac.items.delete(id);
      await w.pairByScan(ios, mac);
      for (final m in [mac, ios]) {
        expect(await m.row(id), isNull);
        expect(await m.db.select(m.db.syncConflicts).get(), isEmpty);
      }
    });

    lanTest('删了又重新建了一样的：合成一条，不问', (w) async {
      final ids = await unpaired(w, ['甲']);
      await ios.items.delete(ids['甲']!);
      await ios.add('甲', username: '甲@a.com', url: 'https://甲.com');
      final p = await preview(w);
      expect(p.removed, isEmpty);
      expect((p.same, p.counts().total), (1, 1));
      await merge(w);
      for (final m in [mac, ios]) {
        expect(await m.titles(), ['甲']);
      }
    });

    lanTest('废纸篓里那份密码不一样时，不和新建的合，两个密码都在', (w) async {
      await two(w);
      final id = await mac.add('甲', password: '旧');
      await w.pairByScan(ios, mac);
      await ios.service.removePeer(mac.id);
      await until(() => !mac.knows(ios), '电脑也解除');
      await ios.edit(id, change: {'password': '新'});
      await ios.items.delete(id);
      final again = await ios.add('甲', password: '旧');
      final p = await preview(w);
      expect([for (final r in p.removed) r.id], [id]);
      await merge(w);
      for (final m in [mac, ios]) {
        expect((await m.plain(id))['password'], '新');
        expect((await m.plain(again))['password'], '旧');
      }
    });

    lanTest('选了删除以后，这台又改过的留着', (w) async {
      final ids = await unpaired(w, ['甲']);
      await mac.items.delete(ids['甲']!);
      await preview(w);
      await ios.edit(ids['甲']!, change: {'password': '刚改的'});
      await ios.service.confirmMerge(delete: {ids['甲']!});
      await w.finish(ios, mac);
      for (final m in [mac, ios]) {
        expect(await m.titles(), ['甲']);
        expect((await m.plain(ids['甲']!))['password'], '刚改的');
      }
    });

    lanTest('对方彻底删过的，看着预览时才扔掉：留在废纸篓，不彻底删', (w) async {
      final ids = await unpaired(w, ['甲']);
      await mac.items.delete(ids['甲']!);
      await mac.items.deletePermanently(ids['甲']!);
      await preview(w);
      await ios.items.delete(ids['甲']!);
      await merge(w);
      for (final m in [mac, ios]) {
        expect((await m.row(ids['甲']!))!.deletedAt, isNotNull);
      }
    });

    lanTest('看着预览时找回来改过、又扔掉：留在废纸篓，不彻底删', (w) async {
      final ids = await unpaired(w, ['甲']);
      final id = ids['甲']!;
      await mac.items.delete(id);
      await mac.items.deletePermanently(id);
      await ios.items.delete(id);
      await preview(w);
      await ios.items.restore(id);
      await ios.edit(id, change: {'password': '刚改的'});
      await ios.items.delete(id);
      await merge(w);
      for (final m in [mac, ios]) {
        expect((await m.row(id))!.deletedAt, isNotNull);
        expect((await m.plain(id))['password'], '刚改的');
      }
    });

    lanTest('只是从废纸篓放回来，也通知密码库变了', (w) async {
      final ids = await unpaired(w, ['甲']);
      await ios.items.delete(ids['甲']!);
      await preview(w);
      final before = ios.vaultChanges;
      await merge(w);
      expect(await ios.titles(), ['甲']);
      expect(ios.vaultChanges, greaterThan(before));
    });

    lanTest('看着预览时又扔掉的，按扔掉算，不会被悄悄放回来', (w) async {
      final ids = await unpaired(w, ['甲', '乙']);
      await preview(w);
      await ios.items.delete(ids['甲']!);
      await merge(w);
      for (final m in [mac, ios]) {
        expect(await m.titles(), ['乙']);
        expect((await m.row(ids['甲']!))!.deletedAt, isNotNull);
      }
    });
  });

  lanTest('自己就有两条一样的，不会都并进对方那一条', (w) async {
    await two(w);
    await ios.add('A');
    await ios.add('A');
    await mac.add('A');
    final p = await preview(w);
    expect((p.same, p.onlyLocal, p.counts().total), (1, 1, 2));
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
      expect(await unchosen(mac), isEmpty, reason: '废纸篓里的先不问');
      await mac.items.restore(id);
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

  lanTest('合并后换掉的图标，撤销时不再写回来', (w) async {
    await two(w);
    final id = await ios.add('换图标');
    await mac.add('电脑的');
    const name = 'a1b2c3d4-0000-4000-8000-000000000000.png';
    ios.icons.files[name] = tinyPng;
    await ios.patch(
      id,
      VaultItemsCompanion(
        iconType: Value(VaultIconType.custom.dbValue),
        iconValue: const Value(name),
      ),
    );
    await preview(w);
    await merge(w);
    await ios.patch(
      id,
      VaultItemsCompanion(
        iconType: Value(VaultIconType.auto.dbValue),
        iconValue: const Value(null),
      ),
    );
    ios.icons.files.remove(name);

    await ios.service.undoFirstMerge();
    expect((await ios.row(id))!.iconValue, isNull);
    expect(ios.icons.files, isEmpty);
  });
}
