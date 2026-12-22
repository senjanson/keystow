import UIKit

/// 登录条目列表：匹配当前网站的一组排前面，其余的在“其他登录”；顶部可搜索。
/// 每行显示标题和用户名，选中后交给 `onSelect`。只拿到 `LoginEntry`，没有明文密码。
/// 填验证码时每行右侧还有当前验证码和剩余秒数，每秒刷新。
final class CredentialListViewController: UITableViewController, UISearchResultsUpdating {
  var onSelect: ((LoginEntry) -> Void)?
  var onCancel: (() -> Void)?

  private let list: LoginList
  private let domains: [String]
  private let kind: CredentialKind
  private var timer: Timer?
  private var isStopped = false
  private(set) var shown: LoginList
  private let searchController = UISearchController(searchResultsController: nil)
  private let emptyLabel = UILabel()
  /// 表格的 backgroundView 拿不到导航栏和搜索栏的安全区，顶部距离按 adjustedContentInset 手动算。
  private var emptyTopConstraint: NSLayoutConstraint?

  init(list: LoginList, domains: [String], kind: CredentialKind = .password) {
    self.list = list
    self.domains = domains
    self.kind = kind
    self.shown = list
    super.init(style: .insetGrouped)
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) is not supported")
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    title = kind == .password ? AutofillStrings.listTitle : AutofillStrings.codeListTitle
    navigationItem.leftBarButtonItem = UIBarButtonItem(
      systemItem: .cancel,
      primaryAction: UIAction { [weak self] _ in self?.onCancel?() })

    searchController.searchResultsUpdater = self
    searchController.obscuresBackgroundDuringPresentation = false
    searchController.searchBar.placeholder = AutofillStrings.searchPlaceholder
    searchController.searchBar.autocapitalizationType = .none
    searchController.searchBar.autocorrectionType = .no
    navigationItem.searchController = searchController
    navigationItem.hidesSearchBarWhenScrolling = false
    definesPresentationContext = true

    tableView.register(UITableViewCell.self, forCellReuseIdentifier: Self.cellID)
    tableView.register(OneTimeCodeCell.self, forCellReuseIdentifier: Self.codeCellID)
    tableView.keyboardDismissMode = .onDrag

    emptyLabel.font = .preferredFont(forTextStyle: .body)
    emptyLabel.adjustsFontForContentSizeCategory = true
    emptyLabel.textColor = .secondaryLabel
    emptyLabel.textAlignment = .center
    emptyLabel.numberOfLines = 0
    updateEmptyState()
  }

  // MARK: - 验证码刷新

  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    guard kind == .oneTimeCode, !isStopped, timer == nil else { return }
    // 对齐到整秒，倒计时和 App 里的同步
    let nextSecond = Date(timeIntervalSince1970: Date().timeIntervalSince1970.rounded(.up))
    let timer = Timer(fire: nextSecond, interval: 1, repeats: true) { [weak self] _ in
      self?.refreshCodes()
    }
    timer.tolerance = 0.05
    // 滚动时也要走
    RunLoop.main.add(timer, forMode: .common)
    self.timer = timer
  }

  override func viewDidDisappear(_ animated: Bool) {
    super.viewDidDisappear(animated)
    timer?.invalidate()
    timer = nil
  }

  /// 流程结束：停掉刷新，清零验证码密钥。界面收起前留着最后显示的内容。
  func stop() {
    isStopped = true
    timer?.invalidate()
    timer = nil
    for entry in list.suggested + list.other { entry.totp?.wipe() }
  }

  private func refreshCodes() {
    guard !isStopped else { return }
    for case let cell as OneTimeCodeCell in tableView.visibleCells {
      cell.refresh(atMilliseconds: Date.nowMilliseconds)
    }
  }

  // MARK: - 搜索

  /// 当前搜索词，测试和界面共用。
  func applySearch(_ query: String) {
    shown = list.filtered(by: query)
    tableView.reloadData()
    updateEmptyState(query: query)
  }

  func updateSearchResults(for searchController: UISearchController) {
    applySearch(searchController.searchBar.text ?? "")
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    updateEmptyLabelOffset()
  }

  private func updateEmptyLabelOffset() {
    emptyTopConstraint?.constant = tableView.adjustedContentInset.top + 32
  }

  private func updateEmptyState(query: String = "") {
    guard shown.isEmpty else {
      tableView.backgroundView = nil
      emptyTopConstraint = nil
      return
    }
    let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
    emptyLabel.text =
      list.isEmpty || trimmed.isEmpty
      ? (kind == .password ? AutofillStrings.noLogins : AutofillStrings.noCodes)
      : AutofillStrings.noResults(trimmed)
    let container = UIView()
    emptyLabel.translatesAutoresizingMaskIntoConstraints = false
    container.addSubview(emptyLabel)
    let top = emptyLabel.topAnchor.constraint(equalTo: container.topAnchor)
    NSLayoutConstraint.activate([
      emptyLabel.leadingAnchor.constraint(equalTo: container.layoutMarginsGuide.leadingAnchor),
      emptyLabel.trailingAnchor.constraint(equalTo: container.layoutMarginsGuide.trailingAnchor),
      top,
    ])
    emptyTopConstraint = top
    updateEmptyLabelOffset()
    tableView.backgroundView = container
    UIAccessibility.post(notification: .layoutChanged, argument: emptyLabel)
  }

  // MARK: - 表格

  private static let cellID = "login"
  private static let codeCellID = "code"

  override func numberOfSections(in tableView: UITableView) -> Int {
    shown.sections.count
  }

  override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    shown.sections[section].entries.count
  }

  override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int)
    -> String?
  {
    switch shown.sections[section].kind {
    case .suggested:
      return domains.count == 1
        ? AutofillStrings.suggestedSection(for: domains[0]) : AutofillStrings.suggestedSection
    case .other:
      return shown.suggested.isEmpty ? AutofillStrings.allSection : AutofillStrings.otherSection
    }
  }

  override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath)
    -> UITableViewCell
  {
    let entry = shown.sections[indexPath.section].entries[indexPath.row]
    let cell = tableView.dequeueReusableCell(
      withIdentifier: entry.totp == nil ? Self.cellID : Self.codeCellID, for: indexPath)
    var content = UIListContentConfiguration.subtitleCell()
    let title = entry.title.trimmingCharacters(in: .whitespacesAndNewlines)
    if title.isEmpty {
      content.text = entry.username.isEmpty ? AutofillStrings.untitled : entry.username
    } else {
      content.text = title
      content.secondaryText = entry.username.isEmpty ? nil : entry.username
    }
    content.textProperties.font = .preferredFont(forTextStyle: .body)
    content.secondaryTextProperties.font = .preferredFont(forTextStyle: .subheadline)
    content.secondaryTextProperties.color = .secondaryLabel
    content.textProperties.adjustsFontForContentSizeCategory = true
    content.secondaryTextProperties.adjustsFontForContentSizeCategory = true
    if let cell = cell as? OneTimeCodeCell, let totp = entry.totp {
      cell.configure(content: content, totp: totp)
      if !isStopped { cell.refresh(atMilliseconds: Date.nowMilliseconds) }
    } else {
      cell.contentConfiguration = content
    }
    // VoiceOver 一次读出标题和用户名
    cell.accessibilityLabel = [content.text, content.secondaryText].compactMap { $0 }
      .joined(separator: ", ")
    cell.accessibilityTraits = .button
    return cell
  }

  override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
    tableView.deselectRow(at: indexPath, animated: true)
    onSelect?(shown.sections[indexPath.section].entries[indexPath.row])
  }
}

/// 验证码列表的一行：左边标题和用户名，右边当前验证码，下面是剩余秒数。超大字号时右边的
/// 内容放到下面，免得挤掉标题。
final class OneTimeCodeCell: UITableViewCell {
  /// 剩余这么多秒时倒计时变红，提醒快换了。
  private static let expiringSeconds: Int64 = 5

  private let listContent = UIListContentView(configuration: .subtitleCell())
  let codeLabel = UILabel()
  let secondsLabel = UILabel()
  private let codeStack = UIStackView()
  private let rowStack = UIStackView()
  private var totp: TotpConfig?

  override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
    super.init(style: style, reuseIdentifier: reuseIdentifier)
    codeLabel.font = Self.digitFont(.title3, weight: .semibold)
    codeLabel.textColor = .label
    secondsLabel.font = Self.digitFont(.footnote, weight: .regular)
    for label in [codeLabel, secondsLabel] {
      label.adjustsFontForContentSizeCategory = true
      label.adjustsFontSizeToFitWidth = true
      label.minimumScaleFactor = 0.5
      // 放不下时截标题，不截验证码
      label.setContentCompressionResistancePriority(.required, for: .horizontal)
      label.setContentHuggingPriority(.required, for: .horizontal)
    }
    codeStack.axis = .vertical
    codeStack.spacing = 2
    codeStack.addArrangedSubview(codeLabel)
    codeStack.addArrangedSubview(secondsLabel)
    codeStack.isLayoutMarginsRelativeArrangement = true

    rowStack.addArrangedSubview(listContent)
    rowStack.addArrangedSubview(codeStack)
    rowStack.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(rowStack)
    NSLayoutConstraint.activate([
      rowStack.topAnchor.constraint(equalTo: contentView.topAnchor),
      rowStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
      rowStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
      rowStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
    ])
    updateAxis()
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) is not supported")
  }

  override func traitCollectionDidChange(_ previous: UITraitCollection?) {
    super.traitCollectionDidChange(previous)
    updateAxis()
  }

  override func layoutMarginsDidChange() {
    super.layoutMarginsDidChange()
    updateMargins()
  }

  override func prepareForReuse() {
    super.prepareForReuse()
    totp = nil
  }

  func configure(content: UIListContentConfiguration, totp: TotpConfig) {
    listContent.configuration = content
    self.totp = totp
    updateMargins()
  }

  func refresh(atMilliseconds milliseconds: Int64) {
    guard let totp = totp else { return }
    let code = totp.code(atMilliseconds: milliseconds)
    let seconds = totp.secondsLeft(atMilliseconds: milliseconds)
    codeLabel.text = Self.grouped(code)
    secondsLabel.text = AutofillStrings.secondsLeft(seconds)
    secondsLabel.textColor = seconds <= Self.expiringSeconds ? .systemRed : .secondaryLabel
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

  private func updateAxis() {
    let vertical = traitCollection.preferredContentSizeCategory.isAccessibilityCategory
    rowStack.axis = vertical ? .vertical : .horizontal
    rowStack.alignment = vertical ? .fill : .center
    codeStack.alignment = vertical ? .leading : .trailing
    updateMargins()
  }

  /// 左右边距跟系统给这一行的一致，才能和分隔线、分组标题、密码列表对齐（各版本 iOS 的值不同）。
  private func updateMargins() {
    let vertical = rowStack.axis == .vertical
    let row = contentView.directionalLayoutMargins
    codeStack.directionalLayoutMargins = NSDirectionalEdgeInsets(
      top: vertical ? 0 : 8, leading: vertical ? row.leading : 0,
      bottom: vertical ? 12 : 8, trailing: row.trailing)
    guard var content = listContent.configuration as? UIListContentConfiguration,
      content.directionalLayoutMargins.leading != row.leading
    else { return }
    content.directionalLayoutMargins.leading = row.leading
    listContent.configuration = content
  }

  /// 数字等宽，倒计时跳动时不左右晃。
  private static func digitFont(_ style: UIFont.TextStyle, weight: UIFont.Weight) -> UIFont {
    let size = UIFontDescriptor.preferredFontDescriptor(
      withTextStyle: style, compatibleWith: UITraitCollection(preferredContentSizeCategory: .large)
    ).pointSize
    return UIFontMetrics(forTextStyle: style).scaledFont(
      for: .monospacedDigitSystemFont(ofSize: size, weight: weight))
  }
}

extension Date {
  /// 当前 Unix 时间（毫秒），算验证码用。
  static var nowMilliseconds: Int64 { Int64(Date().timeIntervalSince1970 * 1000) }
}
