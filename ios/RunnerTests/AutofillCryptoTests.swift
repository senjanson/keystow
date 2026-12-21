import CryptoKit
import XCTest

/// 扩展的派生和字段解密要和 Dart 算出来的一模一样。
final class AutofillCryptoTests: AutofillTestCase {
  func testDerivedKeysMatchDartVectors() throws {
    let vectors = try CryptoVectors.load()
    let keys = try VaultKeyDerivation.deriveKeys(password: vectors.password, salt: vectors.salt)
    XCTAssertEqual(keys.dbKey.count, 32)
    XCTAssertEqual(keys.fieldKey.count, 32)
    XCTAssertEqual(keys.dbKey.hexString(), vectors.dbKeyHex)
    XCTAssertEqual(keys.fieldKey.hexString(), vectors.fieldKeyHex)
  }

  func testVerifyBlockAndLoginDecrypt() throws {
    let vectors = try CryptoVectors.load()
    let keys = try VaultKeyDerivation.deriveKeys(password: vectors.password, salt: vectors.salt)
    XCTAssertEqual(vectors.verifyPlaintext, VaultUnlocker.knownPlaintext)
    XCTAssertEqual(
      try FieldCipher.decrypt(vectors.verifyEncrypted, key: keys.fieldKey),
      vectors.verifyPlaintext)
    XCTAssertEqual(
      try FieldCipher.decrypt(vectors.loginEncrypted, key: keys.fieldKey),
      vectors.loginPlaintext)
  }

  func testWrongPasswordCannotDecrypt() throws {
    let vectors = try CryptoVectors.load()
    let keys = try VaultKeyDerivation.deriveKeys(
      password: vectors.password + "x", salt: vectors.salt)
    XCTAssertNotEqual(keys.fieldKey.hexString(), vectors.fieldKeyHex)
    XCTAssertThrowsError(try FieldCipher.decrypt(vectors.verifyEncrypted, key: keys.fieldKey)) {
      XCTAssertEqual($0 as? FieldCipherError, .authenticationFailed)
    }
    XCTAssertThrowsError(try FieldCipher.decrypt(vectors.loginEncrypted, key: keys.fieldKey)) {
      XCTAssertEqual($0 as? FieldCipherError, .authenticationFailed)
    }
  }

  func testDifferentSaltGivesDifferentKeys() throws {
    let vectors = try CryptoVectors.load()
    var salt = vectors.salt
    salt[0] ^= 1
    let keys = try VaultKeyDerivation.deriveKeys(password: vectors.password, salt: salt)
    XCTAssertNotEqual(keys.dbKey.hexString(), vectors.dbKeyHex)
  }

  func testTamperedCiphertextFailsAuthentication() throws {
    let vectors = try CryptoVectors.load()
    let key = SecretBytes(try XCTUnwrap(BiometricKeyStore.decodeHex(vectors.fieldKeyHex)))
    var bytes = try XCTUnwrap(Data(base64Encoded: vectors.loginEncrypted))
    bytes[20] ^= 0xff
    XCTAssertThrowsError(try FieldCipher.decrypt(bytes.base64EncodedString(), key: key)) {
      XCTAssertEqual($0 as? FieldCipherError, .authenticationFailed)
    }
  }

  func testMalformedInput() throws {
    let key = SecretBytes([UInt8](repeating: 7, count: 32))
    for input in ["not base64!", "", Data(count: 27).base64EncodedString()] {
      XCTAssertThrowsError(try FieldCipher.decrypt(input, key: key), input) {
        XCTAssertEqual($0 as? FieldCipherError, .malformed)
      }
    }
  }

  func testDecryptsWhatCryptoKitEncrypts() throws {
    // 和 Dart 的存储格式一致：nonce(12) + 密文 + tag(16)
    let keyBytes = [UInt8](repeating: 9, count: 32)
    let box = try AES.GCM.seal(Data("你好 🔑".utf8), using: SymmetricKey(data: keyBytes))
    let combined = try XCTUnwrap(box.combined)
    XCTAssertEqual(
      try FieldCipher.decrypt(combined.base64EncodedString(), key: SecretBytes(keyBytes)),
      "你好 🔑")
  }

  func testWipedKeyIsRejected() throws {
    let vectors = try CryptoVectors.load()
    let key = SecretBytes(try XCTUnwrap(BiometricKeyStore.decodeHex(vectors.fieldKeyHex)))
    key.wipe()
    XCTAssertTrue(key.isWiped)
    XCTAssertEqual(key.hexString(), String(repeating: "0", count: 64))
    XCTAssertThrowsError(try FieldCipher.decrypt(vectors.verifyEncrypted, key: key)) {
      XCTAssertEqual($0 as? FieldCipherError, .keyWiped)
    }
  }

  func testEmptyPasswordStillDerives() throws {
    let keys = try VaultKeyDerivation.deriveKeys(password: "", salt: Data(count: 16))
    XCTAssertEqual(keys.dbKey.count, 32)
    XCTAssertFalse(keys.dbKey.isWiped)
  }
}
