import Foundation

/// 扩展界面文字。默认英文；中文翻译在本地化那一步加 `zh-Hans.lproj/Localizable.strings`。
enum AutofillStrings {
  static var unlockTitle: String {
    NSLocalizedString(
      "autofill.unlock.title", value: "Unlock Keystow",
      comment: "Title of the AutoFill unlock screen")
  }

  static var unlockMessage: String {
    NSLocalizedString(
      "autofill.unlock.message", value: "Enter your master password to use AutoFill.",
      comment: "Explanation under the AutoFill unlock title")
  }

  static var unlockFirstTimeMessage: String {
    NSLocalizedString(
      "autofill.unlock.firstTimeMessage",
      value: "The first time, enter your master password. After that, any face or fingerprint set up on this device can unlock AutoFill.",
      comment: "Replaces the explanation under the title before biometrics may be used here for the first time")
  }

  static var passwordPlaceholder: String {
    NSLocalizedString(
      "autofill.unlock.passwordPlaceholder", value: "Master password",
      comment: "Placeholder of the master password field")
  }

  static var unlockButton: String {
    NSLocalizedString(
      "autofill.unlock.unlockButton", value: "Unlock",
      comment: "Button that unlocks the vault with the master password")
  }

  static var useFaceID: String {
    NSLocalizedString(
      "autofill.unlock.useFaceID", value: "Use Face ID",
      comment: "Button that unlocks the vault with Face ID")
  }

  static var useTouchID: String {
    NSLocalizedString(
      "autofill.unlock.useTouchID", value: "Use Touch ID",
      comment: "Button that unlocks the vault with Touch ID")
  }

  static var biometricReason: String {
    NSLocalizedString(
      "autofill.unlock.biometricReason", value: "Unlock Keystow to use AutoFill",
      comment: "Reason shown in the system Face ID / Touch ID prompt")
  }

  static var biometricFallback: String {
    NSLocalizedString(
      "autofill.unlock.biometricFallback", value: "Use Master Password",
      comment: "Fallback button in the system Face ID / Touch ID prompt")
  }

  static var wrongPassword: String {
    NSLocalizedString(
      "autofill.unlock.error.wrongPassword", value: "Incorrect master password.",
      comment: "Error after entering a wrong master password")
  }

  /// %@ 是剩余时间，比如“14 minutes, 59 seconds”。
  static func throttled(_ remaining: String) -> String {
    String(
      format: NSLocalizedString(
        "autofill.unlock.error.throttled",
        value: "Too many incorrect attempts. Try again in %@.",
        comment: "Shown while the master password is locked out; %@ is the remaining time"),
      remaining)
  }

  static var biometricKeyMismatch: String {
    NSLocalizedString(
      "autofill.unlock.error.biometricKeyMismatch",
      value: "Biometric unlock is out of date. Enter your master password.",
      comment: "The key saved for Face ID / Touch ID no longer matches the vault")
  }

  static var unlockFailed: String {
    NSLocalizedString(
      "autofill.unlock.error.failed", value: "Couldn’t unlock. Try again.",
      comment: "Unexpected error while unlocking")
  }

  static var needsMainAppMissing: String {
    NSLocalizedString(
      "autofill.unlock.needsMainApp.missing",
      value: "Open Keystow and unlock your vault once, then try AutoFill again.",
      comment: "The vault key record is missing; the user must open the main app")
  }

  static var needsMainAppPending: String {
    NSLocalizedString(
      "autofill.unlock.needsMainApp.pending",
      value: "Keystow is finishing a master password change. Open Keystow, then try AutoFill again.",
      comment: "A master password change was interrupted; the main app must finish it")
  }

  static var needsMainAppDamaged: String {
    NSLocalizedString(
      "autofill.unlock.needsMainApp.damaged",
      value: "Keystow couldn’t read the vault settings. Open Keystow, then try AutoFill again.",
      comment: "The vault key record is unreadable or malformed")
  }

  static var vaultUnavailable: String {
    NSLocalizedString(
      "autofill.error.vaultUnavailable", value: "Keystow can’t read the vault on this device.",
      comment: "The extension cannot access the shared vault or the encrypted database library")
  }

  static var unlockedTitle: String {
    NSLocalizedString(
      "autofill.unlocked.title", value: "Unlocked",
      comment: "Title of the placeholder shown after unlocking")
  }

  static var unlockedPlaceholder: String {
    NSLocalizedString(
      "autofill.unlocked.placeholder",
      value: "Your vault is unlocked, but choosing a password here isn’t available yet. Open Keystow to copy it.",
      comment: "Placeholder shown after unlocking until the password list is implemented")
  }

  // MARK: - 列表

  static var listTitle: String {
    NSLocalizedString(
      "autofill.list.title", value: "Passwords",
      comment: "Title of the list of saved logins")
  }

  static var searchPlaceholder: String {
    NSLocalizedString(
      "autofill.list.searchPlaceholder", value: "Search",
      comment: "Placeholder of the search field in the login list")
  }

  static var suggestedSection: String {
    NSLocalizedString(
      "autofill.list.section.suggested", value: "Suggested",
      comment: "Header of logins that match the website or app being filled")
  }

  /// %@ 是网站域名，比如 example.com。
  static func suggestedSection(for domain: String) -> String {
    String(
      format: NSLocalizedString(
        "autofill.list.section.suggestedFor", value: "Suggested for %@",
        comment: "Header of logins that match the website; %@ is the domain"),
      domain)
  }

  static var otherSection: String {
    NSLocalizedString(
      "autofill.list.section.other", value: "Other Logins",
      comment: "Header of logins that do not match the website or app")
  }

  static var allSection: String {
    NSLocalizedString(
      "autofill.list.section.all", value: "All Logins",
      comment: "Header of the login list when nothing matches the website or app")
  }

  static var untitled: String {
    NSLocalizedString(
      "autofill.list.untitled", value: "Untitled",
      comment: "Shown for a login without a title or username")
  }

  static var noLogins: String {
    NSLocalizedString(
      "autofill.list.empty", value: "No saved logins with passwords.",
      comment: "Empty state when the vault has no logins that can be filled")
  }

  /// %@ 是搜索词。
  static func noResults(_ query: String) -> String {
    String(
      format: NSLocalizedString(
        "autofill.list.noResults", value: "No results for “%@”.",
        comment: "Empty state when the search finds nothing; %@ is the search text"),
      query)
  }

  static var loading: String {
    NSLocalizedString(
      "autofill.list.loading", value: "Loading…",
      comment: "Shown while the vault is being read")
  }

  // MARK: - 验证码列表

  static var codeListTitle: String {
    NSLocalizedString(
      "autofill.codes.title", value: "Verification Codes",
      comment: "Title of the list of logins with one-time verification codes")
  }

  static var noCodes: String {
    NSLocalizedString(
      "autofill.codes.empty", value: "No saved logins with verification codes.",
      comment: "Empty state when no login has a valid one-time code key")
  }

  /// %lld 是剩余秒数。
  static func secondsLeft(_ seconds: Int64) -> String {
    String(
      format: NSLocalizedString(
        "autofill.codes.secondsLeft", value: "%lld s",
        comment: "Seconds until the verification code changes; keep it very short"),
      seconds)
  }

  static var credentialUnavailable: String {
    NSLocalizedString(
      "autofill.list.error.credentialUnavailable",
      value: "This login can’t be filled. Open Keystow to check it.",
      comment: "The selected login could not be decrypted or has no password")
  }

  static var ok: String {
    NSLocalizedString("autofill.common.ok", value: "OK", comment: "Dismiss button of an alert")
  }

  // MARK: - 读库出错

  static var tryAgain: String {
    NSLocalizedString(
      "autofill.common.tryAgain", value: "Try Again",
      comment: "Button that retries reading the vault")
  }

  static var vaultBusy: String {
    NSLocalizedString(
      "autofill.read.error.busy", value: "Keystow is saving changes. Try again in a moment.",
      comment: "The main app is writing to the vault")
  }

  static var vaultNeedsMainApp: String {
    NSLocalizedString(
      "autofill.read.error.needsMainApp",
      value: "Open Keystow to finish updating your vault, then try AutoFill again.",
      comment: "The vault cannot be read until the main app opens it")
  }

  static var vaultMissing: String {
    NSLocalizedString(
      "autofill.read.error.missing",
      value: "No vault found. Open Keystow to set it up, then try AutoFill again.",
      comment: "The vault database file does not exist")
  }

  static var vaultDamaged: String {
    NSLocalizedString(
      "autofill.read.error.damaged",
      value: "Keystow couldn’t read your vault. Open Keystow to check it.",
      comment: "The vault database is corrupt or cannot be opened with the password key")
  }

  static var biometricDatabaseKeyOutdated: String {
    NSLocalizedString(
      "autofill.read.error.biometricKeyOutdated",
      value: "Biometric unlock is out of date and couldn’t open your vault. Enter your master password.",
      comment: "Face ID / Touch ID key could not open the database; fall back to the master password")
  }

  static var readFailed: String {
    NSLocalizedString(
      "autofill.read.error.failed", value: "Couldn’t read your vault. Try again.",
      comment: "Unexpected error while reading the vault")
  }
}
