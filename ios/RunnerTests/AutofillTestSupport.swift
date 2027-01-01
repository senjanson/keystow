import Foundation
import LocalAuthentication
import SQLCipher
import UIKit
import XCTest

/// Dart 生成的测试向量 test/fixtures/autofill/crypto_vectors.json（见
/// test/core/crypto/autofill_vectors_test.dart）。
struct CryptoVectors {
  let password: String
  let saltBase64: String
  let dbKeyHex: String
  let fieldKeyHex: String
  let verifyEncrypted: String
  let verifyPlaintext: String
  let loginEncrypted: String
  let loginPlaintext: String

  var salt: Data { Data(base64Encoded: saltBase64)! }

  static func load() throws -> CryptoVectors {
    let bundle = Bundle(for: AutofillTestCase.self)
    let url = try XCTUnwrap(
      bundle.url(forResource: "crypto_vectors", withExtension: "json"),
      "crypto_vectors.json 没有打进 RunnerTests")
    let json = try XCTUnwrap(
      JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
    let verify = try XCTUnwrap(json["verify"] as? [String: String])
    let login = try XCTUnwrap(json["login"] as? [String: String])
    return CryptoVectors(
      password: try XCTUnwrap(json["password"] as? String),
      saltBase64: try XCTUnwrap(json["salt"] as? String),
      dbKeyHex: try XCTUnwrap(json["dbKeyHex"] as? String),
      fieldKeyHex: try XCTUnwrap(json["fieldKeyHex"] as? String),
      verifyEncrypted: try XCTUnwrap(verify["encrypted"]),
      verifyPlaintext: try XCTUnwrap(verify["plaintext"]),
      loginEncrypted: try XCTUnwrap(login["encrypted"]),
      loginPlaintext: try XCTUnwrap(login["plaintext"]))
  }
}

/// 每个用例一个临时密码库目录。
class AutofillTestCase: XCTestCase {
  var directory: URL!
  var files: VaultFiles!

  override func setUpWithError() throws {
    try super.setUpWithError()
    directory = FileManager.default.temporaryDirectory
      .appendingPathComponent("autofill-tests-\(UUID().uuidString)", isDirectory: true)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    files = VaultFiles(directory: directory)
  }

  override func tearDownWithError() throws {
    if let directory = directory {
      try? FileManager.default.removeItem(at: directory)
    }
    try super.tearDownWithError()
  }

  func write(_ text: String, to url: URL) throws {
    try Data(text.utf8).write(to: url)
  }

  func readJSON(_ url: URL) throws -> [String: Any] {
    try XCTUnwrap(
      JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
  }

  func fileExists(_ url: URL) -> Bool {
    FileManager.default.fileExists(atPath: url.path)
  }

  /// 主 App 写的密钥记录。
  func writeKeyRecord(salt: String, verify: String, pending: Bool = false) throws {
    let object: [String: Any] = ["pending": pending, "salt": salt, "verify": verify]
    try JSONSerialization.data(withJSONObject: object).write(to: files.keyRecord)
  }
}

/// 内存里的钥匙串。
final class FakeKeychain: KeychainStringReading {
  var items: [String: String] = [:]
  var error: KeychainError?
  /// 读了几次密钥
  private(set) var readCount = 0

  /// 主 App 开过面容解锁：两把密钥都在，之后没有新录过。值只求存在，打不开测试库。
  func storeBiometricKeys() {
    items[BiometricKeyStore.fieldAccount] = Data(count: 32).base64EncodedString()
    items[BiometricKeyStore.dbAccount] = String(repeating: "0", count: 64)
    items[BiometricKeyStore.enrollmentAccount] = FakeAuthenticator.initialEnrollment
  }

  func contains(account: String) throws -> Bool {
    if let error = error { throw error }
    return items[account] != nil
  }

  func string(account: String) throws -> String? {
    if let error = error { throw error }
    if account != BiometricKeyStore.enrollmentAccount { readCount += 1 }
    return items[account]
  }
}

final class FakeAuthenticator: BiometricAuthenticating {
  var available = true
  var result: BiometricAuthResult = .success
  var biometryType: LABiometryType = .faceID
  static let initialEnrollment = "enrolled"
  var enrollment: String? = FakeAuthenticator.initialEnrollment
  private(set) var prompts = 0

  func isAvailable() -> Bool { available }

  func enrollmentState() -> String? { enrollment }

  func authenticate(reason: String, fallbackTitle: String) async -> BiometricAuthResult {
    prompts += 1
    return result
  }
}

extension Data {
  init?(hex: String) {
    guard let bytes = BiometricKeyStore.decodeHex(hex) else { return nil }
    self.init(bytes)
  }
}

// MARK: - 测试用的 SQLCipher 库

/// 在临时目录建一个和主 App 一样的加密库：`PRAGMA key = "x'<hex>'"` + 同样的 cipher 参数，
/// 表结构照 drift schema v3（tables.dart）。
enum TestVaultDatabase {
  struct Item {
    var id: String
    var type: Int = 0
    var title: String
    var subtitle: String? = nil
    var encryptedData: String
    var updatedAt: Int64
    var deletedAt: Int64? = nil
    var iconType: Int = 0
    var iconValue: String? = nil
  }

  static let schema = [
    """
    CREATE TABLE IF NOT EXISTS "categories" ("id" TEXT NOT NULL, "name" TEXT NOT NULL, \
    "icon" TEXT NULL, "color_value" INTEGER NULL, "sort_order" INTEGER NOT NULL DEFAULT 0, \
    "parent_id" TEXT NULL REFERENCES categories (id), "created_at" INTEGER NOT NULL, \
    "updated_at" INTEGER NOT NULL, PRIMARY KEY ("id"));
    """,
    """
    CREATE TABLE IF NOT EXISTS "vault_items" ("id" TEXT NOT NULL, \
    "category_id" TEXT NULL REFERENCES categories (id), "type" INTEGER NOT NULL DEFAULT 0, \
    "title" TEXT NOT NULL, "subtitle" TEXT NULL, "is_favorite" INTEGER NOT NULL DEFAULT 0, \
    "encrypted_data" TEXT NOT NULL, "created_at" INTEGER NOT NULL, \
    "updated_at" INTEGER NOT NULL, "last_used_at" INTEGER NULL, \
    "use_count" INTEGER NOT NULL DEFAULT 0, "sort_order" INTEGER NOT NULL DEFAULT 0, \
    "deleted_at" INTEGER NULL, "icon_type" INTEGER NOT NULL DEFAULT 0, \
    "icon_value" TEXT NULL, PRIMARY KEY ("id"));
    """,
    """
    CREATE TABLE IF NOT EXISTS "app_settings" ("key" TEXT NOT NULL, "value" TEXT NOT NULL, \
    PRIMARY KEY ("key"));
    """,
    "PRAGMA user_version = 3;",
  ]

  /// 以读写方式打开并设好密钥。调用方负责 `sqlite3_close_v2`。
  static func open(_ url: URL, keyHex: String) throws -> OpaquePointer {
    var db: OpaquePointer?
    guard
      sqlite3_open_v2(url.path, &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil)
        == SQLITE_OK, let handle = db
    else {
      sqlite3_close_v2(db)
      throw TestDatabaseError(code: -1)
    }
    for sql in [
      "PRAGMA key = \"x'\(keyHex)'\";",
      "PRAGMA cipher_page_size = 4096;",
      "PRAGMA kdf_iter = 256000;",
      "PRAGMA cipher_hmac_algorithm = HMAC_SHA512;",
      "PRAGMA cipher_kdf_algorithm = PBKDF2_HMAC_SHA512;",
    ] {
      try exec(handle, sql)
    }
    return handle
  }

  static func create(at url: URL, keyHex: String, items: [Item]) throws {
    let db = try open(url, keyHex: keyHex)
    defer { sqlite3_close_v2(db) }
    for sql in schema { try exec(db, sql) }
    for item in items {
      var statement: OpaquePointer?
      defer { sqlite3_finalize(statement) }
      let sql = """
        INSERT INTO vault_items (id, type, title, subtitle, encrypted_data, created_at, \
        updated_at, deleted_at, icon_type, icon_value) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """
      guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else {
        throw TestDatabaseError(code: sqlite3_errcode(db))
      }
      let transient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
      sqlite3_bind_text(statement, 1, item.id, -1, transient)
      sqlite3_bind_int64(statement, 2, Int64(item.type))
      sqlite3_bind_text(statement, 3, item.title, -1, transient)
      if let subtitle = item.subtitle {
        sqlite3_bind_text(statement, 4, subtitle, -1, transient)
      } else {
        sqlite3_bind_null(statement, 4)
      }
      sqlite3_bind_text(statement, 5, item.encryptedData, -1, transient)
      sqlite3_bind_int64(statement, 6, item.updatedAt)
      sqlite3_bind_int64(statement, 7, item.updatedAt)
      if let deletedAt = item.deletedAt {
        sqlite3_bind_int64(statement, 8, deletedAt)
      } else {
        sqlite3_bind_null(statement, 8)
      }
      sqlite3_bind_int64(statement, 9, Int64(item.iconType))
      if let iconValue = item.iconValue {
        sqlite3_bind_text(statement, 10, iconValue, -1, transient)
      } else {
        sqlite3_bind_null(statement, 10)
      }
      guard sqlite3_step(statement) == SQLITE_DONE else {
        throw TestDatabaseError(code: sqlite3_errcode(db))
      }
    }
  }

  static func exec(_ db: OpaquePointer, _ sql: String) throws {
    let code = sqlite3_exec(db, sql, nil, nil, nil)
    guard code == SQLITE_OK else { throw TestDatabaseError(code: code) }
  }
}

struct TestDatabaseError: Error, Equatable {
  let code: Int32
}

extension CryptoVectors {
  /// 用向量里的两把密钥造一个已解锁的密码库。
  func unlockedVault(
    at url: URL, method: UnlockMethod = .password, dbKeyHex: String? = nil
  ) throws -> UnlockedVault {
    let db = try XCTUnwrap(BiometricKeyStore.decodeHex(dbKeyHex ?? self.dbKeyHex))
    let field = try XCTUnwrap(BiometricKeyStore.decodeHex(fieldKeyHex))
    return UnlockedVault(
      databaseURL: url, keys: VaultKeys(dbKey: SecretBytes(db), fieldKey: SecretBytes(field)),
      method: method)
  }

  /// 按主 App 的格式加密一条登录 JSON。
  func encryptLogin(_ object: [String: Any]) throws -> String {
    let data = try JSONSerialization.data(withJSONObject: object)
    return try FieldCipherTestHelper.encrypt(String(decoding: data, as: UTF8.self), keyHex: fieldKeyHex)
  }
}

/// 把界面放进真窗口里布局、截图，结果作为附件存进结果包。
final class ScreenHost {
  private(set) var window: UIWindow?

  func show(
    _ root: UIViewController, style: UIUserInterfaceStyle = .light,
    size: UIContentSizeCategory = .large
  ) throws {
    let scene = try XCTUnwrap(
      UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
    let window = UIWindow(windowScene: scene)
    window.frame = CGRect(x: 0, y: 0, width: 393, height: 852)
    window.overrideUserInterfaceStyle = style
    if #available(iOS 17.0, *) {
      window.traitOverrides.preferredContentSizeCategory = size
    }
    window.rootViewController = root
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    self.window = window
    spin(0.3)
  }

  func screenshot(_ name: String, in testCase: XCTestCase) {
    guard let window = window else { return }
    window.layoutIfNeeded()
    let image = UIGraphicsImageRenderer(bounds: window.bounds).image { _ in
      window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
    }
    let attachment = XCTAttachment(image: image)
    attachment.name = name
    attachment.lifetime = .keepAlways
    testCase.add(attachment)
  }

  func tearDown() {
    window?.isHidden = true
    window = nil
  }
}

/// 让主线程跑一会儿，处理 Task 和动画。
func spin(_ seconds: TimeInterval) {
  RunLoop.main.run(until: Date().addingTimeInterval(seconds))
}

/// 等到条件成立或超时。
@discardableResult
func spinUntil(timeout: TimeInterval = 5, _ condition: () -> Bool) -> Bool {
  let deadline = Date().addingTimeInterval(timeout)
  while !condition() {
    if Date() > deadline { return false }
    RunLoop.main.run(until: Date().addingTimeInterval(0.02))
  }
  return true
}

func allSubviews<T: UIView>(of type: T.Type, in view: UIView) -> [T] {
  view.subviews.flatMap { (($0 as? T).map { [$0] } ?? []) + allSubviews(of: type, in: $0) }
}
