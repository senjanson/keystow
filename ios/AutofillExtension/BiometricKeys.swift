import Foundation
import LocalAuthentication
import Security

// MARK: - 钥匙串

/// 按账号读钥匙串里的字符串，测试时可以换成假的。
protocol KeychainStringReading {
  /// 有没有这一项，不读出值。
  func contains(account: String) throws -> Bool
  /// 读出值，没有时返回 nil。
  func string(account: String) throws -> String?
}

struct KeychainError: Error, Equatable {
  let status: OSStatus
}

/// 读主 App 用 flutter_secure_storage 9.2.4 写的钥匙串条目。
///
/// 查询参数照插件的 `FlutterSecureStorage.baseQuery` 和 `read`（ios/Classes/
/// FlutterSecureStorage.swift）：`kSecClassGenericPassword`，`kSecAttrAccount` 是 key，
/// `kSecAttrService` 是 `accountName`（默认 `flutter_secure_storage_service`），
/// `kSecAttrAccessGroup` 是 `groupId`；读的时候先不带 `kSecAttrSynchronizable`
/// 查，查不到再带 `true` 查。值是 UTF-8 字符串。
///
/// 主 App 的 `BiometricKeyStorage` 在密码库位于 App Group 时用 App Group ID 作访问组，
/// 扩展只能读到这个组里的；主 App 没搬过去的（App Group 不可用时）扩展读不到，
/// 那时扩展也读不到密码库。扩展只读，不写不删。
struct FlutterSecureStorageKeychain: KeychainStringReading {
  static let defaultService = "flutter_secure_storage_service"

  let accessGroup: String
  let service: String

  init(accessGroup: String = VaultFiles.appGroupID, service: String = defaultService) {
    self.accessGroup = accessGroup
    self.service = service
  }

  func query(account: String, synchronizable: Bool?, returnData: Bool) -> [CFString: Any] {
    var query: [CFString: Any] = [
      kSecClass: kSecClassGenericPassword,
      kSecAttrAccount: account,
      kSecAttrAccessGroup: accessGroup,
      kSecAttrService: service,
      kSecReturnData: returnData,
    ]
    if let synchronizable = synchronizable {
      query[kSecAttrSynchronizable] = synchronizable
    }
    return query
  }

  func contains(account: String) throws -> Bool {
    for synchronizable in [nil, true] as [Bool?] {
      let status = SecItemCopyMatching(
        query(account: account, synchronizable: synchronizable, returnData: false)
          as CFDictionary, nil)
      switch status {
      case errSecSuccess: return true
      case errSecItemNotFound: continue
      default: throw KeychainError(status: status)
      }
    }
    return false
  }

  func string(account: String) throws -> String? {
    for synchronizable in [nil, true] as [Bool?] {
      var result: AnyObject?
      let status = SecItemCopyMatching(
        query(account: account, synchronizable: synchronizable, returnData: true)
          as CFDictionary, &result)
      switch status {
      case errSecSuccess:
        guard let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
      case errSecItemNotFound: continue
      default: throw KeychainError(status: status)
      }
    }
    return nil
  }
}

/// 主 App 开启面容解锁时存进钥匙串的两把密钥（session_manager.dart 的
/// `_writeBiometricKeys`）：`vault_master_key.field` 是 fieldKey 的 base64，
/// `vault_master_key.db` 是 dbKey 的小写 hex。
struct BiometricKeyStore {
  static let fieldAccount = "vault_master_key.field"
  static let dbAccount = "vault_master_key.db"
  static let enrollmentAccount = "vault_master_key.enrollment"

  let keychain: KeychainStringReading

  /// 用户在主 App 里开过面容解锁。两把都要有，和主 App 的 `hasBiometricKey` 一致。
  func hasKeys() -> Bool {
    do {
      return try keychain.contains(account: Self.fieldAccount)
        && keychain.contains(account: Self.dbAccount)
    } catch {
      return false
    }
  }

  /// 主 App 开启面容解锁时取到的录入状态。没记或读不出时返回 nil。
  func enrollmentWhenEnabled() -> String? {
    (try? keychain.string(account: Self.enrollmentAccount)) ?? nil
  }

  /// 读出两把密钥。缺一把或格式不对时返回 nil（按没开面容处理，回到主密码）；
  /// 钥匙串本身出错时抛出。
  func readKeys() throws -> VaultKeys? {
    guard let fieldBase64 = try keychain.string(account: Self.fieldAccount),
      let dbHex = try keychain.string(account: Self.dbAccount),
      let fieldData = Data(base64Encoded: fieldBase64),
      fieldData.count == VaultKeyDerivation.keyLength,
      let dbBytes = Self.decodeHex(dbHex),
      dbBytes.count == VaultKeyDerivation.keyLength
    else {
      return nil
    }
    return VaultKeys(dbKey: SecretBytes(dbBytes), fieldKey: SecretBytes(copying: fieldData))
  }

  static func decodeHex(_ hex: String) -> [UInt8]? {
    let utf8 = Array(hex.utf8)
    guard utf8.count % 2 == 0 else { return nil }
    var bytes = [UInt8]()
    bytes.reserveCapacity(utf8.count / 2)
    var index = 0
    while index < utf8.count {
      guard let high = nibble(utf8[index]), let low = nibble(utf8[index + 1]) else {
        return nil
      }
      bytes.append(high << 4 | low)
      index += 2
    }
    return bytes
  }

  private static func nibble(_ char: UInt8) -> UInt8? {
    switch char {
    case UInt8(ascii: "0")...UInt8(ascii: "9"): return char - UInt8(ascii: "0")
    case UInt8(ascii: "a")...UInt8(ascii: "f"): return char - UInt8(ascii: "a") + 10
    case UInt8(ascii: "A")...UInt8(ascii: "F"): return char - UInt8(ascii: "A") + 10
    default: return nil
    }
  }
}

// MARK: - 录入有没有变过

/// 现在录入的指纹、面容能不能信。
enum BiometricEnrollmentTrust {
  /// 和记下的一样。
  case trusted
  /// 还没有记录，说不准主 App 开启面容解锁之后有没有人新录过。
  case unconfirmed
  /// 记录之后变过，要回主 App 重新开启。
  case changed
}

/// 知道锁屏密码的人可以在系统设置里新录一个自己的指纹或面容，不能让它解锁密码库。
///
/// 系统没保证扩展取到的录入状态和主 App 的一样，所以扩展自己记一份；主 App 重新开启
/// 面容解锁时会删掉这个文件。还没有记录时：现在的和主 App 开启时记在钥匙串里的正好一样，
/// 就是没变过；不一样说明不了什么，要先用一次主密码，再由 `confirm` 记下。
///
/// 变了只是不给用面容，回到主密码；密钥由主 App 下次打开时删，扩展不动钥匙串。
struct BiometricEnrollmentCheck {
  let fileURL: URL
  let keys: BiometricKeyStore

  /// `current` 是扩展现在取到的录入状态，取不到时是 nil。
  func trust(current: String?) -> BiometricEnrollmentTrust {
    if let saved = saved {
      // 已经确认过，取不到按没变处理
      return current == nil || saved == current ? .trusted : .changed
    }
    guard let current = current, keys.enrollmentWhenEnabled() == current else {
      return .unconfirmed
    }
    // 写不进去也不要紧，下次再比一次
    record(current)
    return .trusted
  }

  /// 刚用主密码解锁过：本人认可现在录入的这些。变过的不在这里认可。
  func confirm(current: String?) {
    guard let current = current, saved == nil else { return }
    record(current)
  }

  private var saved: String? { try? String(contentsOf: fileURL, encoding: .utf8) }

  private func record(_ state: String) {
    try? state.write(to: fileURL, atomically: true, encoding: .utf8)
  }
}

// MARK: - 面容 / 指纹

enum BiometricAuthResult: Equatable {
  case success
  /// 用户取消，或者点了“使用主密码”。
  case cancelled
  /// 没认出本人。
  case failed
  /// 设备不支持、没录入，或者被锁定了。
  case unavailable
}

protocol BiometricAuthenticating {
  /// 设备上能不能用面容或指纹。
  func isAvailable() -> Bool
  /// 当前设备的生物识别类型，用来决定按钮上写“面容 ID”还是“触控 ID”。
  var biometryType: LABiometryType { get }
  /// 录入的指纹、面容变了，这个值就会变；取不到时返回 nil。
  func enrollmentState() -> String?
  func authenticate(reason: String, fallbackTitle: String) async -> BiometricAuthResult
}

/// 和主 App 一样只认生物识别（local_auth 的 `biometricOnly: true`），不接受设备密码。
final class LocalBiometricAuthenticator: BiometricAuthenticating {
  private let policy = LAPolicy.deviceOwnerAuthenticationWithBiometrics

  func isAvailable() -> Bool {
    LAContext().canEvaluatePolicy(policy, error: nil)
  }

  var biometryType: LABiometryType {
    let context = LAContext()
    _ = context.canEvaluatePolicy(policy, error: nil)
    return context.biometryType
  }

  func enrollmentState() -> String? {
    let context = LAContext()
    guard context.canEvaluatePolicy(policy, error: nil) else { return nil }
    return context.evaluatedPolicyDomainState?.base64EncodedString()
  }

  func authenticate(reason: String, fallbackTitle: String) async -> BiometricAuthResult {
    let context = LAContext()
    context.localizedFallbackTitle = fallbackTitle
    var error: NSError?
    guard context.canEvaluatePolicy(policy, error: &error) else { return .unavailable }
    return await withCheckedContinuation { continuation in
      context.evaluatePolicy(policy, localizedReason: reason) { success, error in
        continuation.resume(returning: success ? .success : Self.map(error))
      }
    }
  }

  private static func map(_ error: Error?) -> BiometricAuthResult {
    guard let error = error as? LAError else { return .failed }
    switch error.code {
    case .userCancel, .appCancel, .systemCancel, .userFallback:
      return .cancelled
    case .biometryNotAvailable, .biometryNotEnrolled, .biometryLockout, .passcodeNotSet:
      return .unavailable
    default:
      return .failed
    }
  }
}
