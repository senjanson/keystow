import UIKit

/// 登录条目列表：匹配当前网站的一组排前面，其余的在“其他登录”；顶部可搜索。
/// 每行显示标题和用户名，选中后交给 `onSelect`。只拿到 `LoginEntry`，没有明文密码。
/// 填验证码时每行还有当前验证码和剩余秒数，每秒刷新。行的样子在 LoginCells.swift。
final class CredentialListViewController: UIViewController, UITableViewDataSource,
  UITableViewDelegate
{
  var onSelect: ((LoginEntry) -> Void)?
  var onCancel: (() -> Void)?
  /// 在搜索框里打字。键盘上的触摸不经过扩展的界面，要单独报。
  var onActivity: (() -> Void)?

  private let list: LoginList
  private let domains: [String]
  private let kind: CredentialKind
  private var timer: Timer?
  private var isStopped = false
  private(set) var shown: LoginList
  let header = ListHeaderView()
  let tableView = UITableView(frame: .zero, style: .grouped)
  private let emptyLabel = UILabel()

  init(list: LoginList, domains: [String], kind: CredentialKind = .password) {
    self.list = list
    self.domains = domains
    self.kind = kind
    self.shown = list
    super.init(nibName: nil, bundle: nil)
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
    navigationItem.rightBarButtonItem = makeBrandItem()
    // 标题画在下面的 ListHeaderView 里，导航栏中间留空
    navigationItem.titleView = UIView()
    navigationItem.largeTitleDisplayMode = .never
    KeywallStyle.apply(
      to: navigationItem, ground: KeywallColors.bg, ink: KeywallColors.textPrimary)

    view.backgroundColor = KeywallColors.bg
    header.titleLabel.text = title
    header.onSearch = { [weak self] query in
      self?.onActivity?()
      self?.applySearch(query)
    }
    tableView.dataSource = self
    tableView.delegate = self
    header.translatesAutoresizingMaskIntoConstraints = false
    tableView.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(header)
    view.addSubview(tableView)
    // 没有键盘时列表铺到屏幕底边，键盘弹出时停在键盘上面
    if #available(iOS 17.0, *) { view.keyboardLayoutGuide.usesBottomSafeArea = false }
    NSLayoutConstraint.activate([
      header.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
      header.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      header.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      tableView.topAnchor.constraint(equalTo: header.bottomAnchor),
      tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      tableView.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor),
    ])

    tableView.backgroundColor = KeywallColors.bg
    tableView.separatorStyle = .none
    tableView.sectionHeaderTopPadding = 0
    tableView.estimatedRowHeight = 68
    tableView.estimatedSectionHeaderHeight = 52
    tableView.estimatedSectionFooterHeight = 0
    tableView.register(LoginCell.self, forCellReuseIdentifier: Self.cellID)
    tableView.register(OneTimeCodeCell.self, forCellReuseIdentifier: Self.codeCellID)
    tableView.keyboardDismissMode = .onDrag

    KeywallStyle.style(
      emptyLabel, font: KeywallFont.scaled(17, .semibold, .body),
      color: KeywallColors.textSecondary)
    emptyLabel.textAlignment = .center
    updateEmptyState()
  }

  /// 右上角的品牌名，不翻译，只是装饰。
  private func makeBrandItem() -> UIBarButtonItem {
    let label = UILabel()
    label.text = "Keystow"
    label.font = .systemFont(ofSize: 15, weight: .bold)
    label.textColor = KeywallColors.textTertiary
    label.isAccessibilityElement = false
    let item = UIBarButtonItem(customView: label)
    // iOS 26 起导航栏按钮自带玻璃底，这里不是按钮
    if #available(iOS 26.0, *) { item.hidesSharedBackground = true }
    return item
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

  private func updateEmptyState(query: String = "") {
    guard shown.isEmpty else {
      tableView.backgroundView = nil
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
    NSLayoutConstraint.activate([
      emptyLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 32),
      emptyLabel.leadingAnchor.constraint(equalTo: container.layoutMarginsGuide.leadingAnchor),
      emptyLabel.trailingAnchor.constraint(equalTo: container.layoutMarginsGuide.trailingAnchor),
    ])
    tableView.backgroundView = container
    UIAccessibility.post(notification: .layoutChanged, argument: emptyLabel)
  }

  // MARK: - 表格

  private static let cellID = "login"
  private static let codeCellID = "code"

  func numberOfSections(in tableView: UITableView) -> Int {
    shown.sections.count
  }

  func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    shown.sections[section].entries.count
  }

  func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int)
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

  func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int)
    -> UIView?
  {
    LoginSectionHeader(title: self.tableView(tableView, titleForHeaderInSection: section))
  }

  func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int)
    -> CGFloat
  {
    UITableView.automaticDimension
  }

  /// grouped 样式默认在每组下面留一段空白，间距已经算在标题里了。
  func tableView(_ tableView: UITableView, heightForFooterInSection section: Int)
    -> CGFloat
  {
    .leastNonzeroMagnitude
  }

  func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath)
    -> UITableViewCell
  {
    let section = shown.sections[indexPath.section]
    let entry = section.entries[indexPath.row]
    let cell = tableView.dequeueReusableCell(
      withIdentifier: entry.totp == nil ? Self.cellID : Self.codeCellID, for: indexPath)
    var text = entry.title.trimmingCharacters(in: .whitespacesAndNewlines)
    var secondaryText: String?
    if text.isEmpty {
      text = entry.username.isEmpty ? AutofillStrings.untitled : entry.username
    } else {
      secondaryText = entry.username.isEmpty ? nil : entry.username
    }
    (cell as? LoginCell)?.configure(
      title: text, username: secondaryText, itemId: entry.id, brandKey: entry.brandKey,
      look: section.kind == .suggested ? .tile : .row, isFirstInSection: indexPath.row == 0)
    if let cell = cell as? OneTimeCodeCell, let totp = entry.totp {
      cell.show(totp)
      if !isStopped { cell.refresh(atMilliseconds: Date.nowMilliseconds) }
    }
    // VoiceOver 一次读出标题和用户名
    cell.accessibilityLabel = [text, secondaryText].compactMap { $0 }.joined(separator: ", ")
    cell.accessibilityTraits = .button
    return cell
  }

  func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
    tableView.deselectRow(at: indexPath, animated: true)
    onSelect?(shown.sections[indexPath.section].entries[indexPath.row])
  }
}

/// 列表上方固定的大标题和搜索框。
/// 不用导航栏的大标题：从解锁页换过来时，系统只留出位置、不画字（iOS 27.2 实测）。
final class ListHeaderView: UIView, UITextFieldDelegate {
  let titleLabel = UILabel()
  let searchField = UITextField()
  var onSearch: ((String) -> Void)?
  private let searchBox = UIView()

  init() {
    super.init(frame: .zero)
    preservesSuperviewLayoutMargins = true
    KeywallStyle.style(
      titleLabel, font: KeywallFont.scaled(34, .black, .largeTitle, maximum: 44),
      color: KeywallColors.textPrimary)
    titleLabel.accessibilityTraits = .header

    // 头部固定不滚动，超大字号时限制一下，给列表留出位置
    let fieldFont = KeywallFont.scaled(17, .medium, .body, maximum: 30)
    searchField.borderStyle = .none
    searchField.font = fieldFont
    searchField.adjustsFontForContentSizeCategory = true
    searchField.textColor = KeywallColors.textPrimary
    searchField.tintColor = KeywallColors.accent
    searchField.attributedPlaceholder = NSAttributedString(
      string: AutofillStrings.searchPlaceholder,
      attributes: [.foregroundColor: KeywallColors.textTertiary])
    searchField.autocapitalizationType = .none
    searchField.autocorrectionType = .no
    searchField.spellCheckingType = .no
    searchField.returnKeyType = .search
    searchField.clearButtonMode = .whileEditing
    searchField.accessibilityTraits.insert(.searchField)
    searchField.delegate = self
    searchField.addAction(
      UIAction { [weak self] _ in self?.onSearch?(self?.searchField.text ?? "") },
      for: .editingChanged)

    let icon = UIImageView(
      image: UIImage(
        systemName: "magnifyingglass",
        withConfiguration: UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)))
    icon.tintColor = KeywallColors.textTertiary
    icon.setContentHuggingPriority(.required, for: .horizontal)
    icon.setContentCompressionResistancePriority(.required, for: .horizontal)

    searchBox.backgroundColor = KeywallColors.fillSubtle
    searchBox.layer.cornerRadius = 18
    searchBox.layer.cornerCurve = .continuous
    // 点到放大镜和边上的空白也能开始输入
    searchBox.addGestureRecognizer(
      UITapGestureRecognizer(target: self, action: #selector(focusSearch)))
    for child in [icon, searchField] {
      child.translatesAutoresizingMaskIntoConstraints = false
      searchBox.addSubview(child)
    }
    for child in [titleLabel, searchBox] {
      child.translatesAutoresizingMaskIntoConstraints = false
      addSubview(child)
    }
    NSLayoutConstraint.activate([
      titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 8),
      titleLabel.leadingAnchor.constraint(equalTo: layoutMarginsGuide.leadingAnchor),
      titleLabel.trailingAnchor.constraint(equalTo: layoutMarginsGuide.trailingAnchor),
      searchBox.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
      searchBox.leadingAnchor.constraint(equalTo: layoutMarginsGuide.leadingAnchor),
      searchBox.trailingAnchor.constraint(equalTo: layoutMarginsGuide.trailingAnchor),
      searchBox.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4),
      icon.leadingAnchor.constraint(equalTo: searchBox.leadingAnchor, constant: 16),
      icon.centerYAnchor.constraint(equalTo: searchBox.centerYAnchor),
      searchField.leadingAnchor.constraint(equalTo: icon.trailingAnchor, constant: 10),
      searchField.trailingAnchor.constraint(equalTo: searchBox.trailingAnchor, constant: -12),
      searchField.topAnchor.constraint(equalTo: searchBox.topAnchor),
      searchField.bottomAnchor.constraint(equalTo: searchBox.bottomAnchor),
      searchField.heightAnchor.constraint(greaterThanOrEqualToConstant: 50),
    ])
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) is not supported")
  }

  @objc private func focusSearch() { searchField.becomeFirstResponder() }

  func textFieldShouldReturn(_ textField: UITextField) -> Bool {
    textField.resignFirstResponder()
    return true
  }
}

extension Date {
  /// 当前 Unix 时间（毫秒），算验证码用。
  static var nowMilliseconds: Int64 { Int64(Date().timeIntervalSince1970 * 1000) }
}
