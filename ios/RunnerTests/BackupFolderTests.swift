import XCTest

@testable import Runner

final class BackupFolderTests: XCTestCase {
  private let vaultId = "0123456789ab"
  private let suite = "BackupFolderTests"
  private var root: URL!
  private var defaults: UserDefaults!
  private var folder: BackupFolder!
  private var picked: URL { root.appendingPathComponent("picked", isDirectory: true) }

  override func setUpWithError() throws {
    root = FileManager.default.temporaryDirectory
      .appendingPathComponent("folder-\(UUID().uuidString)", isDirectory: true)
    try FileManager.default.createDirectory(at: picked, withIntermediateDirectories: true)
    defaults = UserDefaults(suiteName: suite)
    defaults.removePersistentDomain(forName: suite)
    folder = BackupFolder(defaults: defaults)
  }

  override func tearDownWithError() throws {
    defaults.removePersistentDomain(forName: suite)
    try? FileManager.default.removeItem(at: root)
  }

  private func name(_ day: Int, _ hour: Int = 8) -> String {
    String(format: "pv_auto_u2026-12-%02dT%02d-00-00-000-0001_\(vaultId).pvbak", day, hour)
  }

  private func rotation(_ justWritten: String) -> BackupRotation {
    BackupRotation(vaultId: vaultId, justWritten: justWritten, keepRecent: 3, keepDays: 7)
  }

  private func files() throws -> Set<String> {
    Set(try FileManager.default.contentsOfDirectory(atPath: picked.path))
  }

  // MARK: - A15 打不开时保留设置

  func testUnreachableFolderKeepsTheSetting() throws {
    XCTAssertEqual(try folder.save(picked), "picked")
    XCTAssertFalse(folder.isUnavailable())

    // U 盘拔掉后也是找不到这个路径
    let away = root.appendingPathComponent("away", isDirectory: true)
    try FileManager.default.moveItem(at: picked, to: away)
    try FileManager.default.removeItem(at: away)
    XCTAssertTrue(folder.isUnavailable())
    XCTAssertFalse(folder.write(Data([1]), fileName: name(1), rotation: rotation(name(1))))
    folder.cleanupTempFiles()
    XCTAssertThrowsError(try folder.list())
    XCTAssertNil(folder.read(name(1)))

    XCTAssertTrue(folder.isConfigured)
    XCTAssertEqual(folder.displayName, "picked")
  }

  func testFolderInTrashIsUnavailable() throws {
    let trashed = root.appendingPathComponent(".Trash/picked", isDirectory: true)
    try FileManager.default.createDirectory(at: trashed, withIntermediateDirectories: true)
    _ = try folder.save(trashed)
    XCTAssertTrue(folder.isUnavailable())
    XCTAssertFalse(folder.write(Data([1]), fileName: name(1), rotation: rotation(name(1))))
    XCTAssertTrue(folder.isConfigured)
  }

  func testNotConfigured() throws {
    XCTAssertFalse(folder.isUnavailable())
    XCTAssertTrue(try folder.list().isEmpty)
    XCTAssertFalse(folder.write(Data([1]), fileName: name(1), rotation: rotation(name(1))))
    _ = try folder.save(picked)
    folder.clear()
    XCTAssertFalse(folder.isConfigured)
    XCTAssertNil(folder.displayName)
  }

  // MARK: - 读写

  func testWriteListReadAndCleanup() throws {
    _ = try folder.save(picked)
    let data = Data([1, 2, 3])
    XCTAssertTrue(folder.write(data, fileName: name(1), rotation: rotation(name(1))))
    XCTAssertEqual(try files(), [name(1)])
    XCTAssertEqual(folder.read(name(1)), data)
    XCTAssertNil(folder.read("../picked/" + name(1)))

    try Data().write(to: picked.appendingPathComponent(name(2) + ".tmp"))
    try Data().write(to: picked.appendingPathComponent("note.txt"))
    let listed = try folder.list()
    XCTAssertEqual(listed.map { $0["name"] as? String }, [name(1)])
    XCTAssertEqual(listed.first?["size"] as? Int, 3)

    folder.cleanupTempFiles()
    XCTAssertEqual(try files(), [name(1), "note.txt"])
  }

  /// 不在网盘里的文件夹照原来的规则轮转
  func testWriteRotatesLocalFolder() throws {
    _ = try folder.save(picked)
    for hour in 1...5 {
      XCTAssertTrue(
        folder.write(Data([1]), fileName: name(1, hour), rotation: rotation(name(1, hour))))
    }
    XCTAssertEqual(try files(), [name(1, 3), name(1, 4), name(1, 5)])
  }

  // MARK: - A14 没传上去的不能挤掉云端的旧备份

  func testPendingUploadsDoNotPushOutUploadedBackups() {
    let uploaded = (1...5).map { name($0) }
    let pending = (10...21).flatMap { day in [8, 9, 10].map { name(day, $0) } }
    let justWritten = name(22)
    let deleted = Set(
      rotation(justWritten).selectToDelete(
        uploaded.map { .init(name: $0, isUploaded: true) }
          + (pending + [justWritten]).map { .init(name: $0, isUploaded: false) }))
    XCTAssertTrue(deleted.isDisjoint(with: uploaded + [justWritten]))
    // 没传上去的也不会越积越多
    XCTAssertLessThanOrEqual(pending.count - deleted.count, 10)
    XCTAssertFalse(deleted.contains(pending.last!))
  }

  func testUnknownUploadStateIsNeverDeleted() {
    let files = (1...9).map { BackupRotation.File(name: name(1, $0), isUploaded: nil) }
    XCTAssertEqual(rotation(name(1, 9)).selectToDelete(files), [])
  }

  /// 读不出状态的不能当成已经传上去
  func testUnreadableUploadStateIsUnknown() throws {
    XCTAssertNil(BackupFolder.isUploaded(nil))
    let file = picked.appendingPathComponent(name(1))
    try Data([1]).write(to: file)
    XCTAssertEqual(
      BackupFolder.isUploaded(
        try file.resourceValues(forKeys: [.isUbiquitousItemKey, .ubiquitousItemIsUploadedKey])),
      true)
  }

  // MARK: - A80 不在主线程上做

  func testWorkRunsOffTheMainThreadInOrder() {
    let done = expectation(description: "done")
    done.expectedFulfillmentCount = 2
    var order: [Int] = []
    let gate = DispatchSemaphore(value: 0)
    folder.perform({ () -> Bool in
      gate.wait()  // 网络共享卡住了
      return Thread.isMainThread
    }) {
      XCTAssertFalse($0)
      XCTAssertTrue(Thread.isMainThread)
      order.append(1)
      done.fulfill()
    }
    folder.perform({ 2 }) {
      order.append($0)
      done.fulfill()
    }
    gate.signal()  // 主线程没被卡住，能走到这里
    wait(for: [done], timeout: 5)
    XCTAssertEqual(order, [1, 2])
  }
}
