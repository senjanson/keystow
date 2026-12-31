import Foundation

/// 密码库目录里扩展要用的文件，和 vault_data_directory.dart 的约定一致。
///
/// iOS 上主 App 把密码库放在 App Group 容器的 `Library/Application Support/` 下，
/// 附属文件在 `vault.db` 后面加后缀。
struct VaultFiles {
  static let appGroupID = "group.com.asen.password"
  static let databaseFileName = "vault.db"

  /// 密码库所在目录。
  let directory: URL

  /// App Group 容器里的密码库目录；这次构建没带 App Group 权限时返回 nil。
  static func appGroup(fileManager: FileManager = .default) -> VaultFiles? {
    guard
      let container = fileManager.containerURL(
        forSecurityApplicationGroupIdentifier: appGroupID)
    else {
      return nil
    }
    return VaultFiles(
      directory:
        container
        .appendingPathComponent("Library", isDirectory: true)
        .appendingPathComponent("Application Support", isDirectory: true))
  }

  var database: URL { file(suffix: "") }

  /// 密钥记录：salt 和验证块，主 App 写，扩展只读。
  var keyRecord: URL { file(suffix: ".change") }

  /// 解锁失败记录，主 App 和扩展都读写。
  var unlockThrottle: URL { file(suffix: ".throttle") }

  /// 扩展自己记的指纹、面容录入状态，见 `BiometricEnrollmentCheck`。
  /// 主 App 重新开启面容解锁时删掉。
  var biometricEnrollment: URL { file(suffix: ".biometry") }

  /// 自动填充选项，主 App 写，扩展只读。
  var autofillOptions: URL { file(suffix: ".autofill") }

  private func file(suffix: String) -> URL {
    directory.appendingPathComponent(Self.databaseFileName + suffix, isDirectory: false)
  }
}

/// 按 Dart `jsonDecode` 的类型规则读 JSON 值。
///
/// `JSONSerialization` 把 `true` 也解成 `NSNumber`，`as? Int` 会把它当成 1、
/// `as? Bool` 会把 1 当成 true。Dart 里 bool 和数字是两种类型，这里要分开。
enum StrictJSON {
  static func isBoolean(_ value: Any?) -> Bool {
    guard let number = value as? NSNumber else { return false }
    return CFGetTypeID(number) == CFBooleanGetTypeID()
  }

  /// JSON 的 `true`。数字 1、字符串 "true" 都不算。
  static func isTrue(_ value: Any?) -> Bool {
    isBoolean(value) && (value as? NSNumber)?.boolValue == true
  }

  /// JSON 数字（不含 bool），没有就返回 nil。
  static func number(_ value: Any?) -> NSNumber? {
    guard let number = value as? NSNumber, !isBoolean(number) else { return nil }
    return number
  }

  /// 照 Dart 的 `num.toInt()`：小数向零截断，超出 64 位范围时截到上下限。
  static func clampedInt64(_ number: NSNumber) -> Int64 {
    if number.compare(NSNumber(value: Int64.max)) != .orderedAscending { return .max }
    if number.compare(NSNumber(value: Int64.min)) != .orderedDescending { return .min }
    if CFNumberIsFloatType(number) {
      return Int64(number.doubleValue.rounded(.towardZero))
    }
    return number.int64Value
  }
}
