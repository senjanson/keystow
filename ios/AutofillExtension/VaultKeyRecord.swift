import Foundation

/// 为什么现在不能在扩展里解锁，要用户先打开主 App。
enum VaultKeyRecordError: Error, Equatable {
  /// 没有 `vault.db.change`：还没建库，或者老库升级后还没打开过主 App。
  case missing
  /// 文件在，但读不出来。
  case unreadable
  /// 内容不是预期的 JSON，或者 salt、验证块不是合法的 base64。
  case malformed
  /// 主 App 修改主密码还没走到提交点，salt 和验证块可能和数据库对不上。
  case pending
}

/// 密钥记录 `vault.db.change`：`{"pending": bool, "salt": base64, "verify": base64}`。
///
/// 由主 App 写（session_manager.dart 的 `_encodeChangeRecord`），扩展只读不写。
struct VaultKeyRecord: Equatable {
  /// PBKDF2 的 salt（已解码）。
  let salt: Data
  /// 验证块：用 fieldKey 加密的 `vault_ok`，base64。
  let verify: String

  static func load(from url: URL) throws -> VaultKeyRecord {
    let data: Data
    do {
      data = try Data(contentsOf: url)
    } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
      throw VaultKeyRecordError.missing
    } catch let error as NSError
      where error.domain == NSPOSIXErrorDomain && error.code == Int(ENOENT)
    {
      throw VaultKeyRecordError.missing
    } catch {
      throw VaultKeyRecordError.unreadable
    }
    return try parse(data)
  }

  static func parse(_ data: Data) throws -> VaultKeyRecord {
    guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
      let saltBase64 = object["salt"] as? String,
      let verify = object["verify"] as? String
    else {
      throw VaultKeyRecordError.malformed
    }
    // 主 App 只认字面量 true（`record['pending'] == true`），没有这个字段就是已确定
    if StrictJSON.isTrue(object["pending"]) {
      throw VaultKeyRecordError.pending
    }
    guard let salt = Data(base64Encoded: saltBase64), !salt.isEmpty,
      let verifyBytes = Data(base64Encoded: verify),
      verifyBytes.count >= FieldCipher.nonceLength + FieldCipher.tagLength
    else {
      throw VaultKeyRecordError.malformed
    }
    return VaultKeyRecord(salt: salt, verify: verify)
  }
}
