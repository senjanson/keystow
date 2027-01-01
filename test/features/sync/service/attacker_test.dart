import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lan_discovery/lan_discovery.dart';
import 'package:password_vault/features/sync/domain/sync_models.dart';
import 'package:password_vault/features/sync/service/message_link.dart';
import 'package:password_vault/features/sync/service/pairing_code.dart';
import 'package:password_vault/features/sync/service/wire.dart';
import 'package:password_vault/features/sync/transport/noise.dart';
import 'package:password_vault/features/sync/transport/secure_channel.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

import 'machines.dart';

/// 攻击者手里的一条连接
class Rogue {
  Rogue(this.channel);
  final SecureChannel channel;

  static Future<Rogue> connect(
    int port,
    NoisePattern pattern, {
    NoiseKeyPair? key,
    Uint8List? remote,
    Uint8List? psk,
    bool hello = true,
  }) async {
    final socket = await Socket.connect('127.0.0.1', port);
    final r = Rogue(
      await SecureChannel.connect(
        socket,
        pattern: pattern,
        staticKey: key ?? await NoiseKeyPair.generate(),
        remoteStatic: remote,
        psk: psk,
      ),
    );
    if (hello) {
      await r.send(
        const Hello(
          version: protocolVersion,
          minVersion: minProtocolVersion,
          name: '坏人',
          platform: 'macos',
        ).toJson(),
      );
      await r.next('hello');
    }
    return r;
  }

  Future<void> send(Message m) => channel.send(encodeMessage(m));

  Future<Message> next(String type) async {
    while (true) {
      final m = decodeMessage(
        await channel.receive(timeout: const Duration(seconds: 3)),
      );
      if (m['t'] == type) return m;
    }
  }

  /// 对方断开之前收到的全部消息
  Future<List<Message>> rest() async {
    final out = <Message>[];
    try {
      while (true) {
        out.add(
          decodeMessage(
            await channel.receive(timeout: const Duration(seconds: 2)),
          ),
        );
      }
    } on Exception {
      return out;
    }
  }
}

void main() {
  int portOf(Machine m) => m.discovery.advertised!.port;

  Future<NoiseKeyPair> keyOf(Machine m) async {
    final raw = m.secrets.values.entries
        .firstWhere((e) => e.key != 'lan_sync.current')
        .value;
    return NoiseKeyPair.fromPrivate(
      base64Decode((jsonDecode(raw) as Map)['key'] as String),
    );
  }

  lanTest('没配对的连不上：握手就拒绝', (w) async {
    final mac = await w.machine('A');
    final ios = await w.machine('B', platform: DevicePlatform.ios);
    await mac.add('秘密条目');
    await w.pairByScan(ios, mac);
    await until(() => mac.discovery.advertised != null, '在监听');
    final remote = (await keyOf(mac)).publicKey;
    for (final pattern in NoisePattern.values) {
      await expectLater(
        Rogue.connect(
          portOf(mac),
          pattern,
          remote: pattern == NoisePattern.xx ? null : remote,
          psk: pattern.needsPsk ? Uint8List(32) : null,
        ),
        throwsA(isA<Exception>()),
        reason: '$pattern',
      );
    }
    expect(mac.service.state.value.peers, hasLength(1));
  });

  lanTest('不知道二维码里的一次性密钥，配不上', (w) async {
    final mac = await w.machine('A');
    final code = PairingCode.parse(await w.showCode(mac))!;
    await expectLater(
      Rogue.connect(
        code.port,
        NoisePattern.xkPsk3,
        remote: code.publicKey,
        psk: Uint8List(32),
      ),
      throwsA(isA<Exception>()),
    );
    expect(mac.pairing, isA<PairingShowCode>());
  });

  lanTest('核对数字之前乱发消息：什么都拿不到，也成不了配对过的设备', (w) async {
    final mac = await w.machine('A');
    await mac.add('秘密条目');
    await w.showCode(mac);
    for (final m in <Message>[
      {'t': 'accepted'},
      {'t': 'all', 'id': 0},
    ]) {
      final r = await Rogue.connect(portOf(mac), NoisePattern.xx);
      await r.send(m);
      final got = await r.rest();
      expect(got.map((m) => m['t']), everyElement(isIn(['cancel', 'ping'])));
      expect(mac.service.state.value.peers, isEmpty);
      await until(() => mac.pairing is PairingShowCode, '还在显示二维码');
    }
    // 陌生设备连上来不走，不挡住扫码
    final idle = await Rogue.connect(portOf(mac), NoisePattern.xx);
    final ios = await w.machine('B', platform: DevicePlatform.ios);
    await ios.service.pairWithCode((mac.pairing as PairingShowCode).payload);
    await ios.reaches<PairingConfirmScan>();
    await idle.channel.close();
  });

  lanTest('二维码到期时刚连上来的，一起作废', (w) async {
    final mac = await w.machine('A');
    await w.showCode(mac);
    final r = await Rogue.connect(portOf(mac), NoisePattern.xx);
    await mac.reaches<PairingFailed>();
    final nonce = Uint8List(32);
    try {
      await r.send({
        't': 'commit',
        'h': base64Encode(await commitNonce(nonce)),
      });
      await r.send({'t': 'reveal', 'n': base64Encode(nonce)});
    } on Exception {
      // 已经断开
    }
    expect((await r.rest()).map((m) => m['t']), isNot(contains('nonce')));
    expect(mac.pairing, isA<PairingFailed>());
  }, timing: const SyncTiming(code: Duration(milliseconds: 600)));

  /// 攻击者当发起方，走到显示数字
  Future<Rogue> showDigits(Machine mac) async {
    final r = await Rogue.connect(portOf(mac), NoisePattern.xx);
    final nonce = Uint8List.fromList(List.filled(32, 7));
    await r.send({
      't': 'commit',
      'h': base64Encode(await commitNonce(nonce)),
    });
    await r.next('nonce');
    await r.send({'t': 'reveal', 'n': base64Encode(nonce)});
    await mac.reaches<PairingConfirmCode>();
    return r;
  }

  lanTest('这边没点“一样”之前，对方要不到任何东西', (w) async {
    final mac = await w.machine('A');
    await mac.add('秘密条目');
    for (final type in ['all', 'merge', 'accepted', 'data', 'sum', '没见过的']) {
      await w.showCode(mac);
      final r = await showDigits(mac);
      await r.send({'t': 'confirm'});
      await r.send({'t': type, 'id': 0, 'r': <Object?>[]});
      final got = await r.rest();
      expect(got.map((m) => m['t']), everyElement(isIn(['cancel', 'ping'])),
          reason: type);
      await mac.reaches<PairingFailed>();
      expect(mac.service.state.value.peers, isEmpty);
      expect(mac.service.state.value.undoUntil, isNull);
      await until(() => !mac.service.state.value.enabled, '停止监听');
    }
  });

  lanTest('先看到对方的数再换自己的数：承诺对不上，作废', (w) async {
    final mac = await w.machine('A');
    await w.showCode(mac);
    final r = await Rogue.connect(portOf(mac), NoisePattern.xx);
    await r.send({
      't': 'commit',
      'h': base64Encode(await commitNonce(Uint8List(32))),
    });
    await r.next('nonce');
    await r.send({
      't': 'reveal',
      'n': base64Encode(List.filled(32, 1)),
    });
    expect((await mac.reaches<PairingFailed>()).error, PairingError.failed);
  });

  lanTest('中间人两头分别配对：两边显示的数字不一样', (w) async {
    final a = await w.machine('A');
    final b = await w.machine('B');
    await a.add('秘密条目');
    await w.showCode(a);
    await w.showCode(b);

    // 冒充 B 广播，等 A 来连
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final key = await NoiseKeyPair.generate();
    a.discovery.emit(
      LanFound(
        LanService(
          name: 'fake',
          addresses: const ['127.0.0.1'],
          port: server.port,
          txt: const {'nonce': '00', 'tag': '00', 'name': 'B', 'os': 'macos'},
        ),
      ),
    );
    await until(
      () => a.service.state.value.nearby.any((n) => n.id == 'fake'),
      '看见假的 B',
    );
    final incoming = server.first;
    final pairing = a.service.pairWithNearby('fake');
    final toA = Rogue(
      await SecureChannel.accept(
        await incoming,
        staticKey: key,
        allowPattern: (_) => true,
      ),
    );
    await toA.send(
      const Hello(version: protocolVersion, minVersion: minProtocolVersion, name: 'B', platform: 'macos')
          .toJson(),
    );
    final toB = await Rogue.connect(portOf(b), NoisePattern.xx, key: key);
    // 想让两边的数字一样，最好是把两边的随机数原样转过去，但 A 要等收到数才公开自己的，
    // 对 B 只能先承诺一个自己挑的
    final own = Uint8List.fromList(List.filled(32, 9));
    await toA.next('commit');
    await toB.send({'t': 'commit', 'h': base64Encode(await commitNonce(own))});
    final nb = await toB.next('nonce');
    await toA.send(nb);
    await toA.next('reveal');
    await toB.send({'t': 'reveal', 'n': base64Encode(own)});
    await pairing;
    final da = await a.reaches<PairingConfirmCode>();
    final db = await b.reaches<PairingConfirmCode>();
    expect(da.code, isNot(db.code));

    // 用户在 A 上点了“不一样”
    await a.service.cancelPairing();
    await toA.next('cancel');
    expect(a.service.state.value.peers, isEmpty);
    await server.close();
  });

  lanTest('反复连上来猜：几次之后不再理，直到重新打开页面', (w) async {
    final mac = await w.machine('A');
    await w.showCode(mac);
    var accepted = 0;
    for (var i = 0; i < 8; i++) {
      try {
        final r = await Rogue.connect(portOf(mac), NoisePattern.xx);
        accepted++;
        await r.channel.close();
      } on Exception {
        // 被拒绝
      }
      await Future<void>.delayed(const Duration(milliseconds: 30));
    }
    expect(accepted, lessThanOrEqualTo(5));
    expect(mac.pairing, isA<PairingShowCode>());
  });

  lanTest('乱七八糟的字节、连上不说话，不影响正常使用', (w) async {
    final mac = await w.machine('A');
    final ios = await w.machine('B', platform: DevicePlatform.ios);
    await w.pairByScan(ios, mac);
    await until(() => mac.discovery.advertised != null, '在监听');
    final random = Random(1);
    for (var i = 0; i < 12; i++) {
      final s = await Socket.connect('127.0.0.1', portOf(mac));
      s.done.ignore();
      s.listen((_) {}, onError: (_) {});
      if (i.isEven) {
        s.add([
          if (i % 4 == 0) ...[0x4b, 0x53, 0x54, 0x57, 1, i % 3],
          ...List.generate(3000, (_) => random.nextInt(256)),
        ]);
      }
    }
    final id = await mac.add('照常');
    await until(() async => await ios.row(id) != null, '照常同步');
  });

  /// 手机已经配对，但现在用它的密钥连上来的是攻击者
  Future<(Machine, Machine, Future<Rogue> Function())> stolen(World w) async {
    final mac = await w.machine('A');
    final ios = await w.machine('B', platform: DevicePlatform.ios);
    await mac.add('好的');
    await w.pairByScan(ios, mac);
    final key = await keyOf(ios);
    final remote = (await keyOf(mac)).publicKey;
    await ios.service.dispose();
    await until(() => mac.discovery.advertised != null, '在监听');

    Future<Rogue> open() async {
      final r = await Rogue.connect(
        portOf(mac),
        NoisePattern.ik,
        key: key,
        remote: remote,
      );
      await r.send(
        {'t': 'state', 'unlocked': true, 'vault': true, 'clip': true},
      );
      return r;
    }

    return (mac, ios, open);
  }

  lanTest('配对过的设备发坏条目：断开，不写库', (w) async {
    final (mac, ios, open) = await stolen(w);
    final before = await mac.dump();
    final item = <String, Object?>{
      'k': 0,
      'id': 'x',
      'cv': {'${ios.id}-00000000': 1},
      'mv': {'${ios.id}-00000000': 1},
      'c': {
        'type': 0,
        'title': 't',
        'subtitle': null,
        'iconType': 0,
        'iconValue': null,
        'createdAt': 1,
        'updatedAt': 1,
        'plain': '{"type":"login","username":"u","password":"p"}',
      },
      'm': {
        'categoryId': null,
        'isFavorite': 0,
        'sortOrder': 0,
        'deletedAt': null,
      },
    };
    Map<String, Object?> bad(String part, String field, Object? value) => {
          ...item,
          part: {...item[part]! as Map<String, Object?>, field: value},
        };
    final broken = <Object?>[
      null,
      7,
      {...item, 'k': 9},
      {...item, 'id': 5},
      {...item, 'id': 'x' * 5000},
      {...item, 'cv': {'../../x': 1}},
      {...item, 'cv': {'${ios.id}-00000000': -1}},
      {...item, 'cv': {'${ios.id}-00000000': 1 << 60}},
      {...item, 'm': null},
      bad('c', 'type', 99),
      bad('c', 'title', 3),
      bad('c', 'plain', 'not json'),
      bad('c', 'plain', '[]'),
      bad('c', 'plain', '{"urls":[1,2]}'),
      bad('c', 'plain', '${'{"a":' * 50}1${'}' * 50}'),
      {
        ...item,
        'c': {
          ...item['c']! as Map<String, Object?>,
          'iconType': VaultIconType.custom.dbValue,
          'iconValue': '../../../etc/passwd',
        },
      },
      bad('m', 'isFavorite', 'yes'),
    ];

    for (final record in broken) {
      final r = await open();
      await r.send({
        't': 'sum',
        'n': 1,
        'r': [
          {'k': 0, 'id': 'x', 'cv': item['cv'], 'mv': item['mv']},
        ],
      });
      final get = await r.next('get');
      await r.send({
        't': 'data',
        'id': get['id'],
        'more': false,
        'r': [record],
      });
      await r.rest();
      expect(await mac.dump(), before, reason: '$record');
    }
    // 对照：同样的步骤，数据没问题就收下
    final r = await open();
    await r.send({
      't': 'sum',
      'n': 1,
      'r': [
        {'k': 0, 'id': 'x', 'cv': item['cv'], 'mv': item['mv']},
      ],
    });
    final get = await r.next('get');
    await r.send({'t': 'data', 'id': get['id'], 'more': false, 'r': [item]});
    await until(() async => await mac.row('x') != null, '好的收下');
    await r.channel.close();
  });

  lanTest('配对过的设备发坏消息：断开，不崩溃', (w) async {
    final (mac, ios, open) = await stolen(w);
    final before = await mac.dump();
    for (final m in <Message>[
      {'t': 'sum', 'n': 'x', 'r': <Object?>[]},
      {'t': 'sum', 'n': 1, 'r': 'x'},
      {'t': 'get', 'id': 1, 'keys': 5},
      {'t': 'get', 'id': 1, 'keys': [[0]]},
      {'t': 'icons', 'id': 1, 'names': ['../../secret.png']},
      {'t': 'clip', 'id': 1, 'text': 5},
      {'t': 'clip', 'id': 1, 'text': 'x' * (maxClipBytes + 1)},
    ]) {
      final r = await open();
      await r.send(m);
      await r.rest();
      await until(() => mac.sees(ios, PeerLink.offline), '断开 $m');
    }
    // 没打开剪贴板，对方硬发也不收
    final r = await open();
    await r.send({'t': 'clip', 'id': 1, 'text': '硬塞'});
    await r.send({'t': 'data', 'id': 99, 'r': <Object?>[]});
    await r.send({'t': '以后的新消息'});
    await r.next('state');
    expect(mac.clipboard.written, isEmpty);
    expect(await mac.dump(), before);
    await r.channel.close();
  });

  lanTest('同一个地址连得太快就先不理', (w) async {
    final mac = await w.machine('A');
    await w.showCode(mac);
    var closed = 0;
    for (var i = 0; i < 40; i++) {
      final s = await Socket.connect('127.0.0.1', portOf(mac));
      s.done.ignore();
      s.listen((_) {}, onError: (_) => closed++, onDone: () => closed++);
    }
    await until(() => closed >= 20, '多出来的被断开');
    expect(mac.pairing, isA<PairingShowCode>());
  });

  lanTest('线路上看不到明文，日志和安全存储之外也没有名字', (w) async {
    final mac = await w.machine('书房电脑');
    final ios = await w.machine('B', platform: DevicePlatform.ios);
    await mac.add('SecretTitle', password: 'SecretPassword');
    await w.pairByScan(ios, mac);
    final wire = latin1.decode(w.net.seen.toBytes());
    expect(wire.length, greaterThan(1000));
    for (final s in ['SecretTitle', 'SecretPassword', 'vault', ios.id]) {
      expect(wire, isNot(contains(s)));
    }
    final settings = await mac.db.select(mac.db.appSettings).get();
    expect('$settings', isNot(contains(ios.id)));
  });

  lanTest('配对页上的设备名去掉控制字符和翻转字符，太长的截短', (w) async {
    expect(cleanName('a\u202eb\nc'), 'abc');
    expect(cleanName('名' * 100), '名' * maxNameLength);
    expect(cleanName(' \u200b '), '?');
  });

  test('图标：不是 PNG、尺寸离谱的不收', () {
    expect(isSmallPng(tinyPng), isTrue);
    expect(isSmallPng(Uint8List(100)), isFalse);
    final huge = Uint8List.fromList(tinyPng)..[17] = 0xff;
    expect(isSmallPng(huge), isFalse);
    expect(isIconName('../a.png'), isFalse);
  });
}
