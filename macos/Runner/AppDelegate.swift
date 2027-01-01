import Cocoa
import FlutterMacOS
import LocalAuthentication

@main
class AppDelegate: FlutterAppDelegate {
  private var shell: DesktopShell?
  private var backupFolder: BackupFolder?
  private var exportFiles: ExportFiles?

  /// 由 MainFlutterWindow 建好引擎后调用
  func attach(window: MainFlutterWindow, messenger: FlutterBinaryMessenger) {
    shell = DesktopShell(window: window, messenger: messenger)
    backupFolder = BackupFolder(messenger: messenger)
    exportFiles = ExportFiles(messenger: messenger)
    registerBiometricEnrollmentChannel(messenger: messenger)
  }

  /// 录入的指纹变了，这个值就会变。取不到时回 nil，不代表变过
  private func registerBiometricEnrollmentChannel(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "com.sen.password_vault/biometric_enrollment", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "state" else { return result(FlutterMethodNotImplemented) }
      let context = LAContext()
      // 没录入、被锁定、合着盖子时取到的值没有意义
      guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
      else { return result(nil) }
      result(context.evaluatedPolicyDomainState?.base64EncodedString())
    }
  }

  override func applicationDidFinishLaunching(_ notification: Notification) {
    let event = NSAppleEventManager.shared().currentAppleEvent
    let openedAtLogin = event?.eventID == AEEventID(kAEOpenApplication)
      && event?.paramDescriptor(forKeyword: AEKeyword(keyAEPropData))?.enumCodeValue
        == OSType(keyAELaunchedAsLogInItem)
    shell?.launch(openedAtLogin: openedAtLogin)
  }

  /// 关掉窗口后留在菜单栏，要不要退出由 DesktopShell 决定
  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return false
  }

  /// 点程序坞图标、在访达里再次打开
  override func applicationShouldHandleReopen(
    _ sender: NSApplication, hasVisibleWindows flag: Bool
  ) -> Bool {
    shell?.showMainWindow()
    return false
  }

  override func applicationShouldTerminate(_ sender: NSApplication)
    -> NSApplication.TerminateReply
  {
    return shell?.shouldTerminate() ?? .terminateNow
  }

  override func applicationWillTerminate(_ notification: Notification) {
    shell?.clipboard.clearOwned()
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }
}

/// 把导出的文件写到保存窗口选中的位置。
///
/// 沙盒只放开了选中的那个文件，Dart 端在它旁边建不了临时文件；直接写又会先清空选中的
/// 旧备份，写到一半磁盘满了，新旧两份都没有。系统的原子写入在沙盒里有专门的许可。
final class ExportFiles {
  private let channel: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(
      name: "com.sen.password_vault/files", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "write" else { return result(FlutterMethodNotImplemented) }
      guard let args = call.arguments as? [String: Any],
        let path = args["path"] as? String,
        let bytes = args["bytes"] as? FlutterStandardTypedData
      else {
        return result(FlutterError(code: "invalid_args", message: nil, details: nil))
      }
      // 移动硬盘、网络磁盘可能要写一会儿
      DispatchQueue.global(qos: .userInitiated).async {
        let failure: FlutterError?
        do {
          try Self.write(bytes.data, to: URL(fileURLWithPath: path))
          failure = nil
        } catch {
          let e = error as NSError
          failure = FlutterError(
            code: "write_failed", message: "\(e.domain) \(e.code)", details: nil)
        }
        DispatchQueue.main.async { result(failure) }
      }
    }
  }

  static func write(_ data: Data, to url: URL) throws {
    try data.write(to: url, options: .atomic)
    // 可能是明文密码，只让自己读。有的移动硬盘不支持权限，设不上不算失败
    try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: url.path)
  }
}

/// 用户选的备份文件夹。
///
/// 沙盒只让 App 在选文件夹的那次运行里读写它，重开后要靠安全书签恢复授权。恢复后一直
/// 开着，直到换文件夹：读写、列目录、清理都在 Dart 端按路径做，随时会用到。
final class BackupFolder {
  private static let bookmarkKey = "pv_backup_dir_bookmark"

  private let channel: FlutterMethodChannel

  /// 移动硬盘、网络磁盘可能要等一会儿，不能在主线程做。[opened] 只在这个队列里用
  private let queue = DispatchQueue(label: "com.sen.password_vault.backup-folder")
  private var opened: URL?

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(
      name: "com.sen.password_vault/backup_storage", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { return result(nil) }
      let path = (call.arguments as? [String: Any])?["path"] as? String
      self.queue.async {
        let value: Any?
        switch call.method {
        case "macSaveBackupDirectory": value = self.save(path)
        case "macOpenBackupDirectory": value = path.flatMap(self.open)
        default: value = FlutterMethodNotImplemented
        }
        DispatchQueue.main.async { result(value) }
      }
    }
  }

  /// 存下刚选的文件夹的授权，[path] 为 nil 时清掉。存不下时原来的不动
  private func save(_ path: String?) -> Bool {
    var bookmark: Data?
    if let path, Self.needsBookmark(path) {
      do {
        bookmark = try Self.makeBookmark(URL(fileURLWithPath: path, isDirectory: true))
      } catch {
        let e = error as NSError
        NSLog("[BackupFolder] 存不下授权: \(e.domain) \(e.code)")
        return false
      }
    }
    close()
    if let bookmark {
      UserDefaults.standard.set(bookmark, forKey: Self.bookmarkKey)
    } else {
      UserDefaults.standard.removeObject(forKey: Self.bookmarkKey)
    }
    return true
  }

  /// 恢复授权，返回文件夹现在的路径（可能已经改名或挪走）；恢复不了返回 nil。
  /// 恢复不了时不删书签：可能只是移动硬盘没接上，接上就好
  private func open(_ path: String) -> String? {
    guard Self.needsBookmark(path) else { return path }
    guard let data = UserDefaults.standard.data(forKey: Self.bookmarkKey) else { return nil }
    do {
      var isStale = false
      let url = try URL(
        resolvingBookmarkData: data,
        options: [.withSecurityScope, .withoutUI, .withoutMounting],
        relativeTo: nil,
        bookmarkDataIsStale: &isStale
      )
      guard url.startAccessingSecurityScopedResource() else { return nil }
      // 书签跟着文件夹走，扔进废纸篓也能打开，备份不能写到那里去
      guard Self.isFolder(url), !Self.isInTrash(url) else {
        url.stopAccessingSecurityScopedResource()
        return nil
      }
      // 每次都重新恢复：硬盘拔掉又接上后，之前的授权就失效了。先开新的再关旧的，
      // 正在进行的读写不会断
      close()
      opened = url
      if isStale, let fresh = try? Self.makeBookmark(url) {
        UserDefaults.standard.set(fresh, forKey: Self.bookmarkKey)
      }
      return url.path
    } catch {
      let e = error as NSError
      NSLog("[BackupFolder] 恢复不了授权: \(e.domain) \(e.code)")
      return nil
    }
  }

  private func close() {
    opened?.stopAccessingSecurityScopedResource()
    opened = nil
  }

  private static func makeBookmark(_ url: URL) throws -> Data {
    try url.bookmarkData(
      options: .withSecurityScope, includingResourceValuesForKeys: nil, relativeTo: nil)
  }

  /// App 自己容器里的文件夹随时能用；没开沙盒时哪里都能用
  private static func needsBookmark(_ path: String) -> Bool {
    guard ProcessInfo.processInfo.environment["APP_SANDBOX_CONTAINER_ID"] != nil else {
      return false
    }
    return path != NSHomeDirectory() && !path.hasPrefix(NSHomeDirectory() + "/")
  }

  private static func isFolder(_ url: URL) -> Bool {
    var isDirectory: ObjCBool = false
    return FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory)
      && isDirectory.boolValue
  }

  private static func isInTrash(_ url: URL) -> Bool {
    url.pathComponents.contains { $0 == ".Trash" || $0 == ".Trashes" }
  }
}
