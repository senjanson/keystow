import XCTest

/// 解锁失败记录 `vault.db.throttle`，规则对照 session_manager.dart 和
/// unlock_throttle_store.dart。
final class AutofillThrottleTests: AutofillTestCase {
  private var now = Date(timeIntervalSince1970: 1_765_432_100)
  private var store: UnlockThrottleStore!
  private var throttle: UnlockThrottle!

  private var nowMs: Int64 { Int64(now.timeIntervalSince1970 * 1000) }

  override func setUpWithError() throws {
    try super.setUpWithError()
    store = UnlockThrottleStore(fileURL: files.unlockThrottle)
    throttle = UnlockThrottle(store: store, now: { [unowned self] in self.now })
  }

  // MARK: - 每一档的等待时间

  func testEachBackoffTier() {
    // 第 1-4 次不用等；第 5 次起 30 秒、1 分钟、5 分钟，之后一直 15 分钟
    let expected: [TimeInterval?] = [nil, nil, nil, nil, 30, 60, 300, 900, 900, 900]
    for (index, wait) in expected.enumerated() {
      throttle.recordFailure()
      XCTAssertEqual(store.read().failures, index + 1)
      XCTAssertEqual(throttle.waitRemaining(), wait, "第 \(index + 1) 次输错")
      if let wait = wait {
        XCTAssertEqual(store.read().blockedUntilMs, nowMs + Int64(wait * 1000))
        // 等完了才能再试；下一次失败从这个时间点往后算
        now = now.addingTimeInterval(wait)
        XCTAssertNil(throttle.waitRemaining())
      } else {
        XCTAssertNil(store.read().blockedUntilMs)
      }
    }
  }

  func testWaitingCountsDown() {
    for _ in 0..<5 { throttle.recordFailure() }
    XCTAssertEqual(throttle.waitRemaining(), 30)
    now = now.addingTimeInterval(10.5)
    XCTAssertEqual(throttle.waitRemaining()!, 19.5, accuracy: 0.001)
    now = now.addingTimeInterval(19.5)
    XCTAssertNil(throttle.waitRemaining())
  }

  func testSuccessClearsRecord() {
    for _ in 0..<6 { throttle.recordFailure() }
    XCTAssertTrue(fileExists(files.unlockThrottle))
    throttle.recordSuccess()
    XCTAssertFalse(fileExists(files.unlockThrottle))
    XCTAssertEqual(store.read(), .none)
    XCTAssertNil(throttle.waitRemaining())
    // 没有文件时再清一次也不出错
    throttle.recordSuccess()
    // 清零后从头算
    throttle.recordFailure()
    XCTAssertEqual(store.read(), UnlockThrottleState(failures: 1, blockedUntilMs: nil))
  }

  func testClockMovedBackIsClampedToLongestWait() throws {
    let farFuture = nowMs + 3 * 60 * 60 * 1000
    try store.write(UnlockThrottleState(failures: 7, blockedUntilMs: farFuture))
    XCTAssertEqual(throttle.waitRemaining(), 900)
    // 截止时间改写成从现在起 15 分钟，次数不变
    XCTAssertEqual(store.read(), UnlockThrottleState(failures: 7, blockedUntilMs: nowMs + 900_000))
  }

  func testExpiredDeadlineNeedsNoWait() throws {
    try store.write(UnlockThrottleState(failures: 9, blockedUntilMs: 0))
    XCTAssertNil(throttle.waitRemaining())
    // 次数还在，下一次输错直接按最长一档
    throttle.recordFailure()
    XCTAssertEqual(store.read().failures, 10)
    XCTAssertEqual(throttle.waitRemaining(), 900)
  }

  // MARK: - 文件格式

  func testWritesSameJSONAsMainApp() throws {
    try store.write(UnlockThrottleState(failures: 6, blockedUntilMs: 1_765_432_100_000))
    let raw = try String(contentsOf: files.unlockThrottle, encoding: .utf8)
    // 整数不能写成 6.0，主 App 也认，但保持一致
    XCTAssertFalse(raw.contains("."), raw)
    let json = try readJSON(files.unlockThrottle)
    XCTAssertEqual(json["failures"] as? Int, 6)
    XCTAssertEqual(json["blockedUntil"] as? Int64, 1_765_432_100_000)

    try store.write(UnlockThrottleState(failures: 2, blockedUntilMs: nil))
    let noWait = try readJSON(files.unlockThrottle)
    XCTAssertEqual(noWait["failures"] as? Int, 2)
    XCTAssertNil(noWait["blockedUntil"], "不用等时不写 blockedUntil")
  }

  func testReadsMainAppFormat() throws {
    try write(#"{"failures":6,"blockedUntil":1765432100000}"#, to: files.unlockThrottle)
    XCTAssertEqual(store.read(), UnlockThrottleState(failures: 6, blockedUntilMs: 1_765_432_100_000))
  }

  func testAtomicWriteLeavesNoTemporaryFile() throws {
    try write("garbage", to: store.temporaryURL)
    try store.write(UnlockThrottleState(failures: 1))
    try store.write(UnlockThrottleState(failures: 2))
    XCTAssertFalse(fileExists(store.temporaryURL))
    XCTAssertEqual(store.temporaryURL.lastPathComponent, "vault.db.throttle.tmp")
    XCTAssertEqual(store.read().failures, 2)
  }

  func testMissingFileMeansNoFailures() {
    XCTAssertEqual(store.read(), .none)
    XCTAssertNil(throttle.waitRemaining())
    XCTAssertFalse(fileExists(files.unlockThrottle), "读取不会建文件")
  }

  func testBrokenContentsCountAsNoFailures() throws {
    for raw in ["", "not json", "[1,2]", #""text""#, "42", "null"] {
      try write(raw, to: files.unlockThrottle)
      XCTAssertEqual(store.read(), .none, raw)
      XCTAssertNil(throttle.waitRemaining(), raw)
    }
    // 之后还能正常写入
    throttle.recordFailure()
    XCTAssertEqual(store.read(), UnlockThrottleState(failures: 1))
  }

  func testWrongFieldTypes() throws {
    let cases: [(String, UnlockThrottleState)] = [
      (#"{"failures":"six","blockedUntil":null}"#, .none),
      (#"{"failures":-3}"#, .none),
      (#"{"failures":0,"blockedUntil":"soon"}"#, .none),
      // JSON 的 true 不是数字（JSONSerialization 会把它当成 1）
      (#"{"failures":true,"blockedUntil":false}"#, .none),
      // 带小数点的数字也认，向零截断
      (
        #"{"failures":6.0,"blockedUntil":1765432100000.0}"#,
        UnlockThrottleState(failures: 6, blockedUntilMs: 1_765_432_100_000)
      ),
      (#"{"failures":6.9,"blockedUntil":-5}"#, UnlockThrottleState(failures: 6, blockedUntilMs: -5)),
      (#"{"failures":0.5}"#, .none),
      // 超出 64 位时和 Dart 的 toInt() 一样截到上限
      (
        #"{"failures":1e30,"blockedUntil":1e30}"#,
        UnlockThrottleState(failures: Int.max, blockedUntilMs: Int64.max)
      ),
      (#"{"other":1}"#, .none),
    ]
    for (raw, expected) in cases {
      try write(raw, to: files.unlockThrottle)
      XCTAssertEqual(store.read(), expected, raw)
    }
  }

  func testHugeValuesDoNotCrash() throws {
    try write(#"{"failures":1e30,"blockedUntil":1e30}"#, to: files.unlockThrottle)
    XCTAssertEqual(throttle.waitRemaining(), 900)
    throttle.recordFailure()
    XCTAssertEqual(store.read().failures, Int.max)
    XCTAssertEqual(throttle.waitRemaining(), 900)

    try write(#"{"failures":1,"blockedUntil":-1e30}"#, to: files.unlockThrottle)
    XCTAssertNil(throttle.waitRemaining())
  }
}
