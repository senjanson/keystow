import CryptoKit
import Security
import XCTest

/// 解锁流程：主密码、面容、失败次数和密钥记录合在一起。
final class AutofillUnlockerTests: AutofillTestCase {
  private var vectors: CryptoVectors!
  private var now = Date(timeIntervalSince1970: 1_765_432_100)
  private var keychain: FakeKeychain!
  private var authenticator: FakeAuthenticator!
  private var derivations = 0

  override func setUpWithError() throws {
    try super.setUpWithError()
    vectors = try CryptoVectors.load()
    keychain = FakeKeychain()
    authenticator = FakeAuthenticator()
    derivations = 0
    try writeKeyRecord(salt: vectors.saltBase64, verify: vectors.verifyEncrypted)
  }

  private func makeUnlocker() -> VaultUnlocker {
    VaultUnlocker(
      files: files, keychain: keychain, authenticator: authenticator,
      now: { [unowned self] in self.now },
      deriveKeys: { [unowned self] password, salt in
        self.derivations += 1
        return try VaultKeyDerivation.deriveKeys(password: password, salt: salt)
      })
  }

  private var throttleStore: UnlockThrottleStore {
    UnlockThrottleStore(fileURL: files.unlockThrottle)
  }

  /// 主 App 开过面容时钥匙串里的几项。
  private func storeBiometricKeys(fieldKeyHex: String? = nil, dbKeyHex: String? = nil) throws {
    let field = try XCTUnwrap(Data(hex: fieldKeyHex ?? vectors.fieldKeyHex))
    keychain.items[BiometricKeyStore.fieldAccount] = field.base64EncodedString()
    keychain.items[BiometricKeyStore.dbAccount] = dbKeyHex ?? vectors.dbKeyHex
    keychain.items[BiometricKeyStore.enrollmentAccount] = authenticator.enrollment
  }

  // MARK: - 主密码

  func testCorrectPasswordUnlocks() async throws {
    try throttleStore.write(UnlockThrottleState(failures: 3))
    let outcome = await makeUnlocker().unlock(password: vectors.password)
    guard case .unlocked(let vault) = outcome else { return XCTFail("\(outcome)") }
    XCTAssertEqual(vault.databaseKeyHex(), vectors.dbKeyHex)
    XCTAssertEqual(vault.databaseURL, files.database)
    XCTAssertEqual(try vault.decryptField(vectors.loginEncrypted), vectors.loginPlaintext)
    XCTAssertEqual(vault.method, .password)
    XCTAssertFalse(fileExists(files.unlockThrottle), "解锁成功后清掉失败记录")

    vault.lock()
    XCTAssertTrue(vault.isLocked)
    XCTAssertThrowsError(try vault.decryptField(vectors.loginEncrypted)) {
      XCTAssertEqual($0 as? FieldCipherError, .keyWiped)
    }
  }

  func testWrongPasswordCountsAndThrottles() async throws {
    let unlocker = makeUnlocker()
    for attempt in 1...4 {
      let outcome = await unlocker.unlock(password: "wrong-\(attempt)")
      guard case .wrongPassword(let retryAfter) = outcome else { return XCTFail("\(outcome)") }
      XCTAssertNil(retryAfter)
      XCTAssertEqual(throttleStore.read().failures, attempt)
    }
    let fifth = await unlocker.unlock(password: "wrong-5")
    guard case .wrongPassword(let retryAfter) = fifth else { return XCTFail("\(fifth)") }
    XCTAssertEqual(retryAfter, 30)
    XCTAssertEqual(unlocker.passwordWaitRemaining(), 30)
  }

  func testThrottledDoesNotDeriveEvenWithCorrectPassword() async throws {
    try throttleStore.write(
      UnlockThrottleState(failures: 6, blockedUntilMs: Int64(now.timeIntervalSince1970 * 1000) + 60_000))
    let unlocker = makeUnlocker()
    let outcome = await unlocker.unlock(password: vectors.password)
    guard case .throttled(let retryAfter) = outcome else { return XCTFail("\(outcome)") }
    XCTAssertEqual(retryAfter, 60)
    XCTAssertEqual(derivations, 0)
    XCTAssertEqual(throttleStore.read().failures, 6, "等待中的尝试不计数")

    now = now.addingTimeInterval(60)
    let later = await unlocker.unlock(password: vectors.password)
    guard case .unlocked = later else { return XCTFail("\(later)") }
    XCTAssertEqual(derivations, 1)
  }

  func testNeedsMainAppWhenRecordMissingBrokenOrPending() async throws {
    let unlocker = makeUnlocker()

    try FileManager.default.removeItem(at: files.keyRecord)
    XCTAssertEqual(unlocker.checkKeyRecord(), .missing)
    var outcome = await unlocker.unlock(password: vectors.password)
    guard case .needsMainApp(.missing) = outcome else { return XCTFail("\(outcome)") }

    try write("{broken", to: files.keyRecord)
    XCTAssertEqual(unlocker.checkKeyRecord(), .malformed)
    outcome = await unlocker.unlock(password: vectors.password)
    guard case .needsMainApp(.malformed) = outcome else { return XCTFail("\(outcome)") }

    try writeKeyRecord(salt: vectors.saltBase64, verify: vectors.verifyEncrypted, pending: true)
    XCTAssertEqual(unlocker.checkKeyRecord(), .pending)
    outcome = await unlocker.unlock(password: vectors.password)
    guard case .needsMainApp(.pending) = outcome else { return XCTFail("\(outcome)") }

    XCTAssertEqual(derivations, 0)
    XCTAssertFalse(fileExists(files.unlockThrottle), "不能解锁时不计数")
    // 扩展不写密钥记录
    XCTAssertEqual(try readJSON(files.keyRecord)["pending"] as? Bool, true)
  }

  func testVerifyBlockWithWrongPlaintextIsWrongPassword() async throws {
    // 验证块能解开、但明文不是 vault_ok：和主 App 一样算密码不对
    let other = try FieldCipherTestHelper.encrypt("not_ok", keyHex: vectors.fieldKeyHex)
    try writeKeyRecord(salt: vectors.saltBase64, verify: other)
    let outcome = await makeUnlocker().unlock(password: vectors.password)
    guard case .wrongPassword = outcome else { return XCTFail("\(outcome)") }
    XCTAssertEqual(throttleStore.read().failures, 1)
  }

  func testDerivationErrorDoesNotCount() async throws {
    let unlocker = VaultUnlocker(
      files: files, keychain: keychain, authenticator: authenticator, now: { self.now },
      deriveKeys: { _, _ in throw VaultKeyDerivationError.pbkdf2Failed(-1) })
    let outcome = await unlocker.unlock(password: "x")
    guard case .failed = outcome else { return XCTFail("\(outcome)") }
    XCTAssertFalse(fileExists(files.unlockThrottle))
  }

  // MARK: - 面容

  func testBiometricUnlockClearsThrottleEvenWhileWaiting() async throws {
    try storeBiometricKeys()
    try throttleStore.write(
      UnlockThrottleState(failures: 8, blockedUntilMs: Int64(now.timeIntervalSince1970 * 1000) + 900_000))
    let unlocker = makeUnlocker()
    XCTAssertTrue(unlocker.canUseBiometrics())

    let outcome = await unlocker.unlockWithBiometrics(reason: "r", fallbackTitle: "f")
    guard case .unlocked(let vault) = outcome else { return XCTFail("\(outcome)") }
    XCTAssertEqual(authenticator.prompts, 1)
    XCTAssertEqual(vault.databaseKeyHex(), vectors.dbKeyHex)
    XCTAssertEqual(vault.method, .biometrics)
    XCTAssertEqual(try vault.decryptField(vectors.loginEncrypted), vectors.loginPlaintext)
    XCTAssertEqual(derivations, 0, "面容解锁不派生")
    XCTAssertFalse(fileExists(files.unlockThrottle), "刷脸成功后失败次数清零")
  }

  func testKeychainKeyNotMatchingVerifyBlockFallsBackToPassword() async throws {
    // 比如改主密码后钥匙串里还是旧密钥
    try storeBiometricKeys(fieldKeyHex: String(repeating: "ab", count: 32))
    let before = keychain.items
    let unlocker = makeUnlocker()

    let outcome = await unlocker.unlockWithBiometrics(reason: "r", fallbackTitle: "f")
    guard case .keyMismatch = outcome else { return XCTFail("\(outcome)") }
    XCTAssertEqual(keychain.items, before, "扩展不删主 App 的钥匙串条目")
    XCTAssertFalse(fileExists(files.unlockThrottle), "面容对不上不算输错密码")

    // 回到主密码照样能解锁
    let password = await unlocker.unlock(password: vectors.password)
    guard case .unlocked = password else { return XCTFail("\(password)") }
  }

  func testNoStoredKeyDoesNotPrompt() async throws {
    let unlocker = makeUnlocker()
    XCTAssertFalse(unlocker.canUseBiometrics())
    let outcome = await unlocker.unlockWithBiometrics(reason: "r", fallbackTitle: "f")
    guard case .unavailable = outcome else { return XCTFail("\(outcome)") }
    XCTAssertEqual(authenticator.prompts, 0, "没开面容就不弹")
  }

  func testOnlyOneStoredKeyDoesNotPrompt() async throws {
    for account in [BiometricKeyStore.fieldAccount, BiometricKeyStore.dbAccount] {
      try storeBiometricKeys()
      keychain.items[account] = nil
      let unlocker = makeUnlocker()
      XCTAssertFalse(unlocker.canUseBiometrics(), account)
      let outcome = await unlocker.unlockWithBiometrics(reason: "r", fallbackTitle: "f")
      guard case .unavailable = outcome else { return XCTFail("\(outcome)") }
    }
    XCTAssertEqual(authenticator.prompts, 0)
  }

  func testNewEnrollmentDisablesBiometricsUntilReenabledInApp() async throws {
    authenticator.enrollment = "ext-1"
    try storeBiometricKeys()
    let first = await makeUnlocker().unlockWithBiometrics(reason: "r", fallbackTitle: "f")
    guard case .unlocked = first else { return XCTFail("\(first)") }

    // 新录了一个：不弹面容，也不动主 App 的钥匙串
    authenticator.enrollment = "ext-2"
    let before = keychain.items
    XCTAssertFalse(makeUnlocker().canUseBiometrics())
    XCTAssertFalse(makeUnlocker().needsPasswordBeforeBiometrics())
    let second = await makeUnlocker().unlockWithBiometrics(reason: "r", fallbackTitle: "f")
    guard case .unavailable = second else { return XCTFail("\(second)") }
    XCTAssertEqual(authenticator.prompts, 1)
    XCTAssertEqual(keychain.items, before)
    let password = await makeUnlocker().unlock(password: vectors.password)
    guard case .unlocked = password else { return XCTFail("\(password)") }
    XCTAssertFalse(makeUnlocker().canUseBiometrics(), "用主密码解锁不等于认可新录的")

    // 在主 App 里重新开启：删掉扩展的记录，钥匙串里记下现在的
    try FileManager.default.removeItem(at: files.biometricEnrollment)
    try storeBiometricKeys()
    XCTAssertTrue(makeUnlocker().canUseBiometrics())
    authenticator.enrollment = "ext-3"
    XCTAssertFalse(makeUnlocker().canUseBiometrics())
  }

  /// 从没用过自动填充，别人知道锁屏密码、新录了自己的面容：不能直接进来。
  func testFirstUseWithDifferentEnrollmentNeedsPasswordOnce() async throws {
    try storeBiometricKeys()
    authenticator.enrollment = "someone-added"
    let unlocker = makeUnlocker()
    XCTAssertFalse(unlocker.canUseBiometrics())
    XCTAssertTrue(unlocker.needsPasswordBeforeBiometrics())
    let blocked = await unlocker.unlockWithBiometrics(reason: "r", fallbackTitle: "f")
    guard case .unavailable = blocked else { return XCTFail("\(blocked)") }
    XCTAssertEqual(authenticator.prompts, 0)
    XCTAssertFalse(fileExists(files.biometricEnrollment), "不能自己记成可信")

    let wrong = await unlocker.unlock(password: "wrong")
    guard case .wrongPassword = wrong else { return XCTFail("\(wrong)") }
    XCTAssertFalse(unlocker.canUseBiometrics(), "密码不对不算确认")

    let right = await unlocker.unlock(password: vectors.password)
    guard case .unlocked = right else { return XCTFail("\(right)") }
    XCTAssertTrue(unlocker.canUseBiometrics(), "本人输过主密码，之后可以用面容")
    XCTAssertFalse(unlocker.needsPasswordBeforeBiometrics())
    authenticator.enrollment = "another"
    XCTAssertFalse(unlocker.canUseBiometrics())
  }

  /// 旧版本开启的，主 App 没记过录入状态。
  func testFirstUseWithoutAppEnrollmentNeedsPasswordOnce() async throws {
    try storeBiometricKeys()
    keychain.items[BiometricKeyStore.enrollmentAccount] = nil
    XCTAssertTrue(makeUnlocker().needsPasswordBeforeBiometrics())
    _ = await makeUnlocker().unlock(password: vectors.password)
    XCTAssertTrue(makeUnlocker().canUseBiometrics())
  }

  func testPasswordUnlockWithoutBiometricsRecordsNothing() async throws {
    _ = await makeUnlocker().unlock(password: vectors.password)
    XCTAssertFalse(fileExists(files.biometricEnrollment), "之后才开启面容的，要重新确认")
    XCTAssertFalse(makeUnlocker().needsPasswordBeforeBiometrics())
  }

  func testUnknownEnrollmentKeepsConfirmedBiometrics() throws {
    try storeBiometricKeys()
    let enrolled = authenticator.enrollment
    authenticator.enrollment = nil
    XCTAssertFalse(makeUnlocker().canUseBiometrics(), "还没确认过，取不到就不能信")
    authenticator.enrollment = enrolled
    XCTAssertTrue(makeUnlocker().canUseBiometrics(), "和主 App 开启时的一样，记下")
    authenticator.enrollment = nil
    XCTAssertTrue(makeUnlocker().canUseBiometrics(), "确认过的，取不到不算变过")
    authenticator.enrollment = "ext-2"
    XCTAssertFalse(makeUnlocker().canUseBiometrics())
  }

  func testDeviceWithoutBiometricsHidesButton() throws {
    try storeBiometricKeys()
    authenticator.available = false
    XCTAssertFalse(makeUnlocker().canUseBiometrics())
  }

  func testBiometricCancelledOrFailed() async throws {
    try storeBiometricKeys()
    for result in [BiometricAuthResult.cancelled, .failed] {
      authenticator.result = result
      let outcome = await makeUnlocker().unlockWithBiometrics(reason: "r", fallbackTitle: "f")
      guard case .cancelled = outcome else { return XCTFail("\(result): \(outcome)") }
    }
    authenticator.result = .unavailable
    let outcome = await makeUnlocker().unlockWithBiometrics(reason: "r", fallbackTitle: "f")
    guard case .unavailable = outcome else { return XCTFail("\(outcome)") }
    XCTAssertEqual(keychain.readCount, 0, "没通过验证不读密钥")
    XCTAssertFalse(fileExists(files.unlockThrottle))
  }

  func testMalformedKeychainValuesFallBackToPassword() async throws {
    let cases: [[String: String]] = [
      [BiometricKeyStore.fieldAccount: "not base64!", BiometricKeyStore.dbAccount: vectors.dbKeyHex],
      [BiometricKeyStore.fieldAccount: Data(count: 16).base64EncodedString(), BiometricKeyStore.dbAccount: vectors.dbKeyHex],
      [BiometricKeyStore.fieldAccount: Data(hex: vectors.fieldKeyHex)!.base64EncodedString()],
      [BiometricKeyStore.fieldAccount: Data(hex: vectors.fieldKeyHex)!.base64EncodedString(), BiometricKeyStore.dbAccount: "zz"],
    ]
    for items in cases {
      keychain.items = items
      keychain.items[BiometricKeyStore.enrollmentAccount] = authenticator.enrollment
      let outcome = await makeUnlocker().unlockWithBiometrics(reason: "r", fallbackTitle: "f")
      guard case .unavailable = outcome else { return XCTFail("\(items): \(outcome)") }
    }
  }

  func testKeychainErrorHidesBiometrics() async throws {
    try storeBiometricKeys()
    let unlocker = makeUnlocker()
    XCTAssertTrue(unlocker.canUseBiometrics())
    keychain.error = KeychainError(status: errSecInteractionNotAllowed)
    XCTAssertFalse(unlocker.canUseBiometrics())
  }

  func testBiometricNeedsMainAppBeforePrompting() async throws {
    try storeBiometricKeys()
    try writeKeyRecord(salt: vectors.saltBase64, verify: vectors.verifyEncrypted, pending: true)
    let outcome = await makeUnlocker().unlockWithBiometrics(reason: "r", fallbackTitle: "f")
    guard case .needsMainApp(.pending) = outcome else { return XCTFail("\(outcome)") }
    XCTAssertEqual(authenticator.prompts, 0)
  }

  // MARK: - 钥匙串查询

  func testKeychainQueryMatchesFlutterSecureStorage() {
    let keychain = FlutterSecureStorageKeychain()
    XCTAssertEqual(keychain.accessGroup, "group.com.asen.password")
    XCTAssertEqual(keychain.service, "flutter_secure_storage_service")

    let query = keychain.query(
      account: BiometricKeyStore.fieldAccount, synchronizable: nil, returnData: true)
    XCTAssertEqual(query[kSecClass] as? String, kSecClassGenericPassword as String)
    XCTAssertEqual(query[kSecAttrAccount] as? String, "vault_master_key.field")
    XCTAssertEqual(query[kSecAttrService] as? String, "flutter_secure_storage_service")
    XCTAssertEqual(query[kSecAttrAccessGroup] as? String, "group.com.asen.password")
    XCTAssertEqual(query[kSecReturnData] as? Bool, true)
    XCTAssertNil(query[kSecAttrSynchronizable])
    XCTAssertNil(query[kSecAttrAccessible], "读的时候不带 accessibility，和插件一致")

    let synced = keychain.query(account: "a", synchronizable: true, returnData: false)
    XCTAssertEqual(synced[kSecAttrSynchronizable] as? Bool, true)
    XCTAssertEqual(synced[kSecReturnData] as? Bool, false)
    XCTAssertEqual(BiometricKeyStore.dbAccount, "vault_master_key.db")
    XCTAssertEqual(BiometricKeyStore.enrollmentAccount, "vault_master_key.enrollment")
  }

  func testHexDecoding() {
    XCTAssertEqual(BiometricKeyStore.decodeHex("00ff10Ab"), [0x00, 0xff, 0x10, 0xab])
    XCTAssertEqual(BiometricKeyStore.decodeHex(""), [])
    XCTAssertNil(BiometricKeyStore.decodeHex("abc"))
    XCTAssertNil(BiometricKeyStore.decodeHex("zz"))
  }
}

enum FieldCipherTestHelper {
  /// 按主 App 的格式加密：base64(nonce + 密文 + tag)。
  static func encrypt(_ text: String, keyHex: String) throws -> String {
    let key = SymmetricKey(data: try XCTUnwrap(Data(hex: keyHex)))
    return try XCTUnwrap(AES.GCM.seal(Data(text.utf8), using: key).combined).base64EncodedString()
  }
}
