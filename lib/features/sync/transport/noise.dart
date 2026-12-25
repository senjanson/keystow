import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

/// Noise 协议（https://noiseprotocol.org/noise.html，第 34 版）的一个子集，
/// 固定用 25519 / ChaChaPoly / SHA256。test/features/sync/noise_test.dart 用公开的
/// 测试向量核对每一步的密文。
enum NoisePattern {
  /// 电脑和电脑配对：双方事先什么都不知道，握手后靠核对 6 位数字确认对方
  xx('Noise_XX_25519_ChaChaPoly_SHA256', [], [
    [_T.e],
    [_T.e, _T.ee, _T.s, _T.es],
    [_T.s, _T.se],
  ]),

  /// 扫码配对：二维码里有对方的公钥和一次性密钥
  xkPsk3('Noise_XKpsk3_25519_ChaChaPoly_SHA256', [_T.s], [
    [_T.e, _T.es],
    [_T.e, _T.ee],
    [_T.s, _T.se, _T.psk],
  ]),

  /// 配对以后重连：双方都存着对方的公钥
  ik('Noise_IK_25519_ChaChaPoly_SHA256', [_T.s], [
    [_T.e, _T.es, _T.s, _T.ss],
    [_T.e, _T.ee, _T.se],
  ]);

  const NoisePattern(this.protocolName, this._responderPre, this._messages);

  final String protocolName;
  final List<_T> _responderPre;
  final List<List<_T>> _messages;

  bool get needsRemoteStatic => _responderPre.isNotEmpty;
  bool get needsPsk => this == xkPsk3;
}

enum _T { e, s, ee, es, se, ss, psk }

/// 握手或解密失败。不带细节：日志里不能出现密钥和明文。
class NoiseException implements Exception {
  const NoiseException(this.message);
  final String message;

  @override
  String toString() => 'NoiseException: $message';
}

const noiseKeyLength = 32;
const _tagLength = 16;

/// Noise 规定一条消息最长 65535 字节，含 16 字节校验
const noiseMaxPlaintext = 65535 - _tagLength;

final _x25519 = X25519();
final _aead = Chacha20.poly1305Aead();
final _sha256 = Sha256();
final _hmac = Hmac.sha256();

/// 设备身份密钥（X25519）。
@immutable
class NoiseKeyPair {
  const NoiseKeyPair({required this.privateKey, required this.publicKey});

  final Uint8List privateKey;
  final Uint8List publicKey;

  static Future<NoiseKeyPair> generate() => fromPrivate(randomBytes(32));

  static Future<NoiseKeyPair> fromPrivate(List<int> privateKey) async {
    final pair = await _x25519.newKeyPairFromSeed(privateKey);
    final public = await pair.extractPublicKey();
    return NoiseKeyPair(
      privateKey: Uint8List.fromList(privateKey),
      publicKey: Uint8List.fromList(public.bytes),
    );
  }
}

Uint8List randomBytes(int length) {
  final random = Random.secure();
  return Uint8List.fromList(
    List.generate(length, (_) => random.nextInt(256)),
  );
}

/// 比较时间不随内容变化。
bool constantTimeEquals(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}

Future<Uint8List> _dh(NoiseKeyPair own, Uint8List remote) async {
  final pair = SimpleKeyPairData(
    own.privateKey,
    publicKey: SimplePublicKey(own.publicKey, type: KeyPairType.x25519),
    type: KeyPairType.x25519,
  );
  final shared = await _x25519.sharedSecretKey(
    keyPair: pair,
    remotePublicKey: SimplePublicKey(remote, type: KeyPairType.x25519),
  );
  final bytes = Uint8List.fromList(await shared.extractBytes());
  // 对方给的是低阶点时结果全是 0，等于没有密钥交换
  if (bytes.every((b) => b == 0)) {
    throw const NoiseException('invalid public key');
  }
  return bytes;
}

Future<Uint8List> _hash(List<int> data) async =>
    Uint8List.fromList((await _sha256.hash(data)).bytes);

Future<Uint8List> _mac(List<int> key, List<int> data) async =>
    Uint8List.fromList(
      (await _hmac.calculateMac(data, secretKey: SecretKey(key))).bytes,
    );

Future<List<Uint8List>> _hkdf(List<int> ck, List<int> input, int count) async {
  final temp = await _mac(ck, input);
  final out = <Uint8List>[];
  var previous = Uint8List(0);
  for (var i = 1; i <= count; i++) {
    previous = await _mac(temp, [...previous, i]);
    out.add(previous);
  }
  return out;
}

/// 一个方向的加密状态。每条消息的序号加一，漏掉、重复、调换顺序都会解不开。
class NoiseCipher {
  NoiseCipher(Uint8List key) : _key = SecretKey(key);

  final SecretKey _key;
  int _n = 0;

  Uint8List _nextNonce() {
    final nonce = Uint8List(12);
    ByteData.sublistView(nonce).setUint64(4, _n++, Endian.little);
    return nonce;
  }

  Future<Uint8List> encrypt(List<int> plaintext, {List<int> ad = const []}) async {
    // 序号要在第一个 await 之前取，两次调用交错也不会用到同一个
    final nonce = _nextNonce();
    final box = await _aead.encrypt(
      plaintext,
      secretKey: _key,
      nonce: nonce,
      aad: ad,
    );
    return (BytesBuilder(copy: false)
          ..add(box.cipherText)
          ..add(box.mac.bytes))
        .toBytes();
  }

  Future<Uint8List> decrypt(Uint8List data, {List<int> ad = const []}) async {
    if (data.length < _tagLength) throw const NoiseException('message too short');
    final nonce = _nextNonce();
    final split = data.length - _tagLength;
    try {
      return Uint8List.fromList(
        await _aead.decrypt(
          SecretBox(
            Uint8List.sublistView(data, 0, split),
            nonce: nonce,
            mac: Mac(Uint8List.sublistView(data, split)),
          ),
          secretKey: _key,
          aad: ad,
        ),
      );
    } on SecretBoxAuthenticationError {
      throw const NoiseException('authentication failed');
    }
  }
}

class _Symmetric {
  late Uint8List _ck;
  late Uint8List h;
  NoiseCipher? _cipher;

  Future<void> init(String name) async {
    final bytes = ascii.encode(name);
    h = bytes.length <= 32
        ? (Uint8List(32)..setAll(0, bytes))
        : await _hash(bytes);
    _ck = h;
  }

  Future<void> mixHash(List<int> data) async => h = await _hash([...h, ...data]);

  Future<void> mixKey(List<int> input) async {
    final out = await _hkdf(_ck, input, 2);
    _ck = out[0];
    _cipher = NoiseCipher(out[1]);
  }

  Future<void> mixKeyAndHash(List<int> input) async {
    final out = await _hkdf(_ck, input, 3);
    _ck = out[0];
    await mixHash(out[1]);
    _cipher = NoiseCipher(out[2]);
  }

  bool get hasKey => _cipher != null;

  Future<Uint8List> encryptAndHash(List<int> plaintext) async {
    final out = await _cipher?.encrypt(plaintext, ad: h) ??
        Uint8List.fromList(plaintext);
    await mixHash(out);
    return out;
  }

  Future<Uint8List> decryptAndHash(Uint8List data) async {
    final out = await _cipher?.decrypt(data, ad: h) ?? data;
    await mixHash(data);
    return out;
  }

  Future<List<NoiseCipher>> split() async => [
        for (final key in await _hkdf(_ck, const [], 2)) NoiseCipher(key),
      ];
}

/// 握手完成后的两个方向的密钥。
class NoiseSession {
  const NoiseSession({
    required this.send,
    required this.receive,
    required this.handshakeHash,
    required this.remoteStatic,
  });

  final NoiseCipher send;
  final NoiseCipher receive;

  /// 这次握手的唯一标识，双方相同；中间人两边的值一定不同
  final Uint8List handshakeHash;

  /// 对方的身份公钥，已经验证过对方持有私钥
  final Uint8List remoteStatic;
}

class NoiseHandshake {
  NoiseHandshake._(this.pattern, this._static, this.initiator, this._ephemeral,
      this._remoteStatic, this._psk);

  static Future<NoiseHandshake> start({
    required NoisePattern pattern,
    required bool initiator,
    required NoiseKeyPair staticKey,
    Uint8List? remoteStatic,
    Uint8List? psk,
    List<int> prologue = const [],
    @visibleForTesting NoiseKeyPair? debugEphemeral,
  }) async {
    if (initiator && pattern.needsRemoteStatic && remoteStatic == null) {
      throw ArgumentError('$pattern needs the responder public key');
    }
    if (pattern.needsPsk && psk?.length != noiseKeyLength) {
      throw ArgumentError('$pattern needs a 32-byte psk');
    }
    final hs = NoiseHandshake._(pattern, staticKey, initiator, debugEphemeral,
        initiator ? remoteStatic : null, psk);
    await hs._sym.init(pattern.protocolName);
    await hs._sym.mixHash(prologue);
    if (pattern.needsRemoteStatic) {
      await hs._sym.mixHash(initiator ? remoteStatic! : staticKey.publicKey);
    }
    return hs;
  }

  final NoisePattern pattern;
  final bool initiator;
  final NoiseKeyPair _static;
  final Uint8List? _psk;
  final _sym = _Symmetric();
  NoiseKeyPair? _ephemeral;
  Uint8List? _remoteEphemeral;
  Uint8List? _remoteStatic;
  int _index = 0;

  @visibleForTesting
  Uint8List get debugStatic => _static.publicKey;

  bool get finished => _index >= pattern._messages.length;

  /// 现在轮到自己发
  bool get myTurn => !finished && _index.isEven == initiator;

  /// 对方的身份公钥，收到之前是 null
  Uint8List? get remoteStatic => _remoteStatic;

  Future<Uint8List> write([List<int> payload = const []]) async {
    if (!myTurn) throw StateError('not my turn');
    final out = BytesBuilder(copy: false);
    for (final token in pattern._messages[_index]) {
      switch (token) {
        case _T.e:
          final e = _ephemeral ??= await NoiseKeyPair.generate();
          out.add(e.publicKey);
          await _mixEphemeral(e.publicKey);
        case _T.s:
          out.add(await _sym.encryptAndHash(_static.publicKey));
        default:
          await _mixDh(token);
      }
    }
    out.add(await _sym.encryptAndHash(payload));
    _index++;
    return out.toBytes();
  }

  Future<Uint8List> read(Uint8List message) async {
    if (finished || myTurn) throw StateError('not expecting a message');
    var offset = 0;
    Uint8List take(int length) {
      if (message.length - offset < length) {
        throw const NoiseException('handshake message too short');
      }
      final part =
          Uint8List.fromList(message.sublist(offset, offset + length));
      offset += length;
      return part;
    }

    for (final token in pattern._messages[_index]) {
      switch (token) {
        case _T.e:
          final e = _remoteEphemeral = take(noiseKeyLength);
          await _mixEphemeral(e);
        case _T.s:
          final length = noiseKeyLength + (_sym.hasKey ? _tagLength : 0);
          _remoteStatic = await _sym.decryptAndHash(take(length));
        default:
          await _mixDh(token);
      }
    }
    final payload = await _sym.decryptAndHash(take(message.length - offset));
    _index++;
    return payload;
  }

  Future<NoiseSession> finish() async {
    if (!finished) throw StateError('handshake not finished');
    final keys = await _sym.split();
    return NoiseSession(
      send: initiator ? keys[0] : keys[1],
      receive: initiator ? keys[1] : keys[0],
      handshakeHash: _sym.h,
      remoteStatic: _remoteStatic!,
    );
  }

  Future<void> _mixEphemeral(Uint8List public) async {
    await _sym.mixHash(public);
    // 带 psk 的模式里，临时公钥也要混进密钥
    if (pattern.needsPsk) await _sym.mixKey(public);
  }

  Future<void> _mixDh(_T token) async {
    if (token == _T.psk) return _sym.mixKeyAndHash(_psk!);
    // 两个字母依次是发起方、响应方用的密钥
    final ownIsEphemeral = switch (token) {
      _T.ee => true,
      _T.ss => false,
      _T.es => initiator,
      _T.se => !initiator,
      _ => throw StateError('unexpected token'),
    };
    final remoteIsEphemeral = switch (token) {
      _T.ee => true,
      _T.ss => false,
      _T.es => !initiator,
      _T.se => initiator,
      _ => throw StateError('unexpected token'),
    };
    await _sym.mixKey(
      await _dh(
        ownIsEphemeral ? _ephemeral! : _static,
        remoteIsEphemeral ? _remoteEphemeral! : _remoteStatic!,
      ),
    );
  }
}
