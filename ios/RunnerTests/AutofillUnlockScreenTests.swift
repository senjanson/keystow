import UIKit
import XCTest

/// 解锁界面：不同状态下控件是否可用，以及浅色、深色、超大字号下的截图（结果包附件）。
final class AutofillUnlockScreenTests: AutofillTestCase {
  private var keychain: FakeKeychain!
  private var authenticator: FakeAuthenticator!
  private var window: UIWindow?

  override func setUpWithError() throws {
    try super.setUpWithError()
    let vectors = try CryptoVectors.load()
    try writeKeyRecord(salt: vectors.saltBase64, verify: vectors.verifyEncrypted)
    keychain = FakeKeychain()
    authenticator = FakeAuthenticator()
    authenticator.result = .cancelled
  }

  override func tearDownWithError() throws {
    window?.isHidden = true
    window = nil
    try super.tearDownWithError()
  }

  private func show(
    style: UIUserInterfaceStyle = .light,
    size: UIContentSizeCategory = .large
  ) throws -> UnlockViewController {
    let scene = try XCTUnwrap(
      UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
    let unlocker = VaultUnlocker(files: files, keychain: keychain, authenticator: authenticator)
    let unlock = UnlockViewController(unlocker: unlocker)
    let navigation = UINavigationController(rootViewController: unlock)
    let window = UIWindow(windowScene: scene)
    window.frame = CGRect(x: 0, y: 0, width: 393, height: 852)
    window.overrideUserInterfaceStyle = style
    if #available(iOS 17.0, *) {
      window.traitOverrides.preferredContentSizeCategory = size
    }
    window.rootViewController = navigation
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    self.window = window
    // 进来时会自动弹一次面容（这里假的认证器直接取消），等它结束
    waitUntil { !self.subviews(of: UIButton.self, in: unlock.view).contains { $0.configuration?.showsActivityIndicator == true } }
    return unlock
  }

  private func waitUntil(timeout: TimeInterval = 3, _ condition: () -> Bool) {
    let deadline = Date().addingTimeInterval(timeout)
    repeat {
      RunLoop.main.run(until: Date().addingTimeInterval(0.05))
    } while !condition() && Date() < deadline
    RunLoop.main.run(until: Date().addingTimeInterval(0.1))
  }

  private func attachScreenshot(_ name: String) {
    guard let window = window else { return }
    window.layoutIfNeeded()
    let image = UIGraphicsImageRenderer(bounds: window.bounds).image { _ in
      window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
    }
    let attachment = XCTAttachment(image: image)
    attachment.name = name
    attachment.lifetime = .keepAlways
    add(attachment)
  }

  private func subviews<T: UIView>(of type: T.Type, in view: UIView) -> [T] {
    view.subviews.flatMap { (($0 as? T).map { [$0] } ?? []) + subviews(of: type, in: $0) }
  }

  private func visibleLabels(in view: UIView) -> [String] {
    subviews(of: UILabel.self, in: view).filter { !$0.isHiddenInHierarchy }.compactMap(\.text)
  }

  func testNormalStateWithFaceID() throws {
    keychain.storeBiometricKeys()
    let unlock = try show()
    XCTAssertEqual(authenticator.prompts, 1, "开过面容时进来自动弹一次")
    let field = try XCTUnwrap(subviews(of: UITextField.self, in: unlock.view).first)
    XCTAssertTrue(field.isEnabled)
    XCTAssertTrue(field.isSecureTextEntry)
    let buttons = subviews(of: UIButton.self, in: unlock.view).filter { !$0.isHiddenInHierarchy }
    // 解锁按钮是输入框行尾的箭头，没有文字，名字给读屏
    XCTAssertEqual(
      buttons.map { $0.configuration?.title ?? $0.accessibilityLabel },
      [AutofillStrings.useFaceID, AutofillStrings.unlockButton])
    XCTAssertTrue(buttons[0].isEnabled)
    XCTAssertFalse(buttons[1].isEnabled, "没输密码时解锁按钮不可用")
    attachScreenshot("unlock-light")
  }

  func testFirstUseExplainsWhyPasswordIsNeeded() throws {
    keychain.storeBiometricKeys()
    authenticator.enrollment = "someone-added"
    let unlock = try show()
    XCTAssertEqual(authenticator.prompts, 0)
    XCTAssertTrue(
      visibleLabels(in: unlock.view).contains(AutofillStrings.unlockFirstTimeMessage))
    XCTAssertFalse(visibleLabels(in: unlock.view).contains(AutofillStrings.useFaceID))
    attachScreenshot("unlock-first-time")
  }

  func testThrottledDisablesPassword() throws {
    let nowMs = Int64(Date().timeIntervalSince1970 * 1000)
    try UnlockThrottleStore(fileURL: files.unlockThrottle)
      .write(UnlockThrottleState(failures: 7, blockedUntilMs: nowMs + 299_000))
    let unlock = try show(style: .dark)
    let field = try XCTUnwrap(subviews(of: UITextField.self, in: unlock.view).first)
    XCTAssertFalse(field.isEnabled, "等待期间不能输主密码")
    XCTAssertTrue(
      visibleLabels(in: unlock.view).contains { $0.contains("Try again in") },
      "\(visibleLabels(in: unlock.view))")
    attachScreenshot("unlock-dark-throttled")
  }

  func testNeedsMainApp() throws {
    try FileManager.default.removeItem(at: files.keyRecord)
    let unlock = try show(size: .accessibilityExtraExtraExtraLarge)
    XCTAssertTrue(visibleLabels(in: unlock.view).contains(AutofillStrings.needsMainAppMissing))
    XCTAssertTrue(
      subviews(of: UITextField.self, in: unlock.view).allSatisfy(\.isHiddenInHierarchy))
    attachScreenshot("unlock-needs-main-app-ax-xxxl")
  }

  func testLargestTextStillFits() throws {
    keychain.storeBiometricKeys()
    let unlock = try show(style: .dark, size: .accessibilityExtraExtraExtraLarge)
    let scroll = try XCTUnwrap(subviews(of: UIScrollView.self, in: unlock.view).first)
    // 内容比屏幕高时可以滚动，宽度不超出
    XCTAssertLessThanOrEqual(scroll.contentSize.width, scroll.bounds.width + 0.5)
    attachScreenshot("unlock-dark-ax-xxxl")
  }
}

extension UIView {
  fileprivate var isHiddenInHierarchy: Bool {
    var view: UIView? = self
    while let current = view {
      if current.isHidden { return true }
      view = current.superview
    }
    return false
  }
}
