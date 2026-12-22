import XCTest

/// 扩展算出的验证码要和主 App 一模一样。向量由 test/core/crypto/totp_vectors_test.dart 生成。
final class AutofillTotpTests: XCTestCase {
  private struct Vectors: Decodable {
    struct Valid: Decodable {
      struct Code: Decodable {
        let timeMs: Int64
        let code: String
        let secondsLeft: Int64
      }
      let name: String
      let raw: String
      let algorithm: String
      let digits: Int
      let period: Int64
      let codes: [Code]
    }
    struct Invalid: Decodable {
      let name: String
      let raw: String
    }
    let valid: [Valid]
    let invalid: [Invalid]
  }

  private func loadVectors() throws -> Vectors {
    let url = try XCTUnwrap(
      Bundle(for: Self.self).url(forResource: "totp_vectors", withExtension: "json"),
      "totp_vectors.json 没有打进 RunnerTests")
    return try JSONDecoder().decode(Vectors.self, from: Data(contentsOf: url))
  }

  func testValidVectorsMatchDart() throws {
    let vectors = try loadVectors()
    XCTAssertFalse(vectors.valid.isEmpty)
    for vector in vectors.valid {
      guard let config = TotpConfig(vector.raw) else {
        XCTFail("应该能解析：\(vector.name)")
        continue
      }
      XCTAssertEqual(config.algorithm.rawValue, vector.algorithm, vector.name)
      XCTAssertEqual(config.digits, vector.digits, vector.name)
      XCTAssertEqual(config.period, vector.period, vector.name)
      XCTAssertFalse(vector.codes.isEmpty, vector.name)
      for expected in vector.codes {
        let context = "\(vector.name) @ \(expected.timeMs)"
        XCTAssertEqual(config.code(atMilliseconds: expected.timeMs), expected.code, context)
        XCTAssertEqual(
          config.secondsLeft(atMilliseconds: expected.timeMs), expected.secondsLeft, context)
      }
    }
  }

  func testInvalidVectorsGiveNoCode() throws {
    let vectors = try loadVectors()
    XCTAssertFalse(vectors.invalid.isEmpty)
    for vector in vectors.invalid {
      XCTAssertNil(TotpConfig(vector.raw), "不应该能解析：\(vector.name)")
    }
  }
}
