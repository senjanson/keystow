import Foundation
import LocalAuthentication

/// 这次是怎么解锁的。面容解锁只用验证块核对过 fieldKey，dbKey 要打开库才知道对不对。
enum UnlockMethod: Equatable {
  case password
  case biometrics
}

/// 解锁成功后交给读库和列表的东西：密码库位置和两把密钥。
///
/// 用完调 `lock()` 清零密钥；释放时也会清零。
final class UnlockedVault {
  /// SQLCipher 数据库文件 `vault.db`。
  let databaseURL: URL
  let method: UnlockMethod
  private let keys: VaultKeys

  init(databaseURL: URL, keys: VaultKeys, method: UnlockMethod) {
    self.databaseURL = databaseURL
    self.keys = keys
    self.method = method
  }

  deinit {
    lock()
  }

  var isLocked: Bool { keys.fieldKey.isWiped }

  /// 设 SQLCipher 密钥的语句 `PRAGMA key = "x'<hex>'";`（带结尾的 NUL），和主 App 的
  /// `openEncryptedDatabase` 一样按原始密钥传：直接传 hex 或 32 字节会被当成口令再派生一遍。
  ///
  /// 语句在一块可清零的缓冲区里拼，闭包返回后清零，不经过 `String`。
  func withKeyPragma<R>(_ body: (UnsafePointer<CChar>) throws -> R) throws -> R {
    if keys.dbKey.isWiped { throw FieldCipherError.keyWiped }
    let prefix = Array("PRAGMA key = \"x'".utf8)
    let suffix = Array("'\";".utf8)
    let hexLength = keys.dbKey.count * 2
    let statement = SecretBytes(
      [UInt8](repeating: 0, count: prefix.count + hexLength + suffix.count + 1))
    defer { statement.wipe() }
    let digits = Array("0123456789abcdef".utf8)
    statement.withMutableBytes { out in
      var index = 0
      for byte in prefix {
        out[index] = byte
        index += 1
      }
      keys.dbKey.withUnsafeBytes { key in
        for byte in key {
          out[index] = digits[Int(byte >> 4)]
          out[index + 1] = digits[Int(byte & 0x0f)]
          index += 2
        }
      }
      for byte in suffix {
        out[index] = byte
        index += 1
      }
      // 最后一个字节保持 0，作 C 字符串结尾
    }
    return try statement.withUnsafeBytes { buffer in
      try body(buffer.baseAddress!.assumingMemoryBound(to: CChar.self))
    }
  }

  /// 只给测试核对用；返回的字符串清不掉。
  func databaseKeyHex() -> String {
    keys.dbKey.hexString()
  }

  /// 解密一个加密字段（base64(nonce + 密文 + tag)），和主 App 的 `FieldEncryptor.decrypt` 一致。
  func decryptField(_ encryptedBase64: String) throws -> String {
    try FieldCipher.decrypt(encryptedBase64, key: keys.fieldKey)
  }

  func lock() {
    keys.wipe()
  }
}

enum PasswordUnlockOutcome {
  case unlocked(UnlockedVault)
  /// 主密码不对。`retryAfter` 不为 nil 时要等这么久才能再试。
  case wrongPassword(retryAfter: TimeInterval?)
  /// 输错太多次，还在等待中，这次没有核对密码。
  case throttled(retryAfter: TimeInterval)
  /// 密钥记录缺失、损坏或主 App 正在改主密码，要先打开主 App。
  case needsMainApp(VaultKeyRecordError)
  /// 派生或解密出了意外的错。不计入失败次数。
  case failed
}

enum BiometricUnlockOutcome {
  case unlocked(UnlockedVault)
  /// 主 App 没开面容解锁（钥匙串里没有密钥）、开启后又新录过指纹或面容、还没用主密码确认过，
  /// 或者设备不能用面容。
  case unavailable
  /// 用户取消、点了“使用主密码”，或者没认出来。
  case cancelled
  /// 钥匙串里的密钥和当前密码库对不上（比如改主密码时没写成功），要输主密码。
  case keyMismatch
  case needsMainApp(VaultKeyRecordError)
  case failed
}

/// 扩展的解锁逻辑，不依赖界面。目录、钥匙串、面容、时间和派生函数都可以注入。
///
/// 规则对照 session_manager.dart：
/// - 主密码：先看等待时间，等待中直接返回，不派生；派生后用验证块核对，
///   对不上算输错一次，对上了清掉失败记录；
/// - 面容：不受等待时间限制；通过后读钥匙串里的密钥并用验证块核对，
///   对上了同样清掉失败记录；对不上回到主密码，扩展不删主 App 的钥匙串条目；
/// - 开了面容解锁后第一次在扩展里用，多半要先输一次主密码，见 `BiometricEnrollmentCheck`；
/// - 每次解锁都重新读密钥记录，主 App 期间可能改过主密码。
final class VaultUnlocker {
  static let knownPlaintext = "vault_ok"

  typealias KeyDerivation = (_ password: String, _ salt: Data) throws -> VaultKeys

  let files: VaultFiles
  private let biometricKeys: BiometricKeyStore
  private let enrollment: BiometricEnrollmentCheck
  private let authenticator: BiometricAuthenticating
  private let throttle: UnlockThrottle
  private let deriveKeys: KeyDerivation

  init(
    files: VaultFiles,
    keychain: KeychainStringReading = FlutterSecureStorageKeychain(),
    authenticator: BiometricAuthenticating = LocalBiometricAuthenticator(),
    now: @escaping () -> Date = Date.init,
    deriveKeys: @escaping KeyDerivation = VaultKeyDerivation.deriveKeys
  ) {
    self.files = files
    self.biometricKeys = BiometricKeyStore(keychain: keychain)
    self.enrollment = BiometricEnrollmentCheck(
      fileURL: files.biometricEnrollment, keys: biometricKeys)
    self.authenticator = authenticator
    self.throttle = UnlockThrottle(store: UnlockThrottleStore(fileURL: files.unlockThrottle), now: now)
    self.deriveKeys = deriveKeys
  }

  /// 现在能不能解锁；不能时给出原因，界面据此提示用户先打开主 App。
  func checkKeyRecord() -> VaultKeyRecordError? {
    do {
      _ = try VaultKeyRecord.load(from: files.keyRecord)
      return nil
    } catch let error as VaultKeyRecordError {
      return error
    } catch {
      return .unreadable
    }
  }

  /// 还要等多久才能再试主密码，不用等时返回 nil。
  func passwordWaitRemaining() -> TimeInterval? {
    throttle.waitRemaining()
  }

  /// 要不要显示面容按钮：设备能用，主 App 开过面容解锁，确认过之后录入的指纹、面容没变。
  func canUseBiometrics() -> Bool {
    authenticator.isAvailable() && hasUsableBiometricKeys()
  }

  /// 开过面容解锁，但要先输一次主密码才能在这里用：见 `BiometricEnrollmentCheck`。
  func needsPasswordBeforeBiometrics() -> Bool {
    authenticator.isAvailable() && biometricKeys.hasKeys()
      && enrollment.trust(current: authenticator.enrollmentState()) == .unconfirmed
  }

  private func hasUsableBiometricKeys() -> Bool {
    biometricKeys.hasKeys()
      && enrollment.trust(current: authenticator.enrollmentState()) == .trusted
  }

  var biometryType: LABiometryType { authenticator.biometryType }

  func unlock(password: String) async -> PasswordUnlockOutcome {
    if let wait = throttle.waitRemaining() { return .throttled(retryAfter: wait) }

    let record: VaultKeyRecord
    do {
      record = try loadRecord()
    } catch let error as VaultKeyRecordError {
      return .needsMainApp(error)
    } catch {
      return .failed
    }

    let keys: VaultKeys
    do {
      let derive = deriveKeys
      let salt = record.salt
      // PBKDF2 60 万次，放后台线程
      keys = try await Task.detached(priority: .userInitiated) {
        try derive(password, salt)
      }.value
    } catch {
      return .failed
    }

    switch verify(keys.fieldKey, against: record) {
    case .match:
      throttle.recordSuccess()
      if biometricKeys.hasKeys() {
        enrollment.confirm(current: authenticator.enrollmentState())
      }
      return .unlocked(UnlockedVault(databaseURL: files.database, keys: keys, method: .password))
    case .mismatch:
      keys.wipe()
      throttle.recordFailure()
      return .wrongPassword(retryAfter: throttle.waitRemaining())
    case .error:
      keys.wipe()
      return .failed
    }
  }

  func unlockWithBiometrics(reason: String, fallbackTitle: String) async
    -> BiometricUnlockOutcome
  {
    // 先确认能解锁、开过面容，免得用户白刷一次脸
    do {
      _ = try loadRecord()
    } catch let error as VaultKeyRecordError {
      return .needsMainApp(error)
    } catch {
      return .failed
    }
    guard hasUsableBiometricKeys() else { return .unavailable }

    switch await authenticator.authenticate(reason: reason, fallbackTitle: fallbackTitle) {
    case .success: break
    case .cancelled, .failed: return .cancelled
    case .unavailable: return .unavailable
    }

    // 认证期间主 App 可能改了主密码，重新读一次
    let record: VaultKeyRecord
    do {
      record = try loadRecord()
    } catch let error as VaultKeyRecordError {
      return .needsMainApp(error)
    } catch {
      return .failed
    }

    let keys: VaultKeys
    do {
      guard let stored = try biometricKeys.readKeys() else { return .unavailable }
      keys = stored
    } catch {
      return .failed
    }

    switch verify(keys.fieldKey, against: record) {
    case .match:
      // 本人刷过脸，之前输错的次数清零（和主 App 一样）
      throttle.recordSuccess()
      return .unlocked(UnlockedVault(databaseURL: files.database, keys: keys, method: .biometrics))
    case .mismatch:
      keys.wipe()
      return .keyMismatch
    case .error:
      keys.wipe()
      return .failed
    }
  }

  private func loadRecord() throws -> VaultKeyRecord {
    try VaultKeyRecord.load(from: files.keyRecord)
  }

  private enum Verification { case match, mismatch, error }

  /// 和主 App 的 `_fieldKeyMatches` 一致：GCM 校验失败或明文不是 `vault_ok` 都算不匹配；
  /// 其他错误（验证块格式坏了）不算输错。
  private func verify(_ fieldKey: SecretBytes, against record: VaultKeyRecord) -> Verification {
    do {
      let plain = try FieldCipher.decrypt(record.verify, key: fieldKey)
      return plain == Self.knownPlaintext ? .match : .mismatch
    } catch FieldCipherError.authenticationFailed {
      return .mismatch
    } catch {
      return .error
    }
  }
}
