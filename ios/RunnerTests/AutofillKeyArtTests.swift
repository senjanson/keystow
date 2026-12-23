import XCTest

/// 扩展画出的钥匙要和主 App 一模一样。数据由 test/core/theme/keys/key_vectors_test.dart 生成。
final class AutofillKeyArtTests: XCTestCase {
  private struct Vectors: Decodable {
    struct Palette: Decodable {
      let name: String
      let ground: String
      let key: String
      let keyShade: String
      let ink: String
      let isDark: Bool
    }
    struct Key: Decodable {
      let id: String
      let bow: String
      let palette: String
      let random: [String: [UInt32]]
      let right: [Double]
      let left: [Double]
      let grid: [String]
    }
    let palettes: [Palette]
    let brands: [String: String]
    let keys: [Key]
  }

  /// 和 Dart 测试里的 `_rows` 一致
  private let rows = [52.5, 65.0, 133.0, 150.5, 166.0, 182.5]

  private func loadVectors() throws -> Vectors {
    let url = try XCTUnwrap(
      Bundle(for: Self.self).url(forResource: "key_vectors", withExtension: "json"),
      "key_vectors.json 没有打进 RunnerTests")
    return try JSONDecoder().decode(Vectors.self, from: Data(contentsOf: url))
  }

  func testRandomBowAndPaletteMatchDart() throws {
    let vectors = try loadVectors()
    XCTAssertGreaterThanOrEqual(vectors.keys.count, 30)
    for key in vectors.keys {
      XCTAssertEqual(KeyShape.bow(forId: key.id).rawValue, key.bow, key.id)
      XCTAssertEqual(KeyPalette.forId(key.id).name, key.palette, key.id)
      XCTAssertEqual(key.random.count, 3, key.id)
      for (seed, values) in key.random {
        var random = KeyRandom(seed)
        for value in values {
          XCTAssertEqual(random.next() * 4_294_967_296, CGFloat(value), "种子 \(seed)")
        }
      }
    }
  }

  func testGeometryMatchesDart() throws {
    for key in try loadVectors().keys {
      let shape = KeyShape(id: key.id)
      for (i, y) in rows.enumerated() {
        XCTAssertEqual(
          edge(shape, y: y, direction: 1), key.right[i], accuracy: 0.05, "\(key.id) 右 \(y)")
        XCTAssertEqual(
          edge(shape, y: y, direction: -1), key.left[i], accuracy: 0.05, "\(key.id) 左 \(y)")
      }
      let grid = key.grid.enumerated().map { row, line in
        String(
          line.enumerated().map { column, expected -> Character in
            // “?”太靠近边缘，两边的曲线近似误差可能不同，不比
            if expected == "?" { return "?" }
            let point = CGPoint(x: -51.7 + 8 * Double(column), y: -55.7 + 8 * Double(row))
            return shape.contains(point) ? "#" : "."
          })
      }
      XCTAssertEqual(grid, key.grid, "\(key.id) \(key.bow)")
    }
  }

  func testPalettesAndBrandsMatchDart() throws {
    let vectors = try loadVectors()
    XCTAssertEqual(KeyPalette.all.map(\.name), vectors.palettes.map(\.name))
    for (palette, expected) in zip(KeyPalette.all, vectors.palettes) {
      XCTAssertEqual(hex(palette.ground), expected.ground, expected.name)
      XCTAssertEqual(hex(palette.key), expected.key, expected.name)
      XCTAssertEqual(hex(palette.keyShade), expected.keyShade, expected.name)
      XCTAssertEqual(hex(palette.ink), expected.ink, expected.name)
      XCTAssertEqual(palette.isDark, expected.isDark, expected.name)
    }
    XCTAssertEqual(KeyPalette.brands.mapValues(\.name), vectors.brands)
    XCTAssertEqual(
      KeyPalette.of(itemId: "item-1", brandKey: "没有这个图标"), KeyPalette.forId("item-1"))
  }

  /// 从中线往左或往右走，走到哪里出了钥匙。二分。
  private func edge(_ shape: KeyShape, y: Double, direction: Double) -> Double {
    var inside = 0.0
    var outside = 60.0
    while outside - inside > 0.001 {
      let middle = (inside + outside) / 2
      if shape.contains(CGPoint(x: middle * direction, y: y)) {
        inside = middle
      } else {
        outside = middle
      }
    }
    return inside * direction
  }

  private func hex(_ rgb: UInt32) -> String { String(format: "%06X", rgb) }
}
