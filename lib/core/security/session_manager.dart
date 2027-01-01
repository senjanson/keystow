import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:cryptography/cryptography.dart';
// 从 isolate.dart 引入：同一个类，remote.dart 整个库被标成实验性，会报 analyze 警告
import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../crypto/field_encryptor.dart';
import '../crypto/key_derivation.dart';
import '../database/app_database.dart';
import '../../features/settings/data/auto_backup_service.dart';
import '../../features/settings/data/vault_id.dart';
import 'biometric_key_storage.dart';
import 'biometric_service.dart';
import 'unlock_throttle_store.dart';

const _saltKey = 'vault_salt';
const _verifyKey = 'vault_verify';
const _bioKeyAlias = 'vault_master_key';

/// 保存生物识别密钥时系统里录入的指纹、面容（见 [BiometricService.enrollmentState]）。
/// Android 的 DbHelper.kt 也读它；iOS 扩展第一次用时拿它比对，之后另记一份，见
/// [deleteAutofillEnrollment]
const _bioEnrollmentKey = '$_bioKeyAlias.enrollment';
const _knownPlaintext = 'vault_ok';

/// 前几次输错不限制，之后每次失败要等的时间逐级加长。次数和截止时间存盘，杀掉 App
/// 不清零，见 unlock_throttle_store.dart
const _freeUnlockAttempts = 5;
const _unlockBackoff = [
  Duration(seconds: 30),
  Duration(minutes: 1),
  Duration(minutes: 5),
  Duration(minutes: 15),
];

/// 旧版本修改主密码的恢复日志（存在 SharedPreferences），升级后只读不写
const _legacyChangeJournalKey = 'vault_change_journal';

/// 锁定时最多等多久让在途备份收尾。界面在等待前已锁定，这里只影响密钥在内存里多留多久。
const _lockBackupGrace = Duration(seconds: 10);

/// 用户可见的 vault 操作错误类型。UI 层根据 [kind] 显示本地化文案
/// （见 `localizeVaultError` helper）。
enum VaultErrorKind {
  setupFailed,

  /// 要新建密码库时发现已经有一个了（另一个窗口刚建好）
  vaultAlreadyExists,
  unlockUnknown,
  biometricFailed,

  /// 指纹或面容的录入变过，保存的密钥已经删掉
  biometricsChanged,

  /// 旧版明文库要先用主密码解锁一次，完成加密迁移
  biometricNeedsPassword,
  oldPasswordWrong,
  saveNewMasterFailed,
  changeMasterRollbackFailed,
  changeMasterRolledBack,
  backupCorrupted,

  /// 备份密码不对（B8）
  backupWrongPassword,

  /// 备份格式版本比当前 App 支持的新（B8）
  backupNewerVersion,
}

/// 连续输错主密码太多次，要等 [retryAfter] 之后才能再试。
class UnlockThrottledException implements Exception {
  final Duration retryAfter;
  const UnlockThrottledException(this.retryAfter);

  @override
  String toString() => 'UnlockThrottledException(${retryAfter.inSeconds}s)';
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

/// 局域网同步要用的那部分会话。
abstract interface class VaultSession {
  VaultStatus get status;
  AppDatabase? get database;
  Uint8List? get fieldKey;

  /// 正在修改主密码：[fieldKey] 马上要换，这时写进去的数据会解不开
  bool get changingKey;

  /// 解锁、锁定、开始和结束修改主密码时通知。通知是同步发出的，监听的一方不能在
  /// 里面做耗时的事
  Listenable get changes;

  /// 修改主密码前调用，返回后才开始改。用来等还在用旧密钥读写的操作结束
  set beforeKeyChange(Future<void> Function()? callback);
}

class _SessionChanges extends ChangeNotifier {
  void fire() => notifyListeners();
}

/// 会话管理器
///
/// 负责：主密码设置/验证、会话 key 生命周期、锁定策略
class SessionManager implements VaultSession {
  static final _storage = BiometricKeyStorage(
    keys: ['$_bioKeyAlias.field', '$_bioKeyAlias.db', _bioEnrollmentKey],
  );

  /// 测试专用：在修改主密码的各阶段注入失败或挂起，模拟出错和进程被杀。
  @visibleForTesting
  static Future<void> Function(String stage)? debugChangePasswordFaultHook;

  VaultStatus _status = VaultStatus.uninitialized;
  Uint8List? _fieldKey;
  String? _dbKeyHex;
  AppDatabase? _database;

  /// 修改主密码进入写入阶段（快照、恢复记录、写新数据）时非空。这期间的恢复记录
  /// 表示修改正在进行，不是上次被中断，解锁和恢复逻辑都要等它结束。
  Completer<void>? _passwordChangeWrite;

  bool _databaseLost = false;

  /// 这次解锁时数据库文件已经不见或是空的，打开的是一个新的空库。只报一次，
  /// 列表页据此提示用户从备份恢复。
  bool takeDatabaseLost() {
    final lost = _databaseLost;
    _databaseLost = false;
    return lost;
  }

  bool _biometricsChanged = false;

  /// 指纹或面容的录入变过，保存的生物识别密钥因此被删掉了。只报一次，锁屏据此说明
  /// 为什么这次不能用生物识别。
  bool takeBiometricsChanged() {
    final changed = _biometricsChanged;
    _biometricsChanged = false;
    return changed;
  }

  /// 每次解锁加一。锁定时等备份超时后据此判断期间有没有解锁过：只看当前状态的话，
  /// 解锁后又锁定（A-B-A）会被当成没变，误清新会话排队的备份。
  int _sessionEpoch = 0;

  final _changes = _SessionChanges();
  Future<void> Function()? _beforeKeyChange;
  int _keyChanges = 0;

  @override
  Listenable get changes => _changes;

  @override
  bool get changingKey => _keyChanges > 0;

  @override
  set beforeKeyChange(Future<void> Function()? callback) =>
      _beforeKeyChange = callback;

  /// 当前会话状态
  @override
  VaultStatus get status => _status;

  /// 已解锁状态下可访问的数据库
  @override
  AppDatabase? get database => _status == VaultStatus.unlocked ? _database : null;

  /// 已解锁状态下可访问的字段加密 key
  @override
  Uint8List? get fieldKey => _status == VaultStatus.unlocked ? _fieldKey : null;

  /// 检查是否已初始化（是否已设置主密码）
  ///
  /// 有 salt 却缺验证块时，要看数据库文件在不在：UserDefaults 不保证及时落盘，
  /// 系统崩溃可能只丢验证块，这时数据库里可能已有数据，解锁时靠数据库本身核对密码
  /// （见 [unlockWithPassword]），绝不能当成未初始化，否则重新设置会删掉它。
  /// 数据库也不在才说明什么都没留下，可以重新设置。
  Future<bool> isInitialized() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_saltKey)) return false;
    if (await _vaultMovedAway()) return false;
    if (prefs.containsKey(_verifyKey)) return true;
    return encryptedDatabaseExists();
  }

  /// Mac 上 SharedPreferences 不在数据文件夹里。用户按「忘记主密码」页说的给文件夹
  /// 改了名之后，salt 和验证块还在，不看文件的话会一直停在锁屏，建不了新库。
  ///
  /// 数据库、密钥记录、快照一个都不在才算。密钥记录每次启动都会补写，只丢了数据库
  /// 的话它还在。
  Future<bool> _vaultMovedAway() async =>
      defaultTargetPlatform == TargetPlatform.macOS &&
      !await encryptedDatabaseExists() &&
      !await encryptedDatabaseSnapshotExists() &&
      await readPasswordChangeRecord() == null;

  /// 初始化 session 状态
  ///
  /// 先恢复上次中断的主密码修改。未初始化时清掉残留的生物识别密钥：iOS 卸载 App
  /// 不会清 Keychain，重装后这些密钥对应的是已经不存在的旧密码库。
  Future<void> initialize() async {
    if (_status == VaultStatus.unlocked) return;

    final prefs = await SharedPreferences.getInstance();
    try {
      await _passwordChangeWrite?.future;
      await _recoverInterruptedPasswordChange(prefs);
    } catch (e, st) {
      debugPrint('Recover interrupted password change failed: $e\n$st');
    }
    final initialized = await isInitialized();
    if (!initialized) {
      try {
        await _deleteBiometricKeys();
      } catch (e, st) {
        debugPrint('Delete stale biometric keys failed: $e\n$st');
      }
    }
    _status = initialized ? VaultStatus.locked : VaultStatus.uninitialized;
    _changes.fire();
  }

  // ── 主密码设置 ─────────────────────────────────────────────────

  /// 首次设置主密码
  ///
  /// 派生密钥、创建加密数据库、写入验证块
  Future<void> setupMasterPassword(String password) async {
    final prefs = await SharedPreferences.getInstance();
    await _makeRoomForNewVault(prefs);
    final salt = KeyDerivationService.generateSalt();
    final keys = await KeyDerivationService.deriveKeysInBackground(
      password: password,
      saltBase64: salt,
    );
    final encryptedVerify = await FieldEncryptor.encrypt(
      _knownPlaintext,
      keys.fieldKey,
    );

    try {
      // 遗留的附属文件会让新密钥打不开数据库
      await deleteEncryptedDatabaseFile();
      await _activateSession(keys, requireCipher: true);
      // 先写密钥记录：它返回时已落盘，SharedPreferences 没落盘也能靠它补回来
      await writePasswordChangeRecord(
        _encodeChangeRecord(
          pending: false,
          salt: salt,
          verify: encryptedVerify,
        ),
      );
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
    await _ensureVaultIdQuietly();
    _changes.fire();
  }

  /// 建库会删除数据库文件，删之前以磁盘上的为准再看一次有没有密码库。
  ///
  /// 本进程里的设置是启动时读的，这之后另一个窗口可能已经建好了库。那样就转到锁定
  /// 状态，让用户用那个库的主密码解锁。
  Future<void> _makeRoomForNewVault(SharedPreferences prefs) async {
    try {
      await prefs.reload();
      await _recoverInterruptedPasswordChange(prefs);
    } on FormatException catch (e) {
      debugPrint('Key record is unusable: $e');
    } catch (e, st) {
      // 看不清磁盘上有什么，不能往下删
      debugPrint('Checking for an existing vault failed: $e\n$st');
      throw const VaultOperationException(VaultErrorKind.setupFailed);
    }
    if (await isInitialized()) {
      if (_status == VaultStatus.uninitialized) {
        _status = VaultStatus.locked;
        _changes.fire();
      }
      throw const VaultOperationException(VaultErrorKind.vaultAlreadyExists);
    }
    try {
      await setAsideBrokenVault();
    } catch (e, st) {
      debugPrint('Setting aside the old vault failed: $e\n$st');
      throw const VaultOperationException(VaultErrorKind.setupFailed);
    }
  }

  /// 建库和每次解锁成功后确保这个库有 ID（A3：备份轮转只删同一个库的文件）。
  /// 已有的库首次解锁时补生成。失败只记日志，不影响建库和解锁，下次解锁再补。
  Future<void> _ensureVaultIdQuietly() async {
    final db = database;
    if (db == null) return;
    try {
      await ensureVaultId(db);
    } catch (e, st) {
      debugPrint('ensureVaultId failed: $e\n$st');
    }
  }

  // ── 主密码解锁 ─────────────────────────────────────────────────

  /// 解锁排队执行。锁屏上密码和自动弹出的生物识别可能同时在解锁，并发时两边
  /// 各开一个数据库连接，后完成的覆盖先完成的，前一个连接泄漏；旧版明文库还会
  /// 被两边同时迁移。排到的解锁会重新检查状态，已经解锁就直接返回。
  Future<void> _unlockQueue = Future.value();

  Future<T> _serialUnlock<T>(Future<T> Function() body) {
    final result = _unlockQueue.then((_) => body());
    _unlockQueue = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// 使用主密码解锁
  ///
  /// 返回 true 表示密码正确，false 表示密码错误
  ///
  /// 连续输错 [_freeUnlockAttempts] 次之后，每次失败都要等一段时间才能再试，期间
  /// 抛 [UnlockThrottledException]，不做密钥派生。
  Future<bool> unlockWithPassword(String password) => _serialUnlock(() async {
        if (_status == VaultStatus.unlocked) return true;
        final wait = await unlockWaitRemaining();
        if (wait != null) throw UnlockThrottledException(wait);

        final ok = await _unlockWithPassword(password);
        await _recordUnlockAttempt(ok);
        if (ok) {
          await _ensureVaultIdQuietly();
          _changes.fire();
        }
        return ok;
      });

  /// 已解锁时重新确认身份：只校验主密码，不改会话、不开数据库连接。
  ///
  /// 输错次数和解锁共用，太多次同样抛 [UnlockThrottledException]。锁定时、验证块没
  /// 落盘时返回 false。
  Future<bool> verifyMasterPassword(String password) => _serialUnlock(() async {
        if (_status != VaultStatus.unlocked) return false;
        final wait = await unlockWaitRemaining();
        if (wait != null) throw UnlockThrottledException(wait);
        // 修改主密码写到一半时 salt 和验证块可能不配套
        await _passwordChangeWrite?.future;

        final prefs = await SharedPreferences.getInstance();
        final salt = prefs.getString(_saltKey);
        final encryptedVerify = prefs.getString(_verifyKey);
        if (salt == null || encryptedVerify == null) return false;
        final keys = await KeyDerivationService.deriveKeysInBackground(
          password: password,
          saltBase64: salt,
        );
        final bool ok;
        try {
          ok = await _fieldKeyMatches(encryptedVerify, keys.fieldKey);
        } finally {
          keys.fieldKey.fillRange(0, keys.fieldKey.length, 0);
        }
        await _recordUnlockAttempt(ok);
        // 派生密钥要一会儿，这期间可能已经自动锁定
        return ok && _status == VaultStatus.unlocked;
      });

  /// 锁屏用：现在还要等多久才能再试，不用等时返回 null。
  Future<Duration?> unlockWaitRemaining() async {
    final state = await readUnlockThrottle();
    final until = state.blockedUntilMs;
    if (until == null) return null;
    final now = DateTime.now().millisecondsSinceEpoch;
    final remaining = until - now;
    if (remaining <= 0) return null;
    final max = _unlockBackoff.last;
    if (remaining <= max.inMilliseconds) {
      return Duration(milliseconds: remaining);
    }
    // 时间被调回去时剩余时间会大得离谱：截止时间改成从现在起最长一档，
    // 不然提示等 15 分钟，等完了还是解不开
    try {
      await writeUnlockThrottle(
        UnlockThrottleState(
          failures: state.failures,
          blockedUntilMs: now + max.inMilliseconds,
        ),
      );
    } catch (e) {
      debugPrint('Clamp unlock wait failed: ${e.runtimeType}');
    }
    return max;
  }

  Future<void> _recordUnlockAttempt(bool ok) async {
    try {
      if (ok) {
        await clearUnlockThrottle();
        return;
      }
      final failures = (await readUnlockThrottle()).failures + 1;
      int? blockedUntil;
      if (failures >= _freeUnlockAttempts) {
        final step = (failures - _freeUnlockAttempts)
            .clamp(0, _unlockBackoff.length - 1);
        blockedUntil =
            DateTime.now().add(_unlockBackoff[step]).millisecondsSinceEpoch;
      }
      await writeUnlockThrottle(
        UnlockThrottleState(failures: failures, blockedUntilMs: blockedUntil),
      );
    } catch (e) {
      // 记不下来不能影响解锁结果
      debugPrint('Record unlock attempt failed: ${e.runtimeType}');
    }
  }

  Future<bool> _unlockWithPassword(String password) async {
    if (_status == VaultStatus.unlocked) return true;

    final prefs = await SharedPreferences.getInstance();

    try {
      await _passwordChangeWrite?.future;
      await _recoverInterruptedPasswordChange(prefs);

      final salt = prefs.getString(_saltKey);
      if (salt == null) return false;
      final encryptedVerify = prefs.getString(_verifyKey);

      final keys = await KeyDerivationService.deriveKeysInBackground(
        password: password,
        saltBase64: salt,
      );

      if (encryptedVerify == null) {
        return _unlockWithoutVerifyBlock(prefs, keys);
      }
      if (!await _fieldKeyMatches(encryptedVerify, keys.fieldKey)) return false;

      await _activateSession(keys);
      return true;
    } catch (e, st) {
      debugPrint('unlockWithPassword failed: $e\n$st');
      throw const VaultOperationException(VaultErrorKind.unlockUnknown);
    }
  }

  /// 生物识别解锁
  ///
  /// 先通过 local_auth 完成人脸/指纹认证，通过后再从 Keychain/Keystore 读取 Master Key。
  /// [reason] 是系统弹出生物识别对话框时显示的提示文案，必须由调用方传入本地化字符串。
  Future<bool> unlockWithBiometrics({required String reason}) =>
      _serialUnlock(() async {
        final ok = await _unlockWithBiometrics(reason);
        // 本人刷过脸，之前输错的次数清零
        if (ok) {
          await _recordUnlockAttempt(true);
          await _ensureVaultIdQuietly();
          _changes.fire();
        }
        return ok;
      });

  Future<bool> _unlockWithBiometrics(String reason) async {
    if (_status == VaultStatus.unlocked) return true;

    try {
      // ① 必须先通过生物识别认证（Face ID / 指纹 / 设备密码）
      // ⓪ 旧版明文库要用主密码推出的密钥迁移，不能用 Keychain 里的（见
      // plainDatabaseNeedsMigration）。认证前就拦下，不让用户白刷一次脸
      if (await plainDatabaseNeedsMigration()) {
        throw const VaultOperationException(
          VaultErrorKind.biometricNeedsPassword,
        );
      }

      final authenticated = await BiometricService.authenticate(
        reason: reason,
      );
      if (!authenticated) return false;

      // ② 认证通过后才读取密钥。正在修改主密码时，要等它结束再读，否则读到的是旧密钥
      await _passwordChangeWrite?.future;
      // 锁屏开着的时候也可能去系统设置里新录了指纹
      if (!await _checkBiometricKey(enrollmentRequired: true)) {
        if (!takeBiometricsChanged()) return false;
        throw const VaultOperationException(VaultErrorKind.biometricsChanged);
      }
      // 启动时的恢复或当场回滚可能失败过。不恢复的话，旧密钥能通过校验，
      // 打开的却是写了一半的数据库。
      final prefs = await SharedPreferences.getInstance();
      await _recoverInterruptedPasswordChange(prefs);

      final savedFieldKey = await _storage.read('$_bioKeyAlias.field');
      final savedDbKeyHex = await _storage.read('$_bioKeyAlias.db');

      if (savedFieldKey == null || savedDbKeyHex == null) return false;

      final fieldKeyBytes = Uint8List.fromList(base64Decode(savedFieldKey));

      // 保存的密钥可能已过期（比如修改主密码时写新密钥失败）。不校验的话，
      // 这里会“解锁成功”，随后所有读取都报错。
      final encryptedVerify = prefs.getString(_verifyKey);
      // 验证块没落盘时先用主密码解锁一次把它补回来，保存的密钥不一定过期，不删
      if (encryptedVerify == null) return false;
      if (!await _fieldKeyMatches(encryptedVerify, fieldKeyBytes)) {
        await _deleteBiometricKeys();
        return false;
      }

      final AppDatabase database;
      try {
        database = await _openVerifiedDatabase(
          savedDbKeyHex,
          migratePlain: false,
        );
      } catch (e) {
        // 字段密钥对、数据库密钥不对：两个密钥分两次写入 Keychain，修改主密码时
        // 崩在中间就会错配。留着的话每次刷脸都报错，清掉后用户可以在设置里重新开启
        if (!_isWrongKeyError(e)) rethrow;
        debugPrint('Biometric db key does not open the vault, clearing it');
        await _deleteBiometricKeys();
        return false;
      }
      _fieldKey = fieldKeyBytes;
      _dbKeyHex = savedDbKeyHex;
      _database = database;
      _status = VaultStatus.unlocked;
      _sessionEpoch++;
      return true;
    } on VaultOperationException {
      rethrow;
    } catch (e, st) {
      debugPrint('unlockWithBiometrics failed: $e\n$st');
      throw const VaultOperationException(VaultErrorKind.biometricFailed);
    }
  }

  /// 锁屏用：数据库还要先用主密码迁移一次，这时不自动弹生物识别。
  Future<bool> needsPasswordUnlock() => plainDatabaseNeedsMigration();

  /// SQLCipher 用错密钥打开时报 SQLITE_NOTADB（26）。经 drift 后台 isolate
  /// 抛出来的会包一层 [DriftRemoteException]。
  static bool _isWrongKeyError(Object e) {
    final cause = e is DriftRemoteException ? e.remoteCause : e;
    return cause is SqliteException && cause.resultCode == 26;
  }

  /// 检查是否已有生物识别密钥（即用户在设置里启用过生物识别）
  ///
  /// 密钥缺一把（存到一半出错或被杀），或者录入的指纹、面容变过，都解不了锁，
  /// 清掉后返回 false。
  Future<bool> hasBiometricKey() => _checkBiometricKey();

  /// [enrollmentRequired]：解锁时要求看得到现在录入了哪些。看不到就说不准是不是
  /// 本人录的，这一次用主密码，保存的密钥留着。
  Future<bool> _checkBiometricKey({bool enrollmentRequired = false}) async {
    if (!BiometricService.isSupported) return false;
    return _serialBiometricKeys(() async {
      final savedFieldKey = await _storage.read('$_bioKeyAlias.field');
      final savedDbKeyHex = await _storage.read('$_bioKeyAlias.db');
      if (savedFieldKey == null && savedDbKeyHex == null) return false;
      final enrollment = await BiometricService.enrollmentState();
      final changed =
          enrollment != null && await _biometricEnrollmentChanged(enrollment);
      if (savedFieldKey != null &&
          savedDbKeyHex != null &&
          !changed &&
          // 以前开启的，现在只认安全等级高的
          !await BiometricService.isWeakFaceOnly()) {
        return enrollment != null || !enrollmentRequired;
      }
      if (changed) _biometricsChanged = true;
      await _removeBiometricKeys();
      return false;
    });
  }

  /// 知道锁屏密码的人可以在系统设置里新录一个自己的指纹，不能让它打开密码库。
  ///
  /// 没有记录的是旧版本开启的，记下现在的状态。
  Future<bool> _biometricEnrollmentChanged(String current) async {
    final saved = await _storage.read(_bioEnrollmentKey);
    if (saved != null) return saved != current;
    try {
      await _storage.write(_bioEnrollmentKey, current);
    } catch (e) {
      debugPrint('Saving biometric enrollment failed: ${e.runtimeType}');
    }
    return false;
  }

  /// 两把密钥分两次读写，读写和删除要排队，不然会把正在写的当成缺了一把。
  /// 没有排队的时为 null。
  Future<void>? _biometricKeyQueue;

  Future<T> _serialBiometricKeys<T>(Future<T> Function() body) async {
    final previous = _biometricKeyQueue;
    final done = Completer<void>();
    _biometricKeyQueue = done.future;
    try {
      if (previous != null) await previous;
      return await body();
    } finally {
      if (identical(_biometricKeyQueue, done.future)) _biometricKeyQueue = null;
      done.complete();
    }
  }

  /// 关闭生物识别：删除保存的密钥。之后只能用主密码解锁。
  Future<void> disableBiometrics() => _deleteBiometricKeys();

  /// 将当前 session key 保存到 Keychain（供生物识别使用）
  Future<void> saveMasterKeyForBiometrics() async {
    final current = _fieldKey;
    final dbKeyHex = _dbKeyHex;
    if (current == null || dbKeyHex == null) return;
    // 复制一份：下面等待时可能正好锁定，锁定会把会话里的那份清零
    final fieldKey = Uint8List.fromList(current);
    _biometricsChanged = false;
    final enrollment = await BiometricService.enrollmentState();
    await _serialBiometricKeys(() async {
      if (enrollment == null) {
        await _storage.delete(_bioEnrollmentKey);
      } else {
        await _storage.write(_bioEnrollmentKey, enrollment);
      }
      await deleteAutofillEnrollment();
    });
    final writing = _writeBiometricKeys(fieldKey, dbKeyHex);
    fieldKey.fillRange(0, fieldKey.length, 0);
    await writing;
  }

  Future<void> _writeBiometricKeys(Uint8List fieldKey, String dbKeyHex) {
    final fieldKeyBase64 = base64Encode(fieldKey);
    return _serialBiometricKeys(() async {
      await _storage.write('$_bioKeyAlias.field', fieldKeyBase64);
      await _storage.write('$_bioKeyAlias.db', dbKeyHex);
    });
  }

  // ── 锁定 ─────────────────────────────────────────────────────

  /// 锁定 vault，从内存中擦除 key
  ///
  /// 同步部分立刻把会话置为已锁定，不让界面和新的读写等备份。随后最多等
  /// [_lockBackupGrace] 让在途自动备份收尾，再清零 key、关闭数据库，否则网络
  /// 卡住的云上传会让锁定迟迟不生效。
  ///
  /// 这里操作的是局部变量：等待期间用户可能已重新解锁，不能碰新会话的 key 和连接。
  Future<void> lock() async {
    final fieldKey = _fieldKey;
    final database = _database;
    final epoch = _sessionEpoch;
    _fieldKey = null;
    _dbKeyHex = null;
    _database = null;
    _status = VaultStatus.locked;
    _changes.fire();

    try {
      await AutoBackupService.waitForIdle().timeout(_lockBackupGrace);
    } catch (e, st) {
      debugPrint('Waiting for backup before lock failed: $e\n$st');
      // 等待期间用户可能已重新解锁（之后也许又锁定了），这时排队的是新会话的备份，
      // 不能取消，留给新会话自己的锁定处理
      if (_sessionEpoch == epoch) {
        AutoBackupService.cancelPendingBackup();
      }
    }

    // 先关数据库再清零 key。关闭要等好几个事件循环，反过来的话，这期间还在跑的
    // 写入（比如导入到一半）会用全零的 key 加密并写进库里。关闭卡住时也不能让 key
    // 一直留在内存里：超时后照样清零，FieldEncryptor 会拒绝用清零的 key 加密。
    try {
      await database?.close().timeout(_lockBackupGrace);
    } catch (e, st) {
      debugPrint('Closing database on lock failed: $e\n$st');
    } finally {
      fieldKey?.fillRange(0, fieldKey.length, 0);
    }
  }

  /// 修改主密码
  ///
  /// 流程：校验旧密码 → 在内存里重加密所有条目 → 快照数据库并写恢复记录（进行中，
  /// 含旧 salt 和验证块）→ 写入新密文、PRAGMA rekey → 把恢复记录原子替换为新
  /// salt 和验证块（提交点）→ 更新 SharedPreferences、删除快照。
  ///
  /// 提交点之前，无论当场失败还是进程被杀，都恢复快照回到旧密码的状态；提交点之后
  /// 都以恢复记录为准（见 [_recoverInterruptedPasswordChange]）。SharedPreferences
  /// 只是缓存：它不保证及时落盘，系统崩溃后可能停在任何一次写入之前。
  Future<void> changeMasterPassword(
    String oldPassword,
    String newPassword,
  ) async {
    _keyChanges++;
    _changes.fire();
    try {
      await _beforeKeyChange?.call();
      await _changeMasterPassword(oldPassword, newPassword);
    } finally {
      _keyChanges--;
      _changes.fire();
    }
  }

  Future<void> _changeMasterPassword(
    String oldPassword,
    String newPassword,
  ) async {
    final currentDb = _database;
    final oldDbKeyHex = _dbKeyHex;
    final prefs = await SharedPreferences.getInstance();
    final oldSalt = prefs.getString(_saltKey);
    final oldVerify = prefs.getString(_verifyKey);
    if (currentDb == null ||
        oldDbKeyHex == null ||
        oldSalt == null ||
        oldVerify == null) {
      throw const VaultOperationException(
        VaultErrorKind.changeMasterRolledBack,
      );
    }

    // 这里只校验旧密码。解锁状态下不能再走 unlockWithPassword 那种打开新连接的
    // 路径，否则 _database 被替换，旧连接既不关闭也还被各 provider 持有。
    // 输错次数和解锁共用，否则拿到已解锁的 App 就能在这里一直猜主密码。
    final oldKeys = await _serialUnlock(() async {
      final wait = await unlockWaitRemaining();
      if (wait != null) throw UnlockThrottledException(wait);
      final keys = await KeyDerivationService.deriveKeysInBackground(
        password: oldPassword,
        saltBase64: oldSalt,
      );
      final ok = await _fieldKeyMatches(oldVerify, keys.fieldKey);
      await _recordUnlockAttempt(ok);
      if (!ok) {
        throw const VaultOperationException(VaultErrorKind.oldPasswordWrong);
      }
      return keys;
    });

    // 排空自动备份：它拿着旧 key，却会在写文件时读到新 salt，生成无法恢复的备份
    await AutoBackupService.waitForIdle();

    final newSalt = KeyDerivationService.generateSalt();
    final newKeys = await KeyDerivationService.deriveKeysInBackground(
      password: newPassword,
      saltBase64: newSalt,
    );
    final newDbKeyHex = KeyDerivationService.dbKeyToHex(newKeys.dbKey);

    // 这一段只读数据库，失败时什么都还没改
    final reEncryptedData = <String, String>{};
    final reEncryptedConflicts = <String, String>{};
    final reEncryptedSnapshots = <int, String>{};
    String? reEncryptedHistory;
    final String encryptedVerify;
    try {
      final allItems = await currentDb.getAllVaultItemsIncludingTrash();
      for (final item in allItems) {
        final plainText = await FieldEncryptor.decrypt(
          item.encryptedData,
          oldKeys.fieldKey,
        );
        reEncryptedData[item.id] = await FieldEncryptor.encrypt(
          plainText,
          newKeys.fieldKey,
        );
      }
      // 冲突副本里有用户还没选的密码，和条目一样，换不了就不改
      for (final c in await currentDb.select(currentDb.syncConflicts).get()) {
        reEncryptedConflicts[c.id] = await FieldEncryptor.encrypt(
          await FieldEncryptor.decrypt(c.encryptedData, oldKeys.fieldKey),
          newKeys.fieldKey,
        );
      }
      for (final s in await currentDb.select(currentDb.syncSnapshots).get()) {
        reEncryptedSnapshots[s.id] = await FieldEncryptor.encrypt(
          await FieldEncryptor.decrypt(s.encryptedData, oldKeys.fieldKey),
          newKeys.fieldKey,
        );
      }
      encryptedVerify = await FieldEncryptor.encrypt(
        _knownPlaintext,
        newKeys.fieldKey,
      );
      // 生成器历史也用 fieldKey 加密，不跟着换的话改完密码就读不出来。它只是附带
      // 功能，这里失败不拦修改，历史读不出时按空处理
      try {
        final history = await currentDb.getSetting(generatorHistorySettingKey);
        if (history != null && !history.startsWith('[')) {
          reEncryptedHistory = await FieldEncryptor.encrypt(
            await FieldEncryptor.decrypt(history, oldKeys.fieldKey),
            newKeys.fieldKey,
          );
        }
      } catch (e) {
        debugPrint('Re-encrypting generator history failed: ${e.runtimeType}');
      }
    } catch (e, st) {
      debugPrint('changeMasterPassword preparation failed: $e\n$st');
      throw const VaultOperationException(
        VaultErrorKind.changeMasterRolledBack,
      );
    } finally {
      oldKeys.fieldKey.fillRange(0, oldKeys.fieldKey.length, 0);
    }
    await debugChangePasswordFaultHook?.call('prepared');

    // 到这里可能已被锁定甚至重新解锁：连接随时会关，别的连接也可能在用同一个文件
    if (!identical(_database, currentDb)) {
      throw const VaultOperationException(
        VaultErrorKind.changeMasterRolledBack,
      );
    }

    final writing = Completer<void>();
    _passwordChangeWrite = writing;
    try {
      try {
        // 文件复制不受 SQLite 的锁保护，放进事务让其他写入排队，否则可能拷到写了
        // 一半的页。启动时的废纸篓清理就可能和这里同时进行。
        await currentDb.transaction(snapshotEncryptedDatabase);
        await writePasswordChangeRecord(
          _encodeChangeRecord(pending: true, salt: oldSalt, verify: oldVerify),
        );
      } catch (e, st) {
        debugPrint('changeMasterPassword snapshot failed: $e\n$st');
        await _deleteSnapshotQuietly();
        throw const VaultOperationException(
          VaultErrorKind.changeMasterRolledBack,
        );
      }

      try {
        await currentDb.transaction(() async {
          for (final entry in reEncryptedData.entries) {
            await currentDb.reEncryptVaultItem(entry.key, entry.value);
          }
          await currentDb.reEncryptSyncData(
            conflicts: reEncryptedConflicts,
            snapshots: reEncryptedSnapshots,
          );
          final history = reEncryptedHistory;
          if (history != null) {
            await currentDb.setSetting(generatorHistorySettingKey, history);
          }
        });
        await debugChangePasswordFaultHook?.call('rows');

        await currentDb.rekey(newDbKeyHex);
        await debugChangePasswordFaultHook?.call('rekey');

        // 提交点：rename 完成后，修改就算生效了
        await writePasswordChangeRecord(
          _encodeChangeRecord(
            pending: false,
            salt: newSalt,
            verify: encryptedVerify,
          ),
        );
      } catch (e, st) {
        debugPrint('changeMasterPassword failed: $e\n$st');
        await _rollBackPasswordChange(
          currentDb,
          oldDbKeyHex,
          prefs,
          oldSalt,
          oldVerify,
        );
        throw const VaultOperationException(
          VaultErrorKind.changeMasterRolledBack,
        );
      }

      // 旧备份只能用旧密码解开。途中被自动锁定的话没人来排新备份，先记下来，
      // 下次解锁后补做
      await AutoBackupService.markUnbackedChanges();

      // 修改途中可能已被自动锁定，此时不能把新密钥留在内存里
      if (_status == VaultStatus.unlocked) {
        _fieldKey = newKeys.fieldKey;
        _dbKeyHex = newDbKeyHex;
      }

      // 下面都已在提交点之后，失败也不能让修改失败，恢复记录会在下次解锁时补上
      try {
        await debugChangePasswordFaultHook?.call('committed');
        await _saveKeyInfo(prefs, newSalt, encryptedVerify);
        await debugChangePasswordFaultHook?.call('prefs');
      } catch (e, st) {
        debugPrint('Saving new salt failed: $e\n$st');
      }
      await _deleteSnapshotQuietly();
      try {
        // 用户刚刚验证过主密码，已启用的生物识别继续可用。用局部的新密钥：途中被
        // 自动锁定时会话里已没有密钥，不写的话 Keychain 里留着旧密钥，下次认证通过
        // 也解不开，还会被当成过期清掉
        if (await hasBiometricKey()) {
          await _writeBiometricKeys(newKeys.fieldKey, newDbKeyHex);
        }
      } catch (e, st) {
        debugPrint('Updating biometric keys failed: $e\n$st');
        try {
          await _deleteBiometricKeys();
        } catch (_) {}
      }
    } finally {
      _passwordChangeWrite = null;
      writing.complete();
    }
  }

  // ── 内部 ──────────────────────────────────────────────────────

  /// 修改主密码当场失败：关连接 → 恢复快照 → 用旧密钥重新打开。
  ///
  /// 恢复也失败时把会话置为已锁定，恢复记录还在，下次启动或解锁时会再试一次。
  Future<void> _rollBackPasswordChange(
    AppDatabase currentDb,
    String oldDbKeyHex,
    SharedPreferences prefs,
    String oldSalt,
    String oldVerify,
  ) async {
    try {
      await currentDb.close();
    } catch (e, st) {
      debugPrint('Closing database for rollback failed: $e\n$st');
    }
    _database = null;

    try {
      await _restorePasswordChangeSnapshot(prefs, oldSalt, oldVerify);
      final reopened = await _openVerifiedDatabase(oldDbKeyHex);
      // 回滚途中可能已被自动锁定，此时不保留连接
      if (_status == VaultStatus.unlocked) {
        _database = reopened;
      } else {
        await reopened.close();
      }
    } catch (e, st) {
      debugPrint('changeMasterPassword rollback failed: $e\n$st');
      _fieldKey = null;
      _dbKeyHex = null;
      _database = null;
      _status = VaultStatus.locked;
      throw const VaultOperationException(
        VaultErrorKind.changeMasterRollbackFailed,
      );
    }
  }

  /// 恢复记录里的 salt 和验证块永远是和数据库配套的那一份：
  /// - [pending] 为 true：修改没走到提交点，数据库可能写了一半，恢复快照后才配套；
  /// - [pending] 为 false：数据库已经确定，直接配套。
  String _encodeChangeRecord({
    required bool pending,
    required String salt,
    required String verify,
  }) =>
      jsonEncode({'pending': pending, 'salt': salt, 'verify': verify});

  /// 内容坏了返回 null。
  static ({bool pending, String salt, String verify})? _decodeChangeRecord(
    String raw,
  ) {
    try {
      final json = jsonDecode(raw);
      if (json
          case {'salt': final String salt, 'verify': final String verify}) {
        return (pending: json['pending'] == true, salt: salt, verify: verify);
      }
    } on FormatException {
      // 下面返回 null
    }
    return null;
  }

  /// 按恢复记录把数据库、salt、验证块恢复到配套的状态。可重复执行。
  ///
  /// 记录坏了时用 SharedPreferences 里的重写一份，不能因为它让完好的库打不开。还留着
  /// 快照说明修改主密码没收尾，分不清数据库是哪一份密钥，SharedPreferences 里没有时
  /// 也没得补，这两种情况抛 [FormatException]。
  ///
  /// 没有记录说明这个库是旧版本建的、还没改过主密码，或者修改还没开始写新数据，
  /// SharedPreferences 就是准的，残留的快照已无用；这时顺手把记录补上
  /// （见 [_writeKeyRecordIfMissing]）。
  Future<void> _recoverInterruptedPasswordChange(
    SharedPreferences prefs,
  ) async {
    final raw = await readPasswordChangeRecord();
    if (raw == null) {
      if (await _vaultMovedAway()) return;
      // 旧版本把恢复日志放在 SharedPreferences，内容是修改前的 salt 和验证块，
      // 存在就说明修改没提交。必须先按它恢复，否则下面会把唯一的快照删掉。
      final legacy = prefs.getString(_legacyChangeJournalKey);
      if (legacy != null) {
        final journal = jsonDecode(legacy) as Map<String, dynamic>;
        await _restorePasswordChangeSnapshot(
          prefs,
          journal['salt'] as String,
          journal['verify'] as String,
        );
        await prefs.remove(_legacyChangeJournalKey);
        return;
      }
      await _deleteSnapshotQuietly();
      await _writeKeyRecordIfMissing(prefs);
      return;
    }
    final record = _decodeChangeRecord(raw);
    if (record == null) {
      if (!prefs.containsKey(_saltKey) ||
          !prefs.containsKey(_verifyKey) ||
          await encryptedDatabaseSnapshotExists()) {
        throw const FormatException('Key record is damaged');
      }
      await setAsideBrokenKeyRecord();
      await _writeKeyRecordIfMissing(prefs);
      return;
    }
    if (record.pending) {
      await _restorePasswordChangeSnapshot(prefs, record.salt, record.verify);
    } else {
      await _deleteSnapshotQuietly();
      await _saveKeyInfo(prefs, record.salt, record.verify);
    }
  }

  /// 旧版本只在修改主密码时才写密钥记录，建库后没改过密码的库没有这个文件。
  /// 这时 SharedPreferences 就是准的，用它补写一份，自动填充扩展才读得到 salt 和
  /// 验证块。验证块没落盘时先不写，等主密码解锁把它补回来（见
  /// [_unlockWithoutVerifyBlock]）。
  ///
  /// 写入是原子的，中途被杀下次接着补。失败只记日志：记录补不上不影响主 App 解锁。
  Future<void> _writeKeyRecordIfMissing(SharedPreferences prefs) async {
    try {
      // 正在修改主密码时记录由它负责，这里不能插进去写
      if (_passwordChangeWrite != null) return;
      final salt = prefs.getString(_saltKey);
      final verify = prefs.getString(_verifyKey);
      if (salt == null || verify == null) return;
      if (await readPasswordChangeRecord() != null) return;
      await writePasswordChangeRecord(
        _encodeChangeRecord(pending: false, salt: salt, verify: verify),
      );
    } catch (e) {
      debugPrint('Write key record failed: ${e.runtimeType}');
    }
  }

  /// 恢复快照和旧的 salt、验证块。
  ///
  /// 记录不删，改成已确定：删了之后，还没落盘的 prefs 就没有东西能补了。
  /// 所以改过一次主密码后，这个文件会一直留着，下次修改时覆盖。
  Future<void> _restorePasswordChangeSnapshot(
    SharedPreferences prefs,
    String oldSalt,
    String oldVerify,
  ) async {
    await restoreEncryptedDatabaseSnapshot();
    await writePasswordChangeRecord(
      _encodeChangeRecord(pending: false, salt: oldSalt, verify: oldVerify),
    );
    await _saveKeyInfo(prefs, oldSalt, oldVerify);
  }

  /// 把和数据库配套的 salt、验证块写进 SharedPreferences。每次解锁都会走到，
  /// 值没变时不写。
  ///
  /// SharedPreferences 先改缓存再写平台，所以前一个写入抛异常也要接着写后一个：
  /// 否则缓存里是新 salt 配旧验证块，再改密码时正确的当前密码会被判成错误。
  Future<void> _saveKeyInfo(
    SharedPreferences prefs,
    String salt,
    String verify,
  ) async {
    Object? firstError;
    StackTrace? firstStack;
    for (final (key, value) in [(_saltKey, salt), (_verifyKey, verify)]) {
      if (prefs.getString(key) == value) continue;
      try {
        await prefs.setString(key, value);
      } catch (e, st) {
        firstError ??= e;
        firstStack ??= st;
      }
    }
    if (firstError != null) Error.throwWithStackTrace(firstError, firstStack!);
  }

  Future<void> _deleteSnapshotQuietly() async {
    try {
      await deleteEncryptedDatabaseSnapshot();
    } catch (e, st) {
      debugPrint('Deleting database snapshot failed: $e\n$st');
    }
  }

  Future<void> _deleteBiometricKeys() async {
    _biometricsChanged = false;
    // 没存过。钥匙环锁着时一访问，系统就会弹窗要密码
    if (!BiometricService.isSupported) return;
    await _serialBiometricKeys(_removeBiometricKeys);
  }

  Future<void> _removeBiometricKeys() async {
    await _storage.delete('$_bioKeyAlias.field');
    await _storage.delete('$_bioKeyAlias.db');
    // 最后删：中途被杀时密钥还在、记录没了的话，会把现在的录入当成开启时的
    await _storage.delete(_bioEnrollmentKey);
  }

  /// 用验证块判断 [fieldKey] 是否属于当前密码库。
  Future<bool> _fieldKeyMatches(String encryptedVerify, Uint8List fieldKey) async {
    try {
      final decrypted = await FieldEncryptor.decrypt(encryptedVerify, fieldKey);
      return decrypted == _knownPlaintext;
    } on SecretBoxAuthenticationError {
      return false;
    }
  }

  /// 验证块没落盘时用数据库本身核对密码：SQLCipher 用错的密钥读不出 sqlite_master。
  ///
  /// 数据库必须确实加密，否则明文库用什么密钥都能“打开”。数据库文件不在时不能打开，
  /// 那样会用随便输入的密码新建一个空库。核对通过后补写验证块，补写失败下次解锁再补。
  Future<bool> _unlockWithoutVerifyBlock(
    SharedPreferences prefs,
    DerivedKeys keys,
  ) async {
    if (!await encryptedDatabaseExists()) return false;
    try {
      await _activateSession(keys, requireCipher: true);
    } catch (e) {
      debugPrint('Unlock without verify block failed: ${e.runtimeType}');
      return false;
    }
    try {
      final verify = await FieldEncryptor.encrypt(
        _knownPlaintext,
        keys.fieldKey,
      );
      await prefs.setString(_verifyKey, verify);
      await _writeKeyRecordIfMissing(prefs);
    } catch (e, st) {
      debugPrint('Restore verify block failed: $e\n$st');
    }
    return true;
  }

  /// drift 是懒打开：不跑一次查询，密钥不对或迁移失败要到列表页才暴露，
  /// 此时会话已经显示为解锁。
  Future<AppDatabase> _openVerifiedDatabase(
    String dbKeyHex, {
    bool requireCipher = false,
    bool migratePlain = true,
  }) async {
    // 新建密码库时本来就没有文件
    final lost = !requireCipher && await encryptedDatabaseLost();
    final database = await openEncryptedDatabase(
      dbKeyHex,
      // 文件丢了会新建一个库，和建库一样不能建出没加密的
      requireCipher: requireCipher || lost,
      migratePlain: migratePlain,
    );
    try {
      await database.customSelect('SELECT count(*) FROM sqlite_master').get();
      _databaseLost = lost;
      return database;
    } catch (_) {
      try {
        await database.close();
      } catch (_) {}
      rethrow;
    }
  }

  Future<void> _activateSession(
    DerivedKeys keys, {
    bool requireCipher = false,
  }) async {
    final dbKeyHex = KeyDerivationService.dbKeyToHex(keys.dbKey);
    final database = await _openVerifiedDatabase(
      dbKeyHex,
      requireCipher: requireCipher,
    );
    _fieldKey = keys.fieldKey;
    _dbKeyHex = dbKeyHex;
    _database = database;
    _status = VaultStatus.unlocked;
    _sessionEpoch++;
  }
}
