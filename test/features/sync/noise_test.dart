import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/features/sync/transport/noise.dart';

Uint8List _unhex(String s) => Uint8List.fromList([
      for (var i = 0; i < s.length; i += 2)
        int.parse(s.substring(i, i + 2), radix: 16),
    ]);
String _hex(List<int> b) =>
    b.map((e) => e.toRadixString(16).padLeft(2, '0')).join();

void main() {
  final fixture = jsonDecode(
    File('test/fixtures/noise/noise_vectors.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final vectors = (fixture['vectors'] as List).cast<Map<String, dynamic>>();

  group('公开测试向量', () {
    for (final pattern in NoisePattern.values) {
      test(pattern.protocolName, () async {
        final v = vectors
            .singleWhere((v) => v['protocol_name'] == pattern.protocolName);
        Future<NoiseHandshake> side(String p, {required bool initiator}) async =>
            NoiseHandshake.start(
              pattern: pattern,
              initiator: initiator,
              staticKey:
                  await NoiseKeyPair.fromPrivate(_unhex(v['${p}_static'] as String)),
              debugEphemeral: await NoiseKeyPair.fromPrivate(
                _unhex(v['${p}_ephemeral'] as String),
              ),
              remoteStatic: v['${p}_remote_static'] == null
                  ? null
                  : _unhex(v['${p}_remote_static'] as String),
              psk: pattern.needsPsk
                  ? _unhex((v['${p}_psks'] as List).single as String)
                  : null,
              prologue: _unhex(v['${p}_prologue'] as String),
            );
        final a = await side('init', initiator: true);
        final b = await side('resp', initiator: false);
        NoiseSession? sa, sb;
        final messages = (v['messages'] as List).cast<Map<String, dynamic>>();
        for (var i = 0; i < messages.length; i++) {
          final payload = _unhex(messages[i]['payload'] as String);
          final Uint8List wire, got;
          if (!a.finished) {
            final from = i.isEven ? a : b, to = i.isEven ? b : a;
            wire = await from.write(payload);
            got = await to.read(wire);
          } else {
            sa ??= await a.finish();
            sb ??= await b.finish();
            final from = i.isEven ? sa : sb, to = i.isEven ? sb : sa;
            wire = await from.send.encrypt(payload);
            got = await to.receive.decrypt(wire);
          }
          expect(_hex(wire), messages[i]['ciphertext'], reason: '第 $i 条');
          expect(got, payload);
        }
        expect(_hex(sa!.handshakeHash), v['handshake_hash']);
        expect(_hex(sb!.handshakeHash), v['handshake_hash']);
        expect(_hex(sa.remoteStatic), _hex(b.debugStatic));
        expect(_hex(sb.remoteStatic), _hex(a.debugStatic));
      });
    }
  });

  test('二维码里的一次性密钥不对，握手失败', () async {
    final a = await NoiseKeyPair.generate(), b = await NoiseKeyPair.generate();
    final i = await NoiseHandshake.start(
        pattern: NoisePattern.xkPsk3, initiator: true, staticKey: a,
        remoteStatic: b.publicKey, psk: randomBytes(32));
    final r = await NoiseHandshake.start(
        pattern: NoisePattern.xkPsk3, initiator: false, staticKey: b,
        psk: randomBytes(32));
    await r.read(await i.write());
    await i.read(await r.write());
    await expectLater(r.read(await i.write()), throwsA(isA<NoiseException>()));
  });

  test('重连时对方不是配对过的那台，握手失败', () async {
    final a = await NoiseKeyPair.generate(), b = await NoiseKeyPair.generate();
    final i = await NoiseHandshake.start(
        pattern: NoisePattern.ik, initiator: true, staticKey: a,
        remoteStatic: (await NoiseKeyPair.generate()).publicKey);
    final r = await NoiseHandshake.start(
        pattern: NoisePattern.ik, initiator: false, staticKey: b);
    await expectLater(r.read(await i.write()), throwsA(isA<NoiseException>()));
  });

  test('密文被改、重放都解不开', () async {
    final key = randomBytes(32);
    final m = await NoiseCipher(key).encrypt(utf8.encode('secret'));
    final changed = Uint8List.fromList(m)..[0] ^= 1;
    await expectLater(
        NoiseCipher(key).decrypt(changed), throwsA(isA<NoiseException>()));
    final receiver = NoiseCipher(key);
    await receiver.decrypt(m);
    await expectLater(receiver.decrypt(m), throwsA(isA<NoiseException>()));
  });
}
