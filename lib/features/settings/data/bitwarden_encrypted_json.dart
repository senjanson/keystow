import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';

import 'bitwarden_json_importer.dart' show EncryptedImportFileException;
import 'import_entry.dart';

/// Bitwarden 设了文件密码的 JSON 导出（`encrypted: true` 且 `passwordProtected: true`）。
///
/// 解密方式照 Bitwarden 自己的导入器（`bitwarden-password-protected-importer.ts`）：
/// 文件密码加 `salt` 按 KDF 派生 32 字节密钥，用 HKDF-Expand 拉伸成加密和 MAC 两把
/// 密钥，先解 `encKeyValidation_DO_NOT_EDIT` 校验密码，再解 `data`，得到的是未加密的
/// JSON 导出。
class BitwardenPasswordProtectedExport {
  final String salt;
  final int kdfType;
  final int kdfIterations;

  /// Argon2id 的内存，单位 MiB。
  final int? kdfMemory;
  final int? kdfParallelism;
  final String encKeyValidation;
  final String data;

  const BitwardenPasswordProtectedExport._({
    required this.salt,
    required this.kdfType,
    required this.kdfIterations,
    required this.kdfMemory,
    required this.kdfParallelism,
    required this.encKeyValidation,
    required this.data,
  });

  static const kdfPbkdf2 = 0;
  static const kdfArgon2id = 1;

  /// [decoded] 是设了文件密码的导出时返回它，否则返回 null（包括只用账号加密的导出）。
  /// 字段不全时抛 [EncryptedImportFileException]（同样读不了），用了不认识的 KDF
  /// 或参数超出 Bitwarden 自己允许的范围时抛 [UnsupportedImportFileException]，不往下猜。
  static BitwardenPasswordProtectedExport? tryParse(Object? decoded) {
    if (decoded is! Map ||
        decoded['encrypted'] != true ||
        decoded['passwordProtected'] != true) {
      return null;
    }
    final salt = decoded['salt'];
    final kdfType = _int(decoded['kdfType']);
    final iterations = _int(decoded['kdfIterations']);
    final validation = decoded['encKeyValidation_DO_NOT_EDIT'];
    final data = decoded['data'];
    if (salt is! String ||
        kdfType == null ||
        iterations == null ||
        iterations < 1 ||
        validation is! String ||
        data is! String) {
      // 字段不全，同样读不了，按“加密的导出”报
      throw const EncryptedImportFileException();
    }
    if (kdfType != kdfPbkdf2 && kdfType != kdfArgon2id) {
      throw UnsupportedImportFileException('Bitwarden KDF $kdfType');
    }
    final memory = _int(decoded['kdfMemory']);
    final parallelism = _int(decoded['kdfParallelism']);
    if (kdfType == kdfArgon2id &&
        (memory == null ||
            memory < 1 ||
            parallelism == null ||
            parallelism < 1)) {
      throw const EncryptedImportFileException();
    }
    // Bitwarden 自己限制 Argon2 内存最多 1024 MiB；更大的多半是改坏的文件，
    // 在手机上硬算会被系统杀掉
    if (kdfType == kdfArgon2id && memory! > 1024) {
      throw UnsupportedImportFileException('Argon2id $memory MiB');
    }
    return BitwardenPasswordProtectedExport._(
      salt: salt,
      kdfType: kdfType,
      kdfIterations: iterations,
      kdfMemory: memory,
      kdfParallelism: parallelism,
      encKeyValidation: validation,
      data: data,
    );
  }

  /// 用文件密码解开，返回未加密的 JSON 导出。密码不对时抛 [ImportWrongPasswordException]。
  ///
  /// 派生密钥要几秒，调用方应放在后台 isolate 里跑。
  Future<String> decrypt(String password) async {
    // Bitwarden 对空密码直接判为错误，不会去派生
    if (password.trim().isEmpty) throw const ImportWrongPasswordException();
    final (encKey, macKey) = await _deriveKeys(password);
    try {
      await _decryptEncString(encKeyValidation, encKey, macKey);
    } on _MacMismatch {
      throw const ImportWrongPasswordException();
    }
    final List<int> plain;
    try {
      plain = await _decryptEncString(data, encKey, macKey);
    } on _MacMismatch {
      // 校验串能解开而数据解不开：文件被改过，不是密码的问题
      throw const FormatException('Bitwarden export data was modified');
    }
    return utf8.decode(plain);
  }

  Future<(List<int>, List<int>)> _deriveKeys(String password) async {
    final passwordBytes = utf8.encode(password);
    final List<int> key;
    if (kdfType == kdfPbkdf2) {
      final derived = await DartPbkdf2(
        macAlgorithm: const DartHmac(DartSha256()),
        iterations: kdfIterations,
        bits: 256,
      ).deriveKey(
          secretKey: SecretKey(passwordBytes), nonce: utf8.encode(salt));
      key = await derived.extractBytes();
    } else {
      // Argon2id 的盐是 salt 字符串的 SHA-256，内存参数是 MiB
      final saltHash = await const DartSha256().hash(utf8.encode(salt));
      final derived = await DartArgon2id(
        parallelism: kdfParallelism!,
        memory: kdfMemory! * 1024,
        iterations: kdfIterations,
        hashLength: 32,
      ).deriveKey(secretKey: SecretKey(passwordBytes), nonce: saltHash.bytes);
      key = await derived.extractBytes();
    }
    // HKDF 只做 Expand：输出 32 字节时就是 HMAC(key, info || 0x01)
    Future<List<int>> expand(String info) async {
      final mac = await const DartHmac(DartSha256()).calculateMac(
        [...utf8.encode(info), 1],
        secretKey: SecretKey(key),
      );
      return mac.bytes;
    }

    return (await expand('enc'), await expand('mac'));
  }

  /// 解开 `2.iv|ct|mac` 形式的加密串（AES-256-CBC + HMAC-SHA256）。
  static Future<List<int>> _decryptEncString(
    String encString,
    List<int> encKey,
    List<int> macKey,
  ) async {
    final dot = encString.indexOf('.');
    if (dot < 0 || encString.substring(0, dot) != '2') {
      throw const FormatException('Unsupported Bitwarden EncString type');
    }
    final parts = encString.substring(dot + 1).split('|');
    if (parts.length != 3) {
      throw const FormatException('Malformed Bitwarden EncString');
    }
    final iv = base64Decode(parts[0]);
    final cipherText = base64Decode(parts[1]);
    final mac = base64Decode(parts[2]);

    final expected = await const DartHmac(DartSha256()).calculateMac(
      [...iv, ...cipherText],
      secretKey: SecretKey(macKey),
    );
    if (!_constantTimeEquals(expected.bytes, mac)) throw const _MacMismatch();

    return DartAesCbc.with256bits(macAlgorithm: MacAlgorithm.empty).decrypt(
      SecretBox(cipherText, nonce: iv, mac: Mac.empty),
      secretKey: SecretKey(encKey),
    );
  }

  static bool _constantTimeEquals(List<int> a, Uint8List b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (int i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  static int? _int(Object? raw) => switch (raw) {
        int v => v,
        String s => int.tryParse(s.trim()),
        _ => null,
      };
}

class _MacMismatch implements Exception {
  const _MacMismatch();
}
