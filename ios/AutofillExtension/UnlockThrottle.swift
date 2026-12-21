import Foundation

/// 连续输错主密码的次数和下次允许尝试的时间，对应 unlock_throttle_store.dart 的
/// `UnlockThrottleState`。
struct UnlockThrottleState: Equatable {
  static let none = UnlockThrottleState()

  var failures: Int = 0
  /// 毫秒时间戳，在这之前不能再试；nil 表示不用等。
  var blockedUntilMs: Int64?
}

/// 读写解锁失败记录 `vault.db.throttle`，格式和 unlock_throttle_store.dart 一致：
/// `{"failures": 6, "blockedUntil": 1765432100000}`，不用等时没有 `blockedUntil`，
/// 没输错过时文件不存在。主 App 和扩展共用这一份，同时写时后写的生效。
///
/// 扩展读不到主 App 的 SharedPreferences，旧版本留在那里的计数由主 App 负责搬进文件。
final class UnlockThrottleStore {
  let fileURL: URL
  private let fileManager: FileManager

  init(fileURL: URL, fileManager: FileManager = .default) {
    self.fileURL = fileURL
    self.fileManager = fileManager
  }

  var temporaryURL: URL { URL(fileURLWithPath: fileURL.path + ".tmp") }

  /// 不抛异常：文件不在、读不了或内容坏了都当没输错过，不能因为这份记录把解锁卡死。
  /// （主 App 在这些情况下退回 SharedPreferences 里的旧值，扩展没有旧值可退。）
  func read() -> UnlockThrottleState {
    guard let data = try? Data(contentsOf: fileURL) else { return .none }
    return Self.decode(data) ?? .none
  }

  /// 原子写入：写临时文件并落盘，再 rename 覆盖。
  func write(_ state: UnlockThrottleState) throws {
    var object: [String: Any] = ["failures": state.failures]
    if let blockedUntil = state.blockedUntilMs {
      object["blockedUntil"] = blockedUntil
    }
    let data = try JSONSerialization.data(withJSONObject: object)

    let tmp = temporaryURL
    guard fileManager.createFile(atPath: tmp.path, contents: nil) else {
      throw CocoaError(.fileWriteUnknown)
    }
    let handle = try FileHandle(forWritingTo: tmp)
    do {
      try handle.write(contentsOf: data)
      try handle.synchronize()
      try handle.close()
    } catch {
      try? handle.close()
      throw error
    }
    // rename(2) 会原子地替换已有文件；FileManager.moveItem 遇到已有文件会失败
    guard rename(tmp.path, fileURL.path) == 0 else {
      throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
    }
  }

  /// 解锁成功后删掉文件。
  func clear() throws {
    do {
      try fileManager.removeItem(at: fileURL)
    } catch let error as CocoaError where error.code == .fileNoSuchFile {
      return
    }
  }

  /// 照 unlock_throttle_store.dart 的 `_decode`：不是 JSON 对象时返回 nil；
  /// `failures` 是大于 0 的数字才算，否则是 0；`blockedUntil` 是数字才算，否则不用等。
  /// 数字可能带小数点（向零截断）。
  static func decode(_ data: Data) -> UnlockThrottleState? {
    guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
      return nil
    }
    var state = UnlockThrottleState()
    if let failures = StrictJSON.number(object["failures"]), failures.doubleValue > 0 {
      state.failures = Int(StrictJSON.clampedInt64(failures))
    }
    if let blockedUntil = StrictJSON.number(object["blockedUntil"]) {
      state.blockedUntilMs = StrictJSON.clampedInt64(blockedUntil)
    }
    return state
  }
}

/// 解锁失败次数限制，规则和 session_manager.dart 完全一致：
/// - 前 4 次输错不用等；第 5 次起每次输错依次等 30 秒、1 分钟、5 分钟，之后都是 15 分钟；
/// - 只有主密码错（验证块对不上）才算一次；
/// - 等待期间不能试主密码，面容不受限制；
/// - 主密码或面容解锁成功后删掉记录；
/// - 时间被调回去导致剩余时间超过最长一档时，截止时间改成从现在起最长一档。
///
/// 读写失败都不抛：记不下来不能影响解锁结果。
final class UnlockThrottle {
  static let freeAttempts = 5
  static let backoff: [TimeInterval] = [30, 60, 5 * 60, 15 * 60]

  private let store: UnlockThrottleStore
  private let now: () -> Date

  init(store: UnlockThrottleStore, now: @escaping () -> Date = Date.init) {
    self.store = store
    self.now = now
  }

  /// 现在还要等多久才能再试主密码，不用等时返回 nil。
  func waitRemaining() -> TimeInterval? {
    let state = store.read()
    guard let until = state.blockedUntilMs else { return nil }
    let nowMs = currentMs()
    if until <= nowMs { return nil }
    // until > nowMs，溢出只可能是差值超过 Int64 上限，当作超过最长一档
    let (remaining, overflow) = until.subtractingReportingOverflow(nowMs)
    let maxMs = Self.milliseconds(Self.backoff.last!)
    if !overflow && remaining <= maxMs {
      return TimeInterval(remaining) / 1000
    }
    // 时间被调回去时剩余时间会大得离谱：截止时间改成从现在起最长一档，
    // 不然提示等 15 分钟，等完了还是解不开
    try? store.write(
      UnlockThrottleState(failures: state.failures, blockedUntilMs: nowMs + maxMs))
    return Self.backoff.last!
  }

  /// 主密码输错一次。
  func recordFailure() {
    let previous = store.read().failures
    // 主 App 在 Int64 上限时会溢出成负数；这里停在上限，照样按最长一档等
    let failures = previous == Int.max ? Int.max : previous + 1
    var blockedUntil: Int64?
    if failures >= Self.freeAttempts {
      let step = min(max(failures - Self.freeAttempts, 0), Self.backoff.count - 1)
      blockedUntil = currentMs() + Self.milliseconds(Self.backoff[step])
    }
    try? store.write(UnlockThrottleState(failures: failures, blockedUntilMs: blockedUntil))
  }

  /// 主密码或面容解锁成功。
  func recordSuccess() {
    try? store.clear()
  }

  private func currentMs() -> Int64 {
    Int64((now().timeIntervalSince1970 * 1000).rounded(.down))
  }

  private static func milliseconds(_ interval: TimeInterval) -> Int64 {
    Int64(interval * 1000)
  }
}
