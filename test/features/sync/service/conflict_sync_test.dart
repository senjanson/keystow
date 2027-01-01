// 没选的那份跟着同步、撤销、备份走。两台设备之间走完整的局域网协议。
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/sync/domain/sync_models.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

import 'machines.dart';

const _icon = 'a1b2c3d4-0000-4000-8000-000000000000.png';

int _ago(int days) =>
    DateTime.now().millisecondsSinceEpoch - days * 86400000;

void main() {
  late Machine mac;
  late Machine ios;
  Future<void> two(World w) async {
    mac = await w.machine('Mac');
    ios = await w.machine('手机', platform: DevicePlatform.ios);
  }

  lanTest('B1 走完整协议：条目活下来，没选的那份也在', (w) async {
    await two(w);
    final id = await mac.add('A', password: '原来');
    await w.pairByScan(ios, mac);
    await w.clash(mac, ios, id, onA: {'password': '甲'}, onB: {'password': '乙'});
    await ios.shutDown();
    await mac.edit(id, change: {'notes': '新备注'});
    await ios.items.delete(id);
    await ios.items.deletePermanently(id);
    await ios.boot();
    await w.settled(mac, ios);
    for (final m in [mac, ios]) {
      await until(() => m.service.state.value.conflicts == 1, '${m.name} 还能选');
      final c = (await m.service.conflicts()).single;
      expect(
        c.other.fields.firstWhere((f) => f.key == 'password').value,
        '甲',
      );
    }
  });

  lanTest('连着不动时不再有“数据变了”的通知，不会一直同步', (w) async {
    await two(w);
    final id = await mac.add('A', notes: '原来');
    await w.pairByScan(ios, mac);
    await w.clash(mac, ios, id, onA: {'notes': '甲'}, onB: {'notes': '乙'});
    await w.settled(mac, ios);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    var changes = 0;
    final subs = [
      for (final m in [mac, ios])
        m.db.tableUpdates().listen((_) => changes++),
    ];
    await Future<void>.delayed(const Duration(seconds: 1));
    for (final s in subs) {
      await s.cancel();
    }
    expect(changes, 0);
  });

  lanTest('旧版本的协议连上时说要更新，不是反复断开', (w) async {
    await two(w);
    await w.pairByScan(ios, mac);
    await mac.reboot();
    mac.service.debugProtocolVersion = 1;
    w.net.cut();
    await until(() => ios.sees(mac, PeerLink.peerTooOld), '手机说电脑旧');
  });

  lanTest('D22 选“用现在的”之后，没用上的图片两台都清掉', (w) async {
    await two(w);
    final id = await mac.add('A');
    await w.pairByScan(ios, mac);
    await ios.shutDown();
    mac.icons.files[_icon] = tinyPng;
    await mac.edit(id, change: {'notes': '甲改'});
    await mac.patch(
      id,
      VaultItemsCompanion(
        iconType: Value(VaultIconType.custom.dbValue),
        iconValue: const Value(_icon),
        updatedAt: Value((await mac.row(id))!.updatedAt + 1),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await ios.edit(id, change: {'notes': '乙改'});
    await ios.boot();
    await until(() => ios.icons.files.containsKey(_icon), '图片传过来');
    await w.settled(mac, ios);
    await ios.service.resolveConflict(
      (await ios.service.conflicts()).single,
      ConflictChoice.keepCurrent,
    );
    for (final m in [mac, ios]) {
      await until(() => m.icons.files.isEmpty, '${m.name} 清掉图片');
    }
  });

  lanTest('D22 一台彻底删除，另一台也清掉没选的那份的图片', (w) async {
    await two(w);
    final id = await mac.add('A');
    await w.pairByScan(ios, mac);
    await ios.shutDown();
    mac.icons.files[_icon] = tinyPng;
    await mac.edit(id, change: {'notes': '甲改'});
    await mac.patch(
      id,
      VaultItemsCompanion(
        iconType: Value(VaultIconType.custom.dbValue),
        iconValue: const Value(_icon),
        updatedAt: Value((await mac.row(id))!.updatedAt + 1),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await ios.edit(id, change: {'notes': '乙改'});
    await ios.boot();
    await until(() => ios.icons.files.containsKey(_icon), '图片传过来');
    await w.settled(mac, ios);
    await mac.items.delete(id);
    await mac.items.deletePermanently(id);
    await until(() async => await ios.row(id) == null, '手机也删了');
    await until(() => ios.icons.files.isEmpty, '手机清掉图片');
  });

  lanTest('C19 只有冲突变了也要通知备份', (w) async {
    await two(w);
    final id = await mac.add('A', notes: '原来');
    await w.pairByScan(ios, mac);
    await w.clash(mac, ios, id, onA: {'notes': '甲'}, onB: {'notes': '乙'});
    final before = mac.vaultChanges;
    final row = await mac.row(id);
    await ios.service.resolveConflict(
      (await ios.service.conflicts()).single,
      ConflictChoice.keepCurrent,
    );
    await until(() => mac.service.state.value.conflicts == 0, '电脑上也没了');
    expect(await mac.row(id), row, reason: '条目没变，只有冲突没了');
    await until(() => mac.vaultChanges > before, '通知备份');
  });

  lanTest('D19 撤销合并：恢复后改过的不送回废纸篓', (w) async {
    await two(w);
    final id = await mac.add('A', password: '旧');
    final untouched = await mac.add('B');
    for (final i in [id, untouched]) {
      await mac.patch(i, VaultItemsCompanion(deletedAt: Value(_ago(29))));
    }
    await w.pairByScan(ios, mac);
    await until(() async => await ios.row(untouched) != null, '到手机');
    await ios.items.restore(id);
    await ios.items.restore(untouched);
    await until(
      () async =>
          (await mac.row(id))!.deletedAt == null &&
          (await mac.row(untouched))!.deletedAt == null,
      '恢复',
    );
    await w.settled(mac, ios);
    await mac.edit(id, change: {'password': '新'});
    await mac.service.undoFirstMerge();
    expect((await mac.plain(id))['password'], '新');
    expect((await mac.row(id))!.deletedAt, isNull);
    expect((await mac.row(untouched))!.deletedAt, isNotNull);
  });

  lanTest('D21 废纸篓里的冲突不列出，恢复后再让用户选', (w) async {
    await two(w);
    final id = await mac.add('A', password: '0');
    await w.pairByScan(ios, mac);
    await w.clash(mac, ios, id, onA: {'password': '甲'}, onB: {'password': '乙'});
    await mac.items.delete(id);
    await until(() async => (await ios.row(id))!.deletedAt != null, '删');
    for (final m in [mac, ios]) {
      await until(() => m.service.state.value.conflicts == 0, '不再提醒');
      expect(await m.service.conflicts(), isEmpty);
    }
    await mac.items.restore(id);
    for (final m in [mac, ios]) {
      await until(() => m.service.state.value.conflicts == 1, '又能选了');
    }
  });

  lanTest('D22 选另一台的版本，自定义图标也跟过来', (w) async {
    await two(w);
    final id = await mac.add('A');
    await w.pairByScan(ios, mac);
    await ios.shutDown();
    mac.icons.files[_icon] = tinyPng;
    await mac.edit(id, change: {'notes': '甲改'});
    await mac.patch(
      id,
      VaultItemsCompanion(
        iconType: Value(VaultIconType.custom.dbValue),
        iconValue: const Value(_icon),
        updatedAt: Value((await mac.row(id))!.updatedAt + 1),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await ios.edit(id, change: {'notes': '乙改'});
    await ios.boot();
    await until(() => ios.service.state.value.conflicts == 1, '冲突');
    await until(() => ios.icons.files.containsKey(_icon), '图片传过来');
    await w.settled(mac, ios);
    await ios.service.resolveConflict(
      (await ios.service.conflicts()).single,
      ConflictChoice.useOther,
    );
    final row = (await ios.row(id))!;
    expect((row.iconType, row.iconValue), (VaultIconType.custom.dbValue, _icon));
  });

  lanTest('D22 上次断在图片没传完，重新连上补', (w) async {
    await two(w);
    final id = await mac.add('A');
    await w.pairByScan(ios, mac);
    await ios.shutDown();
    await mac.edit(id, change: {'notes': '甲改'});
    await mac.patch(
      id,
      VaultItemsCompanion(
        iconType: Value(VaultIconType.custom.dbValue),
        iconValue: const Value(_icon),
        updatedAt: Value((await mac.row(id))!.updatedAt + 1),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await ios.edit(id, change: {'notes': '乙改'});
    await ios.boot();
    await until(() => ios.service.state.value.conflicts == 1, '冲突');
    await w.settled(mac, ios);
    expect(ios.icons.files, isEmpty);
    mac.icons.files[_icon] = tinyPng;
    await ios.reboot();
    await until(() => ios.icons.files.containsKey(_icon), '图片补上');
  });
}
