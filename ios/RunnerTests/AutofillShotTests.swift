import UIKit
import XCTest

/// 把扩展的几个界面渲染成图片，对照设计稿用。不设 `AUTOFILL_SHOT_DIR` 时跳过。
///
/// 用 xcodebuild 跑时，环境变量名前面要加 `TEST_RUNNER_` 才会传进测试进程；模拟器能直接写
/// Mac 上的目录：
/// `TEST_RUNNER_AUTOFILL_SHOT_DIR=<目录> xcodebuild test-without-building … \
///   -only-testing:RunnerTests/AutofillShotTests`
final class AutofillShotTests: AutofillTestCase {
  private let host = ScreenHost()
  private var output: URL!

  override func setUpWithError() throws {
    try super.setUpWithError()
    guard let path = ProcessInfo.processInfo.environment["AUTOFILL_SHOT_DIR"], !path.isEmpty
    else { throw XCTSkip("没有设置 AUTOFILL_SHOT_DIR") }
    output = URL(fileURLWithPath: path, isDirectory: true)
    try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
    let vectors = try CryptoVectors.load()
    try writeKeyRecord(salt: vectors.saltBase64, verify: vectors.verifyEncrypted)
  }

  override func tearDownWithError() throws {
    host.tearDown()
    try super.tearDownWithError()
  }

  private func shoot(
    _ root: UIViewController, _ name: String, style: UIUserInterfaceStyle = .light,
    size: UIContentSizeCategory = .large, rightToLeft: Bool = false
  ) throws {
    let navigation = UINavigationController(rootViewController: root)
    if rightToLeft {
      navigation.view.semanticContentAttribute = .forceRightToLeft
      navigation.navigationBar.semanticContentAttribute = .forceRightToLeft
      if #available(iOS 17.0, *) { navigation.traitOverrides.layoutDirection = .rightToLeft }
    }
    try host.show(navigation, style: style, size: size)
    spin(0.8)
    let window = try XCTUnwrap(host.window)
    let image = UIGraphicsImageRenderer(bounds: window.bounds).image { _ in
      window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
    }
    try XCTUnwrap(image.pngData()).write(to: output.appendingPathComponent("autofill_\(name).png"))
    host.tearDown()
  }

  private func unlockScreen(
    biometrics: Bool, firstTime: Bool = false, message: String? = nil
  ) -> UIViewController {
    let keychain = FakeKeychain()
    if biometrics {
      keychain.storeBiometricKeys()
    }
    let authenticator = FakeAuthenticator()
    authenticator.result = .cancelled
    // 前一张截图会记下录入状态
    try? FileManager.default.removeItem(at: files.biometricEnrollment)
    if firstTime { authenticator.enrollment = "other" }
    return UnlockViewController(
      unlocker: VaultUnlocker(files: files, keychain: keychain, authenticator: authenticator),
      initialMessage: message, allowsAutomaticBiometrics: false)
  }

  private func listScreen(codes: Bool = false) -> UIViewController {
    let samples: [(String, String, String, String?)] = [
      ("GitHub", "linyi@example.com", "github.com", "github"),
      ("Notion", "linyi@example.com", "notion.so", "notion"),
      ("支付宝", "linyi@example.com", "alipay.com", "alipay"),
      ("哔哩哔哩", "linyi_88", "bilibili.com", "bilibili"),
      ("公司邮箱（只在内网能打开的那个旧系统）", "a.very.long.user.name@mail.example.com", "x.dev", nil),
      ("", "only-username@example.com", "y.dev", nil),
      ("只有标题", "", "z.dev", nil),
    ]
    let entries = samples.enumerated().map { index, sample -> LoginEntry in
      var entry = LoginEntry(
        id: "item-\(index)", title: sample.0, username: sample.1, urls: [sample.2],
        updatedAt: Int64(100 - index), encryptedData: "")
      entry.brandKey = sample.3
      if codes { entry.totp = TotpConfig("GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ") }
      return entry
    }
    return CredentialListViewController(
      list: LoginList(entries: entries, domains: ["github.com"]), domains: ["github.com"],
      kind: codes ? .oneTimeCode : .password)
  }

  func testUnlockShots() throws {
    try shoot(unlockScreen(biometrics: true), "unlock_light")
    try shoot(unlockScreen(biometrics: true), "unlock_dark", style: .dark)
    try shoot(unlockScreen(biometrics: true, firstTime: true), "unlock_first_time")
    try shoot(
      unlockScreen(biometrics: false, message: AutofillStrings.wrongPassword), "unlock_error")
    try shoot(unlockScreen(biometrics: true), "unlock_rtl", rightToLeft: true)
    try shoot(
      unlockScreen(biometrics: true), "unlock_ax", size: .accessibilityExtraExtraExtraLarge)
  }

  func testListShots() throws {
    try shoot(listScreen(), "list_light")
    try shoot(listScreen(), "list_dark", style: .dark)
    try shoot(listScreen(), "list_rtl", rightToLeft: true)
    try shoot(listScreen(), "list_ax", size: .accessibilityExtraExtraExtraLarge)
    try shoot(listScreen(codes: true), "codes_light")
    try shoot(listScreen(codes: true), "codes_dark", style: .dark)
    try shoot(listScreen(codes: true), "codes_ax", size: .accessibilityExtraExtraExtraLarge)
  }

  func testMessageShots() throws {
    try shoot(
      MessageViewController(
        title: nil, message: AutofillStrings.vaultBusy, actionTitle: AutofillStrings.tryAgain,
        onAction: {}, onCancel: {}), "message_light")
  }
}
