import UIKit

/// 扩展界面的颜色，取自 keywall_skin.dart 和 lock_screen.dart 的 `_LockColors`。
/// 明暗跟随系统：用户在 App 里选的明暗存在主 App 自己的偏好里，扩展读不到。
enum KeywallColors {
  static let bg = dynamic(0xFAFAF8, 0x111016)
  static let fillSubtle = dynamic(0xEDECE9, 0x211F29)
  static let divider = dynamic(0xE6E5E1, 0x26242F)
  static let textPrimary = dynamic(0x17151C, 0xF6F4FA)
  static let textSecondary = dynamic(0x4A4751, 0xC9C5D4)
  static let textTertiary = dynamic(0x6A6772, 0xA19DAE)
  static let strongFill = dynamic(0x17151C, 0xFFFFFF)
  static let onStrongFill = dynamic(0xFFFFFF, 0x17151C)
  static let accent = rgb(0xF2482B)
  static let noticeFill = dynamic(0xFFE9A8, 0x3A2F10)
  static let onNoticeFill = dynamic(0x3D2C00, 0xFFDF85)
  /// 验证码快换时的倒计时底色。会叠在各种颜色的色块上，所以两种模式都用深红配白字。
  static let expiringFill = rgb(0xB3230F)
  static let onExpiringFill = rgb(0xFFFFFF)

  // 锁屏：底色是朱红或深紫，要单独配
  static let lockGround = dynamic(0xF2482B, 0x15131D)
  static let lockInk = dynamic(0x1E0A06, 0xF6F4FA)
  static let lockButton = dynamic(0x1E0A06, 0xF2482B)
  static let lockOnButton = dynamic(0xFFFFFF, 0x1E0A06)
  static let lockField = dynamic(0xFFFFFF, 0x262331)
  static let lockOnField = dynamic(0x1E0A06, 0xF6F4FA)
  static let lockHint = dynamic(0x6B5A56, 0xA9A4B8)
  static let lockFieldButton = dynamic(0xF2E9E6, 0x3A3648)
  static let lockOnFieldButton = dynamic(0x1E0A06, 0xFFFFFF)
  static let lockFieldAlert = dynamic(0x1E0A06, 0xFFDF85)

  static func rgb(_ value: UInt32) -> UIColor { UIColor(cgColor: .keywall(value)) }

  private static func dynamic(_ light: UInt32, _ dark: UInt32) -> UIColor {
    UIColor { $0.userInterfaceStyle == .dark ? rgb(dark) : rgb(light) }
  }
}

/// 字体用系统的，不打包 App 里的字体：扩展能用的内存有限。
enum KeywallFont {
  /// 跟随动态字号。`maximum` 给超大字号时会把长单词挤断的大标题用。
  static func scaled(
    _ size: CGFloat, _ weight: UIFont.Weight, _ style: UIFont.TextStyle,
    maximum: CGFloat = .greatestFiniteMagnitude, compatibleWith traits: UITraitCollection? = nil
  ) -> UIFont {
    UIFontMetrics(forTextStyle: style).scaledFont(
      for: .systemFont(ofSize: size, weight: weight), maximumPointSize: maximum,
      compatibleWith: traits)
  }
}

enum KeywallStyle {
  static func style(_ label: UILabel, font: UIFont, color: UIColor) {
    label.font = font
    label.adjustsFontForContentSizeCategory = true
    label.textColor = color
    label.numberOfLines = 0
  }

  /// 纯色圆角按钮。系统会把停用的按钮换成灰色，压在朱红底上看不清，这里改成整体变淡。
  static func style(
    _ button: UIButton, fill: UIColor, foreground: UIColor, cornerRadius: CGFloat = 20
  ) {
    var config = button.configuration ?? .plain()
    config.cornerStyle = .fixed
    config.background.backgroundColor = fill
    config.background.cornerRadius = cornerRadius
    config.baseForegroundColor = foreground
    config.imageColorTransformer = UIConfigurationColorTransformer { _ in foreground }
    config.activityIndicatorColorTransformer = UIConfigurationColorTransformer { _ in foreground }
    button.configuration = config
    button.configurationUpdateHandler = { button in
      let busy = button.configuration?.showsActivityIndicator == true
      button.alpha = button.isEnabled || busy ? (button.isHighlighted ? 0.75 : 1) : 0.5
      let font = KeywallFont.scaled(
        18, .black, .headline, compatibleWith: button.traitCollection)
      button.configuration?.titleTextAttributesTransformer =
        UIConfigurationTextAttributesTransformer { attributes in
          var attributes = attributes
          attributes.font = font
          attributes.foregroundColor = foreground
          return attributes
        }
    }
  }

  /// 导航栏和页面同色，没有分隔线。`ground` 为 nil 时透明。
  static func apply(to item: UINavigationItem, ground: UIColor?, ink: UIColor) {
    let appearance = UINavigationBarAppearance()
    if let ground = ground {
      appearance.configureWithOpaqueBackground()
      appearance.backgroundColor = ground
      appearance.shadowColor = .clear
    } else {
      appearance.configureWithTransparentBackground()
    }
    appearance.titleTextAttributes = [
      .foregroundColor: ink, .font: UIFont.systemFont(ofSize: 17, weight: .heavy),
    ]
    item.standardAppearance = appearance
    item.scrollEdgeAppearance = appearance
    item.compactAppearance = appearance
    item.leftBarButtonItem?.tintColor = ink
  }
}

/// 画一把钥匙，铺满自己的范围。纯装饰：读屏跳过，不接收点按。
/// `pose` 按从左往右的语言给，从右往左时整幅镜像。
final class KeyArtView: UIView {
  private var shape: KeyShape?
  private var palette: KeyPalette?
  private var shadowOpacity: CGFloat = 0

  var pose = KeyPose(x: 0, y: 0, angle: 0, scale: 1) {
    didSet { if pose != oldValue { setNeedsDisplay() } }
  }

  override init(frame: CGRect) {
    super.init(frame: frame)
    isOpaque = false
    backgroundColor = .clear
    isUserInteractionEnabled = false
    contentMode = .redraw
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) is not supported")
  }

  /// 只收编号和配色，见 `KeyShape` 里的说明。
  func show(itemId: String, palette: KeyPalette, shadow: Bool) {
    shape = KeyShape(id: itemId)
    self.palette = palette
    shadowOpacity = shadow ? (palette.isDark ? 0.3 : 0.16) : 0
    setNeedsDisplay()
  }

  override func draw(_ rect: CGRect) {
    guard let context = UIGraphicsGetCurrentContext(), let shape = shape, let palette = palette
    else { return }
    mirrorIfNeeded(context)
    KeyArt.draw(
      shape, light: palette.key, shade: palette.keyShade, pose: pose,
      shadowOpacity: shadowOpacity, in: context)
  }
}

/// 列表行里的钥匙小方块：底色块里斜放一把钥匙。
final class KeyChipView: UIView {
  static let side: CGFloat = 46
  private let key = KeyArtView()

  override init(frame: CGRect) {
    super.init(frame: frame)
    isUserInteractionEnabled = false
    layer.cornerRadius = Self.side * 0.326
    layer.cornerCurve = .continuous
    clipsToBounds = true
    key.pose = KeyArt.chipPose(size: Self.side)
    key.frame = bounds
    key.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    addSubview(key)
    NSLayoutConstraint.activate([
      widthAnchor.constraint(equalToConstant: Self.side),
      heightAnchor.constraint(equalToConstant: Self.side),
    ])
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) is not supported")
  }

  func show(itemId: String, palette: KeyPalette) {
    backgroundColor = KeywallColors.rgb(palette.ground)
    key.show(itemId: itemId, palette: palette, shadow: false)
  }
}

/// 锁屏上挂满钥匙的墙，从自己的底边往上画。
final class KeyWallView: UIView {
  private var rows = 0
  private var scale: CGFloat = 1

  /// 墙露出来的高度，决定画几行。
  var visibleHeight: CGFloat = 0 {
    didSet {
      let layout = KeyWall.layout(visible: visibleHeight)
      guard layout.rows != rows || layout.scale != scale else { return }
      (rows, scale) = layout
      setNeedsDisplay()
    }
  }

  override init(frame: CGRect) {
    super.init(frame: frame)
    isOpaque = false
    backgroundColor = .clear
    isUserInteractionEnabled = false
    contentMode = .redraw
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) is not supported")
  }

  override func traitCollectionDidChange(_ previous: UITraitCollection?) {
    super.traitCollectionDidChange(previous)
    if previous?.userInterfaceStyle != traitCollection.userInterfaceStyle { setNeedsDisplay() }
  }

  override func draw(_ rect: CGRect) {
    guard let context = UIGraphicsGetCurrentContext() else { return }
    mirrorIfNeeded(context)
    KeyWall.draw(
      in: context, size: bounds.size, rows: rows, scale: scale,
      dark: traitCollection.userInterfaceStyle == .dark)
  }
}

/// 四周留白的胶囊标签。
final class PillLabel: UILabel {
  private let insets = UIEdgeInsets(top: 2, left: 8, bottom: 2, right: 8)

  override func drawText(in rect: CGRect) {
    super.drawText(in: rect.inset(by: insets))
  }

  override var intrinsicContentSize: CGSize {
    let size = super.intrinsicContentSize
    return CGSize(
      width: size.width + insets.left + insets.right,
      height: size.height + insets.top + insets.bottom)
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    layer.cornerRadius = min(bounds.height / 2, 12)
    layer.masksToBounds = true
  }
}

extension UIView {
  fileprivate func mirrorIfNeeded(_ context: CGContext) {
    guard effectiveUserInterfaceLayoutDirection == .rightToLeft else { return }
    context.translateBy(x: bounds.width, y: 0)
    context.scaleBy(x: -1, y: 1)
  }
}
