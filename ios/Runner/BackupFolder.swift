import Foundation

/// 用户在“文件”App 里选的备份文件夹。
///
/// 文件夹可能在 iCloud 云盘、第三方网盘、U 盘或 NAS 上，恢复授权和读写都可能等很久，
/// 所以除了只读设置的几个，其他方法都不能在主线程调，要放进 [perform]。
final class BackupFolder {
  private static let bookmarkKey = "pv_backup_dir_bookmark"
  private static let displayNameKey = "pv_backup_dir_display_name"

  enum AccessError: Error { case notConfigured, unavailable }

  /// 写入、列目录、清理排成一队：清理不会碰到正在写的临时文件
  private let queue = DispatchQueue(
    label: "com.sen.password_vault.backup-folder", qos: .userInitiated)
  private let defaults: UserDefaults

  /// 刷新授权和用户重新选文件夹可能同时发生，不能用旧的盖掉刚选的
  private let lock = NSLock()

  init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
  }

  /// 在后台做 [work]，做完回主线程交结果。
  func perform<T>(_ work: @escaping () -> T, completion: @escaping (T) -> Void) {
    queue.async {
      let value = work()
      DispatchQueue.main.async { completion(value) }
    }
  }

  // MARK: - 设置

  var isConfigured: Bool { defaults.data(forKey: Self.bookmarkKey) != nil }
  var displayName: String? { defaults.string(forKey: Self.displayNameKey) }

  /// 记住刚选的文件夹，返回显示用的名字。
  func save(_ url: URL) throws -> String {
    let started = url.startAccessingSecurityScopedResource()
    defer { if started { url.stopAccessingSecurityScopedResource() } }
    let bookmark = try Self.makeBookmark(url)
    let name = url.lastPathComponent.isEmpty ? url.path : url.lastPathComponent
    lock.lock()
    defer { lock.unlock() }
    defaults.set(bookmark, forKey: Self.bookmarkKey)
    defaults.set(name, forKey: Self.displayNameKey)
    return name
  }

  func clear() {
    lock.lock()
    defer { lock.unlock() }
    defaults.removeObject(forKey: Self.bookmarkKey)
    defaults.removeObject(forKey: Self.displayNameKey)
  }

  private static func makeBookmark(_ url: URL) throws -> Data {
    try url.bookmarkData(options: [], includingResourceValuesForKeys: nil, relativeTo: nil)
  }

  // MARK: - 授权

  /// 恢复不了授权时**不清设置**：U 盘没插、网盘离线时系统报的错和文件夹被删掉是一样的，
  /// 分不清。清掉的话自动备份就悄悄停了；留着，设置页会提示打不开，接上就好，真删了也
  /// 知道要重新选。
  func resolve() throws -> URL {
    guard let data = defaults.data(forKey: Self.bookmarkKey) else {
      throw AccessError.notConfigured
    }
    var isStale = false
    let url = try URL(
      resolvingBookmarkData: data, options: [], relativeTo: nil, bookmarkDataIsStale: &isStale)
    // 授权跟着文件夹走，在“文件”里删掉后指向“最近删除”，写到那里的备份过一阵就没了
    if url.pathComponents.contains(".Trash") { throw AccessError.unavailable }
    if isStale { refresh(url, replacing: data) }
    return url
  }

  private func refresh(_ url: URL, replacing old: Data) {
    let started = url.startAccessingSecurityScopedResource()
    defer { if started { url.stopAccessingSecurityScopedResource() } }
    // 刷新不了就先用旧的，下次再试
    guard let fresh = try? Self.makeBookmark(url) else { return }
    lock.lock()
    defer { lock.unlock() }
    guard defaults.data(forKey: Self.bookmarkKey) == old else { return }
    defaults.set(fresh, forKey: Self.bookmarkKey)
  }

  private func withFolder<T>(_ body: (URL) throws -> T) throws -> T {
    let url = try resolve()
    let started = url.startAccessingSecurityScopedResource()
    defer { if started { url.stopAccessingSecurityScopedResource() } }
    return try body(url)
  }

  /// 选过文件夹，但现在打不开。
  func isUnavailable() -> Bool {
    guard isConfigured else { return false }
    let reachable = try? withFolder { try $0.checkResourceIsReachable() }
    return reachable != true
  }

  // MARK: - 读写

  /// 原子写入、读回核对，再清理旧备份。
  func write(_ bytes: Data, fileName: String, rotation: BackupRotation) -> Bool {
    do {
      try withFolder { folder in
        let fm = FileManager.default
        let target = folder.appendingPathComponent(fileName)
        let tmp = folder.appendingPathComponent(fileName + ".tmp")
        do {
          try bytes.write(to: tmp, options: .atomic)
          guard try Data(contentsOf: tmp) == bytes else {
            throw CocoaError(.fileWriteUnknown)
          }
          if fm.fileExists(atPath: target.path) { try fm.removeItem(at: target) }
          try fm.moveItem(at: tmp, to: target)
        } catch {
          try? fm.removeItem(at: tmp)
          throw error
        }
        rotate(folder, rotation)
      }
      return true
    } catch {
      log("写入失败", error)
      return false
    }
  }

  /// 读不出状态时是 nil（不知道，轮转时不删）。不在网盘里的文件写好就算数。
  static func isUploaded(_ values: URLResourceValues?) -> Bool? {
    guard let values = values else { return nil }
    return values.isUbiquitousItem == true ? values.ubiquitousItemIsUploaded : true
  }

  private func rotate(_ folder: URL, _ rotation: BackupRotation) {
    let keys: [URLResourceKey] = [.isUbiquitousItemKey, .ubiquitousItemIsUploadedKey]
    let files =
      (try? FileManager.default.contentsOfDirectory(
        at: folder, includingPropertiesForKeys: keys)) ?? []
    let states = files.map { file in
      BackupRotation.File(
        name: file.lastPathComponent,
        isUploaded: Self.isUploaded(try? file.resourceValues(forKeys: Set(keys))))
    }
    let toDelete = Set(rotation.selectToDelete(states))
    for file in files where toDelete.contains(file.lastPathComponent) {
      try? FileManager.default.removeItem(at: file)
    }
  }

  /// 文件夹里的备份（自动备份和手动导出的 .pvbak），每项：name、size（字节）、
  /// modified（毫秒时间戳）。没选过文件夹时是空的；打不开时抛错，不能当成里面没有备份。
  func list() throws -> [[String: Any]] {
    guard isConfigured else { return [] }
    return try withFolder { folder in
      let keys: [URLResourceKey] = [
        .fileSizeKey, .contentModificationDateKey, .isRegularFileKey,
      ]
      let files = try FileManager.default.contentsOfDirectory(
        at: folder, includingPropertiesForKeys: keys)
      return files.compactMap { file in
        guard file.lastPathComponent.hasSuffix(".pvbak") else { return nil }
        let values = try? file.resourceValues(forKeys: Set(keys))
        if values?.isRegularFile == false { return nil }
        var entry: [String: Any] = ["name": file.lastPathComponent]
        if let size = values?.fileSize { entry["size"] = size }
        if let date = values?.contentModificationDate {
          entry["modified"] = Int64(date.timeIntervalSince1970 * 1000)
        }
        return entry
      }
    }
  }

  /// 读出一个备份文件（恢复用）。文件名不能带路径。
  func read(_ fileName: String) -> Data? {
    guard !fileName.contains("/"), fileName.hasSuffix(".pvbak") else { return nil }
    do {
      return try withFolder { folder in
        // iCloud Drive 里的文件可能还没下载到本机，用 NSFileCoordinator 读会先下载
        var coordinationError: NSError?
        var content: Result<Data, Error>?
        NSFileCoordinator().coordinate(
          readingItemAt: folder.appendingPathComponent(fileName), options: [],
          error: &coordinationError
        ) { url in
          content = Result { try Data(contentsOf: url) }
        }
        if let error = coordinationError { throw error }
        return try content?.get()
      }
    } catch {
      log("读取备份失败", error)
      return nil
    }
  }

  /// 删掉上次写到一半时 App 被杀留下的临时文件。
  func cleanupTempFiles() {
    guard isConfigured else { return }
    try? withFolder { folder in
      let fm = FileManager.default
      for file in try fm.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil) {
        let name = file.lastPathComponent
        if name.hasPrefix("pv_auto_") && name.hasSuffix(".pvbak.tmp") {
          try? fm.removeItem(at: file)
        }
      }
    }
  }

  private func log(_ what: String, _ error: Error) {
    let e = error as NSError
    NSLog("[BackupStorage] \(what): \(e.domain) \(e.code)")
  }
}

/// 自动备份轮转规则，和 Dart 侧 lib/features/settings/data/backup_rotation.dart 的
/// selectBackupsToDelete 保持一致：
/// - 只看本库按新命名写的文件 pv_auto_u<UTC 时间戳>_<vaultId>.pvbak，
///   别的库和旧命名（不带库 ID）的文件一律不删；
/// - 保留最近 keepRecent 份，再加最近 keepDays 个有备份的日子（文件名里的 UTC 日期）
///   各自最新的一份；
/// - 刚写入的 justWritten 永远不删（系统时间回拨时它的时间戳比已有的旧）。
struct BackupRotation {
  struct File {
    let name: String

    /// 有没有传到网盘；nil 是查不到。
    let isUploaded: Bool?
  }

  let vaultId: String
  let justWritten: String
  let keepRecent: Int
  let keepDays: Int

  /// 已上传的和只存在本机的分开算：空间满了以后新备份一直传不上去，合在一起算的话它们会
  /// 把云端仅有的旧备份挤掉。没上传的也照同样的规则留，不会越积越多。查不到的不删。
  func selectToDelete(_ files: [File]) -> [String] {
    selectToDelete(files.filter { $0.isUploaded == true }.map(\.name))
      + selectToDelete(files.filter { $0.isUploaded == false }.map(\.name))
  }

  func selectToDelete(_ names: [String]) -> [String] {
    guard vaultId.range(of: "^[0-9a-f]{12}$", options: .regularExpression) != nil else {
      return []
    }
    let pattern = "^pv_auto_u\\d{4}-\\d{2}-\\d{2}T\\d{2}-\\d{2}-\\d{2}-\\d{3}-\\d{4}_"
      + vaultId + "\\.pvbak$"
    // 时间戳定长，文件名排序就是时间顺序；最新的在前
    let own = Array(Set(names.filter {
      $0.range(of: pattern, options: .regularExpression) != nil
    })).sorted(by: >)
    var keep = Set(own.prefix(keepRecent))
    var days = Set<String>()
    for name in own {
      // pv_auto_u 之后的 10 个字符是 UTC 日期 yyyy-MM-dd
      let start = name.index(name.startIndex, offsetBy: 9)
      let end = name.index(start, offsetBy: 10)
      let day = String(name[start..<end])
      if days.contains(day) { continue }
      if days.count >= keepDays { break }
      days.insert(day)
      keep.insert(name)
    }
    keep.insert(justWritten)
    return own.filter { !keep.contains($0) }
  }
}
