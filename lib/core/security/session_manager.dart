import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../crypto/field_encryptor.dart';
import '../crypto/key_derivation.dart';
import '../database/app_database.dart';
import 'biometric_service.dart';

// compute() 要求顶层函数；将 PBKDF2 推到后台 isolate 以避免阻塞 UI
Future<DerivedKeys> _pbkdf2Worker(List<String> args) =>
    KeyDerivationService.deriveKeys(password: args[0], saltBase64: args[1]);

const _saltKey = 'vault_salt';
const _verifyKey = 'vault_verify';
const _bioKeyAlias = 'vault_master_key';
const _knownPlaintext = 'vault_ok';

/// App 会话状态
enum VaultStatus {
  /// 首次使用，未初始化主密码
  uninitialized,

  /// 已初始化，当前已锁定
  locked,

  /// 已解锁，可以访问数据库
  unlocked,
}

/// 会话管理器
///
/// 负责：主密码设置/验证、会话 key 生命周期、锁定策略
class SessionManager {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  VaultStatus _status = VaultStatus.uninitialized;
  Uint8List? _fieldKey;
  String? _dbKeyHex;
  AppDatabase? _database;

  /// 当前会话状态
  VaultStatus get status => _status;

  /// 已解锁状态下可访问的数据库
  AppDatabase? get database => _status == VaultStatus.unlocked ? _database : null;

  /// 已解锁状态下可访问的字段加密 key
  Uint8List? get fieldKey => _status == VaultStatus.unlocked ? _fieldKey : null;

  /// 检查是否已初始化（是否已设置主密码）
  Future<bool> isInitialized() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_saltKey);
  }

  /// 初始化 session 状态
  Future<void> initialize() async {
    final initialized = await isInitialized();
    _status = initialized ? VaultStatus.locked : VaultStatus.uninitialized;
  }

  // ── 主密码设置 ─────────────────────────────────────────────────

  /// 首次设置主密码
  ///
  /// 派生密钥、创建加密数据库、写入验证块
  Future<void> setupMasterPassword(String password) async {
    final salt = KeyDerivationService.generateSalt();
    final keys = await compute(_pbkdf2Worker, [password, salt]);

    // 将验证块加密后存入 SharedPreferences
    final encryptedVerify = await FieldEncryptor.encrypt(
      _knownPlaintext,
      keys.fieldKey,
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_saltKey, salt);
    await prefs.setString(_verifyKey, encryptedVerify);

    await _activateSession(keys);
  }

  // ── 主密码解锁 ─────────────────────────────────────────────────

  /// 使用主密码解锁
  ///
  /// 返回 true 表示密码正确，false 表示密码错误
  Future<bool> unlockWithPassword(String password) async {
    final prefs = await SharedPreferences.getInstance();
    final salt = prefs.getString(_saltKey);
    final encryptedVerify = prefs.getString(_verifyKey);

    if (salt == null || encryptedVerify == null) return false;

    try {
      final keys = await compute(_pbkdf2Worker, [password, salt]);

      // 验证：尝试解密验证块
      final decrypted = await FieldEncryptor.decrypt(encryptedVerify, keys.fieldKey);
      if (decrypted != _knownPlaintext) return false;

      await _activateSession(keys);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// 生物识别解锁
  ///
  /// 先通过 local_auth 完成人脸/指纹认证，通过后再从 Keychain/Keystore 读取 Master Key
  Future<bool> unlockWithBiometrics() async {
    try {
      // ① 必须先通过生物识别认证（Face ID / 指纹 / 设备密码）
      final authenticated = await BiometricService.authenticate(
        reason: '验证身份以解锁密码库',
      );
      if (!authenticated) return false;

      // ② 认证通过后才读取密钥
      final savedFieldKey = await _storage.read(key: '$_bioKeyAlias.field');
      final savedDbKeyHex = await _storage.read(key: '$_bioKeyAlias.db');

      if (savedFieldKey == null || savedDbKeyHex == null) return false;

      final fieldKeyBytes = Uint8List.fromList(base64Decode(savedFieldKey));
      _fieldKey = fieldKeyBytes;
      _dbKeyHex = savedDbKeyHex;
      _database = await openEncryptedDatabase(savedDbKeyHex);
      _status = VaultStatus.unlocked;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// 检查是否已有生物识别密钥（即用户在设置里启用过生物识别）
  Future<bool> hasBiometricKey() async {
    final savedFieldKey = await _storage.read(key: '$_bioKeyAlias.field');
    return savedFieldKey != null;
  }

  /// 将当前 session key 保存到 Keychain（供生物识别使用）
  Future<void> saveMasterKeyForBiometrics() async {
    if (_fieldKey == null || _dbKeyHex == null) return;
    await _storage.write(
      key: '$_bioKeyAlias.field',
      value: base64Encode(_fieldKey!),
    );
    await _storage.write(key: '$_bioKeyAlias.db', value: _dbKeyHex!);
  }

  // ── 锁定 ─────────────────────────────────────────────────────

  /// 锁定 vault，从内存中擦除 key
  Future<void> lock() async {
    _fieldKey?.fillRange(0, _fieldKey!.length, 0);
    _fieldKey = null;
    _dbKeyHex = null;
    await _database?.close();
    _database = null;
    _status = VaultStatus.locked;
  }

  /// 修改主密码
  ///
  /// 完整流程：用旧密码解锁 → 用新 fieldKey 重加密所有条目 →
  /// PRAGMA rekey 更换 SQLCipher 数据库密钥 → 更新存储的 salt/验证块
  Future<void> changeMasterPassword(
    String oldPassword,
    String newPassword,
  ) async {
    final ok = await unlockWithPassword(oldPassword);
    if (!ok) throw Exception('旧密码错误');

    final oldFieldKey = Uint8List.fromList(_fieldKey!); // 保存旧 key 副本
    final currentDb = _database!;

    final prefs = await SharedPreferences.getInstance();
    final newSalt = KeyDerivationService.generateSalt();
    final newKeys = await compute(_pbkdf2Worker, [newPassword, newSalt]);
    final newDbKeyHex = KeyDerivationService.dbKeyToHex(newKeys.dbKey);

    // 1. 用新 fieldKey 重新加密所有 vault 条目
    final allItems = await currentDb.getAllVaultItems();
    for (final item in allItems) {
      final plainText = await FieldEncryptor.decrypt(item.encryptedData, oldFieldKey);
      final newEncrypted = await FieldEncryptor.encrypt(plainText, newKeys.fieldKey);
      await currentDb.reEncryptVaultItem(item.id, newEncrypted);
    }

    // 2. 用 PRAGMA rekey 更换 SQLCipher 数据库加密密钥
    await currentDb.customStatement("PRAGMA rekey = \"x'$newDbKeyHex'\";");

    // 3. 更新存储的 salt 和验证块
    final encryptedVerify = await FieldEncryptor.encrypt(
      _knownPlaintext,
      newKeys.fieldKey,
    );
    await prefs.setString(_saltKey, newSalt);
    await prefs.setString(_verifyKey, encryptedVerify);

    // 4. 清除旧生物识别 key（与旧密码绑定，已失效）
    await _storage.delete(key: '$_bioKeyAlias.field');
    await _storage.delete(key: '$_bioKeyAlias.db');

    // 5. 更新内存中的 session 密钥（保持原数据库连接，不重新打开）
    oldFieldKey.fillRange(0, oldFieldKey.length, 0); // 擦除旧 fieldKey
    _fieldKey = newKeys.fieldKey;
    _dbKeyHex = newDbKeyHex;
    // _database 保持不变，PRAGMA rekey 已在当前连接上生效
  }

  // ── 内部 ──────────────────────────────────────────────────────

  Future<void> _activateSession(DerivedKeys keys) async {
    _fieldKey = keys.fieldKey;
    _dbKeyHex = KeyDerivationService.dbKeyToHex(keys.dbKey);
    _database = await openEncryptedDatabase(_dbKeyHex!);
    _status = VaultStatus.unlocked;
  }
}
