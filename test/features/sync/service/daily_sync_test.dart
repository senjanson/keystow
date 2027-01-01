import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:lan_discovery/lan_discovery.dart';
import 'package:password_vault/core/crypto/field_encryptor.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/sync/data/sync_pause.dart';
import 'package:password_vault/features/sync/domain/sync_models.dart';
import 'package:password_vault/features/sync/service/message_link.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

import 'machines.dart';

/// 一秒没消息就算断
const quickDeath = SyncTiming(
  push: Duration(milliseconds: 50),
  ping: Duration(milliseconds: 200),
  dead: Duration(seconds: 1),
  probe: Duration(milliseconds: 300),
  connect: Duration(seconds: 1),
  yieldTo: Duration(milliseconds: 200),
  retry: [Duration(milliseconds: 100)],
);

void main() {
  late Machine mac;
  late Machine ios;
  Future<void> paired(World w) async {
    mac = await w.machine('Mac');
    ios = await w.machine('手机', platform: DevicePlatform.ios);
    await mac.add('一');
    await ios.add('二');
    await w.pairByScan(ios, mac);
  }

  lanTest('没有设备发现服务，靠上次的地址连上后，不再说不能同步（D25）', (w) async {
    final mac = await w.machine('Mac');
    final ios = await w.machine('手机', platform: DevicePlatform.ios);
    await w.pairByScan(ios, mac);
    w.lan.working = false;
    ios.discovery.emit(const LanFailed(-1, browsing: true));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(ios.sees(mac), isTrue);
    expect(ios.service.state.value.problem, isNull);

    // 断开后问题还在，要接着说
    await mac.shutDown();
    await until(
      () => ios.service.state.value.problem == SyncProblem.unavailable,
      '断开后又提示',
    );
  });

  lanTest('一方锁定时停下，对方显示已锁定；解锁后补上', (w) async {
    await paired(w);
    mac.vault.lock();
    await until(() => ios.sees(mac, PeerLink.peerLocked), '显示电脑锁着');
    final id = await ios.add('锁着时加的');
    expect(await ios.service.syncNow(mac.id), isFalse);
    expect(await mac.db.getAllVaultItemsIncludingTrash(), hasLength(2));
    mac.vault.unlock();
    await until(() async => await mac.row(id) != null, '解锁后补上');
    await w.settled(mac, ios);
  });

  lanTest('开了本地网络权限再切回来，提示消失、恢复查找，连接不断', (w) async {
    await paired(w);
    await w.settled(mac, ios);
    SyncProblem? problem() => mac.service.state.value.problem;
    mac.discovery.deny();
    await until(() => problem() == SyncProblem.noPermission, '提示没有权限');

    final seen = <SyncProblem?>{};
    void note() => seen.add(problem());
    mac.service.state.addListener(note);
    final calls = mac.discovery.calls;
    mac.service.recheckPermission();
    await until(() => mac.discovery.calls >= calls + 2, '重新查过');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(problem(), SyncProblem.noPermission, reason: '还没开权限');
    expect(seen, isNot(contains(null)), reason: '提示不能闪');
    mac.service.state.removeListener(note);

    mac.discovery.denied = false;
    mac.service.recheckPermission();
    await until(() => problem() == null, '提示消失');
    expect(mac.discovery.browsing, isTrue);
    expect(mac.sees(ios), isTrue, reason: '原来的连接不能断');

    final after = mac.discovery.calls;
    mac.service.recheckPermission();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(mac.discovery.calls, after, reason: '有权限时不重复查');
  });

  lanTest('立即同步返回时两边已经一样', (w) async {
    await paired(w);
    final a = await mac.add('甲');
    final b = await ios.add('乙');
    expect(await ios.service.syncNow(), isTrue);
    expect(await ios.row(a), isNotNull);
    expect(await mac.row(b), isNotNull);
    final p = ios.peer(mac);
    expect(p.lastSyncAt, isNotNull);
    expect(p.lastReceived + p.lastSent, greaterThan(0));
  });

  lanTest('连接断了自动重连，断开期间的改动补上', (w) async {
    await paired(w);
    for (var i = 0; i < 3; i++) {
      w.net.cut();
      final a = await mac.add('mac$i');
      final b = await ios.add('ios$i');
      await until(
        () async => await ios.row(a) != null && await mac.row(b) != null,
        '第 $i 次断开后补上',
      );
    }
    await w.settled(mac, ios);
  });

  lanTest('传到一半断开，重连后不多不少', (w) async {
    await paired(w);
    for (var i = 0; i < 150; i++) {
      await mac.add('批量$i', notes: 'x' * 2000);
    }
    for (var i = 0; i < 6; i++) {
      await Future<void>.delayed(Duration(milliseconds: 15 * i));
      w.net.cut();
    }
    await w.settled(mac, ios);
    expect(await ios.titles(), hasLength(152));
  });

  lanTest('对方悄悄消失：心跳发现，之后重连', (w) async {
    await paired(w);
    w.net.frozen = true;
    final id = await mac.add('冻住时加的');
    await until(() => !ios.sees(mac) || !mac.sees(ios), '发现断了');
    w.net.frozen = false;
    await until(() async => await ios.row(id) != null, '重连后补上');
    await w.settled(mac, ios);
  }, timing: quickDeath);

  lanTest('两边同时互连，最后只剩一条连接', (w) async {
    await paired(w);
    w.net.cut();
    await Future.wait([mac.service.syncNow(), ios.service.syncNow()]);
    await w.settled(mac, ios);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final n = w.net.connections;
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(w.net.connections, n, reason: '不会互相踢来踢去');
  });

  lanTest('发现不了时用上次的地址；手动输入地址也行', (w) async {
    await paired(w);
    w.lan.working = false;
    w.net.cut();
    await until(() => ios.sees(mac) && mac.sees(ios), '用上次的地址连上');

    // 电脑重启后端口变了（测试里不固定端口）
    await mac.reboot();
    expect(await ios.service.connectTo(mac.id, '不是地址 :x'), isFalse);
    final port = mac.discovery.advertised?.port;
    await until(() => mac.discovery.advertised != null, '电脑重新监听');
    expect(
      await ios.service.connectTo(
        mac.id,
        '127.0.0.1:${port ?? mac.discovery.advertised!.port}',
      ),
      isTrue,
    );
    await w.settled(mac, ios);
  });

  lanTest('对方换过端口又回到默认端口，发现不了时也能连上', (w) async {
    await paired(w);
    w.lan.working = false;
    // 两边记着的都是对方以前的端口
    await mac.shutDown();
    await ios.shutDown();
    final free = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    mac.port = ios.port = free.port;
    await free.close();
    await mac.boot();
    await until(() => mac.discovery.advertised != null, '电脑在默认端口监听');
    await ios.boot();
    await until(() => ios.sees(mac) && mac.sees(ios), '试默认端口连上');
  });

  lanTest('手机进后台断开，回前台重连', (w) async {
    await paired(w);
    ios.service.setForeground(false);
    await until(() => mac.sees(ios, PeerLink.offline), '电脑看到手机离线');
    expect(ios.service.state.value.enabled, isFalse);
    final id = await mac.add('后台时');
    ios.service.setForeground(true);
    await until(() async => await ios.row(id) != null, '回来后补上');
  });

  lanTest('重启后身份、配对、名字都在', (w) async {
    await paired(w);
    await mac.service.renameSelf('新名字');
    await ios.service.renamePeer(mac.id, '我的电脑');
    await mac.reboot();
    await w.settled(mac, ios);
    expect(ios.peer(mac).name, '我的电脑');
    await ios.service.renamePeer(mac.id, '');
    expect(ios.peer(mac).name, '新名字');
    expect(mac.service.state.value.selfName, '新名字');
  });

  lanTest('修改主密码时停下，换好后用新密钥继续', (w) async {
    await paired(w);
    final next = Uint8List.fromList(List.filled(32, 99));
    final change = mac.vault.changeKey(next, (old, key) async {
      // 换密钥期间对方一直在改
      await ios.add('换密钥时加的');
      await Future<void>.delayed(const Duration(milliseconds: 200));
      await mac.db.transaction(() async {
        for (final i in await mac.db.getAllVaultItemsIncludingTrash()) {
          await mac.patch(
            i.id,
            VaultItemsCompanion(
              encryptedData: Value(
                await FieldEncryptor.encrypt(
                  await FieldEncryptor.decrypt(i.encryptedData, old),
                  key,
                ),
              ),
            ),
          );
        }
      });
    });
    await change;
    await until(() async => (await mac.titles()).length == 3, '新条目到电脑');
    await w.settled(mac, ios);
  });

  lanTest('关掉密码库同步后不再传，打开后补上', (w) async {
    await paired(w);
    await until(() => ios.peer(mac).sharesVault, '两边都开着');
    await mac.service.setSyncVault(ios.id, false);
    expect(mac.peer(ios).sharesVault, isFalse);
    await until(() => !ios.peer(mac).sharesVault, '手机也知道电脑关了');
    expect(ios.peer(mac).syncVault, isTrue, reason: '手机自己的开关没动');
    mac.vault.lock();
    await until(() => ios.peer(mac).link == PeerLink.peerLocked, '电脑锁定');
    expect(ios.peer(mac).sharesVault, isFalse, reason: '锁定不等于又打开了');
    w.net.cut();
    await until(() => !ios.peer(mac).online, '断开');
    await until(() => ios.peer(mac).link == PeerLink.peerLocked, '重连后还锁着');
    expect(ios.peer(mac).sharesVault, isFalse, reason: '重连也不等于又打开了');
    mac.vault.unlock();
    await until(() => ios.peer(mac).link == PeerLink.connected, '电脑解锁');
    final id = await ios.add('x');
    expect(await ios.service.syncNow(), isFalse);
    expect(await mac.row(id), isNull);
    await mac.service.setSyncVault(ios.id, true);
    await until(() async => await mac.row(id) != null, '补上');
    expect(ios.peer(mac).sharesVault, isTrue);
  });

  lanTest('关掉同步时存不下来：开关还是开着，和实际一致', (w) async {
    await paired(w);
    final id = await mac.add('x', password: '1');
    await until(() async => await ios.row(id) != null, '到手机');
    await mac.service.setClipboardEnabled(true);
    await mac.service.setSyncClipboard(ios.id, true);
    mac.secrets.broken = true;
    await expectLater(
      mac.service.setSyncVault(ios.id, false),
      throwsException,
    );
    await expectLater(
      mac.service.setSyncClipboard(ios.id, false),
      throwsException,
    );
    await expectLater(mac.service.setClipboardEnabled(false), throwsException);
    await expectLater(mac.service.setSkipConcealed(false), throwsException);
    expect(mac.peer(ios).syncVault, isTrue);
    expect(mac.peer(ios).syncClipboard, isTrue);
    expect(mac.service.clipboard.value.enabled, isTrue);
    expect(mac.service.clipboard.value.skipConcealed, isTrue);
    await mac.edit(id, change: {'password': '2'});
    await until(
      () async => (await ios.plain(id))['password'] == '2',
      '还在同步',
    );

    mac.secrets.broken = false;
    await mac.service.setSyncVault(ios.id, false);
    expect(mac.peer(ios).syncVault, isFalse);
  });

  lanTest('移除设备：两边都去掉，公钥删掉，再也连不上', (w) async {
    await paired(w);
    await mac.service.removePeer(ios.id);
    expect(mac.service.state.value.peers, isEmpty);
    await until(() => ios.service.state.value.peers.isEmpty, '手机也去掉');
    expect(mac.secrets.values.values.join(), isNot(contains(ios.id)));
    await until(() => !mac.service.state.value.enabled, '停止监听');
    final id = await mac.add('之后加的');
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(await ios.row(id), isNull);
  });

  lanTest('移除时对方不在线：对方回来后被拒绝', (w) async {
    await paired(w);
    ios.service.setForeground(false);
    await until(() => mac.sees(ios, PeerLink.offline), '离线');
    await mac.service.removePeer(ios.id);
    ios.service.setForeground(true);
    expect(await ios.service.syncNow(), isFalse);
    expect(ios.sees(mac, PeerLink.offline), isTrue);
  });

  lanTest('版本对不上时说出谁旧，更新后恢复', (w) async {
    await paired(w);
    await mac.shutDown();
    await mac.boot();
    mac.service.debugProtocolVersion = 9;
    w.net.cut();
    await until(() => ios.sees(mac, PeerLink.selfTooOld), '手机太旧');
    await until(() => mac.sees(ios, PeerLink.peerTooOld), '电脑说手机旧');
    mac.service.debugProtocolVersion = null;
    await until(() => ios.sees(mac), '恢复');
  });

  lanTest('钥匙串读不了时不会把身份覆盖掉', (w) async {
    await paired(w);
    final id = mac.id;
    await mac.shutDown();
    mac.secrets.broken = true;
    await mac.boot();
    expect(mac.service.state.value.peers, isEmpty);
    await mac.service.startPairing();
    expect(mac.pairing, isA<PairingFailed>());
    mac.secrets.broken = false;
    mac.vault.lock();
    mac.vault.unlock();
    await until(() => mac.knows(ios), '读回来');
    await w.settled(mac, ios);
    expect(ios.peer(mac).id, id);
  });

  lanTest('本机的库被换成旧的（整机恢复）：两边的内容都不丢', (w) async {
    await paired(w);
    final id = await mac.add('条目', password: '1');
    await until(() async => await ios.row(id) != null, '到手机');
    Future<List<Map<String, Object?>>> read(String table) async => [
          for (final r in await mac.db
              .customSelect("SELECT * FROM $table WHERE id = '$id'")
              .get())
            r.data,
        ];
    final item = (await read('vault_items')).single;
    final record = (await read('sync_records')).single;

    await mac.edit(id, change: {'password': '2'});
    await until(
      () async => (await ios.plain(id))['password'] == '2',
      '第二版到手机',
    );
    // 库回到第一版，手机记得的“电脑的计数”比库里的大
    await mac.shutDown();
    for (final (table, old) in [('vault_items', item), ('sync_records', record)]) {
      for (final e in old.entries) {
        if (e.key == 'id' || e.key == 'kind') continue;
        await mac.db.customStatement(
          "UPDATE $table SET ${e.key} = ? WHERE id = '$id'",
          [e.value],
        );
      }
    }
    expect((await mac.plain(id))['password'], '1');
    await mac.edit(id, change: {'password': '3'});
    await mac.boot();
    await until(() => ios.service.state.value.conflicts == 1, '让用户选');
    final c = (await ios.service.conflicts()).single;
    expect(
      {
        for (final v in [c.current, c.other])
          v.fields.firstWhere((f) => f.key == 'password').value,
      },
      {'2', '3'},
    );
  });

  group('三台', () {
    lanTest('手机在中间，三台都一样', (w) async {
      await paired(w);
      final pad = await w.machine('平板', platform: DevicePlatform.ios);
      await pad.add('三');
      await w.pairByScan(pad, mac);
      await until(() async => await ios.dump() == await pad.dump(), '三台一致');
      expect(await ios.titles(), ['一', '三', '二']);

      // 两台同时改同一条
      final id = await mac.add('争用');
      await until(
        () async => await ios.row(id) != null && await pad.row(id) != null,
        '都有了',
      );
      w.lan.working = false;
      mac.vault.lock();
      await until(() => ios.sees(mac, PeerLink.peerLocked), '停下');
      await until(() => pad.sees(mac, PeerLink.peerLocked), '停下');
      await ios.edit(id, change: {'password': '手机'});
      await pad.edit(id, change: {'password': '平板'});
      mac.vault.unlock();
      for (final m in [mac, ios, pad]) {
        await until(() => m.service.state.value.conflicts == 1, '${m.name} 有冲突');
      }
      final c = (await pad.service.conflicts()).single;
      expect(c.current.fields.map((f) => f.key), ['password']);
      // 一台选完，其他设备也消失
      await pad.service.resolveConflict(c, ConflictChoice.keepCurrent);
      for (final m in [mac, ios, pad]) {
        await until(() => m.service.state.value.conflicts == 0, '${m.name} 没了');
      }
      await until(
        () async =>
            await ios.dump() == await pad.dump() &&
            await ios.dump() == await mac.dump(),
        '三台一致',
      );
      final plain = await mac.plain(id);
      final history = [
        for (final h in plain['passwordHistory']! as List)
          (h as Map)['password'],
      ];
      expect({plain['password'], ...history}, containsAll(['手机', '平板']));
    });

    lanTest('彻底删除不会被第三台传回来', (w) async {
      await paired(w);
      final pad = await w.machine('平板', platform: DevicePlatform.ios);
      await w.pairByScan(pad, mac);
      final id = (await mac.db.getAllVaultItemsIncludingTrash()).first.id;
      await until(() async => await pad.row(id) != null, '平板有');
      pad.service.setForeground(false);
      await until(() => mac.sees(pad, PeerLink.offline), '离线');
      await ios.items.delete(id);
      await ios.items.deletePermanently(id);
      await until(() async => await mac.row(id) == null, '电脑删了');
      pad.service.setForeground(true);
      await until(() async => await pad.row(id) == null, '平板也删了');
      expect(await mac.row(id), isNull);
    });
  });

  group('两边都改过', () {
    Future<(String, ItemConflict)> clash(World w) async {
      await paired(w);
      final id = await mac.add('争用', password: '原来');
      await until(() async => await ios.row(id) != null, '到手机');
      mac.vault.lock();
      await until(() => ios.sees(mac, PeerLink.peerLocked), '停下');
      await ios.edit(id, change: {'password': '手机'});
      mac.vault.unlock();
      // 解锁后马上改，抢在同步之前
      await mac.db.transaction(() => mac.edit(id, change: {'password': '电脑'}));
      await until(() => mac.service.state.value.conflicts == 1, '电脑有冲突');
      await until(() => ios.service.state.value.conflicts == 1, '手机有冲突');
      return (id, (await ios.service.conflicts()).single);
    }

    String password(ConflictVersion v) =>
        v.fields.firstWhere((f) => f.key == 'password').value;

    lanTest('用另一份：现在这份进历史', (w) async {
      final (id, c) = await clash(w);
      expect({c.current.isSelf, c.other.isSelf}, {true, false});
      final other = password(c.other);
      final current = password(c.current);
      await ios.service.resolveConflict(c, ConflictChoice.useOther);
      await w.settled(mac, ios);
      final plain = await mac.plain(id);
      expect(plain['password'], other);
      expect('${plain['passwordHistory']}', contains(current));
      expect(mac.service.state.value.conflicts, 0);
    });

    lanTest('看着对比时对方又改了：状态跟着变，按旧的选不生效', (w) async {
      final (id, c) = await clash(w);
      final before = mac.service.state.value.conflictsRevision;
      final shown = (await mac.service.conflicts()).single;
      await ios.edit(id, change: {'totp': 'JBSWY3DPEHPK3PXP'});
      await until(
        () async => (await mac.plain(id))['totp'] != null,
        '验证码密钥到电脑',
      );
      await until(
        () => mac.service.state.value.conflictsRevision != before,
        '界面知道要重新读',
      );
      expect(mac.service.state.value.conflicts, 1);

      for (final choice in [
        ConflictChoice.useOther,
        ConflictChoice.keepCurrent,
      ]) {
        expect(await mac.service.resolveConflict(shown, choice), isFalse);
      }
      expect((await mac.plain(id))['totp'], 'JBSWY3DPEHPK3PXP');
      expect(mac.service.state.value.conflicts, 1);

      // 看过新的再选
      final fresh = (await mac.service.conflicts()).single;
      expect(fresh.id, c.id);
      expect(fresh.current.fields.map((f) => f.key), contains('totp'));
      expect(
        await mac.service.resolveConflict(fresh, ConflictChoice.keepCurrent),
        isTrue,
      );
      await w.settled(mac, ios);
      expect((await ios.plain(id))['totp'], 'JBSWY3DPEHPK3PXP');
      expect(mac.service.state.value.conflicts, 0);
    });

    lanTest('两份都要：多出一条', (w) async {
      final (_, c) = await clash(w);
      await ios.service.resolveConflict(c, ConflictChoice.keepBoth);
      await w.settled(mac, ios);
      final titles = await mac.titles();
      expect(titles.where((t) => t == '争用'), hasLength(2));
    });

    lanTest('两台各点了一次“两份都要”，还是只多一条', (w) async {
      final (_, c) = await clash(w);
      await Future.wait([
        ios.service.resolveConflict(c, ConflictChoice.keepBoth),
        mac.service.resolveConflict(c, ConflictChoice.keepBoth),
      ]);
      await w.settled(mac, ios);
      await until(
        () =>
            mac.service.state.value.conflicts == 0 &&
            ios.service.state.value.conflicts == 0,
        '冲突没了',
      );
      expect((await mac.titles()).where((t) => t == '争用'), hasLength(2));
      // 已经选过的再选一次不出错
      await mac.service.resolveConflict(c, ConflictChoice.useOther);
      expect((await mac.titles()).where((t) => t == '争用'), hasLength(2));
    });
  });

  group('恢复备份后', () {
    // 和 BackupService 一样：在一个事务里改写，同时暂停
    Future<void> restore(Machine m, String id, String password) =>
        m.db.transaction(() async {
          await m.edit(id, change: {'password': password});
          await pauseSyncAfterRestore(m.db);
        });

    lanTest('先停下，选了“更新其他设备”才推过去', (w) async {
      await paired(w);
      final id = await mac.add('条目', password: '新');
      await until(() async => await ios.row(id) != null, '到手机');
      await restore(mac, id, '备份里的');
      await until(() => mac.service.state.value.paused, '暂停');
      expect(await mac.service.syncNow(), isFalse);
      expect((await ios.plain(id))['password'], '新');

      await mac.service.resumeAfterRestore(pushToOthers: true);
      expect(mac.service.state.value.paused, isFalse);
      await until(
        () async => (await ios.plain(id))['password'] == '备份里的',
        '推到手机',
      );
    });

    lanTest('暂停期间对方改了同一条：不悄悄覆盖，让用户选', (w) async {
      await paired(w);
      final id = await mac.add('条目', password: '新');
      await until(() async => await ios.row(id) != null, '到手机');
      await restore(mac, id, '备份里的');
      await ios.edit(id, change: {'password': '手机刚改的'});
      await mac.service.resumeAfterRestore(pushToOthers: true);
      await until(() => ios.service.state.value.conflicts == 1, '进冲突列表');
    });

    lanTest('只恢复这台：解除全部配对，对方不受影响', (w) async {
      await paired(w);
      final id = await mac.add('条目', password: '新');
      await until(() async => await ios.row(id) != null, '到手机');
      await restore(mac, id, '备份里的');
      await mac.service.resumeAfterRestore(pushToOthers: false);
      expect(mac.service.state.value.peers, isEmpty);
      expect(mac.service.state.value.paused, isFalse);
      await until(() => ios.service.state.value.peers.isEmpty, '手机也解除');
      expect((await ios.plain(id))['password'], '新');
      expect((await mac.plain(id))['password'], '备份里的');
    });

    /// 两份密码都还在：一份在条目里，一份等用户选
    Future<void> bothKept(Machine m, Set<String> passwords) async {
      await until(() => m.service.state.value.conflicts == 1, '进冲突列表');
      final c = (await m.service.conflicts()).single;
      expect(
        {
          for (final v in [c.current, c.other])
            v.fields.firstWhere((f) => f.key == 'password').value,
        },
        passwords,
      );
    }

    lanTest('没配对时恢复旧备份，再配对不会盖掉对方的新密码', (w) async {
      await paired(w);
      final id = await mac.add('条目', password: '旧');
      await until(() async => await ios.row(id) != null, '到手机');
      await ios.edit(id, change: {'password': '新'});
      await until(
        () async => (await mac.plain(id))['password'] == '新',
        '新密码到电脑',
      );
      await mac.service.removePeer(ios.id);
      await until(() => !ios.knows(mac), '手机也解除');
      await restore(mac, id, '旧');
      await until(() async => !await isSyncPaused(mac.db), '不用问用户');
      expect(mac.service.state.value.paused, isFalse);
      expect((await mac.plain(id))['password'], '旧');

      await w.pairByScan(ios, mac);
      for (final m in [mac, ios]) {
        await bothKept(m, {'旧', '新'});
      }
    });

    lanTest('暂停时移除最后一台设备，马上再配对也一样', (w) async {
      await paired(w);
      final id = await mac.add('条目', password: '旧');
      await until(() async => await ios.row(id) != null, '到手机');
      await ios.edit(id, change: {'password': '新'});
      await until(
        () async => (await mac.plain(id))['password'] == '新',
        '新密码到电脑',
      );
      await restore(mac, id, '旧');
      await until(() => mac.service.state.value.paused, '暂停');
      await mac.service.removePeer(ios.id);
      await until(() => !ios.knows(mac), '手机也解除');

      await w.pairByScan(ios, mac);
      for (final m in [mac, ios]) {
        await bothKept(m, {'旧', '新'});
      }
    });

    lanTest('重启后还是暂停的', (w) async {
      await paired(w);
      await pauseSyncAfterRestore(mac.db);
      await mac.reboot();
      await until(() => mac.service.state.value.paused, '还是暂停');
      final id = await ios.add('x');
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(await mac.row(id), isNull);
    });
  });

  lanTest('收到的图标：补传，已有的不覆盖，没人用的删掉', (w) async {
    await paired(w);
    const name = 'b1b2c3d4-0000-4000-8000-000000000000.png';
    final id = await mac.add('带图标');
    mac.icons.files[name] = tinyPng;
    await mac.patch(
      id,
      VaultItemsCompanion(
        iconType: Value(VaultIconType.custom.dbValue),
        iconValue: const Value(name),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch + 5),
      ),
    );
    await until(() => ios.icons.files.containsKey(name), '图标到手机');
    final own = Uint8List.fromList([...tinyPng, 0]);
    ios.icons.files[name] = own;
    await ios.reboot();
    await w.settled(mac, ios);
    expect(ios.icons.files[name], own);
    await mac.items.delete(id);
    await mac.items.deletePermanently(id);
    await until(() => ios.icons.files.isEmpty, '手机上的图标删掉');
  });
}
