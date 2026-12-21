import AuthenticationServices
import SQLCipher
import UIKit
import XCTest

/// 解锁 → 读库 → 列表 → 选中返回的整个流程，以及取消、密钥不对、主 App 正在写。
final class AutofillFlowTests: AutofillTestCase {
  private final class FakeHandler: AutofillRequestHandling {
    var completed: [LoginCredential] = []
    var cancelled: [ASExtensionError.Code] = []
    func completeRequest(with credential: LoginCredential) { completed.append(credential) }
    func cancelRequest(with code: ASExtensionError.Code) { cancelled.append(code) }
  }

  private var vectors: CryptoVectors!
  private var handler: FakeHandler!
  private var keychain: FakeKeychain!
  private var authenticator: FakeAuthenticator!
  private var navigation: UINavigationController!

  override func setUpWithError() throws {
    try super.setUpWithError()
    vectors = try CryptoVectors.load()
    handler = FakeHandler()
    keychain = FakeKeychain()
    authenticator = FakeAuthenticator()
    navigation = UINavigationController()
    try writeKeyRecord(salt: vectors.saltBase64, verify: vectors.verifyEncrypted)
    try TestVaultDatabase.create(
      at: files.database, keyHex: vectors.dbKeyHex,
      items: [
        .init(id: "match", title: "Example", subtitle: "user@example.com",
              encryptedData: vectors.loginEncrypted, updatedAt: 10),
        .init(id: "other", title: "Bank",
              encryptedData: try vectors.encryptLogin(
                ["username": "alice", "password": "bank-pw", "urls": ["bank.com"]]),
              updatedAt: 20),
      ])
  }

  override func tearDown() {
    VaultDatabase.busyTimeoutMilliseconds = 1500
    super.tearDown()
  }

  private func makeFlow(
    deriveKeys: @escaping VaultUnlocker.KeyDerivation = VaultKeyDerivation.deriveKeys
  ) -> AutofillFlowController {
    let flow = AutofillFlowController(
      navigation: navigation, files: files, cipherAvailable: true,
      makeUnlocker: { [unowned self] files in
        VaultUnlocker(
          files: files, keychain: self.keychain, authenticator: self.authenticator,
          deriveKeys: deriveKeys)
      })
    flow.handler = handler
    flow.serviceIdentifiers = [
      ASCredentialServiceIdentifier(identifier: "https://login.example.com/signin", type: .URL)
    ]
    return flow
  }

  private var top: UIViewController? { navigation.viewControllers.last }

  private func waitForList() throws -> CredentialListViewController {
    XCTAssertTrue(spinUntil { self.top is CredentialListViewController }, "\(String(describing: top))")
    return try XCTUnwrap(top as? CredentialListViewController)
  }

  private func visibleLabels(_ controller: UIViewController) -> [String] {
    controller.loadViewIfNeeded()
    return allSubviews(of: UILabel.self, in: controller.view).filter { !$0.isHidden }
      .compactMap(\.text)
  }

  // MARK: - 正常流程

  func testPasswordUnlockListAndSelect() throws {
    var derived: VaultKeys?
    let flow = makeFlow(deriveKeys: { password, salt in
      let keys = try VaultKeyDerivation.deriveKeys(password: password, salt: salt)
      derived = keys
      return keys
    })
    flow.start()
    let unlock = try XCTUnwrap(top as? UnlockViewController)
    unlock.loadViewIfNeeded()
    let field = try XCTUnwrap(allSubviews(of: UITextField.self, in: unlock.view).first)
    field.text = vectors.password
    _ = unlock.textFieldShouldReturn(field)

    let list = try waitForList()
    XCTAssertEqual(list.shown.suggested.map(\.id), ["match"], "login.example.com 匹配 example.com")
    XCTAssertEqual(list.shown.other.map(\.id), ["other"])
    XCTAssertNotNil(flow.vault)

    // 手动选没匹配上的也可以
    flow.select(list.shown.other[0])
    XCTAssertEqual(handler.completed, [LoginCredential(username: "alice", password: "bank-pw")])
    XCTAssertTrue(handler.cancelled.isEmpty)
    XCTAssertNil(flow.vault)
    XCTAssertTrue(try XCTUnwrap(derived).fieldKey.isWiped, "返回后密钥已清零")
    XCTAssertTrue(try XCTUnwrap(derived).dbKey.isWiped)

    // 结束后再选不会重复返回
    flow.select(list.shown.suggested[0])
    XCTAssertEqual(handler.completed.count, 1)
  }

  func testSelectReturnsDartEncryptedCredential() throws {
    let flow = makeFlow()
    flow.start()
    let vault = try vectors.unlockedVault(at: files.database)
    flow.didUnlock(vault)
    let list = try waitForList()
    flow.select(list.shown.suggested[0])
    XCTAssertEqual(
      handler.completed, [LoginCredential(username: "user@example.com", password: "p@ss\"\\词🔑")])
    XCTAssertTrue(vault.isLocked)
  }

  func testSuggestionFillsRequestedRecordDirectly() throws {
    let flow = makeFlow()
    flow.requestedRecordId = "other"
    flow.start()
    let vault = try vectors.unlockedVault(at: files.database)
    flow.didUnlock(vault)
    XCTAssertTrue(spinUntil { !self.handler.completed.isEmpty }, "解锁后直接返回建议对应的条目")
    XCTAssertEqual(handler.completed, [LoginCredential(username: "alice", password: "bank-pw")])
    XCTAssertFalse(navigation.viewControllers.contains { $0 is CredentialListViewController })
    XCTAssertTrue(vault.isLocked)
  }

  func testSuggestionForMissingRecordFallsBackToList() throws {
    let flow = makeFlow()
    flow.requestedRecordId = "deleted"
    flow.start()
    flow.didUnlock(try vectors.unlockedVault(at: files.database))
    let list = try waitForList()
    XCTAssertEqual(list.shown.suggested.map(\.id), ["match"])
    XCTAssertTrue(handler.completed.isEmpty)
  }

  func testCancelFromListWipesKeys() throws {
    let flow = makeFlow()
    flow.start()
    let vault = try vectors.unlockedVault(at: files.database)
    flow.didUnlock(vault)
    let list = try waitForList()
    list.onCancel?()
    XCTAssertEqual(handler.cancelled, [.userCanceled])
    XCTAssertTrue(vault.isLocked)
    XCTAssertNil(flow.vault)
  }

  func testEndWhileLoadingIgnoresResult() throws {
    let flow = makeFlow()
    flow.start()
    let vault = try vectors.unlockedVault(at: files.database)
    flow.didUnlock(vault)
    flow.end()  // 扩展消失
    spin(0.5)
    XCTAssertFalse(top is CredentialListViewController)
    XCTAssertTrue(vault.isLocked)
    XCTAssertTrue(handler.completed.isEmpty)
  }

  // MARK: - 派生途中取消

  func testCancelDuringDerivationNeverShowsList() throws {
    let started = DispatchSemaphore(value: 0)
    let release = DispatchSemaphore(value: 0)
    var derived: VaultKeys?
    let flow = makeFlow(deriveKeys: { password, salt in
      started.signal()
      release.wait()
      let keys = try VaultKeyDerivation.deriveKeys(password: password, salt: salt)
      derived = keys
      return keys
    })
    flow.start()
    let unlock = try XCTUnwrap(top as? UnlockViewController)
    unlock.loadViewIfNeeded()
    let field = try XCTUnwrap(allSubviews(of: UITextField.self, in: unlock.view).first)
    field.text = vectors.password
    _ = unlock.textFieldShouldReturn(field)

    XCTAssertTrue(spinUntil { started.wait(timeout: .now()) == .success }, "派生已开始")
    unlock.cancel()
    XCTAssertEqual(handler.cancelled, [.userCanceled])

    release.signal()
    XCTAssertTrue(spinUntil { derived != nil })
    spin(0.5)
    XCTAssertTrue(try XCTUnwrap(derived).fieldKey.isWiped, "取消后派生出来的密钥直接清零")
    XCTAssertTrue(try XCTUnwrap(derived).dbKey.isWiped)
    XCTAssertFalse(navigation.viewControllers.contains { $0 is CredentialListViewController })
    XCTAssertNil(flow.vault)
    XCTAssertTrue(handler.completed.isEmpty)
    XCTAssertEqual(handler.cancelled.count, 1)
  }

  func testLateUnlockAfterCancelIsWiped() throws {
    let flow = makeFlow()
    flow.start()
    flow.cancel()
    let vault = try vectors.unlockedVault(at: files.database)
    flow.didUnlock(vault)
    XCTAssertTrue(vault.isLocked)
    XCTAssertNil(flow.vault)
    flow.cancel()
    XCTAssertEqual(handler.cancelled.count, 1, "只取消一次")
  }

  // MARK: - 出错

  func testBiometricKeyThatCannotOpenDatabaseFallsBackToPassword() throws {
    keychain.items[BiometricKeyStore.fieldAccount] = "x"
    let flow = makeFlow()
    flow.start()
    let vault = try vectors.unlockedVault(
      at: files.database, method: .biometrics, dbKeyHex: String(repeating: "cd", count: 32))
    flow.didUnlock(vault)

    let first = top
    XCTAssertTrue(spinUntil { vault.isLocked && self.top is UnlockViewController })
    XCTAssertFalse(top === first, "换了一个新的解锁页")
    let unlock = try XCTUnwrap(top as? UnlockViewController)
    XCTAssertTrue(vault.isLocked, "锁定并清零")
    XCTAssertNil(flow.vault)
    XCTAssertTrue(
      visibleLabels(unlock).contains(AutofillStrings.biometricDatabaseKeyOutdated),
      "说明原因：\(visibleLabels(unlock))")

    // 放进窗口触发 viewDidAppear，也不会自动再弹面容
    let host = ScreenHost()
    try host.show(navigation)
    spin(0.3)
    XCTAssertEqual(authenticator.prompts, 0, "不循环自动弹面容")
    host.tearDown()
    XCTAssertTrue(handler.cancelled.isEmpty)
  }

  func testPasswordKeyThatCannotOpenDatabaseShowsMessage() throws {
    let flow = makeFlow()
    flow.start()
    let vault = try vectors.unlockedVault(
      at: files.database, method: .password, dbKeyHex: String(repeating: "cd", count: 32))
    flow.didUnlock(vault)
    XCTAssertTrue(spinUntil { self.top is MessageViewController && vault.isLocked })
    XCTAssertTrue(visibleLabels(try XCTUnwrap(top)).contains(AutofillStrings.vaultDamaged))
  }

  func testMissingDatabaseShowsMessage() throws {
    try FileManager.default.removeItem(at: files.database)
    let flow = makeFlow()
    flow.start()
    let vault = try vectors.unlockedVault(at: files.database)
    flow.didUnlock(vault)
    XCTAssertTrue(spinUntil { self.top is MessageViewController && vault.isLocked })
    XCTAssertTrue(visibleLabels(try XCTUnwrap(top)).contains(AutofillStrings.vaultMissing))
  }

  func testBusyCanRetry() throws {
    let writer = try TestVaultDatabase.open(files.database, keyHex: vectors.dbKeyHex)
    defer { sqlite3_close_v2(writer) }
    try TestVaultDatabase.exec(writer, "BEGIN EXCLUSIVE;")
    VaultDatabase.busyTimeoutMilliseconds = 100

    let flow = makeFlow()
    flow.start()
    let vault = try vectors.unlockedVault(at: files.database)
    flow.didUnlock(vault)
    XCTAssertTrue(
      spinUntil {
        (self.top as? MessageViewController).map {
          self.visibleLabels($0).contains(AutofillStrings.vaultBusy)
        } ?? false
      })
    XCTAssertFalse(vault.isLocked, "可以重试时留着密钥")
    let retry = try XCTUnwrap(
      allSubviews(of: UIButton.self, in: try XCTUnwrap(top).view)
        .first { $0.configuration?.title == AutofillStrings.tryAgain })

    try TestVaultDatabase.exec(writer, "COMMIT;")
    retry.sendActions(for: .touchUpInside)
    let list = try waitForList()
    XCTAssertEqual(list.shown.suggested.count + list.shown.other.count, 2)
  }
}
