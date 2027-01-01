import Flutter
import LocalAuthentication
import UIKit
import UniformTypeIdentifiers

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate,
  UIDocumentPickerDelegate, UIAdaptivePresentationControllerDelegate {
  private let backupFolder = BackupFolder()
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
      result(backupFolder.isConfigured)
    case "iosGetBackupDirectoryDisplayName":
      result(backupFolder.displayName)
    case "iosIsBackupDirectoryInsideApp":
      // 旧版本没有拦截，可能已经存了一个指向 App 自己目录的 bookmark
      backupFolder.perform({ [backupFolder] in
        (try? backupFolder.resolve()).map(Self.isInsideAppContainer) ?? false
      }, completion: { result($0) })
    case "iosIsBackupDirectoryUnavailable":
      backupFolder.perform(backupFolder.isUnavailable) { result($0) }
    case "iosClearBackupDirectory":
      backupFolder.clear()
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
      backupFolder.perform({ [backupFolder] in
        backupFolder.write(typed.data, fileName: fileName, rotation: rotation)
      }, completion: { result($0) })
    case "iosListBackupFiles":
      backupFolder.perform({ [backupFolder] in Result { try backupFolder.list() } }) {
        switch $0 {
        case .success(let files): result(files)
        case .failure(let error):
          let e = error as NSError
          result(FlutterError(code: "list_failed", message: "\(e.domain) \(e.code)", details: nil))
        }
      }
    case "iosReadBackupFile":
      guard let args = call.arguments as? [String: Any],
            let fileName = args["fileName"] as? String else {
        result(nil)
        return
      }
      // 可能要先从网盘下载，不占着写入那一队
      DispatchQueue.global(qos: .userInitiated).async { [backupFolder] in
        let bytes = backupFolder.read(fileName).map { FlutterStandardTypedData(bytes: $0) }
        DispatchQueue.main.async { result(bytes) }
      }
    case "iosICloudAvailable":
      checkICloudAvailable(containerId: (call.arguments as? [String: Any])?["containerId"] as? String,
                           result: result)
    case "iosICloudWriteBackup":
      writeICloudBackup(arguments: call.arguments, result: result)
    case "iosICloudUploadState":
      queryICloudUploadState(arguments: call.arguments, result: result)
    case "iosCleanupTempFiles":
      backupFolder.perform(backupFolder.cleanupTempFiles) { result(true) }
    case "dismissShareSheet":
      dismissShareSheet()
      result(true)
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
    if Self.isInsideAppContainer(url) {
      callback(FlutterError(
        code: "INSIDE_APP_CONTAINER",
        message: "picked directory is inside the app container",
        details: nil
      ))
      return
    }
    do {
      let display = try backupFolder.save(url)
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
  private static func isInsideAppContainer(_ url: URL) -> Bool {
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

  // MARK: - Share sheet

  /// 密码库锁定时关掉还开着的分享面板，连同从面板里打开的邮件等界面。share_plus 在面板
  /// 消失后自己会回调。
  private func dismissShareSheet() {
    var presenter = activeRootViewController
    while let current = presenter, let presented = current.presentedViewController {
      if presented is UIActivityViewController {
        current.dismiss(animated: false)
        return
      }
      presenter = presented
    }
  }

  // MARK: - iCloud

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
        SensitivePasteboard.shared.write(text, expireSeconds: (args["expireSeconds"] as? Int) ?? 0)
        result(true)
      case "clearOwned":
        SensitivePasteboard.shared.clearOwned()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}

/// 复制的密码。记下写完时剪贴板的变化计数，清的时候只比较计数：读别的 App 的内容，
/// 系统会问用户允不允许粘贴。
final class SensitivePasteboard {
  static let shared = SensitivePasteboard(.general)

  private let board: UIPasteboard
  private var owned: Int?

  init(_ board: UIPasteboard) {
    self.board = board
  }

  func write(_ text: String, expireSeconds: Int) {
    var options: [UIPasteboard.OptionsKey: Any] = [.localOnly: true]
    if expireSeconds > 0 {
      options[.expirationDate] = Date().addingTimeInterval(TimeInterval(expireSeconds))
    }
    // Flutter 的 Clipboard.getData 读的是 UIPasteboard.string，也就是这个类型
    board.setItems([["public.utf8-plain-text": text]], options: options)
    owned = board.changeCount
  }

  /// 剪贴板里还是自己写的就清空
  func clearOwned() {
    guard let count = owned else { return }
    owned = nil
    if board.changeCount == count { board.items = [] }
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
