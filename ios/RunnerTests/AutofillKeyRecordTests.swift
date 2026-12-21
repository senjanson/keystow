import XCTest

/// 密钥记录 `vault.db.change`：缺失、损坏、pending 时都不能解锁。
final class AutofillKeyRecordTests: AutofillTestCase {
  private let salt = "AAECAwQFBgcICQoLDA0ODw=="
  private var verify: String { Data(count: 36).base64EncodedString() }

  func testLoadsRecordWrittenByMainApp() throws {
    // 和 session_manager.dart `_encodeChangeRecord` 写出的格式一样
    try write(#"{"pending":false,"salt":"\#(salt)","verify":"\#(verify)"}"#, to: files.keyRecord)
    let record = try VaultKeyRecord.load(from: files.keyRecord)
    XCTAssertEqual(record.salt, Data(base64Encoded: salt))
    XCTAssertEqual(record.verify, verify)
  }

  func testMissingFile() {
    XCTAssertThrowsError(try VaultKeyRecord.load(from: files.keyRecord)) {
      XCTAssertEqual($0 as? VaultKeyRecordError, .missing)
    }
  }

  func testPending() throws {
    try writeKeyRecord(salt: salt, verify: verify, pending: true)
    XCTAssertThrowsError(try VaultKeyRecord.load(from: files.keyRecord)) {
      XCTAssertEqual($0 as? VaultKeyRecordError, .pending)
    }
  }

  func testOnlyLiteralTrueIsPending() throws {
    // 主 App 判断的是 `record['pending'] == true`：没有这个字段、或者不是 bool 都算已确定
    for pending in ["", #""pending":1,"#, #""pending":"true","#, #""pending":null,"#] {
      try write(#"{\#(pending)"salt":"\#(salt)","verify":"\#(verify)"}"#, to: files.keyRecord)
      XCTAssertNoThrow(try VaultKeyRecord.load(from: files.keyRecord), pending)
    }
  }

  func testMalformedContents() throws {
    let cases = [
      "",
      "not json",
      "[]",
      "42",
      #"{"pending":false}"#,
      #"{"pending":false,"salt":"\#(salt)"}"#,
      #"{"pending":false,"verify":"\#(verify)"}"#,
      #"{"pending":false,"salt":123,"verify":"\#(verify)"}"#,
      #"{"pending":false,"salt":"\#(salt)","verify":null}"#,
      #"{"pending":false,"salt":"***","verify":"\#(verify)"}"#,
      #"{"pending":false,"salt":"","verify":"\#(verify)"}"#,
      #"{"pending":false,"salt":"\#(salt)","verify":"***"}"#,
      // 太短，放不下 nonce 和 tag
      #"{"pending":false,"salt":"\#(salt)","verify":"AAAA"}"#,
    ]
    for contents in cases {
      try write(contents, to: files.keyRecord)
      XCTAssertThrowsError(try VaultKeyRecord.load(from: files.keyRecord), contents) {
        XCTAssertEqual($0 as? VaultKeyRecordError, .malformed, contents)
      }
    }
  }

  func testUnreadable() throws {
    // 同名目录：文件存在但读不出来
    try FileManager.default.createDirectory(at: files.keyRecord, withIntermediateDirectories: true)
    XCTAssertThrowsError(try VaultKeyRecord.load(from: files.keyRecord)) {
      XCTAssertEqual($0 as? VaultKeyRecordError, .unreadable)
    }
  }

  func testFilePaths() {
    XCTAssertEqual(files.database.lastPathComponent, "vault.db")
    XCTAssertEqual(files.keyRecord.lastPathComponent, "vault.db.change")
    XCTAssertEqual(files.unlockThrottle.lastPathComponent, "vault.db.throttle")
    XCTAssertEqual(files.keyRecord.deletingLastPathComponent().path, directory.path)
  }
}
