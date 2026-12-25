import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  private var shell: DesktopShell?

  /// 由 MainFlutterWindow 建好引擎后调用
  func attach(window: MainFlutterWindow, messenger: FlutterBinaryMessenger) {
    shell = DesktopShell(window: window, messenger: messenger)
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
