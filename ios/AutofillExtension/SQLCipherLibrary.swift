import Foundation
import SQLCipher

/// 确认当前链接到的 SQLite 是 SQLCipher。
///
/// 系统自带的 libsqlite3 有同名函数，会静默忽略 `PRAGMA key`。主 App 踩过这个坑
/// （见 app_database.dart 的 useSqlCipher），扩展打开密码库之前必须先检查。
enum SQLCipherLibrary {
  /// SQLCipher 的版本，比如 "4.10.0 community"；链接到的不是 SQLCipher 时返回 nil。
  static func cipherVersion() -> String? {
    var db: OpaquePointer?
    defer { sqlite3_close(db) }
    guard sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE, nil) == SQLITE_OK else {
      return nil
    }

    var statement: OpaquePointer?
    defer { sqlite3_finalize(statement) }
    guard
      sqlite3_prepare_v2(db, "PRAGMA cipher_version;", -1, &statement, nil) == SQLITE_OK,
      sqlite3_step(statement) == SQLITE_ROW,
      let text = sqlite3_column_text(statement, 0)
    else {
      return nil
    }
    return String(cString: text)
  }
}
