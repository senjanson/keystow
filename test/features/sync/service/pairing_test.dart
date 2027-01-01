import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/features/sync/domain/sync_models.dart';
import 'package:password_vault/features/sync/service/message_link.dart';

import 'machines.dart';

const phone = DevicePlatform.ios;

void main() {
  group('扫码配对', () {
    lanTest('配对、合并、之后互相同步', (w) async {
      final mac = await w.machine('书房 Mac');
      final ios = await w.machine('手机', platform: phone);
      await mac.add('电脑上的');
      await ios.add('手机上的');

      await ios.service.pairWithCode(await w.showCode(mac));
      final scan = await ios.reaches<PairingConfirmScan>();
      expect(scan.peerName, '书房 Mac');
      expect(scan.platform, DevicePlatform.macos);
      expect((await mac.reaches<PairingConfirmScan>()).peerName, '手机');

      // 电脑这边没确认，手机什么都拿不到
      await ios.service.confirmPairing();
      expect(ios.pairing, isA<PairingWaiting>());
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(ios.pairing, isA<PairingWaiting>());
      expect(mac.pairing, isA<PairingConfirmScan>());
      expect(mac.service.state.value.peers, isEmpty);

      await mac.service.confirmPairing();
      final preview = (await ios.reaches<PairingPreview>()).preview;
      expect(mac.pairing, isA<PairingWaiting>());
      expect(preview.localTotal, 1);
      expect(preview.remoteTotal, 1);
      expect(preview.counts().total, 2);
      expect(await ios.titles(), ['手机上的']);

      await ios.service.confirmMerge();
      await w.finish(ios, mac);
      expect(await mac.titles(), ['手机上的', '电脑上的']);
      expect(mac.vaultChanges, greaterThan(0));

      final id = await mac.add('后来加的');
      await until(() async => await ios.row(id) != null, '新条目到手机');
      await ios.edit(id, change: {'password': '改过'});
      await until(
        () async => (await mac.plain(id))['password'] == '改过',
        '手机的修改到电脑',
      );
    });

    lanTest('没配对也没在配对时，不监听、不广播、不查找', (w) async {
      final mac = await w.machine('A');
      await mac.add('x');
      expect(mac.service.state.value.enabled, isFalse);
      expect(mac.discovery.calls, 0);
      await mac.service.startPairing();
      await mac.reaches<PairingShowCode>();
      expect(mac.service.state.value.enabled, isTrue);
      await mac.service.cancelPairing();
      await until(() => mac.discovery.advertised == null, '停止广播');
      expect(mac.discovery.browsing, isFalse);
      expect(mac.service.state.value.enabled, isFalse);
    });

    lanTest('不是 Keystow 的码、自己的码', (w) async {
      final mac = await w.machine('A');
      for (final bad in ['', 'https://example.com', 'KEYSTOW1:', 'KEYSTOW1:AAAA']) {
        await mac.service.pairWithCode(bad);
        expect((mac.pairing as PairingFailed).error, PairingError.badCode);
      }
      final own = await w.showCode(mac);
      await mac.service.pairWithCode(own);
      expect((mac.pairing as PairingFailed).error, PairingError.badCode);
    });

    lanTest('码到期就作废', (w) async {
      final mac = await w.machine('A');
      await w.showCode(mac);
      expect((await mac.reaches<PairingFailed>()).error, PairingError.expired);
      await until(() => !mac.service.state.value.enabled, '停止监听');
    }, timing: const SyncTiming(code: Duration(milliseconds: 300)));

    lanTest('换了新码，旧码不能再用', (w) async {
      final mac = await w.machine('A');
      final ios = await w.machine('B', platform: phone);
      final old = await w.showCode(mac);
      final fresh = await w.showCode(mac);
      expect(fresh, isNot(old));
      await ios.service.pairWithCode(old);
      expect((await ios.reaches<PairingFailed>()).error, PairingError.expired);
      expect(mac.pairing, isA<PairingShowCode>());
      await ios.service.pairWithCode(fresh);
      await ios.reaches<PairingConfirmScan>();
    });

    lanTest('换新码时不经过空闲，配对页不会以为已经结束', (w) async {
      final ios = await w.machine('A', platform: phone);
      final old = await w.showCode(ios);
      final seen = <PairingState>[];
      ios.service.pairing.addListener(() => seen.add(ios.pairing));
      expect(await w.showCode(ios), isNot(old));
      expect(seen.whereType<PairingIdle>(), isEmpty);
      await ios.service.cancelPairing();
      expect(ios.pairing, isA<PairingIdle>());
    });

    lanTest('一个码只能用一次', (w) async {
      final mac = await w.machine('A');
      final ios = await w.machine('B', platform: phone);
      final thief = await w.machine('C', platform: phone);
      final code = await w.showCode(mac);
      await ios.service.pairWithCode(code);
      await ios.reaches<PairingConfirmScan>();
      await thief.service.pairWithCode(code);
      expect(
        (await thief.reaches<PairingFailed>()).error,
        PairingError.expired,
      );
      // 正在进行的不受影响
      expect(ios.pairing, isA<PairingConfirmScan>());
      await ios.service.cancelPairing();
      expect((await mac.reaches<PairingFailed>()).error, PairingError.rejected);
      await ios.service.pairWithCode(code);
      expect(
        (await ios.reaches<PairingFailed>()).error,
        isIn([PairingError.expired, PairingError.unreachable]),
      );
    });

    lanTest('电脑不在了', (w) async {
      final mac = await w.machine('A');
      final ios = await w.machine('B', platform: phone);
      final code = await w.showCode(mac);
      await mac.service.cancelPairing();
      await until(() => !mac.service.state.value.enabled, '停止监听');
      await ios.service.pairWithCode(code);
      expect(
        (await ios.reaches<PairingFailed>()).error,
        PairingError.unreachable,
      );
    });

    lanTest('预览时取消，两边都没有变化', (w) async {
      final mac = await w.machine('A');
      final ios = await w.machine('B', platform: phone);
      await mac.add('a');
      await ios.add('b');
      final before = (await mac.dump(), await ios.dump());
      await ios.service.pairWithCode(await w.showCode(mac));
      await w.confirmScan(ios, mac);
      await ios.reaches<PairingPreview>();
      await ios.service.cancelPairing();
      expect(
        (await mac.reaches<PairingFailed>()).error,
        PairingError.notMerged,
      );
      expect((await mac.dump(), await ios.dump()), before);
      expect(mac.service.state.value.peers, isEmpty);
      expect(ios.service.state.value.peers, isEmpty);
      expect(mac.service.state.value.undoUntil, isNull);
    });

    lanTest('电脑不认识扫码的人，点了取消', (w) async {
      final mac = await w.machine('A');
      final thief = await w.machine('B', platform: phone);
      await mac.add('a');
      await thief.service.pairWithCode(await w.showCode(mac));
      await thief.reaches<PairingConfirmScan>();
      await thief.service.confirmPairing();
      await mac.reaches<PairingConfirmScan>();
      await mac.service.cancelPairing();
      expect(
        (await thief.reaches<PairingFailed>()).error,
        PairingError.rejected,
      );
      expect(await thief.titles(), isEmpty);
      expect(mac.service.state.value.peers, isEmpty);
    });

    lanTest('确认前断线，作废', (w) async {
      final mac = await w.machine('A');
      final ios = await w.machine('B', platform: phone);
      await ios.service.pairWithCode(await w.showCode(mac));
      await ios.reaches<PairingConfirmScan>();
      w.net.cut();
      await ios.reaches<PairingFailed>();
      await mac.reaches<PairingFailed>();
      await ios.service.confirmPairing();
      expect(ios.pairing, isA<PairingFailed>());
      expect(mac.service.state.value.peers, isEmpty);
    });

    lanTest('配对途中锁定，作废', (w) async {
      final mac = await w.machine('A');
      final ios = await w.machine('B', platform: phone);
      await ios.service.pairWithCode(await w.showCode(mac));
      await ios.reaches<PairingConfirmScan>();
      mac.vault.lock();
      expect(mac.pairing, isA<PairingFailed>());
      await ios.reaches<PairingFailed>();
    });

    lanTest('验证身份时进了后台，回来还能接着配', (w) async {
      final mac = await w.machine('A');
      final ios = await w.machine('B', platform: phone);
      await ios.service.pairWithCode(await w.showCode(mac));
      await ios.reaches<PairingConfirmScan>();
      ios.service.setForeground(false);
      ios.service.setForeground(true);
      expect(ios.pairing, isA<PairingConfirmScan>());
      // 一直不回来就断开
      ios.service.setForeground(false);
      await ios.reaches<PairingFailed>();
      await mac.reaches<PairingFailed>();
      await until(() => ios.discovery.advertised == null, '手机停止广播');
    });

    lanTest('版本对不上，两边都说得出谁旧', (w) async {
      final mac = await w.machine('A');
      final ios = await w.machine('B', platform: phone);
      mac.service.debugProtocolVersion = 9;
      await ios.service.pairWithCode(await w.showCode(mac));
      expect(
        (await ios.reaches<PairingFailed>()).error,
        PairingError.selfTooOld,
      );
      expect(
        (await mac.reaches<PairingFailed>()).error,
        PairingError.peerTooOld,
      );
    });

    lanTest('恢复备份后还没选之前，不能再配对新设备', (w) async {
      final mac = await w.machine('A');
      final ios = await w.machine('B', platform: phone);
      await w.pairByScan(ios, mac);
      await mac.db.setSetting('syncPausedAfterRestore', '1');
      await until(() => mac.service.state.value.paused, '暂停');
      await mac.service.startPairing();
      expect((mac.pairing as PairingFailed).error, PairingError.paused);
      // 扫别人的码也一样说得出原因（D29）
      final third = await w.machine('C');
      await mac.service.pairWithCode(await w.showCode(third));
      expect((mac.pairing as PairingFailed).error, PairingError.paused);
      await mac.service.cancelPairing();
      await third.service.cancelPairing();

      // 选过以后就能配了
      await mac.service.resumeAfterRestore(pushToOthers: false);
      await w.pairByScan(mac, third);
      expect(mac.knows(third), isTrue);
    });

    lanTest('扫码后两边显示同一个数字，每次都不一样（D28）', (w) async {
      final a = await w.machine('iPhone', platform: phone);
      final b = await w.machine('iPhone', platform: phone);
      final seen = <String>{};
      for (var i = 0; i < 3; i++) {
        await a.service.pairWithCode(await w.showCode(b));
        final code = (await a.reaches<PairingConfirmScan>()).code;
        expect(code, matches(RegExp(r'^\d{6}$')));
        expect((await b.reaches<PairingConfirmScan>()).code, code);
        seen.add(code);
        // 先确认的一边接着显示，另一边确认时才有得对
        await a.service.confirmPairing();
        expect((a.pairing as PairingWaiting).code, code);
        await a.service.cancelPairing();
        await b.reaches<PairingFailed>();
        await b.service.cancelPairing();
      }
      expect(seen.length, greaterThan(1));
    });

    lanTest('看过预览才取消的，说没有合并，不说没传数据（B15）', (w) async {
      final mac = await w.machine('A');
      final ios = await w.machine('B', platform: phone);
      for (final (quits, told) in [(ios, mac), (mac, ios)]) {
        await ios.service.pairWithCode(await w.showCode(mac));
        await w.confirmScan(ios, mac);
        await ios.reaches<PairingPreview>();
        await mac.reaches<PairingWaiting>();
        await quits.service.cancelPairing();
        expect(
          (await told.reaches<PairingFailed>()).error,
          PairingError.notMerged,
        );
        expect(told.service.state.value.peers, isEmpty);
        await told.service.cancelPairing();
      }
      // 还没都确认就取消的，确实没传过
      await ios.service.pairWithCode(await w.showCode(mac));
      await ios.reaches<PairingConfirmScan>();
      await mac.reaches<PairingConfirmScan>();
      await mac.service.confirmPairing();
      await ios.service.cancelPairing();
      expect(
        (await mac.reaches<PairingFailed>()).error,
        PairingError.rejected,
      );
    });
  });

  group('核对数字', () {
    Future<(PairingConfirmCode, PairingConfirmCode)> meet(
      World w,
      Machine a,
      Machine b,
    ) async {
      await w.showCode(a);
      await w.showCode(b);
      await until(() => a.service.state.value.nearby.isNotEmpty, '看见附近的');
      final found = a.service.state.value.nearby.single;
      expect(found.name, b.name);
      await a.service.pairWithNearby(found.id);
      return (
        await a.reaches<PairingConfirmCode>(),
        await b.reaches<PairingConfirmCode>(),
      );
    }

    lanTest('两边数字一样，都确认才算', (w) async {
      final a = await w.machine('客厅');
      final b = await w.machine('书房', platform: DevicePlatform.windows);
      await a.add('a');
      await b.add('b');
      final (ca, cb) = await meet(w, a, b);
      expect(ca.code, cb.code);
      expect(ca.code, matches(RegExp(r'^\d{6}$')));
      expect(ca.platform, DevicePlatform.windows);

      await a.service.confirmPairing();
      expect((a.pairing as PairingConfirmCode).waitingForPeer, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(a.pairing, isA<PairingConfirmCode>());
      await b.service.confirmPairing();
      await a.reaches<PairingPreview>();
      await b.reaches<PairingWaiting>();
      await a.service.confirmMerge();
      await w.finish(a, b);
      expect(await b.titles(), ['a', 'b']);
    });

    lanTest('说不一样，两边都作废', (w) async {
      final a = await w.machine('A');
      final b = await w.machine('B');
      await meet(w, a, b);
      await a.service.confirmPairing();
      await b.service.cancelPairing();
      expect((await a.reaches<PairingFailed>()).error, PairingError.rejected);
      expect(b.pairing, isA<PairingIdle>());
      expect(a.service.state.value.peers, isEmpty);
    });

    lanTest('没停在添加页面的电脑不会出现在附近，名字也不外泄', (w) async {
      final a = await w.machine('A');
      final b = await w.machine('B');
      final c = await w.machine('C');
      await w.pairByScan(b, c);
      await w.showCode(a);
      await until(() => b.discovery.advertised != null, 'B 在广播');
      expect(a.service.state.value.nearby, isEmpty);
      expect(b.discovery.advertised!.txt.keys, {'nonce', 'tag'});
      expect(a.discovery.advertised!.txt['name'], 'A');
    });
  });
}
