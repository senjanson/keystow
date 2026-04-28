import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../crypto/field_encryptor.dart';
import '../crypto/key_derivation.dart';
import '../database/app_database.dart';
import '../../features/settings/data/auto_backup_service.dart';
import 'biometric_service.dart';

// compute() 要求顶层函数；将 PBKDF2 推到后台 isolate 以避免阻塞 UI
Future<DerivedKeys> _pbkdf2Worker(List<String> args) =>
    KeyDerivationService.deriveKeys(password: args[0], saltBase64: args[1]);

const _saltKey = 'vault_salt';
const _verifyKey = 'vault_verify';
const _bioKeyAlias = 'vault_master_key';
const _knownPlaintext = 'vault_ok';

/// 用户可见的 vault 操作错误类型。UI 层根据 [kind] 显示本地化文案
/// （见 `localizeVaultError` helper）。
enum VaultErrorKind {
  setupFailed,
  unlockUnknown,
  biometricFailed,
  oldPasswordWrong,
  saveNewMasterFailed,
  changeMasterRollbackFailed,
  changeMasterRolledBack,
  backupCorrupted,
}

class VaultOperationException implements Exception {
  final VaultErrorKind kind;

  /// 可选的开发者信息（如版本号、缺失文件名）。仅写入日志，不展示给用户。
  final String? detail;

  const VaultOperationException(this.kind, {this.detail});

  /// 仅供调试日志/未本地化场景使用。UI 层应该用 `localizeVaultError(loc, e)`
  /// 把 [kind] 翻译成当前 locale 的文案，而不是直接用 toString。
  @override
  String toString() => detail == null
      ? 'VaultOperationException(${kind.name})'
      : 'VaultOperationException(${kind.name}: $detail)';
}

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
    final prefs = await SharedPreferences.getInstance();
    final encryptedVerify = await FieldEncryptor.encrypt(
      _knownPlaintext,
      keys.fieldKey,
    );

    try {
      await _activateSession(keys);
      await prefs.setString(_saltKey, salt);
      await prefs.setString(_verifyKey, encryptedVerify);
    } catch (e, st) {
      debugPrint('setupMasterPassword failed: $e\n$st');
      await prefs.remove(_saltKey);
      await prefs.remove(_verifyKey);
      try {
        await _database?.close();
      } catch (_) {}
      _database = null;
      _fieldKey = null;
      _dbKeyHex = null;
      _status = VaultStatus.uninitialized;
      // 清理残留的数据库文件：_activateSession 可能已用旧 key 创建了 vault.db，
      // 若不删除，下次用户重新设置主密码会因密钥不匹配而无法打开
      try {
        await deleteEncryptedDatabaseFile();
      } catch (e, st) {
        debugPrint('Failed to delete leftover db file: $e\n$st');
      }
      throw const VaultOperationException(VaultErrorKind.setupFailed);
    }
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
    } on SecretBoxAuthenticationError {
      return false;
    } catch (e, st) {
      debugPrint('unlockWithPassword failed: $e\n$st');
      throw const VaultOperationException(VaultErrorKind.unlockUnknown);
    }
  }

  /// 生物识别解锁
  ///
  /// 先通过 local_auth 完成人脸/指纹认证，通过后再从 Keychain/Keystore 读取 Master Key。
  /// [reason] 是系统弹出生物识别对话框时显示的提示文案，必须由调用方传入本地化字符串。
  Future<bool> unlockWithBiometrics({required String reason}) async {
    try {
      // ① 必须先通过生物识别认证（Face ID / 指纹 / 设备密码）
      final authenticated = await BiometricService.authenticate(
        reason: reason,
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
    } catch (e, st) {
      debugPrint('unlockWithBiometrics failed: $e\n$st');
      _fieldKey = null;
      _dbKeyHex = null;
      _database = null;
      _status = VaultStatus.locked;
      throw const VaultOperationException(VaultErrorKind.biometricFailed);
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
  ///
  /// 必须先等待在途自动备份完成，否则备份正在使用的 fieldKey 会被清零、
  /// 数据库会被关闭，导致备份损坏。[AutoBackupService.waitForIdle] 会
  /// 同时取消尚未触发的防抖 timer 和 pending 调度。
  Future<void> lock() async {
    await AutoBackupService.waitForIdle();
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
    if (!ok) {
      throw const VaultOperationException(VaultErrorKind.oldPasswordWrong);
    }

    final oldFieldKey = Uint8List.fromList(_fieldKey!); // 保存旧 key 副本
    final currentDb = _database!;
    final oldDbKeyHex = _dbKeyHex!;

    final prefs = await SharedPreferences.getInstance();
    final oldSalt = prefs.getString(_saltKey);
    final oldVerify = prefs.getString(_verifyKey);
    final newSalt = KeyDerivationService.generateSalt();
    final newKeys = await compute(_pbkdf2Worker, [newPassword, newSalt]);
    final newDbKeyHex = KeyDerivationService.dbKeyToHex(newKeys.dbKey);
    final originalEncryptedData = <String, String>{};
    final reEncryptedData = <String, String>{};

    final allItems = await currentDb.getAllVaultItemsIncludingTrash();
    for (final item in allItems) {
      originalEncryptedData[item.id] = item.encryptedData;
      final plainText = await FieldEncryptor.decrypt(item.encryptedData, oldFieldKey);
      reEncryptedData[item.id] = await FieldEncryptor.encrypt(
        plainText,
        newKeys.fieldKey,
      );
    }

    final encryptedVerify = await FieldEncryptor.encrypt(
      _knownPlaintext,
      newKeys.fieldKey,
    );
    var rowsUpdated = false;
    var dbRekeyed = false;

    try {
      await currentDb.transaction(() async {
        for (final entry in reEncryptedData.entries) {
          await currentDb.reEncryptVaultItem(entry.key, entry.value);
        }
      });
      rowsUpdated = true;

      await currentDb.customStatement("PRAGMA rekey = \"x'$newDbKeyHex'\";");
      dbRekeyed = true;

      final savedSalt = await prefs.setString(_saltKey, newSalt);
      final savedVerify = await prefs.setString(_verifyKey, encryptedVerify);
      if (!savedSalt || !savedVerify) {
        throw const VaultOperationException(
          VaultErrorKind.saveNewMasterFailed,
        );
      }

      await _storage.delete(key: '$_bioKeyAlias.field');
      await _storage.delete(key: '$_bioKeyAlias.db');

      _fieldKey = newKeys.fieldKey;
      _dbKeyHex = newDbKeyHex;
    } catch (e, st) {
      debugPrint('changeMasterPassword failed: $e\n$st');

      Object? rollbackError;

      try {
        if (rowsUpdated) {
          await currentDb.transaction(() async {
            for (final entry in originalEncryptedData.entries) {
              await currentDb.reEncryptVaultItem(entry.key, entry.value);
            }
          });
        }

        if (dbRekeyed) {
          await currentDb.customStatement("PRAGMA rekey = \"x'$oldDbKeyHex'\";");
        }

        if (oldSalt == null) {
          await prefs.remove(_saltKey);
        } else {
          await prefs.setString(_saltKey, oldSalt);
        }

        if (oldVerify == null) {
          await prefs.remove(_verifyKey);
        } else {
          await prefs.setString(_verifyKey, oldVerify);
        }
      } catch (rollbackE, rollbackSt) {
        rollbackError = rollbackE;
        debugPrint('changeMasterPassword rollback failed: $rollbackE\n$rollbackSt');
      }

      _fieldKey = Uint8List.fromList(oldFieldKey);
      _dbKeyHex = oldDbKeyHex;

      if (rollbackError != null) {
        throw const VaultOperationException(
          VaultErrorKind.changeMasterRollbackFailed,
        );
      }

      if (e is VaultOperationException) rethrow;
      throw const VaultOperationException(
        VaultErrorKind.changeMasterRolledBack,
      );
    } finally {
      oldFieldKey.fillRange(0, oldFieldKey.length, 0); // 擦除旧 fieldKey
    }
  }

  // ── 内部 ──────────────────────────────────────────────────────

  Future<void> _activateSession(DerivedKeys keys) async {
    _fieldKey = keys.fieldKey;
    _dbKeyHex = KeyDerivationService.dbKeyToHex(keys.dbKey);
    _database = await openEncryptedDatabase(_dbKeyHex!);
    _status = VaultStatus.unlocked;
  }
}
