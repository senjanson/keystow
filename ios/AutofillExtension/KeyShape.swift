import CoreGraphics
import Foundation

/// 钥匙柄的 10 种形状，和 key_shape.dart 的 `KeyBow` 一一对应。
/// 顺序参与“编号 → 形状”的计算，不能改，只能两边一起在末尾追加。
enum KeyBow: String, CaseIterable {
  case ring, clover, flower, square, heart, arch, quad, drop, doubleRing, hex
}

/// 一把钥匙的几何，照搬 key_shape.dart：柄心在 (0,0)，竖直朝下（y 轴向下），
/// 整体约 x -48..48、y -52..196。同一个条目在主 App 和扩展里必须是同一把。
///
/// 形状只能由条目编号这类**不含秘密**的值决定。绝不能传入密码、用户名、标题等内容，
/// 否则等于把它们的特征画在屏幕上。
struct KeyShape {
  let bow: KeyBow

  /// 实心部分，洞还没挖。每一块都按同一个方向画，用非零环绕填充就是它们的并集
  /// （`CGPath.union` 要 iOS 16，扩展支持到 15.5）。
  let solids: CGPath

  /// 柄上的洞，互不重叠。
  let holes: CGPath

  /// 编号对应的钥匙。
  init(id: String) {
    self.init(bow: Self.bow(forId: id), seed: id)
  }

  static func bow(forId id: String) -> KeyBow {
    var random = KeyRandom("bow" + id)
    return KeyBow.allCases[Int(random.next() * 10)]
  }

  init(bow: KeyBow, seed: String, length: CGFloat = 196) {
    self.bow = bow
    let solids = CGMutablePath()
    let holes = CGMutablePath()
    bow.add(solids: solids, holes: holes)

    // 花瓣拼成的柄底部中间是凹的，杆要往上伸一截才接得住
    let top: CGFloat
    switch bow {
    case .clover, .quad: top = 18
    case .doubleRing: top = 6
    default: top = 40
    }
    // 取随机数的次数和先后必须和 Dart 一致
    var random = KeyRandom(seed)
    solids.addKeyRect(-8, top, 16, length - top, 5)
    solids.addKeyRect(-15, 48, 30, 9, 3)
    if random.next() > 0.4 { solids.addKeyRect(-12, 62, 24, 6, 2.5) }
    if random.next() > 0.5 { solids.addKeyRect(-11, length - 66, 22, 6, 2.5) }
    var y = length - 52
    let y0 = y
    let teeth: [CGFloat] = [
      24 + random.next() * 14,
      12 + random.next() * 20,
      20 + random.next() * 18,
    ]
    let heights: [CGFloat] = [13, 10, 15]
    for i in 0..<3 {
      solids.addKeyRect(0, y, 8 + teeth[i], heights[i], 2.5)
      y += heights[i] + (i < 2 ? 4 : 0)
    }
    if random.next() > 0.55 {
      solids.addKeyRect(-18 - random.next() * 8, y0 + 4, 22, 12, 2.5)
    }
    self.solids = solids
    self.holes = holes
  }

  /// 点在不在钥匙的实心部分上（洞不算），对照测试用。
  func contains(_ point: CGPoint) -> Bool {
    solids.contains(point, using: .winding) && !holes.contains(point, using: .winding)
  }
}

/// 32 位种子随机数，与 key_shape.dart 的 `KeyRandom` 同一算法。
///
/// 初值用的是 UTF-16 长度（Dart 的 `String.length`），逐个混入的是 Unicode 码点
/// （Dart 的 `runes`），两个口径不同，emoji 等字符上会有差别，不能统一成一个。
struct KeyRandom {
  private var h: UInt32

  init(_ seed: String) {
    h = 1_779_033_703 ^ UInt32(truncatingIfNeeded: seed.utf16.count)
    for scalar in seed.unicodeScalars {
      let mixed = (h ^ scalar.value) &* 3_432_918_353
      h = (mixed << 13) | (mixed >> 19)
    }
  }

  /// [0, 1)
  mutating func next() -> CGFloat {
    h = (h ^ (h >> 16)) &* 2_246_822_507
    h = (h ^ (h >> 13)) &* 3_266_489_909
    h ^= h >> 16
    return CGFloat(h) / 4_294_967_296
  }
}

extension KeyBow {
  fileprivate func add(solids: CGMutablePath, holes: CGMutablePath) {
    switch self {
    case .ring:
      solids.addKeyCircle(0, 0, 46)
      holes.addKeyCircle(0, 0, 24)
    case .clover:
      solids.addPetals(3, distance: 27, radius: 25)
      solids.addKeyCircle(0, 0, 20)
      holes.addPetals(3, distance: 28, radius: 11)
    case .flower:
      solids.addPetals(6, distance: 29, radius: 18)
      solids.addKeyCircle(0, 0, 30)
      holes.addKeyCircle(0, 0, 15)
    case .square:
      solids.addKeyRect(-41, -41, 82, 86, 20)
      holes.addKeyRect(-20, -22, 40, 40, 9)
    case .heart:
      solids.move(to: CGPoint(x: 0, y: 48))
      solids.addKeyCurve(-14, 34, -48, 18, -48, -12)
      solids.addKeyCurve(-48, -32, -34, -44, -20, -44)
      solids.addKeyCurve(-10, -44, -3, -38, 0, -31)
      solids.addKeyCurve(3, -38, 10, -44, 20, -44)
      solids.addKeyCurve(34, -44, 48, -32, 48, -12)
      solids.addKeyCurve(48, 18, 14, 34, 0, 48)
      solids.closeSubpath()
      holes.addKeyCircle(-19, -14, 10)
      holes.addKeyCircle(19, -14, 10)
    case .arch:
      solids.move(to: CGPoint(x: -42, y: 44))
      solids.addLine(to: CGPoint(x: -42, y: -4))
      solids.addKeyArc(to: CGPoint(x: 42, y: -4), radiusX: 42)
      solids.addLine(to: CGPoint(x: 42, y: 44))
      solids.addKeyArc(to: CGPoint(x: 34, y: 48), radiusX: 8)
      solids.addLine(to: CGPoint(x: -34, y: 48))
      solids.addKeyArc(to: CGPoint(x: -42, y: 44), radiusX: 8)
      solids.closeSubpath()
      holes.move(to: CGPoint(x: -20, y: 24))
      holes.addLine(to: CGPoint(x: -20, y: -3))
      holes.addKeyArc(to: CGPoint(x: 20, y: -3), radiusX: 20)
      holes.addLine(to: CGPoint(x: 20, y: 24))
      holes.closeSubpath()
    case .quad:
      solids.addPetals(4, distance: 25, radius: 23, from: -.pi / 4)
      solids.addKeyCircle(0, 0, 20)
      holes.addLines(between: [
        CGPoint(x: 0, y: -17), CGPoint(x: 17, y: 0), CGPoint(x: 0, y: 17), CGPoint(x: -17, y: 0),
      ])
      holes.closeSubpath()
    case .drop:
      solids.move(to: CGPoint(x: 0, y: -52))
      solids.addKeyCurve(10, -36, 44, -22, 44, 8)
      solids.addKeyArc(to: CGPoint(x: -44, y: 8), radiusX: 44, radiusY: 40)
      solids.addKeyCurve(-44, -22, -10, -36, 0, -52)
      solids.closeSubpath()
      holes.addKeyCircle(0, 8, 19)
    case .doubleRing:
      solids.addKeyCircle(-22, 0, 29)
      solids.addKeyCircle(22, 0, 29)
      holes.addKeyCircle(-24, 0, 13)
      holes.addKeyCircle(24, 0, 13)
    case .hex:
      solids.addLines(between: [
        CGPoint(x: 0, y: -50), CGPoint(x: 44, y: -25), CGPoint(x: 44, y: 25),
        CGPoint(x: 0, y: 50), CGPoint(x: -44, y: 25), CGPoint(x: -44, y: -25),
      ])
      solids.closeSubpath()
      holes.addKeyCircle(0, 0, 20)
    }
  }
}

/// 锁孔。`radius` 是圆的半径，圆心在 (`cx`, `cy`)，整体高约 `radius * 4`。
func keyholePath(_ cx: CGFloat, _ cy: CGFloat, _ radius: CGFloat) -> CGPath {
  let r = radius
  let path = CGMutablePath()
  path.move(to: CGPoint(x: cx - r * 0.5, y: cy + r * 0.84))
  path.addKeyArc(to: CGPoint(x: cx + r * 0.5, y: cy + r * 0.84), radiusX: r, largeArc: true)
  path.addLine(to: CGPoint(x: cx + r * 0.86, y: cy + r * 2.72))
  path.addQuadCurve(
    to: CGPoint(x: cx + r * 0.64, y: cy + r * 2.98),
    control: CGPoint(x: cx + r * 0.9, y: cy + r * 2.98))
  path.addLine(to: CGPoint(x: cx - r * 0.64, y: cy + r * 2.98))
  path.addQuadCurve(
    to: CGPoint(x: cx - r * 0.86, y: cy + r * 2.72),
    control: CGPoint(x: cx - r * 0.9, y: cy + r * 2.98))
  path.closeSubpath()
  return path
}

// 下面几个都按角度增大的方向画（y 轴向下时看起来是顺时针），非零环绕才等于并集。
extension CGMutablePath {
  fileprivate func addKeyCircle(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat) {
    move(to: CGPoint(x: x + radius, y: y))
    addArc(
      center: CGPoint(x: x, y: y), radius: radius, startAngle: 0, endAngle: 2 * .pi,
      clockwise: false)
    closeSubpath()
  }

  fileprivate func addPetals(
    _ count: Int, distance: CGFloat, radius: CGFloat, from: CGFloat = -.pi / 2
  ) {
    for i in 0..<count {
      let angle = from + CGFloat(i) * 2 * .pi / CGFloat(count)
      addKeyCircle(cos(angle) * distance, sin(angle) * distance, radius)
    }
  }

  fileprivate func addKeyRect(
    _ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat, _ corner: CGFloat
  ) {
    let right = x + width
    let bottom = y + height
    // 和 Flutter 的 RRect 一样，圆角放不下时按比例缩小
    let r = min(corner, width / 2, height / 2)
    move(to: CGPoint(x: x + r, y: y))
    addArc(
      center: CGPoint(x: right - r, y: y + r), radius: r, startAngle: -.pi / 2, endAngle: 0,
      clockwise: false)
    addArc(
      center: CGPoint(x: right - r, y: bottom - r), radius: r, startAngle: 0, endAngle: .pi / 2,
      clockwise: false)
    addArc(
      center: CGPoint(x: x + r, y: bottom - r), radius: r, startAngle: .pi / 2, endAngle: .pi,
      clockwise: false)
    addArc(
      center: CGPoint(x: x + r, y: y + r), radius: r, startAngle: .pi, endAngle: 1.5 * .pi,
      clockwise: false)
    closeSubpath()
  }

  fileprivate func addKeyCurve(
    _ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat, _ x: CGFloat, _ y: CGFloat
  ) {
    addCurve(
      to: CGPoint(x: x, y: y), control1: CGPoint(x: x1, y: y1), control2: CGPoint(x: x2, y: y2))
  }

  /// Flutter `arcToPoint`（顺时针）的等价写法：从当前点沿椭圆弧画到 `end`。
  fileprivate func addKeyArc(
    to end: CGPoint, radiusX: CGFloat, radiusY: CGFloat? = nil, largeArc: Bool = false
  ) {
    let ry = radiusY ?? radiusX
    // 换算到单位圆上求圆心
    let start = CGPoint(x: currentPoint.x / radiusX, y: currentPoint.y / ry)
    let target = CGPoint(x: end.x / radiusX, y: end.y / ry)
    let dx = target.x - start.x
    let dy = target.y - start.y
    let squared = dx * dx + dy * dy
    let offset = sqrt(max(0, 1 / squared - 0.25)) * (largeArc ? -1 : 1)
    let center = CGPoint(
      x: (start.x + target.x) / 2 - dy * offset, y: (start.y + target.y) / 2 + dx * offset)
    addArc(
      center: center, radius: 1, startAngle: atan2(start.y - center.y, start.x - center.x),
      endAngle: atan2(target.y - center.y, target.x - center.x), clockwise: false,
      transform: CGAffineTransform(scaleX: radiusX, y: ry))
  }
}
