import XCTest

@testable import Keystow

/// 菜单栏小窗收到按键、点击和 Dart 端的推送之后做什么。
final class QuickPanelModelTests: XCTestCase {
  private var model: QuickPanelModel!
  private var sent: [(method: String, args: Any?)] = []

  override func setUp() {
    sent = []
    model = QuickPanelModel()
    model.send = { [unowned self] in self.sent.append(($0, $1)) }
    model.reset()
    model.update(["status": "unlocked"])
    push("", ["recent1", "recent2"])
    sent = []
  }

  private func push(_ query: String, _ ids: [String], secondary: String? = "复制验证码") {
    model.update([
      "query": query,
      "items": ids.map { id -> [String: Any] in
        var item = ["id": id, "title": id, "action": "复制密码"]
        item["secondary"] = secondary
        return item
      },
    ])
  }

  /// 发给 Dart 的操作：条目和是不是第二种操作
  private var activated: [String] {
    sent.filter { $0.method == "activate" }.map {
      let args = $0.args as! [String: Any]
      return "\(args["id"]!)\(args["secondary"] as! Bool ? "+" : "")"
    }
  }

  // MARK: - 锁定后搜索框和列表一致（A21）

  func testLockClearsSearch() {
    model.query = "github"
    push("github", ["github"])
    model.update(["status": "locked"])
    XCTAssertEqual(model.query, "")
    XCTAssertEqual(sent.last?.method, "query")
    XCTAssertEqual(sent.last?.args as? String, "", "Dart 端也要知道清空了")

    model.update(["status": "unlocked"])
    model.submit(secondary: false)
    XCTAssertEqual(activated, [], "新的条目还没到")
    push("", ["recent1"])
    XCTAssertEqual(activated, ["recent1"])
  }

  // MARK: - 列表没跟上时按回车（A51）

  func testEnterWaitsForMatchingItems() {
    model.query = "ban"
    model.query = "bank"
    model.submit(secondary: false)
    XCTAssertEqual(activated, [])
    push("ban", ["banana"])
    XCTAssertEqual(activated, [], "这是上一个搜索词的结果")
    push("bank", ["bank", "bank2"])
    XCTAssertEqual(activated, ["bank"])
    push("bank", ["bank", "bank2"])
    XCTAssertEqual(activated, ["bank"], "只做一次")
  }

  func testArrowsAndCommandWaitToo() {
    model.query = "bank"
    model.move(1)
    model.submit(secondary: true)
    push("bank", ["bank", "bank2"])
    XCTAssertEqual(activated, ["bank2+"])
  }

  func testWaitingKeysRunInOrder() {
    model.query = "bank"
    model.move(-1)
    model.move(1)
    model.submit(secondary: false)
    model.move(1)
    push("bank", ["bank", "bank2", "bank3"])
    XCTAssertEqual(activated, ["bank2"], "第一条再往上还是第一条；回车之后按的不影响它")
  }

  func testClickCancelsWaitingEnter() {
    model.query = "bank"
    model.submit(secondary: false)
    model.click(model.items[1])
    push("bank", ["bank"])
    XCTAssertEqual(activated, ["recent2"])
  }

  func testCopyingAClipCancelsWaitingEnter() {
    model.update(["clips": [["text": "剪贴板"]]])
    model.query = "bank"
    model.submit(secondary: false)
    model.copyClip(model.clips[0])
    push("bank", ["bank"])
    XCTAssertEqual(activated, [])
    XCTAssertEqual(sent.last?.method, "copyClip")
  }

  /// 三次的结果都已经发出来了，旧词的那次不能打乱选中的条目
  func testLateResultsOfAnotherQueryAreIgnored() {
    model.query = "bank"
    model.query = "banks"
    model.query = "bank"
    model.move(1)
    push("bank", ["bank", "bank2"])
    push("banks", ["banks"])
    push("bank", ["bank", "bank2"])
    model.submit(secondary: false)
    XCTAssertEqual(activated, ["bank2"])
  }

  /// 改成别的词又马上改回来，Dart 只推送最后一次的结果
  func testRetypingTheSameQueryStartsOver() {
    model.query = "bank"
    push("bank", ["bank", "bank2"])
    model.move(1)
    model.query = "banks"
    model.query = "bank"
    model.submit(secondary: false)
    XCTAssertEqual(activated, [], "新的条目还没到")
    push("bank", ["bank", "bank2"])
    XCTAssertEqual(activated, ["bank"])
  }

  func testTypingMoreOrClosingCancelsWaitingEnter() {
    model.query = "bank"
    model.submit(secondary: false)
    model.query = "banks"
    push("banks", ["banks"])
    XCTAssertEqual(activated, [])

    model.query = "x"
    model.submit(secondary: false)
    model.reset()
    push("", ["recent1"])
    XCTAssertEqual(activated, [])
  }

  func testEnterWithUpToDateItems() {
    model.query = "bank"
    push("bank", ["bank", "bank2"])
    model.move(1)
    // 列表自己变了，保持选中的那一条
    push("bank", ["new", "bank", "bank2"])
    model.submit(secondary: false)
    XCTAssertEqual(activated, ["bank2"])
  }

  // MARK: - 点击和显示的提示一致（D32）

  func testClickFollowsTheShownHint() {
    model.click(model.items[0])
    model.commandDown = true
    model.click(model.items[1])
    push("", ["card"], secondary: nil)
    model.click(model.items[0])
    XCTAssertEqual(activated, ["recent1", "recent2+", "card"])
  }

  // MARK: - 等待倒计时不清密码（A52）

  func testCountdownKeepsPassword() {
    model.update(["status": "locked"])
    model.password = "wrong"
    model.update(["message": "密码不对", "error": true, "clearPassword": true])
    XCTAssertEqual(model.password, "")
    model.password = "next"
    model.update(["message": "还要等 20 秒", "error": true])
    XCTAssertEqual(model.password, "next")
    XCTAssertTrue(model.messageIsError)
  }
}

/// 导出的文件写到选中的位置（C91）。
final class ExportFilesTests: XCTestCase {
  /// 导出：盖掉旧文件，只有自己能读；写不进去时报错，旧文件还在
  func testExportWrite() throws {
    let fm = FileManager.default
    let dir = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try fm.createDirectory(at: dir, withIntermediateDirectories: true)
    defer {
      try? fm.setAttributes([.posixPermissions: 0o700], ofItemAtPath: dir.path)
      try? fm.removeItem(at: dir)
    }
    let file = dir.appendingPathComponent("a.pvbak")
    try Data("old".utf8).write(to: file)

    try ExportFiles.write(Data("new".utf8), to: file)
    XCTAssertEqual(try Data(contentsOf: file), Data("new".utf8))
    let mode = try fm.attributesOfItem(atPath: file.path)[.posixPermissions] as? Int
    XCTAssertEqual(mode, 0o600)
    XCTAssertEqual(try fm.contentsOfDirectory(atPath: dir.path), ["a.pvbak"])

    try fm.setAttributes([.posixPermissions: 0o500], ofItemAtPath: dir.path)
    XCTAssertThrowsError(try ExportFiles.write(Data("x".utf8), to: file))
    XCTAssertEqual(try Data(contentsOf: file), Data("new".utf8))
  }
}
