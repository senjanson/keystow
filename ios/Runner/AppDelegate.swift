import Flutter
import LocalAuthentication
import UIKit
import UniformTypeIdentifiers

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate,
  UIDocumentPickerDelegate, UIAdaptivePresentationControllerDelegate {
  private let bookmarkKey = "pv_backup_dir_bookmark"
  private let displayNameKey = "pv_backup_dir_display_name"
  private var pickResult: FlutterResult?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // 用 UIScene 生命周期（iOS 27 起不用就启动即终止）后，引擎由 SceneDelegate 的
  // storyboard 隐式创建，这时 window 还没有，插件和通道要在这里注册。
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    // 要在注册插件之前调用，见 DeferredGoogleSignIn 的说明
    DeferredGoogleSignIn.install()
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let messenger = engineBridge.applicationRegistrar.messenger()
    let channel = FlutterMethodChannel(
      name: "com.sen.password_vault/backup_storage",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call: call, result: result)
    }
    registerClipboardChannel(binaryMessenger: messenger)
    registerBiometricEnrollmentChannel(binaryMessenger: messenger)
    CredentialIdentitySync.register(binaryMessenger: messenger)
    PostureChannel.register(binaryMessenger: messenger)
  }

  /// 当前前台窗口的根控制器。UIScene 生命周期下 AppDelegate 的 window 是 nil，
  /// 要从已连接的 window scene 里找。
  private var activeRootViewController: UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let scene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
    let window = scene?.windows.first { $0.isKeyWindow } ?? scene?.windows.first
    return window?.rootViewController
  }

  // MARK: - Method dispatch

  private func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "iosPickBackupDirectory":
      pickDirectory(result: result)
    case "iosHasBackupDirectory":
      result(UserDefaults.standard.data(forKey: bookmarkKey) != nil)
    case "iosGetBackupDirectoryDisplayName":
      result(UserDefaults.standard.string(forKey: displayNameKey))
    case "iosIsBackupDirectoryInsideApp":
      // 旧版本没有拦截，可能已经存了一个指向 App 自己目录的 bookmark
      if let url = resolveBookmarkURL() {
        result(isInsideAppContainer(url))
      } else {
        result(false)
      }
    case "iosClearBackupDirectory":
      UserDefaults.standard.removeObject(forKey: bookmarkKey)
      UserDefaults.standard.removeObject(forKey: displayNameKey)
      result(true)
    case "iosWriteBackupFile":
      guard let args = call.arguments as? [String: Any],
            let fileName = args["fileName"] as? String,
            let typed = args["bytes"] as? FlutterStandardTypedData else {
        result(false)
        return
      }
      let rotation = BackupRotation(
        vaultId: args["vaultId"] as? String ?? "",
        justWritten: fileName,
        keepRecent: args["keepRecent"] as? Int ?? 3,
        keepDays: args["keepDays"] as? Int ?? 7
      )
      writeBackupFile(fileName: fileName, bytes: typed.data, rotation: rotation, result: result)
    case "iosListBackupFiles":
      listBackupFiles(result: result)
    case "iosReadBackupFile":
      guard let args = call.arguments as? [String: Any],
            let fileName = args["fileName"] as? String else {
        result(nil)
        return
      }
      readBackupFile(fileName: fileName, result: result)
    case "iosICloudAvailable":
      checkICloudAvailable(containerId: (call.arguments as? [String: Any])?["containerId"] as? String,
                           result: result)
    case "iosICloudWriteBackup":
      writeICloudBackup(arguments: call.arguments, result: result)
    case "iosICloudUploadState":
      queryICloudUploadState(arguments: call.arguments, result: result)
    case "iosCleanupTempFiles":
      cleanupTempFiles(result: result)
    case "iosEnsureGoogleSignInRegistered":
      result(DeferredGoogleSignIn.registerNow())
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Directory picker

  private func pickDirectory(result: @escaping FlutterResult) {
    // 拒绝并发 pick：pickResult 是实例变量，若被覆盖会导致上一次的 Flutter
    // callback 永远不触发，Dart 侧 await 永久挂起。
    if pickResult != nil {
      result(FlutterError(
        code: "PICKER_BUSY",
        message: "another directory picker is already active",
        details: nil
      ))
      return
    }
    guard let rootVC = activeRootViewController else {
      result(nil)
      return
    }
    let picker = UIDocumentPickerViewController(
      forOpeningContentTypes: [UTType.folder],
      asCopy: false
    )
    picker.delegate = self
    picker.presentationController?.delegate = self
    picker.allowsMultipleSelection = false
    pickResult = result

    var top = rootVC
    while let presented = top.presentedViewController { top = presented }
    top.present(picker, animated: true)
  }

  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    let cb = pickResult
    pickResult = nil
    guard let url = urls.first, let callback = cb else {
      cb?(nil)
      return
    }
    // 选择器默认就停在“我的 iPhone › Keystow”，也就是 App 自己的 Documents。
    // 备份放在那里会随 App 一起被卸载，起不到备份的作用，不能接受。
    if isInsideAppContainer(url) {
      callback(FlutterError(
        code: "INSIDE_APP_CONTAINER",
        message: "picked directory is inside the app container",
        details: nil
      ))
      return
    }
    let started = url.startAccessingSecurityScopedResource()
    defer { if started { url.stopAccessingSecurityScopedResource() } }
    do {
      let bookmark = try url.bookmarkData(
        options: [],
        includingResourceValuesForKeys: nil,
        relativeTo: nil
      )
      UserDefaults.standard.set(bookmark, forKey: bookmarkKey)
      let display = url.lastPathComponent.isEmpty ? url.path : url.lastPathComponent
      UserDefaults.standard.set(display, forKey: displayNameKey)
      callback(["displayName": display, "path": url.path])
    } catch {
      NSLog("[BackupStorage] bookmark 创建失败: \(error.localizedDescription)")
      callback(FlutterError(
        code: "BOOKMARK_FAILED",
        message: error.localizedDescription,
        details: nil
      ))
    }
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    let cb = pickResult
    pickResult = nil
    cb?(nil)
  }

  // 下滑关闭选择器不走 documentPickerWasCancelled。不在这里回调的话 Dart 会一直等，
  // pickResult 也清不掉，之后每次选目录都报 PICKER_BUSY，只能杀进程。
  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    let cb = pickResult
    pickResult = nil
    cb?(nil)
  }

  /// 目录是否在 App 自己的容器里（卸载时会被系统一并删除）。
  private func isInsideAppContainer(_ url: URL) -> Bool {
    // 选择器给的路径带 /private 前缀，NSHomeDirectory() 不带，统一去掉再比
    func normalized(_ path: String) -> String {
      var p = URL(fileURLWithPath: path).standardizedFileURL.resolvingSymlinksInPath().path
      if p.hasPrefix("/private/") { p = String(p.dropFirst("/private".count)) }
      while p.count > 1 && p.hasSuffix("/") { p.removeLast() }
      return p
    }
    let home = normalized(NSHomeDirectory())
    let target = normalized(url.path)
    return target == home || target.hasPrefix(home + "/")
  }

  // MARK: - Bookmark resolution

  /// 解析 bookmark 为 URL；若 bookmark 已损坏 / 指向的目录被用户在"文件"App 里
  /// 删除或移动无法恢复，**自动清除持久化 bookmark 与显示名**，避免 APP 长期
  /// 处于"已配置但每次写入都失败"的假状态。下次启动 Dart 侧 isAutoBackupConfigured
  /// 会返回 false，重新引导用户选择目录。
  private func resolveBookmarkURL() -> URL? {
    guard let data = UserDefaults.standard.data(forKey: bookmarkKey) else { return nil }
    var isStale = false
    do {
      let url = try URL(
        resolvingBookmarkData: data,
        options: [],
        relativeTo: nil,
        bookmarkDataIsStale: &isStale
      )
      if isStale {
        let started = url.startAccessingSecurityScopedResource()
        defer { if started { url.stopAccessingSecurityScopedResource() } }
        do {
          let refreshed = try url.bookmarkData(
            options: [],
            includingResourceValuesForKeys: nil,
            relativeTo: nil
          )
          UserDefaults.standard.set(refreshed, forKey: bookmarkKey)
        } catch {
          NSLog("[BackupStorage] stale bookmark 无法刷新，自动清除: \(error.localizedDescription)")
          UserDefaults.standard.removeObject(forKey: bookmarkKey)
          UserDefaults.standard.removeObject(forKey: displayNameKey)
          return nil
        }
      }
      return url
    } catch {
      NSLog("[BackupStorage] bookmark 解析失败，自动清除: \(error.localizedDescription)")
      UserDefaults.standard.removeObject(forKey: bookmarkKey)
      UserDefaults.standard.removeObject(forKey: displayNameKey)
      return nil
    }
  }

  // MARK: - File operations (scoped)

  private func writeBackupFile(
    fileName: String,
    bytes: Data,
    rotation: BackupRotation,
    result: @escaping FlutterResult
  ) {
    guard let url = resolveBookmarkURL() else {
      NSLog("[BackupStorage] 无可用 bookmark")
      result(false)
      return
    }
    let started = url.startAccessingSecurityScopedResource()
    defer { if started { url.stopAccessingSecurityScopedResource() } }

    do {
      try? FileManager.default.createDirectory(
        at: url,
        withIntermediateDirectories: true
      )

      let targetURL = url.appendingPathComponent(fileName)
      let tmpURL = url.appendingPathComponent(fileName + ".tmp")

      if FileManager.default.fileExists(atPath: tmpURL.path) {
        try? FileManager.default.removeItem(at: tmpURL)
      }

      try bytes.write(to: tmpURL, options: .atomic)

      // 读回校验：字节长度 + 全量比对
      let readBack = try Data(contentsOf: tmpURL)
      guard readBack == bytes else {
        NSLog("[BackupStorage] tmp 读回校验失败")
        try? FileManager.default.removeItem(at: tmpURL)
        result(false)
        return
      }

      if FileManager.default.fileExists(atPath: targetURL.path) {
        try FileManager.default.removeItem(at: targetURL)
      }
      try FileManager.default.moveItem(at: tmpURL, to: targetURL)

      // 轮转：只删本库的旧备份，规则见 BackupRotation
      let contents = (try? FileManager.default.contentsOfDirectory(
        at: url,
        includingPropertiesForKeys: nil
      )) ?? []
      let toDelete = Set(rotation.selectToDelete(contents.map { $0.lastPathComponent }))
      for f in contents where toDelete.contains(f.lastPathComponent) {
        try? FileManager.default.removeItem(at: f)
      }

      result(true)
    } catch {
      NSLog("[BackupStorage] 写入失败: \(error.localizedDescription)")
      result(false)
    }
  }

  /// 列出所选目录里的备份文件（自动备份和手动导出的 .pvbak），供恢复页显示。
  /// 每项：name、size（字节）、modified（毫秒时间戳）。
  private func listBackupFiles(result: @escaping FlutterResult) {
    guard let url = resolveBookmarkURL() else {
      result([[String: Any]]())
      return
    }
    let started = url.startAccessingSecurityScopedResource()
    defer { if started { url.stopAccessingSecurityScopedResource() } }

    let keys: [URLResourceKey] = [.fileSizeKey, .contentModificationDateKey, .isRegularFileKey]
    let contents = (try? FileManager.default.contentsOfDirectory(
      at: url,
      includingPropertiesForKeys: keys
    )) ?? []
    var entries: [[String: Any]] = []
    for f in contents where f.lastPathComponent.hasSuffix(".pvbak") {
      let values = try? f.resourceValues(forKeys: Set(keys))
      if values?.isRegularFile == false { continue }
      var entry: [String: Any] = ["name": f.lastPathComponent]
      if let size = values?.fileSize { entry["size"] = size }
      if let date = values?.contentModificationDate {
        entry["modified"] = Int64(date.timeIntervalSince1970 * 1000)
      }
      entries.append(entry)
    }
    result(entries)
  }

  /// 读出所选目录里的一个备份文件（恢复用）。文件名不能带路径。文件可能要先从 iCloud
  /// 下载，不能在主线程等。
  private func readBackupFile(fileName: String, result: @escaping FlutterResult) {
    guard !fileName.contains("/"), fileName.hasSuffix(".pvbak"),
          let url = resolveBookmarkURL() else {
      result(nil)
      return
    }
    DispatchQueue.global(qos: .userInitiated).async {
      let started = url.startAccessingSecurityScopedResource()
      defer { if started { url.stopAccessingSecurityScopedResource() } }
      let fileURL = url.appendingPathComponent(fileName)
      // iCloud Drive 里的文件可能还没下载到本机，用 NSFileCoordinator 读会先下载
      var coordError: NSError?
      var data: Data?
      NSFileCoordinator().coordinate(readingItemAt: fileURL, options: [], error: &coordError) { readURL in
        data = try? Data(contentsOf: readURL)
      }
      if data == nil {
        NSLog("[BackupStorage] 读取备份失败: \(coordError?.localizedDescription ?? "unknown")")
      }
      let bytes = data.map { FlutterStandardTypedData(bytes: $0) }
      DispatchQueue.main.async { result(bytes) }
    }
  }

  /// iCloud 是否可用：已登录 iCloud（ubiquityIdentityToken 非空），并且安装包开通了
  /// iCloud 容器（url(forUbiquityContainerIdentifier:) 能拿到）。后者可能要等一会儿，
  /// 不能在主线程调。
  private func checkICloudAvailable(containerId: String?, result: @escaping FlutterResult) {
    guard FileManager.default.ubiquityIdentityToken != nil else {
      result(false)
      return
    }
    DispatchQueue.global(qos: .userInitiated).async {
      let url = FileManager.default.url(forUbiquityContainerIdentifier: containerId)
      DispatchQueue.main.async { result(url != nil) }
    }
  }

  private func writeICloudBackup(arguments: Any?, result: @escaping FlutterResult) {
    guard let args = arguments as? [String: Any],
          let containerId = args["containerId"] as? String,
          let fileName = args["fileName"] as? String,
          let sourcePath = args["sourcePath"] as? String else {
      result(false)
      return
    }
    DispatchQueue.global(qos: .userInitiated).async {
      var ok = false
      do {
        guard let directory = ICloudBackup.directory(containerId: containerId) else {
          throw ICloudBackup.WriteError.containerUnavailable
        }
        let data = try Data(contentsOf: URL(fileURLWithPath: sourcePath))
        try ICloudBackup.write(data, fileName: fileName, to: directory)
        ok = true
      } catch {
        let e = error as NSError
        NSLog("[BackupStorage] 写入 iCloud 失败: \(e.domain) \(e.code)")
      }
      DispatchQueue.main.async { result(ok) }
    }
  }

  /// 拿不到容器（退出了 iCloud 等）时返回 nil。
  private func queryICloudUploadState(arguments: Any?, result: @escaping FlutterResult) {
    guard let args = arguments as? [String: Any],
          let containerId = args["containerId"] as? String,
          let fileName = args["fileName"] as? String else {
      result(nil)
      return
    }
    DispatchQueue.global(qos: .userInitiated).async {
      let state = ICloudBackup.directory(containerId: containerId).map {
        ICloudBackup.uploadState(fileName: fileName, in: $0).rawValue
      }
      DispatchQueue.main.async { result(state) }
    }
  }

  private func cleanupTempFiles(result: @escaping FlutterResult) {
    guard let url = resolveBookmarkURL() else {
      result(true)
      return
    }
    let started = url.startAccessingSecurityScopedResource()
    defer { if started { url.stopAccessingSecurityScopedResource() } }

    let contents = (try? FileManager.default.contentsOfDirectory(
      at: url,
      includingPropertiesForKeys: nil
    )) ?? []
    for f in contents {
      let n = f.lastPathComponent
      if n.hasPrefix("pv_auto_") && n.hasSuffix(".pvbak.tmp") {
        try? FileManager.default.removeItem(at: f)
      }
    }
    result(true)
  }
}

// MARK: - Biometric enrollment

extension AppDelegate {
  /// 录入的指纹、面容变了，这个值就会变。取不到时回 nil，不代表变过
  func registerBiometricEnrollmentChannel(binaryMessenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "com.sen.password_vault/biometric_enrollment",
      binaryMessenger: binaryMessenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "state" else { return result(FlutterMethodNotImplemented) }
      let context = LAContext()
      // 没录入、被锁定时取到的值没有意义
      guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
      else { return result(nil) }
      result(context.evaluatedPolicyDomainState?.base64EncodedString())
    }
  }
}

// MARK: - Sensitive clipboard
//
// 复制密码时不经通用剪贴板（Universal Clipboard）同步到其他设备，并让系统到期自动清掉。
// 和备份相关的代码分开放，方便合并。
extension AppDelegate {
  func registerClipboardChannel(binaryMessenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "com.sen.password_vault/clipboard",
      binaryMessenger: binaryMessenger
    )
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "setSensitiveText":
        guard let args = call.arguments as? [String: Any],
              let text = args["text"] as? String else {
          result(FlutterError(code: "invalid_args", message: "text missing", details: nil))
          return
        }
        let expireSeconds = (args["expireSeconds"] as? Int) ?? 0
        var options: [UIPasteboard.OptionsKey: Any] = [.localOnly: true]
        if expireSeconds > 0 {
          options[.expirationDate] = Date().addingTimeInterval(TimeInterval(expireSeconds))
        }
        // Flutter 的 Clipboard.getData 读的是 UIPasteboard.string，也就是这个类型
        UIPasteboard.general.setItems([["public.utf8-plain-text": text]], options: options)
        result(true)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}

/// 自动备份轮转规则，和 Dart 侧 lib/features/settings/data/backup_rotation.dart 的
/// selectBackupsToDelete 保持一致：
/// - 只看本库按新命名写的文件 pv_auto_u<UTC 时间戳>_<vaultId>.pvbak，
///   别的库和旧命名（不带库 ID）的文件一律不删；
/// - 保留最近 keepRecent 份，再加最近 keepDays 个有备份的日子（文件名里的 UTC 日期）
///   各自最新的一份；
/// - 刚写入的 justWritten 永远不删（系统时间回拨时它的时间戳比已有的旧）。
private struct BackupRotation {
  let vaultId: String
  let justWritten: String
  let keepRecent: Int
  let keepDays: Int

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

/// Google 登录插件推迟到第一次用到时再注册。
///
/// 插件一注册就会创建 `GIDSignIn.sharedInstance`，它在 iOS 14+ 上会连带建好
/// App Check 的 App Attest 提供方和一个 `NSURLSession`。App 要求平时完全不碰
/// 网络，只有用 Google Drive 备份时才联网，所以不能让它在启动时发生。
///
/// `GeneratedPluginRegistrant` 是自动生成的，没法单独跳过一个插件，这里在它运行
/// 之前把插件的 `+registerWithRegistrar:` 换成“只记下 registrar”，等 Dart 侧调
/// `iosEnsureGoogleSignInRegistered` 时再用原来的实现注册。找不到这个类或方法时
/// 什么都不换，插件照常在启动时注册。
private enum DeferredGoogleSignIn {
  private static let className = "FLTGoogleSignInPlugin"
  private static let selector = NSSelectorFromString("registerWithRegistrar:")
  private typealias RegisterFunction = @convention(c) (AnyObject, Selector, AnyObject) -> Void

  private static var originalImplementation: IMP?
  private static var pendingRegistrar: AnyObject?
  private static var installed = false

  static func install() {
    guard !installed,
      let pluginClass = NSClassFromString(className),
      let method = class_getClassMethod(pluginClass, selector)
    else { return }
    let capture: @convention(block) (AnyObject, AnyObject) -> Void = { _, registrar in
      pendingRegistrar = registrar
    }
    originalImplementation = method_setImplementation(method, imp_implementationWithBlock(capture))
    installed = true
  }

  /// 返回插件现在是否已注册。只在主线程调用（方法通道的回调就在主线程）。
  static func registerNow() -> Bool {
    // 没换成功说明插件已经在启动时照常注册了
    guard installed else { return true }
    guard let original = originalImplementation else { return true }
    guard let pluginClass = NSClassFromString(className), let registrar = pendingRegistrar else {
      return false
    }
    originalImplementation = nil
    pendingRegistrar = nil
    unsafeBitCast(original, to: RegisterFunction.self)(pluginClass, selector, registrar)
    return true
  }
}
