import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/features/sync/domain/sync_models.dart';

import 'machines.dart';

void main() {
  late Machine mac;
  late Machine pc;
  late Machine ios;

  Future<void> on(Machine a, Machine b) async {
    await a.service.setClipboardEnabled(true);
    await a.service.setSyncClipboard(b.id, true);
  }

  Future<void> macAndPhone(World w) async {
    mac = await w.machine('Mac');
    ios = await w.machine('手机', platform: DevicePlatform.ios);
    await w.pairByScan(ios, mac);
    await on(mac, ios);
    await on(ios, mac);
    await until(() => mac.clipboard.watching, '电脑开始看剪贴板');
  }

  List<String> recent(Machine m) =>
      [for (final e in m.service.clipboard.value.recent) e.text];

  lanTest('电脑复制：手机只进最近记录，不写系统剪贴板', (w) async {
    await macAndPhone(w);
    mac.clipboard.copy('你好');
    await until(() => recent(ios).isNotEmpty, '手机收到');
    final e = ios.service.clipboard.value.recent.single;
    expect((e.text, e.isSelf, e.deviceName), ('你好', false, 'Mac'));
    expect(ios.clipboard.written, isEmpty);
    expect(mac.service.clipboard.value.recent.single.isSelf, isTrue);
  });

  lanTest('系统不让读剪贴板：状态马上跟着变', (w) async {
    await macAndPhone(w);
    mac.clipboard.blockedBySystem.value = true;
    expect(mac.service.clipboard.value.blockedBySystem, isTrue);
    mac.clipboard.blockedBySystem.value = false;
    expect(mac.service.clipboard.value.blockedBySystem, isFalse);
  });

  lanTest('手机发送：电脑直接写剪贴板', (w) async {
    await macAndPhone(w);
    expect(await ios.service.sendText('链接'), SendResult.sent);
    expect(mac.clipboard.written, [('链接', false)]);
    expect(recent(mac), ['链接']);
    expect(recent(ios), ['链接']);
  });

  lanTest('敏感内容：对方标记隐藏，两边都不进记录', (w) async {
    await macAndPhone(w);
    expect(
      await ios.service.sendText('密码', sensitive: true, peerId: mac.id),
      SendResult.sent,
    );
    expect(mac.clipboard.written, [('密码', true)]);
    expect(recent(mac), isEmpty);
    expect(recent(ios), isEmpty);
  });

  lanTest('对方写不进剪贴板：不回“已收到”，发送方知道没成', (w) async {
    await macAndPhone(w);
    mac.clipboard.broken = true;
    expect(
      await ios.service.sendText('密码', sensitive: true, peerId: mac.id),
      SendResult.offline,
    );
    mac.clipboard.broken = false;
    expect(
      await ios.service.sendText('密码', sensitive: true, peerId: mac.id),
      SendResult.sent,
    );
  });

  lanTest('空的、太长的、没人在线', (w) async {
    await macAndPhone(w);
    expect(await ios.service.sendText(''), SendResult.empty);
    // 按字节算，不是按字数
    expect(await ios.service.sendText('长' * 40000), SendResult.tooLong);
    expect(await ios.service.sendText('a' * maxClipBytes), SendResult.sent);
    mac.service.setForeground(false);
    await until(() => ios.sees(mac, PeerLink.offline), '离线');
    expect(await ios.service.sendText('x'), SendResult.offline);
    expect(await ios.service.sendText('x', peerId: '没有'), SendResult.offline);
  });

  lanTest('连着却发不了：说清是哪边没开，不说不在线', (w) async {
    mac = await w.machine('Mac');
    ios = await w.machine('手机', platform: DevicePlatform.ios);
    await w.pairByScan(ios, mac);
    Future<SendResult> send(Machine from, Machine to) =>
        from.service.sendText('x', peerId: to.id, sensitive: true);
    expect(await send(ios, mac), SendResult.clipboardOffHere);
    await on(ios, mac);
    expect(await send(ios, mac), SendResult.clipboardOffThere);
    await on(mac, ios);
    await until(
      () async => await send(ios, mac) == SendResult.sent,
      '两边都开了',
    );
    ios.vault.lock();
    await until(() => mac.sees(ios, PeerLink.peerLocked), '手机锁了');
    expect(await send(mac, ios), SendResult.peerLocked);
    ios.service.setForeground(false);
    await until(() => mac.sees(ios, PeerLink.offline), '离线');
    expect(await send(mac, ios), SendResult.offline);
  });

  lanTest('只有一边打开时不收也不发，也不看剪贴板', (w) async {
    mac = await w.machine('Mac');
    ios = await w.machine('手机', platform: DevicePlatform.ios);
    await w.pairByScan(ios, mac);
    await on(mac, ios);
    await ios.service.setClipboardEnabled(true);
    expect(mac.clipboard.watching, isFalse);
    mac.clipboard.copy('不该发');
    expect(await mac.service.sendText('不该发'), SendResult.offline);
    await ios.service.setSyncClipboard(mac.id, true);
    await until(() => mac.clipboard.watching, '两边都开了');
    await ios.service.setClipboardEnabled(false);
    await until(() => !mac.clipboard.watching, '关掉就停');
  });

  lanTest('电脑锁着密码库照样传，但不留记录；手机锁着不收', (w) async {
    await macAndPhone(w);
    mac.clipboard.copy('之前');
    await until(() => recent(mac).isNotEmpty, '有记录');
    mac.vault.lock();
    expect(recent(mac), isEmpty);
    expect(await ios.service.sendText('锁着也收'), SendResult.sent);
    expect(mac.clipboard.written, [('锁着也收', false)]);
    expect(recent(mac), isEmpty);

    // 重启后还没解锁也能传
    await mac.reboot();
    await until(() => ios.sees(mac, PeerLink.peerLocked), '连上');
    await until(() => mac.clipboard.watching, '开始看');
    mac.clipboard.copy('没解锁');
    await until(() => recent(ios).contains('没解锁'), '手机收到');

    ios.vault.lock();
    await until(() => !mac.clipboard.watching, '手机锁了就停');
  });

  lanTest('电脑系统锁屏时不收发', (w) async {
    await macAndPhone(w);
    mac.service.setScreenLocked(true);
    await until(
        () async => await ios.service.sendText('x') == SendResult.offline, '停');
    expect(mac.clipboard.watching, isFalse);
    mac.service.setScreenLocked(false);
    await until(
        () async => await ios.service.sendText('y') == SendResult.sent, '恢复');
  });

  lanTest('别的密码管理器的隐藏内容默认跳过', (w) async {
    await macAndPhone(w);
    mac.clipboard
      ..copy('隐藏的', concealed: true)
      ..copy('普通的');
    await until(() => recent(ios).isNotEmpty, '普通的到了');
    expect(recent(ios), ['普通的']);

    await mac.service.setSkipConcealed(false);
    mac.clipboard.copy('隐藏的', concealed: true);
    await until(() => ios.clipboard.written.isNotEmpty, '到手机');
    expect(ios.clipboard.written, [('隐藏的', true)]);
    expect(recent(ios), ['普通的']);
    expect(recent(mac), ['普通的']);
  });

  lanTest('两台电脑不会来回传', (w) async {
    mac = await w.machine('Mac');
    pc = await w.machine('PC', platform: DevicePlatform.windows);
    await w.pairByScan(pc, mac);
    await on(mac, pc);
    await on(pc, mac);
    await until(() => mac.clipboard.watching && pc.clipboard.watching, '都在看');
    mac.clipboard.copy('甲');
    await until(() => pc.clipboard.written.isNotEmpty, '到 PC');
    // 剪贴板工具把刚收到的又写了一遍
    pc.clipboard.copy('甲');
    pc.clipboard.copy('乙');
    await until(() => mac.clipboard.written.isNotEmpty, '到 Mac');
    expect(mac.clipboard.written, [('乙', false)]);
  });

  lanTest('过了几秒再复制同一段，照样发（B18）', (w) async {
    await macAndPhone(w);
    mac.clipboard.copy('甲');
    await until(() => recent(ios).isNotEmpty, '收到');
    ios.vault.lock();
    ios.vault.unlock();
    await until(() => mac.clipboard.watching && mac.sees(ios), '又连着');
    expect(recent(ios), isEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    mac.clipboard.copy('甲');
    await until(() => recent(ios).contains('甲'), '又收到');
  });

  lanTest('发出去的从系统的通用剪贴板又回来，过多久都不再发（B18）', (w) async {
    await macAndPhone(w);
    mac.clipboard.copy('甲');
    await until(() => recent(ios).contains('甲'), '收到');
    ios.service.clearClipboardHistory();
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    mac.clipboard.copy('甲', remote: true);
    mac.clipboard.copy('乙', remote: true);
    await until(() => recent(ios).contains('乙'), '别的照常发');
    expect(recent(ios), ['乙']);
  });

  lanTest('收到密码后，剪贴板工具去掉标记又写一遍，不会再发出去（B9）', (w) async {
    await macAndPhone(w);
    await ios.service.sendText('密码', sensitive: true);
    await until(() => mac.clipboard.written.isNotEmpty, '电脑收到');
    mac.clipboard.copy('密码');
    mac.clipboard.copy('别的');
    await until(() => recent(ios).contains('别的'), '别的照常发');
    expect(recent(ios), ['别的']);
    expect(recent(mac), ['别的']);
  });

  lanTest('清空记录、锁定以后，马上复制同一段也照样发（B19）', (w) async {
    await macAndPhone(w);
    for (final reset in [
      () => mac.service.clearClipboardHistory(),
      () {
        mac.vault.lock();
        mac.vault.unlock();
      },
    ]) {
      mac.clipboard.copy('甲');
      await until(() => recent(ios).contains('甲'), '收到');
      ios.service.clearClipboardHistory();
      reset();
      mac.clipboard.copy('甲');
      await until(() => recent(ios).contains('甲'), '又收到');
      ios.service.clearClipboardHistory();
      mac.service.clearClipboardHistory();
    }
  });

  lanTest('清空记录、锁定以后，从系统的通用剪贴板回来的还是不再发', (w) async {
    await macAndPhone(w);
    mac.clipboard.copy('甲');
    await until(() => recent(ios).contains('甲'), '收到');
    ios.service.clearClipboardHistory();
    mac.service.clearClipboardHistory();
    mac.vault.lock();
    mac.vault.unlock();
    mac.clipboard.copy('甲', remote: true);
    mac.clipboard.copy('乙', remote: true);
    await until(() => recent(ios).contains('乙'), '别的照常发');
    expect(recent(ios), ['乙']);
  });

  lanTest('最近记录最多 20 条，重复的移到最前，可以清空', (w) async {
    await macAndPhone(w);
    for (var i = 0; i < 25; i++) {
      mac.clipboard.copy('$i');
    }
    await until(() => recent(ios).contains('24'), '都到了');
    expect(recent(ios), hasLength(20));
    expect(recent(ios).first, '24');
    mac.clipboard.copy('10');
    await until(() => recent(ios).first == '10', '移到最前');
    expect(recent(ios), hasLength(20));
    ios.service.clearClipboardHistory();
    expect(recent(ios), isEmpty);
  });
}
