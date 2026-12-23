import UIKit

/// 列表的分组标题。不用 `UITableViewHeaderFooterView`：表格会把 `titleForHeaderInSection`
/// 的文字也填进它自带的标签，叠成两层。
final class LoginSectionHeader: UIView {
  let label = UILabel()

  init(title: String?) {
    super.init(frame: .zero)
    preservesSuperviewLayoutMargins = true
    label.text = title
    KeywallStyle.style(
      label, font: KeywallFont.scaled(20, .black, .title3), color: KeywallColors.textPrimary)
    label.accessibilityTraits = .header
    label.translatesAutoresizingMaskIntoConstraints = false
    addSubview(label)
    let bottom = label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8)
    // 表格先按估算高度排一次，让一让免得报约束冲突
    bottom.priority = UILayoutPriority(999)
    NSLayoutConstraint.activate([
      label.topAnchor.constraint(equalTo: topAnchor, constant: 18),
      bottom,
      label.leadingAnchor.constraint(equalTo: layoutMarginsGuide.leadingAnchor),
      label.trailingAnchor.constraint(equalTo: layoutMarginsGuide.trailingAnchor),
    ])
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) is not supported")
  }
}

/// 列表的一行，两种样子：匹配当前网站的是整块色板加一把大钥匙，其余的是普通行加钥匙小方块。
class LoginCell: UITableViewCell {
  enum Look { case tile, row }

  let titleLabel = UILabel()
  let usernameLabel = UILabel()
  private(set) var look = Look.row

  /// 文字和子类加的内容（验证码）从上到下或从左到右排。
  let contentStack = UIStackView()
  private let headStack = UIStackView()
  private let textStack = UIStackView()
  private let card = UIView()
  private let keyView = KeyArtView()
  private let chip = KeyChipView()
  private let separator = UIView()

  private var cardHeight: NSLayoutConstraint!
  private var cardBottom: NSLayoutConstraint!
  private var stackTop: NSLayoutConstraint!
  private var stackBottom: NSLayoutConstraint!
  private var stackLeading: NSLayoutConstraint!
  private var stackTrailing: NSLayoutConstraint!
  private var stackPinnedTop: NSLayoutConstraint!
  private var stackCentered: NSLayoutConstraint!

  /// 辅助功能的超大字号：横着放不下，改成上下排，大钥匙也让位给文字。
  var isAccessibilitySize: Bool {
    traitCollection.preferredContentSizeCategory.isAccessibilityCategory
  }

  /// 色板右边留给钥匙的宽度。
  var tileKeyWidth: CGFloat { 150 }

  override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
    super.init(style: style, reuseIdentifier: reuseIdentifier)
    selectionStyle = .none
    backgroundColor = .clear
    isAccessibilityElement = true

    card.layer.cornerCurve = .continuous
    card.clipsToBounds = true
    separator.backgroundColor = KeywallColors.divider

    textStack.axis = .vertical
    textStack.addArrangedSubview(titleLabel)
    textStack.addArrangedSubview(usernameLabel)
    headStack.alignment = .center
    headStack.spacing = 13
    headStack.addArrangedSubview(chip)
    headStack.addArrangedSubview(textStack)
    contentStack.addArrangedSubview(headStack)

    for view in [card, keyView, separator, contentStack] {
      view.translatesAutoresizingMaskIntoConstraints = false
    }
    contentView.addSubview(card)
    card.addSubview(keyView)
    card.addSubview(separator)
    card.addSubview(contentStack)

    cardHeight = card.heightAnchor.constraint(greaterThanOrEqualToConstant: 0)
    cardBottom = card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
    // 表格先按估算高度排一次，让一让免得报约束冲突
    cardBottom.priority = UILayoutPriority(999)
    stackTop = contentStack.topAnchor.constraint(greaterThanOrEqualTo: card.topAnchor)
    stackBottom = contentStack.bottomAnchor.constraint(lessThanOrEqualTo: card.bottomAnchor)
    stackLeading = contentStack.leadingAnchor.constraint(equalTo: card.leadingAnchor)
    stackTrailing = contentStack.trailingAnchor.constraint(equalTo: card.trailingAnchor)
    stackPinnedTop = contentStack.topAnchor.constraint(equalTo: card.topAnchor)
    stackCentered = contentStack.centerYAnchor.constraint(equalTo: card.centerYAnchor)
    // 左右边距跟系统给这一行的一致，才能和导航栏标题、搜索框对齐（各版本 iOS 的值不同）
    let margins = contentView.layoutMarginsGuide
    NSLayoutConstraint.activate([
      card.topAnchor.constraint(equalTo: contentView.topAnchor),
      card.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
      card.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
      cardBottom, cardHeight, stackTop, stackBottom, stackLeading, stackTrailing,
      keyView.topAnchor.constraint(equalTo: card.topAnchor),
      keyView.bottomAnchor.constraint(equalTo: card.bottomAnchor),
      keyView.leadingAnchor.constraint(equalTo: card.leadingAnchor),
      keyView.trailingAnchor.constraint(equalTo: card.trailingAnchor),
      separator.topAnchor.constraint(equalTo: card.topAnchor),
      separator.leadingAnchor.constraint(equalTo: card.leadingAnchor),
      separator.trailingAnchor.constraint(equalTo: card.trailingAnchor),
      separator.heightAnchor.constraint(equalToConstant: 1),
    ])
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) is not supported")
  }

  /// `itemId` 和 `brandKey` 决定钥匙，文字不参与。
  func configure(
    title: String, username: String?, itemId: String, brandKey: String?, look: Look,
    isFirstInSection: Bool
  ) {
    self.look = look
    let palette = KeyPalette.of(itemId: itemId, brandKey: brandKey)
    let tile = look == .tile
    let ink = tile ? KeywallColors.rgb(palette.ink) : KeywallColors.textPrimary
    KeywallStyle.style(
      titleLabel,
      font: tile ? KeywallFont.scaled(24, .black, .title2) : KeywallFont.scaled(17, .bold, .body),
      color: ink)
    KeywallStyle.style(
      usernameLabel,
      font: tile
        ? KeywallFont.scaled(14.5, .semibold, .subheadline)
        : KeywallFont.scaled(13.5, .medium, .footnote),
      color: tile ? ink : KeywallColors.textTertiary)
    titleLabel.text = title
    usernameLabel.text = username
    usernameLabel.isHidden = username == nil

    card.backgroundColor = tile ? KeywallColors.rgb(palette.ground) : .clear
    card.layer.cornerRadius = tile ? 26 : 0
    chip.isHidden = tile
    separator.isHidden = tile || isFirstInSection
    if tile {
      keyView.show(itemId: itemId, palette: palette, shadow: true)
    } else {
      chip.show(itemId: itemId, palette: palette)
    }
    textStack.spacing = tile ? 2 : 0
    cardHeight.constant = tile ? 124 : 68
    cardBottom.constant = tile ? -10 : 0
    stackTop.constant = tile ? 18 : 11
    stackBottom.constant = tile ? -18 : -11
    stackLeading.constant = tile ? 18 : 0
    stackPinnedTop.constant = 18
    // 先停用再启用，两条同时生效会冲突
    (tile ? stackCentered : stackPinnedTop)?.isActive = false
    (tile ? stackPinnedTop : stackCentered)?.isActive = true
    updateForTextSize()
  }

  /// 字号类别或样子变了之后重排。
  func updateForTextSize() {
    keyView.isHidden = look == .row || isAccessibilitySize
    let keyWidth = isAccessibilitySize ? 18 : tileKeyWidth
    stackTrailing.constant = look == .tile ? -keyWidth : 0
    setNeedsLayout()
  }

  override func traitCollectionDidChange(_ previous: UITraitCollection?) {
    super.traitCollectionDidChange(previous)
    if previous?.preferredContentSizeCategory != traitCollection.preferredContentSizeCategory {
      updateForTextSize()
    }
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    guard look == .tile else { return }
    contentView.layoutIfNeeded()
    card.layoutIfNeeded()
    // 文字只有两行时按设计稿斜放；再往下就会压到钥匙杆，改成竖一点让开
    let width = card.bounds.width
    keyView.pose =
      contentStack.frame.maxY > 78
      ? KeyPose(x: width - 64, y: 56, angle: 18, scale: 0.8)
      : KeyPose(x: width - 86, y: 56, angle: 62, scale: 0.8)
  }

  override func setHighlighted(_ highlighted: Bool, animated: Bool) {
    super.setHighlighted(highlighted, animated: animated)
    card.alpha = highlighted ? 0.6 : 1
  }
}

/// 验证码列表的一行：标题和用户名之外，还有当前验证码和剩余秒数。普通行放右边，色板放下面；
/// 超大字号时都放到下面，免得挤掉标题。
final class OneTimeCodeCell: LoginCell {
  /// 剩余这么多秒时倒计时变红，提醒快换了。
  private static let expiringSeconds: Int64 = 5

  let codeLabel = UILabel()
  let secondsLabel: UILabel = PillLabel()
  private let codeStack = UIStackView()
  private var totp: TotpConfig?

  override var tileKeyWidth: CGFloat { 124 }

  override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
    super.init(style: style, reuseIdentifier: reuseIdentifier)
    secondsLabel.font = Self.digitFont(13, .semibold, .footnote)
    for label in [codeLabel, secondsLabel] {
      label.adjustsFontForContentSizeCategory = true
      label.adjustsFontSizeToFitWidth = true
      label.minimumScaleFactor = 0.5
      label.setContentHuggingPriority(.required, for: .horizontal)
    }
    secondsLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
    codeStack.addArrangedSubview(codeLabel)
    codeStack.addArrangedSubview(secondsLabel)
    contentStack.addArrangedSubview(codeStack)
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) is not supported")
  }

  override func prepareForReuse() {
    super.prepareForReuse()
    totp = nil
  }

  override func configure(
    title: String, username: String?, itemId: String, brandKey: String?, look: Look,
    isFirstInSection: Bool
  ) {
    codeLabel.font =
      look == .tile ? Self.digitFont(28, .black, .title1) : Self.digitFont(20, .bold, .title3)
    super.configure(
      title: title, username: username, itemId: itemId, brandKey: brandKey, look: look,
      isFirstInSection: isFirstInSection)
    codeLabel.textColor = titleLabel.textColor
  }

  func show(_ totp: TotpConfig) {
    self.totp = totp
  }

  func refresh(atMilliseconds milliseconds: Int64) {
    guard let totp = totp else { return }
    let code = totp.code(atMilliseconds: milliseconds)
    let seconds = totp.secondsLeft(atMilliseconds: milliseconds)
    codeLabel.text = Self.grouped(code)
    secondsLabel.text = AutofillStrings.secondsLeft(seconds)
    if seconds <= Self.expiringSeconds {
      secondsLabel.textColor = KeywallColors.onExpiringFill
      secondsLabel.backgroundColor = KeywallColors.expiringFill
    } else if look == .tile {
      secondsLabel.textColor = codeLabel.textColor
      secondsLabel.backgroundColor = codeLabel.textColor.withAlphaComponent(0.12)
    } else {
      secondsLabel.textColor = KeywallColors.textSecondary
      secondsLabel.backgroundColor = KeywallColors.fillSubtle
    }
    // 逐个数字读。不读剩余秒数，免得焦点停在这一行时每秒都念
    let spoken = code.map(String.init).joined(separator: " ")
    if accessibilityValue != spoken { accessibilityValue = spoken }
  }

  /// 从中间分成两段，和 App 详情页一样：123 456、1234 5678。
  static func grouped(_ code: String) -> String {
    guard code.count >= 4 else { return code }
    let middle = code.index(code.startIndex, offsetBy: code.count / 2)
    return code[..<middle] + " " + code[middle...]
  }

  override func updateForTextSize() {
    super.updateForTextSize()
    let below = look == .tile || isAccessibilitySize
    contentStack.axis = below ? .vertical : .horizontal
    contentStack.alignment = below ? .leading : .center
    contentStack.spacing = below ? 8 : 12
    let inline = look == .tile && !isAccessibilitySize
    codeStack.axis = inline ? .horizontal : .vertical
    codeStack.alignment = inline ? .center : (below ? .leading : .trailing)
    codeStack.spacing = inline ? 10 : 2
    // 排在标题右边时，放不下就让标题换行，不缩验证码；单独一行时可以缩小
    codeLabel.setContentCompressionResistancePriority(
      below ? .defaultHigh : .required, for: .horizontal)
  }

  /// 数字等宽，倒计时跳动时不左右晃。
  private static func digitFont(
    _ size: CGFloat, _ weight: UIFont.Weight, _ style: UIFont.TextStyle
  ) -> UIFont {
    UIFontMetrics(forTextStyle: style).scaledFont(
      for: .monospacedDigitSystemFont(ofSize: size, weight: weight))
  }
}
