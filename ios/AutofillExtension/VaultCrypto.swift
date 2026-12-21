import CommonCrypto
import CryptoKit
import Foundation

/// 用完要清零的字节，比如密钥。
///
/// 只能清掉自己持有的这一份：交给 CryptoKit 的 `SymmetricKey` 会复制一份，
/// 由 CryptoKit 在释放时清零；转成 `String` 的副本（比如 hex）清不掉，尽量少转。
final class SecretBytes: ContiguousBytes {
  private var storage: [UInt8]

  init(_ bytes: [UInt8]) {
    storage = bytes
  }

  /// 复制 [data] 的内容。调用方手里的 `Data` 不会被清零。
  convenience init<D: ContiguousBytes>(copying data: D) {
    self.init(data.withUnsafeBytes { Array($0) })
  }

  deinit {
    wipe()
  }

  var count: Int { storage.count }

  /// 清零后所有字节都是 0。全零的密钥不会是派生出来的，可以当作“已清零”。
  var isWiped: Bool { storage.allSatisfy { $0 == 0 } }

  func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
    try storage.withUnsafeBytes(body)
  }

  func wipe() {
    storage.withUnsafeMutableBytes { buffer in
      guard let base = buffer.baseAddress, buffer.count > 0 else { return }
      // memset_s 不会被编译器优化掉
      _ = memset_s(base, buffer.count, 0, buffer.count)
    }
  }

  /// 小写 hex，SQLCipher 的 `PRAGMA key = "x'…'"` 用这种格式。返回的字符串清不掉。
  func hexString() -> String {
    storage.map { String(format: "%02x", $0) }.joined()
  }
}

/// 主密码派生出的两把密钥，对应 key_derivation.dart 的 `DerivedKeys`。
final class VaultKeys {
  /// SQLCipher 数据库密钥，32 字节。
  let dbKey: SecretBytes
  /// 字段加密（AES-256-GCM）密钥，32 字节。
  let fieldKey: SecretBytes

  init(dbKey: SecretBytes, fieldKey: SecretBytes) {
    self.dbKey = dbKey
    self.fieldKey = fieldKey
  }

  func wipe() {
    dbKey.wipe()
    fieldKey.wipe()
  }
}

enum VaultKeyDerivationError: Error {
  case pbkdf2Failed(Int32)
}

/// 和 key_derivation.dart 的 `KeyDerivationService.deriveKeys` 完全一致：
/// 主密码 UTF-8 → PBKDF2-HMAC-SHA256（60 万次，salt 是 base64 解码后的字节）→ 32 字节
/// master key → HKDF-SHA256（不传 salt，info 分别是 `db`、`field`）→ 各 32 字节。
enum VaultKeyDerivation {
  static let iterations: UInt32 = 600_000
  static let keyLength = 32

  /// 要跑一两秒，不要在主线程调。
  static func deriveKeys(password: String, salt: Data) throws -> VaultKeys {
    let master = try pbkdf2(password: password, salt: salt)
    defer { master.wipe() }

    let masterKey = SymmetricKey(data: master)
    return VaultKeys(
      dbKey: hkdf(masterKey, info: "db"),
      fieldKey: hkdf(masterKey, info: "field"))
  }

  private static func pbkdf2(password: String, salt: Data) throws -> SecretBytes {
    // 密码转成字节后用完清零；String 本身清不掉
    let passwordBytes = SecretBytes(Array(password.utf8))
    defer { passwordBytes.wipe() }
    let derived = SecretBytes([UInt8](repeating: 0, count: keyLength))

    var status: Int32 = 0
    passwordBytes.withUnsafeBytes { passwordBuffer in
      salt.withUnsafeBytes { saltBuffer in
        derived.withMutableBytes { output in
          // 空密码时 baseAddress 是 nil，CommonCrypto 只看长度，给个空串指针即可
          let passwordPointer =
            passwordBuffer.baseAddress?.assumingMemoryBound(to: Int8.self) ?? emptyCString
          status = CCKeyDerivationPBKDF(
            CCPBKDFAlgorithm(kCCPBKDF2),
            passwordPointer, passwordBuffer.count,
            saltBuffer.baseAddress?.assumingMemoryBound(to: UInt8.self), saltBuffer.count,
            CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256),
            iterations,
            output.baseAddress?.assumingMemoryBound(to: UInt8.self), output.count)
        }
      }
    }
    guard status == kCCSuccess else {
      derived.wipe()
      throw VaultKeyDerivationError.pbkdf2Failed(status)
    }
    return derived
  }

  private static func hkdf(_ master: SymmetricKey, info: String) -> SecretBytes {
    let key = HKDF<SHA256>.deriveKey(
      inputKeyMaterial: master, info: Data(info.utf8), outputByteCount: keyLength)
    return key.withUnsafeBytes { SecretBytes(Array($0)) }
  }

  private static let emptyCString: UnsafePointer<Int8> = {
    let pointer = UnsafeMutablePointer<Int8>.allocate(capacity: 1)
    pointer.initialize(to: 0)
    return UnsafePointer(pointer)
  }()
}

extension SecretBytes {
  /// 原地写入，比如派生的输出。不要先拼好 `[UInt8]` 再传给 `init`：那个数组还活着时
  /// `wipe()` 会触发写时复制，清掉的是副本。
  func withMutableBytes<R>(_ body: (UnsafeMutableRawBufferPointer) throws -> R)
    rethrows -> R
  {
    try storage.withUnsafeMutableBytes(body)
  }
}

enum FieldCipherError: Error, Equatable {
  /// 不是 base64，或者短得放不下 nonce 和 MAC。
  case malformed
  /// 密钥不对或数据被改过（GCM 校验失败）。
  case authenticationFailed
  /// 解出来的不是 UTF-8 文本。
  case notUTF8
  /// 密钥已经清零（锁定了）。
  case keyWiped
}

/// 和 field_encryptor.dart 的 `FieldEncryptor.decrypt` 一致：
/// 输入是 base64(nonce[12] + ciphertext + tag[16])，AES-256-GCM，明文是 UTF-8。
enum FieldCipher {
  static let nonceLength = 12
  static let tagLength = 16

  static func decrypt(_ encryptedBase64: String, key: SecretBytes) throws -> String {
    if key.isWiped { throw FieldCipherError.keyWiped }
    guard let combined = Data(base64Encoded: encryptedBase64),
      combined.count >= nonceLength + tagLength
    else {
      throw FieldCipherError.malformed
    }

    let plain: Data
    do {
      let box = try AES.GCM.SealedBox(combined: combined)
      plain = try AES.GCM.open(box, using: SymmetricKey(data: key))
    } catch CryptoKitError.authenticationFailure {
      throw FieldCipherError.authenticationFailed
    } catch {
      throw FieldCipherError.malformed
    }
    guard let text = String(data: plain, encoding: .utf8) else {
      throw FieldCipherError.notUTF8
    }
    return text
  }
}
