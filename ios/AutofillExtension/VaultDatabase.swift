import Foundation
import SQLCipher

/// 读库失败的原因，界面据此决定提示和下一步。
enum VaultReadError: Error, Equatable {
  /// 没有 `vault.db`：还没建库。
  case databaseMissing
  /// 密钥打不开库（SQLITE_NOTADB）。面容解锁时说明钥匙串里的 dbKey 过期了。
  case wrongKey
  /// 主 App 正在写，等了一会儿还是锁着。可以重试。
  case busy
  /// 库需要主 App 先处理一下才能读（比如留着要回滚的日志，只读连接回滚不了）。
  case needsMainApp
  /// 库文件坏了。
  case damaged
  /// 链接到的不是 SQLCipher。
  case cipherUnavailable
  /// 其他 SQLite 错误（扩展结果码）。
  case failed(Int32)
}

/// 这次要填什么：账号密码，还是一次性验证码。
enum CredentialKind {
  case password
  case oneTimeCode
}

/// 一条可以填的登录条目。列表阶段只留标题、用户名、网址；密码还在密文里，选中时才解密。
struct LoginEntry: Equatable {
  let id: String
  let title: String
  let username: String
  let urls: [String]
  /// 毫秒时间戳，列表按它倒序。
  let updatedAt: Int64
  /// 原样留着的加密 JSON，选中时用 `UnlockedVault.credential(for:)` 解出密码。
  let encryptedData: String
  /// 填验证码时才有：列表上要实时显示验证码。
  var totp: TotpConfig? = nil
  /// 内置品牌图标名，没有就是 nil。只用来选钥匙的颜色。
  var brandKey: String? = nil
}

/// 选中后交给系统的用户名和密码。
struct LoginCredential: Equatable {
  let username: String
  let password: String
}

/// 只读打开 SQLCipher 密码库，读出登录条目后马上关库。
///
/// 和主 App（app_database.dart 的 `openEncryptedDatabase`）一致：`PRAGMA key = "x'<hex>'"`
/// 原始密钥，再设 `cipher_page_size`、`kdf_iter`、`cipher_hmac_algorithm`、`cipher_kdf_algorithm`。
/// 查询范围和 Android 的 `DbHelper` 一致：登录类、不在废纸篓、加密数据不为空。
///
/// 扩展不写库：连接是 `SQLITE_OPEN_READONLY` 加 `PRAGMA query_only`，`use_count`、
/// `last_used_at` 都不更新。读完就关，列表显示期间不留连接和文件锁（App Group 容器里的
/// 文件锁被挂起时还拿着，系统会以 0xdead10cc 杀掉进程）。
enum VaultDatabase {
  /// 主 App 正在写时最多等这么久，超时报 `.busy`。
  static var busyTimeoutMilliseconds: Int32 = 1500

  static let loginQuery = """
    SELECT id, title, subtitle, encrypted_data, updated_at, icon_type, icon_value \
    FROM vault_items \
    WHERE type = 0 AND deleted_at IS NULL AND encrypted_data != '' \
    ORDER BY updated_at DESC
    """

  /// 读出所有能填的登录条目（已按 `updated_at` 倒序）。解不开的跳过；填密码时跳过没有密码的，
  /// 填验证码时跳过没有验证码密钥或密钥不合法的（没有密码的照样列出）。
  static func readLogins(from vault: UnlockedVault, kind: CredentialKind = .password) throws
    -> [LoginEntry]
  {
    let rows = try readRows(from: vault)
    return rows.compactMap { row in parse(row, vault: vault, kind: kind) }
  }

  struct Row {
    let id: String
    let title: String
    let subtitle: String?
    let encryptedData: String
    let updatedAt: Int64
    let brandKey: String?
  }

  /// `icon_type` 是这个值时，`icon_value` 是内置品牌图标名（vault_item_model.dart 的
  /// `VaultIconType.preset`）；其他类型里是自定义图片的文件名，用不上。
  private static let presetIconType: Int64 = 1

  /// 主 App 的自动锁定设置（秒，取值约定见 lock_timeout.dart）。读不到返回 nil。
  static func readLockTimeout(from vault: UnlockedVault) -> Int64? {
    try? withDatabase(of: vault) { db in
      var statement: OpaquePointer?
      defer { sqlite3_finalize(statement) }
      let sql = "SELECT value FROM app_settings WHERE key = 'lockTimeout'"
      guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK,
        sqlite3_step(statement) == SQLITE_ROW
      else {
        return nil
      }
      return text(statement, 0).flatMap { Int64($0) }
    }
  }

  static func readRows(from vault: UnlockedVault) throws -> [Row] {
    try withDatabase(of: vault, readRows)
  }

  /// 只读打开库，用完就关。
  private static func withDatabase<T>(
    of vault: UnlockedVault, _ body: (OpaquePointer) throws -> T
  ) throws -> T {
    let path = vault.databaseURL.path
    guard FileManager.default.fileExists(atPath: path) else {
      throw VaultReadError.databaseMissing
    }

    var db: OpaquePointer?
    let openCode = sqlite3_open_v2(path, &db, SQLITE_OPEN_READONLY, nil)
    // 打开失败时 db 也可能非空，一样要关
    defer { sqlite3_close_v2(db) }
    guard openCode == SQLITE_OK, let db = db else {
      throw error(for: db.map { sqlite3_extended_errcode($0) } ?? openCode)
    }
    sqlite3_extended_result_codes(db, 1)
    sqlite3_busy_timeout(db, busyTimeoutMilliseconds)

    guard cipherVersion(db) != nil else { throw VaultReadError.cipherUnavailable }

    let keyCode = try vault.withKeyPragma { sqlite3_exec(db, $0, nil, nil, nil) }
    guard keyCode == SQLITE_OK else { throw error(for: sqlite3_extended_errcode(db)) }
    for pragma in [
      "PRAGMA cipher_page_size = 4096;",
      "PRAGMA kdf_iter = 256000;",
      "PRAGMA cipher_hmac_algorithm = HMAC_SHA512;",
      "PRAGMA cipher_kdf_algorithm = PBKDF2_HMAC_SHA512;",
      "PRAGMA query_only = ON;",
    ] {
      guard sqlite3_exec(db, pragma, nil, nil, nil) == SQLITE_OK else {
        throw error(for: sqlite3_extended_errcode(db))
      }
    }

    return try body(db)
  }

  private static func readRows(_ db: OpaquePointer) throws -> [Row] {
    var statement: OpaquePointer?
    defer { sqlite3_finalize(statement) }
    // 密钥不对时在这里第一次读页，报 SQLITE_NOTADB
    guard sqlite3_prepare_v2(db, loginQuery, -1, &statement, nil) == SQLITE_OK else {
      throw error(for: sqlite3_extended_errcode(db))
    }

    var rows: [Row] = []
    while true {
      let code = sqlite3_step(statement)
      if code == SQLITE_DONE { break }
      guard code == SQLITE_ROW else { throw error(for: sqlite3_extended_errcode(db)) }
      guard let id = text(statement, 0), let encrypted = text(statement, 3) else { continue }
      rows.append(
        Row(
          id: id, title: text(statement, 1) ?? "", subtitle: text(statement, 2),
          encryptedData: encrypted, updatedAt: sqlite3_column_int64(statement, 4),
          brandKey: sqlite3_column_int64(statement, 5) == presetIconType
            ? text(statement, 6) : nil))
    }
    return rows
  }

  /// 照 Android 的 `parseRow`：解密 JSON，没有要填的内容的不要；用户名取 JSON 里的
  /// `username`，没有时用明文摘要 `subtitle`；网址取 `urls` 里非空的字符串。
  static func parse(_ row: Row, vault: UnlockedVault, kind: CredentialKind) -> LoginEntry? {
    guard let json = try? decryptJSON(row.encryptedData, vault: vault) else { return nil }
    var totp: TotpConfig?
    switch kind {
    case .password:
      guard let password = json["password"] as? String,
        !password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
      else {
        return nil
      }
    case .oneTimeCode:
      totp = (json["totp"] as? String).flatMap { TotpConfig($0) }
      if totp == nil { return nil }
    }
    let urls = (json["urls"] as? [Any] ?? []).compactMap { $0 as? String }
      .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    return LoginEntry(
      id: row.id, title: row.title,
      username: json["username"] as? String ?? row.subtitle ?? "",
      urls: urls, updatedAt: row.updatedAt, encryptedData: row.encryptedData,
      totp: totp, brandKey: row.brandKey)
  }

  static func decryptJSON(_ encrypted: String, vault: UnlockedVault) throws -> [String: Any] {
    let plain = try vault.decryptField(encrypted)
    guard let object = try JSONSerialization.jsonObject(with: Data(plain.utf8)) as? [String: Any]
    else {
      throw VaultReadError.damaged
    }
    return object
  }

  static func error(for extendedCode: Int32) -> VaultReadError {
    switch extendedCode & 0xff {
    case SQLITE_NOTADB: return .wrongKey
    case SQLITE_BUSY, SQLITE_LOCKED: return .busy
    // 只读连接遇到要回滚的日志（主 App 写到一半被杀）回滚不了，要主 App 打开一次
    case SQLITE_READONLY, SQLITE_CANTOPEN, SQLITE_PERM, SQLITE_AUTH: return .needsMainApp
    case SQLITE_CORRUPT: return .damaged
    default: return .failed(extendedCode)
    }
  }

  private static func text(_ statement: OpaquePointer?, _ column: Int32) -> String? {
    guard let pointer = sqlite3_column_text(statement, column) else { return nil }
    return String(cString: pointer)
  }

  private static func cipherVersion(_ db: OpaquePointer) -> String? {
    var statement: OpaquePointer?
    defer { sqlite3_finalize(statement) }
    guard sqlite3_prepare_v2(db, "PRAGMA cipher_version;", -1, &statement, nil) == SQLITE_OK,
      sqlite3_step(statement) == SQLITE_ROW,
      let text = sqlite3_column_text(statement, 0)
    else {
      return nil
    }
    return String(cString: text)
  }
}

extension UnlockedVault {
  /// 选中后才解密取出用户名和密码。解不开或没有密码时抛错，界面提示后留在列表。
  func credential(for entry: LoginEntry) throws -> LoginCredential {
    let json = try VaultDatabase.decryptJSON(entry.encryptedData, vault: self)
    guard let password = json["password"] as? String,
      !password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    else {
      throw VaultReadError.damaged
    }
    return LoginCredential(
      username: json["username"] as? String ?? entry.username, password: password)
  }

  /// 条目当前的验证码；没有或密钥不合法时返回 nil。
  func currentOneTimeCode(for entry: LoginEntry) -> String? {
    guard let json = try? VaultDatabase.decryptJSON(entry.encryptedData, vault: self),
      let totp = (json["totp"] as? String).flatMap({ TotpConfig($0) })
    else {
      return nil
    }
    return totp.code(atMilliseconds: Date.nowMilliseconds)
  }
}
