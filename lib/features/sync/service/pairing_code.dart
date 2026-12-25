import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

import '../transport/noise.dart';
import 'wire.dart';

/// 二维码由更新的 App 生成，本机不认识
class NewerPairingCode implements Exception {
  const NewerPairingCode();
}

const _prefix = 'KEYSTOW';
const _version = 1;
const _secretLength = 16;
const _maxAddresses = 4;

/// 二维码内容：`KEYSTOW1:` 加 base64url 编码的
///
///     公钥 32 | 一次性密钥 16 | 端口 2 | 地址个数 1 | 每个地址 长度 1 + 4 或 16 | 名字
///
/// 用二进制而不是网址，码点少，手机好扫。
@immutable
class PairingCode {
  const PairingCode({
    required this.publicKey,
    required this.secret,
    required this.port,
    required this.addresses,
    required this.name,
  });

  final Uint8List publicKey;

  /// 只用一次。握手用的 32 字节密钥由它算出，见 [psk]
  final Uint8List secret;
  final int port;
  final List<InternetAddress> addresses;
  final String name;

  static Uint8List newSecret() => randomBytes(_secretLength);

  static Future<Uint8List> psk(Uint8List secret) async => Uint8List.fromList(
        (await Sha256().hash([...utf8.encode('keystow-pair-v1'), ...secret]))
            .bytes,
      );

  String encode() {
    final b = BytesBuilder()
      ..add(publicKey)
      ..add(secret)
      ..addByte(port >> 8)
      ..addByte(port & 0xff);
    final used = addresses.take(_maxAddresses).toList();
    b.addByte(used.length);
    for (final a in used) {
      b
        ..addByte(a.rawAddress.length)
        ..add(a.rawAddress);
    }
    b.add(utf8.encode(truncateUtf8(name, 40)));
    return '$_prefix$_version:'
        '${base64Url.encode(b.takeBytes()).replaceAll('=', '')}';
  }

  /// 不是 Keystow 的码返回 null
  static PairingCode? parse(String text) {
    final match = RegExp('^$_prefix(\\d{1,4}):([A-Za-z0-9_-]{1,512})\$')
        .firstMatch(text.trim());
    if (match == null) return null;
    if (int.parse(match[1]!) > _version) throw const NewerPairingCode();
    final Uint8List bytes;
    try {
      bytes = base64Url.decode(base64Url.normalize(match[2]!));
    } on FormatException {
      return null;
    }
    var offset = 0;
    Uint8List? take(int n) {
      if (offset + n > bytes.length) return null;
      final part = Uint8List.fromList(bytes.sublist(offset, offset + n));
      offset += n;
      return part;
    }

    final key = take(noiseKeyLength);
    final secret = take(_secretLength);
    final port = take(2);
    final count = take(1)?.first;
    if (key == null || secret == null || port == null || count == null) {
      return null;
    }
    if (count > _maxAddresses) return null;
    final addresses = <InternetAddress>[];
    for (var i = 0; i < count; i++) {
      final length = take(1)?.first;
      if (length != 4 && length != 16) return null;
      final raw = take(length!);
      if (raw == null) return null;
      addresses.add(InternetAddress.fromRawAddress(raw));
    }
    final portNumber = port[0] << 8 | port[1];
    if (portNumber == 0 || addresses.isEmpty) return null;
    return PairingCode(
      publicKey: key,
      secret: secret,
      port: portNumber,
      addresses: addresses,
      name: cleanName(
        utf8.decode(bytes.sublist(offset), allowMalformed: true),
      ),
    );
  }
}

// ── 核对数字 ─────────────────────────────────────────────────────

const checkNonceLength = 32;

/// 发起方先交出的承诺值。没有它的话，中间人可以看到一边的随机数后不停试自己的，
/// 直到两边的 6 位数字碰巧一样
Future<Uint8List> commitNonce(Uint8List nonce) async => Uint8List.fromList(
      (await Sha256().hash([...utf8.encode('keystow-commit-v1'), ...nonce]))
          .bytes,
    );

/// 两边各自算出的 6 位数字。[handshakeHash] 每条加密连接都不同，中间有人转接的话，
/// 两边算出来就不一样
Future<String> checkDigits({
  required Uint8List initiatorNonce,
  required Uint8List responderNonce,
  required Uint8List handshakeHash,
}) async {
  final key = await Hkdf(hmac: Hmac.sha256(), outputLength: 8).deriveKey(
    secretKey: SecretKey([...initiatorNonce, ...responderNonce]),
    nonce: handshakeHash,
    info: utf8.encode('keystow-digits-v1'),
  );
  var n = 0;
  for (final b in await key.extractBytes()) {
    n = (n * 256 + b) % 1000000;
  }
  return n.toString().padLeft(6, '0');
}
