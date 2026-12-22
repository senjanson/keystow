import Foundation

/// 把备份写进 iCloud 容器，并查它有没有真正传到云端。
///
/// 写进容器只代表文件存到了本机，之后由系统找时间上传，没网时会一直排队。插件
/// `icloud_storage` 的 upload 复制完就算成功，而且复制失败时会回调两次，所以写入和
/// 查状态在这里自己做；列表、下载、删除仍用插件。
///
/// 目录在容器的 `Documents/` 下：Info.plist 的 `NSUbiquitousContainers` 把它公开后，
/// 用户能在“文件”App 的 iCloud 云盘里看到。路径要和 Dart 侧
/// `cloud_backup_service.dart` 的 `_iCloudBackupDir` 一致。
enum ICloudBackup {
  /// 名字和 Dart 侧的 `ICloudUploadState` 一一对应。
  enum UploadState: String {
    case uploaded, uploading, quotaExceeded, failed, missing
  }

  enum WriteError: Error { case badFileName, containerUnavailable, verifyFailed }

  /// 取容器可能要等一会儿，不能在主线程调。
  static func directory(containerId: String) -> URL? {
    FileManager.default.url(forUbiquityContainerIdentifier: containerId)?
      .appendingPathComponent("Documents/backups", isDirectory: true)
  }

  static func isValidFileName(_ name: String) -> Bool {
    name.hasSuffix(".pvbak") && !name.contains("/") && !name.hasPrefix(".")
  }

  /// 原子写入，写完读回核对。
  static func write(_ data: Data, fileName: String, to directory: URL) throws {
    guard isValidFileName(fileName) else { throw WriteError.badFileName }
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    let target = directory.appendingPathComponent(fileName)
    var coordinationError: NSError?
    var writeError: Error?
    NSFileCoordinator().coordinate(
      writingItemAt: target, options: .forReplacing, error: &coordinationError
    ) { url in
      do {
        try data.write(to: url, options: .atomic)
        guard try Data(contentsOf: url) == data else { throw WriteError.verifyFailed }
      } catch {
        writeError = error
      }
    }
    if let error = coordinationError ?? writeError { throw error }
  }

  static func uploadState(fileName: String, in directory: URL) -> UploadState {
    guard isValidFileName(fileName) else { return .missing }
    var url = directory.appendingPathComponent(fileName)
    if !FileManager.default.fileExists(atPath: url.path) {
      // 旧系统把只在云端、本机已清掉的文件换成这个占位文件，说明早就传上去了
      let placeholder = directory.appendingPathComponent(".\(fileName).icloud")
      return FileManager.default.fileExists(atPath: placeholder.path) ? .uploaded : .missing
    }
    url.removeAllCachedResourceValues()
    let values = try? url.resourceValues(forKeys: [
      .ubiquitousItemIsUploadedKey, .ubiquitousItemUploadingErrorKey,
    ])
    return state(
      isUploaded: values?.ubiquitousItemIsUploaded ?? false,
      error: values?.ubiquitousItemUploadingError)
  }

  static func state(isUploaded: Bool, error: Error?) -> UploadState {
    if isUploaded { return .uploaded }
    guard let error = error as NSError? else { return .uploading }
    guard error.domain == NSCocoaErrorDomain else { return .failed }
    switch error.code {
    case NSUbiquitousFileNotUploadedDueToQuotaError: return .quotaExceeded
    // 连不上 iCloud：系统会等有网时再传，和排队一样
    case NSUbiquitousFileUbiquityServerNotAvailable: return .uploading
    default: return .failed
    }
  }
}
