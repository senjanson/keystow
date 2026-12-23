import UIKit
import XCTest

/// 列表界面：分组标题、行内容、搜索、空状态，以及浅色、深色、超大字号截图（结果包附件）。
final class AutofillListScreenTests: XCTestCase {
  private let host = ScreenHost()

  override func tearDown() {
    host.tearDown()
    super.tearDown()
  }

  private func entry(
    _ id: String, _ title: String, _ username: String, _ url: String, _ updatedAt: Int64
  ) -> LoginEntry {
    LoginEntry(
      id: id, title: title, username: username, urls: [url], updatedAt: updatedAt,
      encryptedData: "")
  }

  private var sampleEntries: [LoginEntry] {
    [
      entry("1", "Example", "user@example.com", "example.com", 90),
      entry("2", "Example (work)", "me@company.com", "https://login.example.com", 80),
      entry("3", "My Bank", "alice", "bank.com", 70),
      entry("4", "Forum", "carol", "forum.dev", 60),
      entry("5", "", "no-title@mail.com", "mail.com", 50),
      entry("6", "Shop", "", "shop.com", 40),
    ]
  }

  private func show(
    _ entries: [LoginEntry], domains: [String] = ["login.example.com"],
    style: UIUserInterfaceStyle = .light, size: UIContentSizeCategory = .large
  ) throws -> CredentialListViewController {
    let list = CredentialListViewController(
      list: LoginList(entries: entries, domains: domains), domains: domains)
    try host.show(UINavigationController(rootViewController: list), style: style, size: size)
    return list
  }

  private func search(_ list: CredentialListViewController, _ query: String) {
    list.header.searchField.text = query
    list.header.searchField.sendActions(for: .editingChanged)
    spin(0.2)
  }

  private func cellTexts(_ list: CredentialListViewController) -> [[String?]] {
    list.tableView.layoutIfNeeded()
    return (0..<list.tableView.numberOfSections).map { section in
      (0..<list.tableView.numberOfRows(inSection: section)).map { row in
        let cell = list.tableView(list.tableView, cellForRowAt: IndexPath(row: row, section: section))
        guard let login = cell as? LoginCell else { return nil }
        return [login.titleLabel, login.usernameLabel].filter { !$0.isHidden }
          .compactMap(\.text).joined(separator: " / ")
      }
    }
  }

  private var emptyText: (CredentialListViewController) -> String? = { list in
    list.tableView.backgroundView.flatMap { allSubviews(of: UILabel.self, in: $0).first?.text }
  }

  /// 空状态文字必须在搜索框下面，不能叠在一起（超大字号时尤其容易压上去）。
  private func assertEmptyLabelBelowHeader(
    _ list: CredentialListViewController, file: StaticString = #filePath, line: UInt = #line
  ) throws {
    let window = try XCTUnwrap(host.window, file: file, line: line)
    window.layoutIfNeeded()
    let background = try XCTUnwrap(list.tableView.backgroundView, file: file, line: line)
    background.layoutIfNeeded()
    let label = try XCTUnwrap(allSubviews(of: UILabel.self, in: background).first, file: file, line: line)
    let labelFrame = label.convert(label.bounds, to: window)
    let headerFrame = list.header.convert(list.header.bounds, to: window)
    XCTAssertGreaterThanOrEqual(
      labelFrame.minY, headerFrame.maxY, "空状态文字压在搜索框上", file: file, line: line)
  }

  func testSectionsRowsAndSelection() throws {
    let list = try show(sampleEntries)
    XCTAssertEqual(list.tableView.numberOfSections, 2)
    XCTAssertEqual(
      list.tableView(list.tableView, titleForHeaderInSection: 0),
      AutofillStrings.suggestedSection(for: "login.example.com"))
    XCTAssertEqual(
      list.tableView(list.tableView, titleForHeaderInSection: 1), AutofillStrings.otherSection)
    XCTAssertEqual(
      cellTexts(list),
      [
        ["Example / user@example.com", "Example (work) / me@company.com"],
        ["My Bank / alice", "Forum / carol", "no-title@mail.com", "Shop"],
      ])
    XCTAssertNil(emptyText(list))
    let looks = (0..<2).map { section in
      (list.tableView(list.tableView, cellForRowAt: IndexPath(row: 0, section: section))
        as? LoginCell)?.look
    }
    XCTAssertEqual(looks, [.tile, .row], "匹配当前网站的用整块色板")
    let header =
      list.tableView(list.tableView, viewForHeaderInSection: 0) as? LoginSectionHeader
    XCTAssertEqual(header?.label.text, AutofillStrings.suggestedSection(for: "login.example.com"))

    var selected: [String] = []
    list.onSelect = { selected.append($0.id) }
    list.tableView(list.tableView, didSelectRowAt: IndexPath(row: 0, section: 1))
    XCTAssertEqual(selected, ["3"])
    host.screenshot("list-light", in: self)
  }

  /// 按真实流程从别的页面带动画换过来，标题要真的画在导航栏和搜索框之间。
  func testTitleShowsAfterReplacingScreen() throws {
    for (kind, size) in [
      (CredentialKind.password, UIContentSizeCategory.large),
      (.oneTimeCode, .accessibilityExtraExtraExtraLarge),
    ] {
      let navigation = UINavigationController(rootViewController: UIViewController())
      try host.show(navigation, size: size)
      let list = CredentialListViewController(
        list: LoginList(entries: sampleEntries, domains: []), domains: [], kind: kind)
      navigation.setViewControllers([list], animated: true)
      spin(0.8)
      let window = try XCTUnwrap(host.window)
      window.layoutIfNeeded()
      let label = list.header.titleLabel
      XCTAssertEqual(
        label.text, kind == .password ? AutofillStrings.listTitle : AutofillStrings.codeListTitle)
      let frame = label.convert(label.bounds, to: window)
      let bar = navigation.navigationBar.convert(navigation.navigationBar.bounds, to: window)
      let field = list.header.searchField
      let fieldFrame = field.convert(field.bounds, to: window)
      XCTAssertTrue(window.bounds.contains(frame), "标题超出屏幕：\(frame)")
      XCTAssertGreaterThan(frame.height, 30)
      XCTAssertGreaterThanOrEqual(frame.minY, bar.maxY - 0.5, "标题被导航栏盖住")
      XCTAssertGreaterThan(fieldFrame.minY, frame.maxY, "搜索框压住标题")
      XCTAssertGreaterThan(list.tableView.frame.height, 200, "列表没有位置了")
      host.tearDown()
    }
  }

  func testNoMatchShowsAllLogins() throws {
    let list = try show(sampleEntries, domains: ["nothing.org"])
    XCTAssertEqual(list.tableView.numberOfSections, 1)
    XCTAssertEqual(
      list.tableView(list.tableView, titleForHeaderInSection: 0), AutofillStrings.allSection)
  }

  func testSearchAndNoResults() throws {
    let list = try show(sampleEntries, style: .dark)
    search(list, "BANK")
    XCTAssertEqual(cellTexts(list), [["My Bank / alice"]])
    XCTAssertEqual(list.tableView(list.tableView, titleForHeaderInSection: 0), AutofillStrings.allSection)
    host.screenshot("list-dark-search", in: self)

    search(list, "zzz")
    XCTAssertEqual(list.tableView.numberOfSections, 0)
    XCTAssertEqual(emptyText(list), AutofillStrings.noResults("zzz"))
    try assertEmptyLabelBelowHeader(list)
    host.screenshot("list-dark-no-results", in: self)

    search(list, "")
    XCTAssertEqual(list.tableView.numberOfSections, 2)
    XCTAssertNil(emptyText(list))
  }

  func testEmptyVault() throws {
    let list = try show([])
    XCTAssertEqual(list.tableView.numberOfSections, 0)
    XCTAssertEqual(emptyText(list), AutofillStrings.noLogins)
    try assertEmptyLabelBelowHeader(list)
    host.screenshot("list-light-empty", in: self)
  }

  func testLargestText() throws {
    let list = try show(sampleEntries, style: .dark, size: .accessibilityExtraExtraExtraLarge)
    let cell = try XCTUnwrap(list.tableView.visibleCells.first)
    XCTAssertGreaterThan(cell.bounds.height, 80, "超大字号时行高跟着变高")
    host.screenshot("list-dark-ax-xxxl", in: self)
    search(list, "zzz")
    try assertEmptyLabelBelowHeader(list)
    host.screenshot("list-dark-ax-xxxl-no-results", in: self)
  }

  // MARK: - 验证码

  private func showCodes(
    style: UIUserInterfaceStyle = .light, size: UIContentSizeCategory = .large
  ) throws -> CredentialListViewController {
    var entries = sampleEntries
    let uris = [
      "GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ",
      "otpauth://totp/x?secret=GEZDGNBVGY3TQOJQ&digits=8&period=60",
      "otpauth://totp/x?secret=GEZDGNBVGY3TQOJQ&digits=10",
    ]
    for index in entries.indices { entries[index].totp = TotpConfig(uris[index % uris.count]) }
    let list = CredentialListViewController(
      list: LoginList(entries: entries, domains: ["login.example.com"]),
      domains: ["login.example.com"], kind: .oneTimeCode)
    try host.show(UINavigationController(rootViewController: list), style: style, size: size)
    return list
  }

  func testCodesShowAndRefresh() throws {
    let list = try showCodes()
    XCTAssertEqual(list.title, AutofillStrings.codeListTitle)
    let cell = try XCTUnwrap(list.tableView.visibleCells.first as? OneTimeCodeCell)
    let config = try XCTUnwrap(list.shown.suggested[0].totp)

    cell.refresh(atMilliseconds: 59_000)
    XCTAssertEqual(cell.codeLabel.text, "287 082")
    XCTAssertEqual(cell.secondsLabel.text, AutofillStrings.secondsLeft(1))
    XCTAssertEqual(cell.secondsLabel.backgroundColor, KeywallColors.expiringFill, "快换时变红")
    XCTAssertEqual(cell.accessibilityValue, "2 8 7 0 8 2")
    XCTAssertEqual(cell.accessibilityLabel, "Example, user@example.com")

    // 定时器会把上面的旧时刻换成当前时刻
    XCTAssertTrue(
      spinUntil(timeout: 3) {
        cell.codeLabel.text
          == OneTimeCodeCell.grouped(config.code(atMilliseconds: Date.nowMilliseconds))
      }, "每秒刷新")
    host.screenshot("codes-light", in: self)

    list.stop()
    let shown = cell.codeLabel.text
    spin(1.3)
    XCTAssertEqual(cell.codeLabel.text, shown, "结束后不再用清零的密钥算")
  }

  func testCodesDarkAndLargestText() throws {
    _ = try showCodes(style: .dark)
    host.screenshot("codes-dark", in: self)
    host.tearDown()
    let list = try showCodes(size: .accessibilityExtraExtraExtraLarge)
    let cell = try XCTUnwrap(list.tableView.visibleCells.first as? OneTimeCodeCell)
    XCTAssertLessThanOrEqual(cell.codeLabel.bounds.width, cell.contentView.bounds.width)
    host.screenshot("codes-light-ax-xxxl", in: self)
  }

  func testNoCodes() throws {
    let list = CredentialListViewController(
      list: LoginList(entries: [], domains: []), domains: [], kind: .oneTimeCode)
    try host.show(UINavigationController(rootViewController: list))
    XCTAssertEqual(emptyText(list), AutofillStrings.noCodes)
  }

  func testLargestTextLight() throws {
    _ = try show(sampleEntries, style: .light, size: .accessibilityExtraExtraExtraLarge)
    host.screenshot("list-light-ax-xxxl", in: self)
  }

  func testVoiceOverReadsTitleAndUsername() throws {
    let list = try show(sampleEntries)
    let cell = try XCTUnwrap(list.tableView.visibleCells.first)
    let label = cell.accessibilityLabel ?? ""
    XCTAssertTrue(label.contains("Example") && label.contains("user@example.com"), label)
    XCTAssertTrue(cell.accessibilityTraits.contains(.button))
  }
}
