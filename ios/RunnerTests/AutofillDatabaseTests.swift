import CryptoKit
import SQLCipher
import XCTest

/// 用真的 SQLCipher 在临时目录建库，扩展只读打开、读完就关。
final class AutofillDatabaseTests: AutofillTestCase {
  private var vectors: CryptoVectors!

  override func setUpWithError() throws {
    try super.setUpWithError()
    vectors = try CryptoVectors.load()
    XCTAssertNotNil(SQLCipherLibrary.cipherVersion(), "RunnerTests 链接到的必须是 SQLCipher")
  }

  override func tearDown() {
    VaultDatabase.busyTimeoutMilliseconds = 1500
    super.tearDown()
  }

  private func login(_ object: [String: Any]) throws -> String {
    try vectors.encryptLogin(object)
  }

  /// 各种该跳过和不该跳过的条目。
  private func makeStandardDatabase() throws {
    let otherKey = SymmetricKey(size: .bits256)
    let foreign = try XCTUnwrap(
      AES.GCM.seal(Data(#"{"password":"x"}"#.utf8), using: otherKey).combined
    ).base64EncodedString()
    try TestVaultDatabase.create(
      at: files.database, keyHex: vectors.dbKeyHex,
      items: [
        // Dart 加密的向量条目
        .init(id: "dart", title: "Example", subtitle: "user@example.com",
              encryptedData: vectors.loginEncrypted, updatedAt: 200),
        .init(id: "newest", title: "Bank", subtitle: "摘要里的用户名",
              encryptedData: try login(["password": "pw2", "urls": ["bank.com", "", 3]]),
              updatedAt: 300),
        .init(id: "plain-subtitle", title: "Forum", subtitle: nil,
              encryptedData: try login(["username": "carol", "password": "pw3"]), updatedAt: 100),
        .init(id: "trashed", title: "Trashed",
              encryptedData: try login(["username": "t", "password": "p"]), updatedAt: 400,
              deletedAt: 401),
        .init(id: "card", type: 1, title: "Card",
              encryptedData: try login(["password": "1234"]), updatedAt: 500),
        .init(id: "note", type: 3, title: "Note",
              encryptedData: try login(["password": "x"]), updatedAt: 501),
        .init(id: "empty", title: "Empty", encryptedData: "", updatedAt: 502),
        .init(id: "garbage", title: "Garbage", encryptedData: "not base64 at all", updatedAt: 503),
        .init(id: "foreign-key", title: "Foreign", encryptedData: foreign, updatedAt: 504),
        .init(id: "blank-password", title: "Blank",
              encryptedData: try login(["username": "u", "password": "  \n"]), updatedAt: 505),
        .init(id: "no-password", title: "NoPassword",
              encryptedData: try login(["username": "u"]), updatedAt: 506),
        .init(id: "not-json", title: "NotJSON",
              encryptedData: try FieldCipherTestHelper.encrypt("[1,2]", keyHex: vectors.fieldKeyHex),
              updatedAt: 507),
      ])
  }

  func testReadsLoginsAndSkipsTheRest() throws {
    try makeStandardDatabase()
    let vault = try vectors.unlockedVault(at: files.database)
    let entries = try VaultDatabase.readLogins(from: vault)

    XCTAssertEqual(entries.map(\.id), ["newest", "dart", "plain-subtitle"], "按 updated_at 倒序")
    let dart = entries[1]
    XCTAssertEqual(dart.title, "Example")
    XCTAssertEqual(dart.username, "user@example.com")
    XCTAssertEqual(dart.urls, ["https://example.com/login", "accounts.example.org"])
    XCTAssertEqual(dart.updatedAt, 200)
    XCTAssertEqual(entries[0].username, "摘要里的用户名", "JSON 里没有 username 时用 subtitle")
    XCTAssertEqual(entries[0].urls, ["bank.com"], "空串和非字符串的网址丢掉")
    XCTAssertEqual(entries[2].username, "carol")

    // 列表里没有明文密码，选中时才解出来
    XCTAssertFalse(entries.contains { $0.encryptedData.contains("p@ss") })
    let credential = try vault.credential(for: dart)
    XCTAssertEqual(credential, LoginCredential(username: "user@example.com", password: "p@ss\"\\词🔑"))
    XCTAssertEqual(try vault.credential(for: entries[0]).password, "pw2")
  }

  /// 只有内置品牌图标的名字拿来选颜色，自定义图片的文件名不要。
  func testReadsBrandIconOnly() throws {
    let data = try login(["password": "p"])
    try TestVaultDatabase.create(
      at: files.database, keyHex: vectors.dbKeyHex,
      items: [
        .init(id: "preset", title: "A", encryptedData: data, updatedAt: 3, iconType: 1,
              iconValue: "github"),
        .init(id: "custom", title: "B", encryptedData: data, updatedAt: 2, iconType: 2,
              iconValue: "github"),
        .init(id: "auto", title: "C", encryptedData: data, updatedAt: 1),
      ])
    let entries = try VaultDatabase.readLogins(from: vectors.unlockedVault(at: files.database))
    XCTAssertEqual(entries.map(\.id), ["preset", "custom", "auto"])
    XCTAssertEqual(entries.map(\.brandKey), ["github", nil, nil])
  }

  func testReadsLoginsWithValidOneTimeCodes() throws {
    let secret = "GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ"
    try TestVaultDatabase.create(
      at: files.database, keyHex: vectors.dbKeyHex,
      items: [
        .init(id: "both", title: "Both",
              encryptedData: try login(
                ["username": "a", "password": "p", "totp": secret, "urls": ["a.com"]]),
              updatedAt: 50),
        .init(id: "code-only", title: "Code only", subtitle: "sub",
              encryptedData: try login(["totp": secret]), updatedAt: 60),
        .init(id: "invalid", title: "Invalid",
              encryptedData: try login(["password": "p", "totp": "GEZD=GNBV"]), updatedAt: 70),
        .init(id: "blank", title: "Blank",
              encryptedData: try login(["password": "p", "totp": "  "]), updatedAt: 80),
        .init(id: "no-code", title: "No code",
              encryptedData: try login(["password": "p"]), updatedAt: 90),
        .init(id: "trashed", title: "Trashed",
              encryptedData: try login(["password": "p", "totp": secret]), updatedAt: 100,
              deletedAt: 101),
      ])
    let vault = try vectors.unlockedVault(at: files.database)

    let codes = try VaultDatabase.readLogins(from: vault, kind: .oneTimeCode)
    XCTAssertEqual(codes.map(\.id), ["code-only", "both"])
    XCTAssertEqual(codes[0].username, "sub")
    XCTAssertEqual(codes[1].urls, ["a.com"])
    // RFC 6238 附录 B，取 6 位
    XCTAssertEqual(codes[0].totp?.code(atMilliseconds: 59_000), "287082")

    let passwords = try VaultDatabase.readLogins(from: vault)
    XCTAssertEqual(passwords.map(\.id), ["no-code", "blank", "invalid", "both"], "密码列表不变")
    XCTAssertTrue(passwords.allSatisfy { $0.totp == nil }, "填密码时不留验证码密钥")
  }

  func testCredentialAfterLockFails() throws {
    try makeStandardDatabase()
    let vault = try vectors.unlockedVault(at: files.database)
    let entry = try XCTUnwrap(try VaultDatabase.readLogins(from: vault).first)
    vault.lock()
    XCTAssertThrowsError(try vault.credential(for: entry))
    XCTAssertThrowsError(try VaultDatabase.readLogins(from: vault)) {
      XCTAssertEqual($0 as? FieldCipherError, .keyWiped, "清零后连库都不打开")
    }
  }

  func testWrongDatabaseKey() throws {
    try makeStandardDatabase()
    let vault = try vectors.unlockedVault(
      at: files.database, method: .biometrics, dbKeyHex: String(repeating: "ab", count: 32))
    XCTAssertThrowsError(try VaultDatabase.readLogins(from: vault)) {
      XCTAssertEqual($0 as? VaultReadError, .wrongKey)
    }
  }

  func testMissingDatabase() throws {
    let vault = try vectors.unlockedVault(at: files.database)
    XCTAssertThrowsError(try VaultDatabase.readLogins(from: vault)) {
      XCTAssertEqual($0 as? VaultReadError, .databaseMissing)
    }
    XCTAssertFalse(fileExists(files.database), "只读打开不会建库")
  }

  func testDamagedDatabase() throws {
    try Data(repeating: 0x42, count: 8192).write(to: files.database)
    let vault = try vectors.unlockedVault(at: files.database)
    XCTAssertThrowsError(try VaultDatabase.readLogins(from: vault)) {
      // SQLCipher 分不出“密钥不对”和“文件坏了”，都报 NOTADB
      XCTAssertEqual($0 as? VaultReadError, .wrongKey)
    }
  }

  func testLeavesNoLockAndDoesNotWrite() throws {
    try makeStandardDatabase()
    let before = try Data(contentsOf: files.database)
    let vault = try vectors.unlockedVault(at: files.database)
    _ = try VaultDatabase.readLogins(from: vault)

    XCTAssertEqual(try Data(contentsOf: files.database), before, "扩展不写库")
    XCTAssertFalse(fileExists(URL(fileURLWithPath: files.database.path + "-journal")))

    // 读完后能立刻以写方式拿到排他锁，说明没有留下连接和文件锁
    let db = try TestVaultDatabase.open(files.database, keyHex: vectors.dbKeyHex)
    defer { sqlite3_close_v2(db) }
    sqlite3_busy_timeout(db, 0)
    try TestVaultDatabase.exec(db, "BEGIN EXCLUSIVE;")
    try TestVaultDatabase.exec(db, "UPDATE vault_items SET use_count = use_count + 1;")
    try TestVaultDatabase.exec(db, "COMMIT;")
  }

  func testBusyWhileMainAppWrites() throws {
    try makeStandardDatabase()
    let writer = try TestVaultDatabase.open(files.database, keyHex: vectors.dbKeyHex)
    defer { sqlite3_close_v2(writer) }
    try TestVaultDatabase.exec(writer, "BEGIN EXCLUSIVE;")

    VaultDatabase.busyTimeoutMilliseconds = 200
    let vault = try vectors.unlockedVault(at: files.database)
    let start = Date()
    XCTAssertThrowsError(try VaultDatabase.readLogins(from: vault)) {
      XCTAssertEqual($0 as? VaultReadError, .busy)
    }
    let elapsed = Date().timeIntervalSince(start)
    XCTAssertGreaterThanOrEqual(elapsed, 0.15, "等过 busy timeout")
    XCTAssertLessThan(elapsed, 2)

    // 主 App 写完后可以重试
    try TestVaultDatabase.exec(writer, "COMMIT;")
    XCTAssertEqual(try VaultDatabase.readLogins(from: vault).count, 3)
  }

  func testErrorMapping() {
    XCTAssertEqual(VaultDatabase.error(for: SQLITE_NOTADB), .wrongKey)
    XCTAssertEqual(VaultDatabase.error(for: SQLITE_BUSY), .busy)
    XCTAssertEqual(VaultDatabase.error(for: SQLITE_BUSY | (2 << 8)), .busy)
    XCTAssertEqual(VaultDatabase.error(for: SQLITE_READONLY | (3 << 8)), .needsMainApp)
    XCTAssertEqual(VaultDatabase.error(for: SQLITE_CANTOPEN), .needsMainApp)
    XCTAssertEqual(VaultDatabase.error(for: SQLITE_CORRUPT), .damaged)
    XCTAssertEqual(VaultDatabase.error(for: SQLITE_IOERR), .failed(SQLITE_IOERR))
  }

  func testKeyPragmaUsesRawKeyAndIsWiped() throws {
    let vault = try vectors.unlockedVault(at: files.database)
    var captured = ""
    try vault.withKeyPragma { captured = String(cString: $0) }
    XCTAssertEqual(captured, "PRAGMA key = \"x'\(vectors.dbKeyHex)'\";")
    vault.lock()
    XCTAssertThrowsError(try vault.withKeyPragma { _ in })
  }
}
