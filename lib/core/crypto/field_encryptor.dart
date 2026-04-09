import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// AES-256-GCM 字段级加密/解密
///
/// 存储格式：base64(iv[12] + ciphertext + mac[16])
class FieldEncryptor {
  static final _aesGcm = AesGcm.with256bits();

  /// 用给定密钥加密明文字符串
  ///
  /// 返回 base64 编码的 `iv(12) + ciphertext + mac(16)` 字节序列
  static Future<String> encrypt(String plaintext, Uint8List keyBytes) async {
    final key = SecretKey(keyBytes);
    final nonce = _generateNonce();

    final box = await _aesGcm.encrypt(
      utf8.encode(plaintext),
      secretKey: key,
      nonce: nonce,
    );

    // 拼接 nonce + ciphertext + mac
    final combined = Uint8List(
      nonce.length + box.cipherText.length + box.mac.bytes.length,
    );
    combined.setAll(0, nonce);
    combined.setAll(nonce.length, box.cipherText);
    combined.setAll(nonce.length + box.cipherText.length, box.mac.bytes);

    return base64Encode(combined);
  }

  /// 解密 [encrypt] 返回的 base64 字符串
  ///
  /// 返回明文字符串，失败时抛出异常
  static Future<String> decrypt(String encryptedBase64, Uint8List keyBytes) async {
    final combined = base64Decode(encryptedBase64);

    const nonceLength = 12;
    const macLength = 16;
    if (combined.length < nonceLength + macLength) {
      throw const FormatException('加密数据格式错误');
    }

    final nonce = combined.sublist(0, nonceLength);
    final mac = Mac(combined.sublist(combined.length - macLength));
    final cipherText = combined.sublist(nonceLength, combined.length - macLength);

    final key = SecretKey(keyBytes);
    final box = SecretBox(cipherText, nonce: nonce, mac: mac);

    final plainBytes = await _aesGcm.decrypt(box, secretKey: key);
    return utf8.decode(plainBytes);
  }

  static List<int> _generateNonce() {
    final random = Random.secure();
    return List.generate(12, (_) => random.nextInt(256));
  }
}
