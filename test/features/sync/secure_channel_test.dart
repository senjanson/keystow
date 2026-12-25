import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/features/sync/transport/noise.dart';
import 'package:password_vault/features/sync/transport/secure_channel.dart';

/// 转发并记下经过的所有字节，相当于在局域网里抓包
class _Tap {
  _Tap(this._server, this.target);
  final ServerSocket _server;
  final int target;
  final seen = BytesBuilder();
  int get port => _server.port;

  static Future<_Tap> start(int target) async {
    final tap =
        _Tap(await ServerSocket.bind(InternetAddress.loopbackIPv4, 0), target);
    tap._server.listen((a) async {
      final b = await Socket.connect(InternetAddress.loopbackIPv4, target);
      a.listen((d) { tap.seen.add(d); b.add(d); }, onDone: b.destroy, onError: (_) {});
      b.listen((d) { tap.seen.add(d); a.add(d); }, onDone: a.destroy, onError: (_) {});
      a.done.ignore();
      b.done.ignore();
    });
    return tap;
  }
}

void main() {
  late ServerSocket server;
  late NoiseKeyPair phone, mac;

  setUp(() async {
    server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    phone = await NoiseKeyPair.generate();
    mac = await NoiseKeyPair.generate();
  });
  tearDown(() => server.close());

  Future<(SecureChannel, SecureChannel)> pair({
    NoisePattern pattern = NoisePattern.ik,
    Uint8List? psk,
    Uint8List? serverPsk,
    Future<bool> Function(Uint8List)? allow,
    int? port,
  }) async {
    final accepted = server.first.then((s) => SecureChannel.accept(s,
        staticKey: mac,
        allowPattern: (_) => true,
        pskFor: () => serverPsk ?? psk,
        allow: allow));
    accepted.ignore();
    final client = await SecureChannel.connect(
        await Socket.connect(InternetAddress.loopbackIPv4, port ?? server.port),
        pattern: pattern, staticKey: phone, remoteStatic: mac.publicKey, psk: psk);
    return (client, await accepted);
  }

  test('三种方式都能连上，双方拿到对方的公钥', () async {
    for (final pattern in NoisePattern.values) {
      final (c, s) = await pair(
          pattern: pattern, psk: pattern.needsPsk ? randomBytes(32) : null);
      expect(c.remoteStatic, mac.publicKey);
      expect(s.remoteStatic, phone.publicKey);
      expect(c.handshakeHash, s.handshakeHash);
      await c.send(utf8.encode('你好'));
      expect(utf8.decode(await s.receive()), '你好');
      await c.close();
      await s.close();
      server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    }
  });

  test('大消息拆帧后完整，空消息也行，顺序不乱', () async {
    final (c, s) = await pair();
    final big = randomBytes(3 * 1024 * 1024 + 7);
    final sent = [c.send(big), c.send(const []), c.send(const [1, 2])];
    expect(await s.receive(), big);
    expect(await s.receive(), isEmpty);
    expect(await s.receive(), [1, 2]);
    await Future.wait(sent);
    await c.close();
    await s.close();
  });

  test('抓包里没有明文', () async {
    final tap = await _Tap.start(server.port);
    final (c, s) = await pair(port: tap.port);
    await c.send(utf8.encode('SuperSecretPassword'));
    await s.receive();
    final wire = latin1.decode(tap.seen.toBytes());
    expect(wire.length, greaterThan(100));
    expect(wire.contains('SuperSecret'), isFalse);
    expect(wire.contains(latin1.decode(phone.publicKey)), isFalse);
    await c.close();
    await s.close();
  });

  test('录下重连的第一条消息再重放，电脑不会当成连上了', () async {
    final tap = await _Tap.start(server.port);
    final (c, s) = await pair(port: tap.port);
    await c.close();
    await s.close();
    server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final accepted = server.first.then((s) => SecureChannel.accept(s,
        staticKey: mac, allowPattern: (_) => true));
    accepted.ignore();
    final raw = await Socket.connect(InternetAddress.loopbackIPv4, server.port);
    raw.done.ignore();
    final reply = raw.first;
    // 6 字节开头 + 2 字节长度 + 第一条握手消息（32 + 48 + 16）
    raw.add(tap.seen.toBytes().sublist(0, 6 + 2 + 96));
    expect(await reply, isNotEmpty, reason: '重放的消息本身是有效的，电脑会回复');
    raw.destroy();
    await expectLater(accepted, throwsA(isA<ChannelException>()));
  });

  test('没配对过的设备连不上', () async {
    await expectLater(
      pair(allow: (_) async => false).then((r) => r.$1.receive()),
      throwsA(isA<ChannelException>()),
    );
  });

  test('一次性密钥不对，服务端拒绝', () async {
    await expectLater(
      pair(pattern: NoisePattern.xkPsk3, psk: randomBytes(32),
              serverPsk: randomBytes(32)),
      throwsA(isA<NoiseException>()),
    );
  });

  test('乱发数据、报超大长度都直接断开', () async {
    for (final junk in [
      utf8.encode('GET / HTTP/1.1\r\n\r\n'),
      [0x4b, 0x53, 0x54, 0x57, 1, 9],
      [0x4b, 0x53, 0x54, 0x57, 1, 2, 0xff, 0xff],
    ]) {
      final accepted = server.first.then((s) => SecureChannel.accept(s,
          staticKey: mac, allowPattern: (_) => true));
      accepted.ignore();
      final raw = await Socket.connect(InternetAddress.loopbackIPv4, server.port);
      raw.done.ignore();
      raw.add(junk);
      await expectLater(accepted, throwsA(isA<ChannelException>()));
      raw.destroy();
      server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    }
  });

  test('对方断开后，收和发都报错，不会卡住', () async {
    final (c, s) = await pair();
    await s.close();
    await expectLater(c.receive(), throwsA(isA<ChannelException>()));
    await c.close();
    await expectLater(c.send([1]), throwsA(isA<ChannelException>()));
  });
}
