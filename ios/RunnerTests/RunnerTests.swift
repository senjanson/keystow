import UIKit
import XCTest

@testable import Runner

/// 复制的密码：清的时候只比较变化计数，不读内容
class RunnerTests: XCTestCase {
  private var board: UIPasteboard!

  override func setUp() {
    board = UIPasteboard.withUniqueName()
  }

  override func tearDown() {
    UIPasteboard.remove(withName: board.name)
  }

  func testClearsOwnText() {
    let sensitive = SensitivePasteboard(board)
    sensitive.write("secret", expireSeconds: 30)
    XCTAssertEqual(board.string, "secret")
    sensitive.clearOwned()
    XCTAssertFalse(board.hasStrings)
  }

  func testKeepsTextCopiedLater() {
    let sensitive = SensitivePasteboard(board)
    sensitive.write("secret", expireSeconds: 30)
    board.string = "from another app"
    sensitive.clearOwned()
    XCTAssertEqual(board.string, "from another app")
  }

  func testClearsOnlyOnce() {
    let sensitive = SensitivePasteboard(board)
    sensitive.write("secret", expireSeconds: 30)
    sensitive.clearOwned()
    board.string = "later"
    sensitive.clearOwned()
    XCTAssertEqual(board.string, "later")
  }
}
