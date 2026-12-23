import CoreGraphics
import Foundation

/// 一把钥匙在画面里的摆法：柄心位置、顺时针旋转角度（度）、缩放。
struct KeyPose: Equatable {
  var x: CGFloat
  var y: CGFloat
  var angle: CGFloat
  var scale: CGFloat
}

/// 画钥匙，照搬 key_art.dart 的 `KeyArtPainter`：左半亮面、右半暗面、中间一道细高光，
/// 外加错开的投影。画布的 y 轴要向下（UIKit 的默认方向）。
enum KeyArt {
  static func draw(
    _ shape: KeyShape, light: UInt32, shade: UInt32, pose: KeyPose, shadowOpacity: CGFloat,
    in context: CGContext
  ) {
    context.saveGState()
    defer { context.restoreGState() }
    context.translateBy(x: pose.x, y: pose.y)
    context.rotate(by: pose.angle * .pi / 180)
    context.scaleBy(x: pose.scale, y: pose.scale)

    if shadowOpacity > 0 {
      context.saveGState()
      context.translateBy(x: 9, y: 11)
      clipOutHoles(shape, in: context)
      fill(shape.solids, CGColor(gray: 0, alpha: shadowOpacity), in: context)
      context.restoreGState()
    }

    context.saveGState()
    clipOutHoles(shape, in: context)
    fill(shape.solids, .keywall(light), in: context)
    context.saveGState()
    context.clip(to: CGRect(x: 0, y: -90, width: 110, height: 350))
    fill(shape.solids, .keywall(shade), in: context)
    context.restoreGState()
    // 高光只有 1.4 宽，太小的钥匙上看不出来
    if pose.scale > 0.3 {
      context.addPath(shape.solids)
      context.clip(using: .winding)
      context.setFillColor(CGColor(gray: 1, alpha: 0x59 / 255))
      context.fill(CGRect(x: -1.4, y: -90, width: 1.4, height: 350))
    }
    context.restoreGState()

    if pose.scale > 0.3 {
      context.addPath(shape.holes)
      context.setStrokeColor(.keywall(shade, alpha: 0.55))
      context.setLineWidth(1.6)
      context.strokePath()
    }
  }

  /// 列表行里的钥匙小方块（不含底色）：斜放一把钥匙，超出的部分由外层圆角裁掉。
  static func chipPose(size: CGFloat) -> KeyPose {
    let k = size / 46
    return KeyPose(x: 16.5 * k, y: 15 * k, angle: -42, scale: 0.165 * k)
  }

  private static func fill(_ path: CGPath, _ color: CGColor, in context: CGContext) {
    context.addPath(path)
    context.setFillColor(color)
    context.fillPath(using: .winding)
  }

  private static func clipOutHoles(_ shape: KeyShape, in context: CGContext) {
    context.addRect(CGRect(x: -200, y: -200, width: 400, height: 600))
    context.addPath(shape.holes)
    context.clip(using: .evenOdd)
  }
}

/// 锁屏上挂满钥匙的墙，照搬 lock_screen.dart 的 `_KeyWallPainter`，只有行数的算法不同。
/// 钥匙固定不变，和密码库里的内容无关：锁屏谁都能看到。
enum KeyWall {
  static let rowStep: CGFloat = 166
  /// 最后一行柄心到墙底的距离
  static let bottomInset: CGFloat = 160
  /// 最上面一行的柄心到柄顶的距离
  static let topInset: CGFloat = 34
  static let minScale: CGFloat = 0.8

  /// 露出 `visible` 高时画几行、缩放多少。地方不够先缩到八成，再不够就少画几行。
  /// 只画能完整露出来的行：半截钥匙会伸到导航栏下面，旧系统的“取消”没有底色，叠上去看不清。
  static func layout(visible: CGFloat) -> (rows: Int, scale: CGFloat) {
    let oneRow = bottomInset + topInset
    let extraRows = ((visible / minScale - oneRow) / rowStep).rounded(.down)
    // 键盘弹出时连一行都不够：单独一行可以再缩到六成，还不够就不画
    guard extraRows >= 0 else {
      return visible / oneRow >= 0.6 ? (1, visible / oneRow) : (0, minScale)
    }
    return (Int(extraRows) + 1, min(1, visible / (oneRow + extraRows * rowStep)))
  }

  /// 在 `size` 里从底边往上画 `rows` 行。
  static func draw(
    in context: CGContext, size: CGSize, rows: Int, scale: CGFloat, dark: Bool
  ) {
    // 402 宽正好 4 列、列距 95.3；宽度不同时增减列，把整面墙铺满
    let columns = max(1, Int((size.width / 95.3 - 0.218).rounded()))
    let step = size.width / (CGFloat(columns) + 0.218)
    let firstColumn = floorDivide(columns - 4, 2)
    for row in 0..<max(0, rows) {
      let fromBottom = rows - 1 - row
      let y = size.height - (bottomInset + CGFloat(fromBottom) * rowStep) * scale
      for column in 0..<columns {
        let block = floorDivide(column - firstColumn, 4)
        // 每组往下错一行，重复的图案不会并排出现
        let patternRow = modulo(2 - fromBottom + block, 3)
        let index = patternRow * 4 + modulo(column - firstColumn, 4)
        let x = step * (0.609 + CGFloat(column))
        // 锁孔只在正中那一组出现一次
        if index == holeIndex, block == 0, fromBottom < 3 {
          drawKeyhole(in: context, x: x, y: y, scale: scale, dark: dark)
        } else {
          let color = (dark ? darkColors : lightColors)[index]
          KeyArt.draw(
            shapes[index], light: color.0, shade: color.1,
            pose: KeyPose(x: x, y: y, angle: angles[index], scale: 0.655 * scale),
            shadowOpacity: dark ? 0.45 : 0.2, in: context)
        }
      }
    }
  }

  private static func drawKeyhole(
    in context: CGContext, x: CGFloat, y: CGFloat, scale: CGFloat, dark: Bool
  ) {
    context.addPath(keyholePath(x, y + 16 * scale, 24 * scale))
    context.setFillColor(dark ? .keywall(0x000000, alpha: 0.9) : .keywall(0x8E1D0C))
    context.fillPath()
    context.addPath(keyholePath(x + 2.5 * scale, y + 19.5 * scale, 22.5 * scale))
    context.setFillColor(dark ? .keywall(0x2B2738, alpha: 0.9) : .keywall(0x1E0A06))
    context.fillPath()
  }

  private static let holeIndex = 6

  private static let angles: [CGFloat] = [-3, 2, -1.5, 3, 1.5, -2, 0, 2.5, -2.5, 1, -1, 2]

  private static let shapes: [KeyShape] = {
    let bows: [KeyBow] = [
      .ring, .clover, .heart, .hex, .flower, .arch, .ring, .square, .doubleRing, .quad, .drop,
      .ring,
    ]
    return bows.enumerated().map { KeyShape(bow: $1, seed: "lock\($0)", length: 190) }
  }()

  /// 亮面、暗面。锁孔那一格的颜色只在宽屏重复图案时用到
  private static let lightColors: [(UInt32, UInt32)] = [
    (0x2A2448, 0x130F26), (0xFFD9A0, 0xF0B159), (0xFFC1D6, 0xF48BB0), (0x1F4FD8, 0x12329A),
    (0xFFE45C, 0xE9BC1F), (0xFFFFFF, 0xE3DCE8), (0xBFD8FF, 0x86AFF0), (0x0F6B45, 0x07472C),
    (0xBFD8FF, 0x86AFF0), (0x2A2448, 0x130F26), (0xFFC1D6, 0xF48BB0), (0xFFD9A0, 0xF0B159),
  ]

  private static let darkColors: [(UInt32, UInt32)] = [
    (0xCDB9F5, 0x9F84DC), (0xFF6B57, 0xD53F31), (0xFF8FB6, 0xDB5A88), (0x5C8DFF, 0x2F60DA),
    (0xFFE45C, 0xE0B21C), (0xFFFFFF, 0xC9C3D6), (0xFFB36B, 0xE5863A), (0x46E383, 0x1FB55B),
    (0xBFD8FF, 0x86AFF0), (0xFFB36B, 0xE5863A), (0xFF6B57, 0xD53F31), (0x46E383, 0x1FB55B),
  ]

  /// 向下取整的除法和对应的余数，负数时和 Dart 一致。
  private static func floorDivide(_ a: Int, _ b: Int) -> Int {
    Int((Double(a) / Double(b)).rounded(.down))
  }

  private static func modulo(_ a: Int, _ b: Int) -> Int {
    let r = a % b
    return r < 0 ? r + b : r
  }
}

extension CGColor {
  /// 0xRRGGBB
  static func keywall(_ rgb: UInt32, alpha: CGFloat = 1) -> CGColor {
    CGColor(
      srgbRed: CGFloat(rgb >> 16 & 0xFF) / 255, green: CGFloat(rgb >> 8 & 0xFF) / 255,
      blue: CGFloat(rgb & 0xFF) / 255, alpha: alpha)
  }
}
