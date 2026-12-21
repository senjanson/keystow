import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/crypto/field_encryptor.dart';
import 'package:password_vault/core/crypto/key_derivation.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

/// iOS 自动填充扩展用 Swift 重新实现了密钥派生和字段解密，两边靠同一份测试向量对齐：
/// 这里保证向量和 Dart 的实现一致，扩展的测试读同一个文件。
///
/// 这里失败说明加密格式变了，扩展会解不开密码库，要同时改扩展。确认要改时重新生成：
/// `UPDATE_AUTOFILL_VECTORS=1 fvm flutter test test/core/crypto/autofill_vectors_test.dart`
const _path = 'test/fixtures/autofill/crypto_vectors.json';

const _password = 'Autofill-向量-🔑 1';
const _saltBase64 = 'AAECAwQFBgcICQoLDA0ODw==';

/// 和 SessionManager 的 `_knownPlaintext` 一致。
const _verifyPlaintext = 'vault_ok';

const _login = LoginData(
  urls: ['https://example.com/login', 'accounts.example.org'],
  username: 'user@example.com',
  password: r'p@ss"\词🔑',
  notes: '第一行\n第二行',
);

void main() {
  test('自动填充扩展的测试向量和当前加密实现一致', () async {
    final file = File(_path);
    if (Platform.environment['UPDATE_AUTOFILL_VECTORS'] == '1') {
      await file.parent.create(recursive: true);
      await file.writeAsString(await _generate());
    }
    final vectors = jsonDecode(await file.readAsString()) as Map<String, dynamic>;

    final keys = await KeyDerivationService.deriveKeys(
      password: vectors['password'] as String,
      saltBase64: vectors['salt'] as String,
    );
    expect(KeyDerivationService.dbKeyToHex(keys.dbKey), vectors['dbKeyHex']);
    expect(
      KeyDerivationService.dbKeyToHex(keys.fieldKey),
      vectors['fieldKeyHex'],
    );

    final verify = vectors['verify'] as Map<String, dynamic>;
    expect(verify['plaintext'], _verifyPlaintext);
    expect(
      await FieldEncryptor.decrypt(verify['encrypted'] as String, keys.fieldKey),
      _verifyPlaintext,
    );

    final login = vectors['login'] as Map<String, dynamic>;
    final json = await FieldEncryptor.decrypt(
      login['encrypted'] as String,
      keys.fieldKey,
    );
    expect(json, login['plaintext']);
    // 扩展按字段名取值，LoginData 改字段名时这里要跟着失败
    expect(json, jsonEncode(_login.toJson()));
  });
}

Future<String> _generate() async {
  final keys = await KeyDerivationService.deriveKeys(
    password: _password,
    saltBase64: _saltBase64,
  );
  final login = jsonEncode(_login.toJson());
  return '${const JsonEncoder.withIndent('  ').convert({
    'password': _password,
    'salt': _saltBase64,
    'dbKeyHex': KeyDerivationService.dbKeyToHex(keys.dbKey),
    'fieldKeyHex': KeyDerivationService.dbKeyToHex(keys.fieldKey),
    'verify': {
      'plaintext': _verifyPlaintext,
      'encrypted': await FieldEncryptor.encrypt(_verifyPlaintext, keys.fieldKey),
    },
    'login': {
      'plaintext': login,
      'encrypted': await FieldEncryptor.encrypt(login, keys.fieldKey),
    },
  })}\n';
}
