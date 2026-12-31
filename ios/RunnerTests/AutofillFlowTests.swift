import AuthenticationServices
import SQLCipher
import UIKit
import XCTest

/// 解锁 → 读库 → 列表 → 选中返回的整个流程，以及取消、密钥不对、主 App 正在写。
final class AutofillFlowTests: AutofillTestCase {
  private final class FakeHandler: AutofillRequestHandling {
    var completed: [LoginCredential] = []
    var codes: [String] = []
    var texts: [String] = []
    var cancelled: [ASExtensionError.Code] = []
    func completeRequest(with credential: LoginCredential) { completed.append(credential) }
    func completeRequest(withOneTimeCode code: String) { codes.append(code) }
    func completeRequest(withText text: String) { texts.append(text) }
    func cancelRequest(with code: ASExtensionError.Code) { cancelled.append(code) }
  }

  private let codeSecret = "GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ"
  private var vectors: CryptoVectors!
  private var handler: FakeHandler!
  private var keychain: FakeKeychain!
  private var authenticator: FakeAuthenticator!
  private var navigation: UINavigationController!
  private var copied: [String] = []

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
                ["username": "alice", "password": "bank-pw", "urls": ["bank.com"],
                 "totp": codeSecret]),
              updatedAt: 20),
        .init(id: "code", title: "Example code",
              encryptedData: try vectors.encryptLogin(
                ["username": "bob", "totp": codeSecret, "urls": ["example.com"]]),
              updatedAt: 5),
      ])
  }

  override func tearDown() {
    VaultDatabase.busyTimeoutMilliseconds = 1500
    super.tearDown()
  }

  private func makeFlow(
    deriveKeys: @escaping VaultUnlocker.KeyDerivation = VaultKeyDerivation.deriveKeys,
    idleLimit: TimeInterval? = nil
  ) -> AutofillFlowController {
    let flow = AutofillFlowController(
      navigation: navigation, files: files, cipherAvailable: true,
      makeUnlocker: { [unowned self] files in
        VaultUnlocker(
          files: files, keychain: self.keychain, authenticator: self.authenticator,
          deriveKeys: deriveKeys)
      },
      readIdleLimit: { _ in idleLimit },
      copyCode: { [unowned self] in copied.append($0) })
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
    flow.serviceIdentifiers = [
      ASCredentialServiceIdentifier(identifier: "bank.com", type: .domain)
    ]
    flow.start()
    let vault = try vectors.unlockedVault(at: files.database)
    flow.didUnlock(vault)
    XCTAssertTrue(spinUntil { !self.handler.completed.isEmpty }, "解锁后直接返回建议对应的条目")
    XCTAssertEqual(handler.completed, [LoginCredential(username: "alice", password: "bank-pw")])
    XCTAssertFalse(navigation.viewControllers.contains { $0 is CredentialListViewController })
    XCTAssertTrue(vault.isLocked)
  }

  /// 建议登记之后条目的网址改过：不能把别的网站的密码直接填进去。
  func testSuggestionForAnotherSiteFallsBackToList() throws {
    let flow = makeFlow()
    flow.requestedRecordId = "other"
    flow.start()
    flow.didUnlock(try vectors.unlockedVault(at: files.database))
    let list = try waitForList()
    XCTAssertEqual(list.shown.suggested.map(\.id), ["match"])
    XCTAssertTrue(handler.completed.isEmpty)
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

  // MARK: - 验证码

  /// 前后各算一次，免得正好跨过 30 秒。
  private func assertCurrentCode(
    _ code: String?, since start: Int64, file: StaticString = #filePath, line: UInt = #line
  ) throws {
    let config = try XCTUnwrap(TotpConfig(codeSecret))
    let valid = [start, Date.nowMilliseconds].map { config.code(atMilliseconds: $0) }
    XCTAssertTrue(valid.contains(code ?? ""), "\(code ?? "nil") 不在 \(valid) 里", file: file, line: line)
  }

  func testOneTimeCodeListAndSelect() throws {
    let flow = makeFlow()
    flow.kind = .oneTimeCode
    flow.start()
    let vault = try vectors.unlockedVault(at: files.database)
    flow.didUnlock(vault)
    let list = try waitForList()
    XCTAssertEqual(list.shown.suggested.map(\.id), ["code"], "只列有验证码的，没有密码也列")
    XCTAssertEqual(list.shown.other.map(\.id), ["other"])

    let start = Date.nowMilliseconds
    flow.select(list.shown.suggested[0])
    XCTAssertEqual(handler.codes.count, 1)
    try assertCurrentCode(handler.codes.first, since: start)
    XCTAssertTrue(handler.completed.isEmpty, "不会把密码交出去")
    XCTAssertTrue(handler.texts.isEmpty)
    XCTAssertTrue(vault.isLocked)
    let wiped = try XCTUnwrap(list.shown.suggested[0].totp)
    XCTAssertEqual(
      wiped.code(atMilliseconds: 59_000),
      TotpConfig("AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA")?.code(atMilliseconds: 59_000), "密钥已清零")
  }

  /// iOS 27 的 Safari 点验证码框的钥匙键走“插入文字”，系统不给网站。
  func testTextInsertionListsAllCodesAndReturnsText() throws {
    let flow = makeFlow()
    flow.serviceIdentifiers = []
    flow.kind = .oneTimeCode
    flow.insertsText = true
    flow.start()
    let vault = try vectors.unlockedVault(at: files.database)
    flow.didUnlock(vault)
    let list = try waitForList()
    XCTAssertTrue(list.shown.suggested.isEmpty)
    XCTAssertEqual(list.shown.other.map(\.id), ["other", "code"], "只列有验证码的，不列只有密码的")
    list.applySearch("bob")
    XCTAssertEqual(list.shown.other.map(\.id), ["code"], "没有网站时靠搜索找")

    let start = Date.nowMilliseconds
    flow.select(list.shown.other[0])
    XCTAssertEqual(handler.texts.count, 1)
    try assertCurrentCode(handler.texts.first, since: start)
    XCTAssertTrue(handler.codes.isEmpty)
    XCTAssertTrue(handler.completed.isEmpty, "不会把密码交出去")
    XCTAssertTrue(vault.isLocked)
  }

  /// 系统只把声明过的能力列进菜单，漏一项就进不了对应的入口。
  func testExtensionDeclaresEveryEntryPoint() throws {
    let plugIns = try XCTUnwrap(Bundle.main.builtInPlugInsURL)
    let bundle = try XCTUnwrap(
      Bundle(url: plugIns.appendingPathComponent("AutofillExtension.appex")))
    let info = try XCTUnwrap(bundle.infoDictionary?["NSExtension"] as? [String: Any])
    let attributes = try XCTUnwrap(info["NSExtensionAttributes"] as? [String: Any])
    let capabilities = try XCTUnwrap(
      attributes["ASCredentialProviderExtensionCapabilities"] as? [String: Bool])
    XCTAssertEqual(
      capabilities,
      ["ProvidesPasswords": true, "ProvidesOneTimeCodes": true, "ProvidesTextToInsert": true])
  }

  /// 选中 [id] 填密码，返回这次复制的内容。
  private func copiedAfterFillingPassword(id: String, options: String?) throws -> [String] {
    try? FileManager.default.removeItem(at: files.autofillOptions)
    if let options = options { try Data(options.utf8).write(to: files.autofillOptions) }
    copied = []
    handler.completed = []
    let flow = makeFlow()
    flow.start()
    flow.didUnlock(try vectors.unlockedVault(at: files.database))
    let list = try waitForList()
    flow.select(try XCTUnwrap((list.shown.suggested + list.shown.other).first { $0.id == id }))
    XCTAssertEqual(handler.completed.count, 1, "不管复不复制，密码都要填")
    return copied
  }

  func testCopiesCodeOnlyWhenTurnedOn() throws {
    for off in [nil, "", "[]", "{}", #"{"copyOneTimeCode":false}"#, #"{"copyOneTimeCode":1}"#] {
      XCTAssertEqual(
        try copiedAfterFillingPassword(id: "other", options: off), [], off ?? "没有文件")
    }
    let on = #"{"copyOneTimeCode":true}"#
    let start = Date.nowMilliseconds
    let codes = try copiedAfterFillingPassword(id: "other", options: on)
    XCTAssertEqual(codes.count, 1)
    try assertCurrentCode(codes.first, since: start)
    XCTAssertEqual(
      try copiedAfterFillingPassword(id: "match", options: on), [], "没有验证码的条目不碰剪贴板")
  }

  func testClipboardIsReplacedByCode() {
    OneTimeCodeClipboard.copy("123456")
    XCTAssertEqual(UIPasteboard.general.string, "123456")
    UIPasteboard.general.items = []
  }

  func testCancelFromCodeListWipesCodeKeys() throws {
    let flow = makeFlow()
    flow.kind = .oneTimeCode
    flow.start()
    flow.didUnlock(try vectors.unlockedVault(at: files.database))
    let list = try waitForList()
    list.onCancel?()
    XCTAssertEqual(handler.cancelled, [.userCanceled])
    XCTAssertEqual(
      list.shown.suggested[0].totp?.code(atMilliseconds: 59_000),
      TotpConfig("AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA")?.code(atMilliseconds: 59_000))
  }

  @available(iOS 18.0, *)
  func testOneTimeCodeSuggestionFillsDirectly() throws {
    let flow = makeFlow()
    let service = ASCredentialServiceIdentifier(identifier: "example.com", type: .domain)
    XCTAssertTrue(
      flow.prepare(
        for: ASOneTimeCodeCredentialRequest(
          credentialIdentity: ASOneTimeCodeCredentialIdentity(
            serviceIdentifier: service, label: "bob", recordIdentifier: "code"))))
    XCTAssertEqual(flow.kind, .oneTimeCode)
    flow.start()
    let start = Date.nowMilliseconds
    flow.didUnlock(try vectors.unlockedVault(at: files.database))
    XCTAssertTrue(spinUntil { !self.handler.codes.isEmpty }, "解锁后直接返回验证码")
    try assertCurrentCode(handler.codes.first, since: start)
    XCTAssertFalse(navigation.viewControllers.contains { $0 is CredentialListViewController })
  }

  @available(iOS 17.0, *)
  func testPasswordSuggestionRequestStillFillsPassword() throws {
    let flow = makeFlow()
    let service = ASCredentialServiceIdentifier(identifier: "bank.com", type: .domain)
    XCTAssertTrue(
      flow.prepare(
        for: ASPasswordCredentialRequest(
          credentialIdentity: ASPasswordCredentialIdentity(
            serviceIdentifier: service, user: "alice", recordIdentifier: "other"))))
    XCTAssertEqual(flow.kind, .password)
    flow.start()
    flow.didUnlock(try vectors.unlockedVault(at: files.database))
    XCTAssertTrue(spinUntil { !self.handler.completed.isEmpty })
    XCTAssertEqual(handler.completed, [LoginCredential(username: "alice", password: "bank-pw")])
    XCTAssertTrue(handler.codes.isEmpty)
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

  // MARK: - 没有操作时锁定

  func testIdleListLocksAndWipesKeys() throws {
    let flow = makeFlow(idleLimit: 0.4)
    flow.kind = .oneTimeCode
    flow.start()
    let vault = try vectors.unlockedVault(at: files.database)
    flow.didUnlock(vault)
    let list = try waitForList()
    XCTAssertTrue(spinUntil { self.top is UnlockViewController }, "超时回到解锁页")
    XCTAssertTrue(vault.isLocked)
    XCTAssertNil(flow.vault)
    XCTAssertEqual(
      list.shown.suggested[0].totp?.code(atMilliseconds: 59_000),
      TotpConfig("AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA")?.code(atMilliseconds: 59_000), "密钥已清零")
    flow.select(list.shown.suggested[0])
    XCTAssertTrue(handler.codes.isEmpty, "锁定后选旧列表不返回")
    XCTAssertTrue(handler.cancelled.isEmpty)
  }

  func testActivityPostponesIdleLock() throws {
    let flow = makeFlow(idleLimit: 1)
    flow.start()
    flow.didUnlock(try vectors.unlockedVault(at: files.database))
    let list = try waitForList()
    list.loadViewIfNeeded()  // 搜索框在这时才接上
    for _ in 0..<4 {
      spin(0.4)
      list.header.onSearch?("bank")
    }
    XCTAssertTrue(top is CredentialListViewController)
    XCTAssertNotNil(flow.vault)
    XCTAssertTrue(spinUntil { self.top is UnlockViewController })
  }

  func testIdleLimitFollowsAppSetting() throws {
    XCTAssertEqual(AutofillIdleLimit.limit(forSetting: nil), 30)
    XCTAssertEqual(AutofillIdleLimit.limit(forSetting: -1), 30)
    XCTAssertEqual(AutofillIdleLimit.limit(forSetting: 10), 30)
    XCTAssertEqual(AutofillIdleLimit.limit(forSetting: 300), 300)
    XCTAssertNil(AutofillIdleLimit.limit(forSetting: 0))

    let vault = try vectors.unlockedVault(at: files.database)
    XCTAssertNil(VaultDatabase.readLockTimeout(from: vault), "没存过")
    let db = try TestVaultDatabase.open(files.database, keyHex: vectors.dbKeyHex)
    defer { sqlite3_close_v2(db) }
    try TestVaultDatabase.exec(db, "INSERT INTO app_settings VALUES ('lockTimeout', '300');")
    XCTAssertEqual(VaultDatabase.readLockTimeout(from: vault), 300)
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
    keychain.storeBiometricKeys()
    let flow = makeFlow()
    flow.start()
    let vault = try vectors.unlockedVault(
      at: files.database, method: .biometrics, dbKeyHex: String(repeating: "cd", count: 32))
    flow.didUnlock(vault)

    let first = top
    // 开始时就是解锁页，锁定又比换页面早，所以要等到换了新的
    XCTAssertTrue(
      spinUntil { vault.isLocked && self.top !== first && self.top is UnlockViewController },
      "换了一个新的解锁页")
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
