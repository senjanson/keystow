import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart' show compute;

// compute() 要求顶层函数
Future<DerivedKeys> _deriveKeysWorker(List<String> args) =>
    KeyDerivationService.deriveKeys(password: args[0], saltBase64: args[1]);

/// 密钥派生结果
class DerivedKeys {
  /// SQLCipher 数据库加密密钥（32 bytes）
  final Uint8List dbKey;

  /// AES-256-GCM 字段加密密钥（32 bytes）
  final Uint8List fieldKey;

  const DerivedKeys({required this.dbKey, required this.fieldKey});
}

/// 密钥派生服务
///
/// 使用 PBKDF2-HMAC-SHA256 从主密码派生加密密钥。
/// 每次解锁时在 isolate 中执行，避免阻塞 UI。
///
/// 注意：生产环境建议升级为 Argon2id（内存硬函数）。
/// 当前使用 PBKDF2 with 600,000 iterations，符合 OWASP 推荐。
class KeyDerivationService {
  /// PBKDF2 迭代次数（OWASP 2023 推荐值）
  static const int _iterations = 600000;

  /// 派生密钥长度（bytes）
  static const int _keyLength = 32;

  /// Salt 长度（bytes）
  static const int _saltLength = 16;

  /// 从随机字节生成 hex salt 字符串
  static String generateSalt() {
    final random = Random.secure();
    final bytes = Uint8List.fromList(
      List.generate(_saltLength, (_) => random.nextInt(256)),
    );
    return base64Encode(bytes);
  }

  /// 在后台 isolate 里执行 [deriveKeys]。PBKDF2 要跑好几秒，放在主 isolate 会卡住界面。
  static Future<DerivedKeys> deriveKeysInBackground({
    required String password,
    required String saltBase64,
  }) =>
      compute(_deriveKeysWorker, [password, saltBase64]);

  /// 从主密码和 salt 派生 MasterKey，再用 HKDF 分发出 dbKey 和 fieldKey
  ///
  /// [password] 用户主密码
  /// [saltBase64] generateSalt() 返回的 base64 编码的 salt
  static Future<DerivedKeys> deriveKeys({
    required String password,
    required String saltBase64,
  }) async {
    final salt = base64Decode(saltBase64);
    final passwordBytes = utf8.encode(password);

    // PBKDF2-HMAC-SHA256 派生 Master Key
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: _iterations,
      bits: _keyLength * 8,
    );

    final masterSecretKey = await pbkdf2.deriveKey(
      secretKey: SecretKey(passwordBytes),
      nonce: salt,
    );
    final masterKeyBytes = Uint8List.fromList(
      await masterSecretKey.extractBytes(),
    );

    // HKDF-SHA256 分发 dbKey 和 fieldKey
    final hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: _keyLength);

    final dbSecretKey = await hkdf.deriveKey(
      secretKey: SecretKey(masterKeyBytes),
      info: utf8.encode('db'),
    );
    final fieldSecretKey = await hkdf.deriveKey(
      secretKey: SecretKey(masterKeyBytes),
      info: utf8.encode('field'),
    );

    final dbKey = Uint8List.fromList(await dbSecretKey.extractBytes());
    final fieldKey = Uint8List.fromList(await fieldSecretKey.extractBytes());

    // 擦除 master key（减少内存暴露时间）
    masterKeyBytes.fillRange(0, masterKeyBytes.length, 0);

    return DerivedKeys(dbKey: dbKey, fieldKey: fieldKey);
  }

  /// 将 dbKey 转换为 SQLCipher 需要的 hex 格式
  static String dbKeyToHex(Uint8List dbKey) {
    return dbKey.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}
