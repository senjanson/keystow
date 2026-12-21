import UIKit

/// 登录条目列表：匹配当前网站的一组排前面，其余的在“其他登录”；顶部可搜索。
/// 每行显示标题和用户名，选中后交给 `onSelect`。只拿到 `LoginEntry`，没有明文密码。
final class CredentialListViewController: UITableViewController, UISearchResultsUpdating {
  var onSelect: ((LoginEntry) -> Void)?
  var onCancel: (() -> Void)?

  private let list: LoginList
  private let domains: [String]
  private(set) var shown: LoginList
  private let searchController = UISearchController(searchResultsController: nil)
  private let emptyLabel = UILabel()
  /// 表格的 backgroundView 拿不到导航栏和搜索栏的安全区，顶部距离按 adjustedContentInset 手动算。
  private var emptyTopConstraint: NSLayoutConstraint?

  init(list: LoginList, domains: [String]) {
    self.list = list
    self.domains = domains
    self.shown = list
    super.init(style: .insetGrouped)
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) is not supported")
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    title = AutofillStrings.listTitle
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
    tableView.keyboardDismissMode = .onDrag

    emptyLabel.font = .preferredFont(forTextStyle: .body)
    emptyLabel.adjustsFontForContentSizeCategory = true
    emptyLabel.textColor = .secondaryLabel
    emptyLabel.textAlignment = .center
    emptyLabel.numberOfLines = 0
    updateEmptyState()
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
      list.isEmpty || trimmed.isEmpty ? AutofillStrings.noLogins : AutofillStrings.noResults(trimmed)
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
    let cell = tableView.dequeueReusableCell(withIdentifier: Self.cellID, for: indexPath)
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
    cell.contentConfiguration = content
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
