import Cocoa
import FlutterMacOS
import ServiceManagement

/// 主窗口、菜单栏图标、小窗、全局快捷键、应用菜单，以及系统锁屏时锁定。
/// 设置和文案都由 Dart 端（mac_desktop_shell.dart）给，这里不存。
final class DesktopShell: NSObject, NSWindowDelegate, NSMenuItemValidation {
  let clipboard: ClipboardBridge

  private let window: MainFlutterWindow
  private let channel: FlutterMethodChannel
  private let hotKey = HotKey()
  private let panel: QuickPanel

  private var statusItem: NSStatusItem?
  private var titles: [String: String] = [:]
  private var unlocked = false
  private var watching = false
  private var coverColor = NSColor.black

  /// Dart 端准备好了（调用过 start）。没准备好时关窗口、退出不用问它
  private var ready = false
  private var openedAtLogin = false
  private var terminating = false

  init(window: MainFlutterWindow, messenger: FlutterBinaryMessenger) {
    self.window = window
    channel = FlutterMethodChannel(
      name: "com.sen.password_vault/desktop", binaryMessenger: messenger)
    clipboard = ClipboardBridge(messenger: messenger)
    panel = QuickPanel()
    super.init()

    channel.setMethodCallHandler { [weak self] call, result in self?.handle(call, result) }
    clipboard.onWatchingChanged = { [weak self] in
      self?.watching = $0
      self?.updateActivity()
    }
    hotKey.onPressed = { [weak self] in self?.togglePanel() }
    panel.send = { [weak self] in self?.channel.invokeMethod($0, arguments: $1) }
    panel.onVisibleChanged = { [weak self] in self?.statusItem?.button?.highlight($0) }
    window.delegate = self
    observeSystemLock()
    buildMenu()
  }

  func launch(openedAtLogin: Bool) {
    self.openedAtLogin = openedAtLogin
    if openedAtLogin {
      // 只在菜单栏运行，打开主窗口时再出现在程序坞
      NSApp.setActivationPolicy(.accessory)
      window.runEngine()
    } else {
      window.makeKeyAndOrderFront(nil)
    }
  }

  // MARK: - Dart 调用

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "start":
      ready = true
      setShowInMenuBar(args["showInMenuBar"] as? Bool ?? true)
      setAllowScreenCapture(args["allowScreenCapture"] as? Bool ?? false)
      // 菜单栏图标关掉了，登录时打开就只能显示窗口，否则找不到它
      if openedAtLogin && statusItem == nil { showMainWindow() }
      result([
        "hotkeyTaken": !hotKey.set(args["hotkey"] as? String ?? ""),
        "openAtLogin": openAtLogin,
        "canOpenAtLogin": canOpenAtLogin,
      ])
    case "update":
      update(args)
      result(nil)
    case "panel":
      panel.model.update(args)
      result(nil)
    case "closePanel":
      panel.close()
      result(nil)
    case "authenticating":
      panel.authenticating = call.arguments as? Bool ?? false
      result(nil)
    case "setShowInMenuBar":
      setShowInMenuBar(call.arguments as? Bool ?? true)
      result(nil)
    case "setHotkey":
      result(hotKey.set(call.arguments as? String ?? ""))
    case "setOpenAtLogin":
      result(setOpenAtLogin(call.arguments as? Bool ?? false))
    case "setAllowScreenCapture":
      setAllowScreenCapture(call.arguments as? Bool ?? false)
      result(nil)
    case "showMainWindow":
      showMainWindow()
      result(nil)
    case "dragWindow":
      if let event = NSApp.currentEvent { window.performDrag(with: event) }
      result(nil)
    case "zoomWindow":
      titleBarDoubleClicked()
      result(nil)
    case "uncover":
      window.hideCover()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func update(_ args: [String: Any]) {
    if let titles = args["titles"] as? [String: String], titles != self.titles {
      self.titles = titles
      buildMenu()
      statusItem?.button?.toolTip = Self.appName
    }
    if let color = args["cover"] as? Int { coverColor = NSColor(argb: color) }
    guard let unlocked = args["unlocked"] as? Bool, unlocked != self.unlocked else { return }
    self.unlocked = unlocked
    updateActivity()
    if !unlocked && (!window.isVisible || window.isMiniaturized) {
      window.showCover(color: coverColor)
      // 程序坞里的缩略图还是锁定前的样子
      if window.isMiniaturized { window.miniwindowImage = NSApp.applicationIconImage }
    }
  }

  /// 解锁时要按时自动锁定、盯剪贴板时要及时发现变化，都不能让系统把后台计时器拖慢
  private var activity: NSObjectProtocol?

  private func updateActivity() {
    let needed = unlocked || watching
    if needed, activity == nil {
      activity = ProcessInfo.processInfo.beginActivity(
        options: .userInitiatedAllowingIdleSystemSleep, reason: "Auto-lock and clipboard sync")
    } else if !needed, let current = activity {
      ProcessInfo.processInfo.endActivity(current)
      activity = nil
    }
  }

  // MARK: - 主窗口

  func showMainWindow() {
    panel.close()
    if NSApp.activationPolicy() != .regular { NSApp.setActivationPolicy(.regular) }
    if window.isMiniaturized { window.deminiaturize(nil) }
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
    shown()
  }

  private func shown() {
    window.miniwindowImage = nil
    channel.invokeMethod("windowShown", arguments: nil)
    DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [window] in window.hideCover() }
  }

  func windowDidDeminiaturize(_ notification: Notification) { shown() }

  /// 全屏时空的工具栏会在顶上留一条
  func windowWillEnterFullScreen(_ notification: Notification) { window.toolbar?.isVisible = false }
  func windowWillExitFullScreen(_ notification: Notification) { window.toolbar?.isVisible = true }

  func windowShouldClose(_ sender: NSWindow) -> Bool {
    // 没有菜单栏图标时，关窗口就是退出
    confirmLeave(quitting: statusItem == nil) { [weak self] ok in
      guard let self, ok else { return }
      if self.statusItem == nil {
        self.terminating = true
        NSApp.terminate(nil)
      } else {
        self.window.orderOut(nil)
      }
    }
    return false
  }

  /// 有没保存的内容时先问用户
  private func confirmLeave(quitting: Bool, _ done: @escaping (Bool) -> Void) {
    guard ready else { return done(true) }
    channel.invokeMethod("confirmLeave", arguments: quitting) { done($0 as? Bool ?? true) }
  }

  func shouldTerminate() -> NSApplication.TerminateReply {
    if terminating || !ready { return .terminateNow }
    confirmLeave(quitting: true) { NSApp.reply(toApplicationShouldTerminate: $0) }
    return .terminateLater
  }

  private func titleBarDoubleClicked() {
    switch UserDefaults.standard.string(forKey: "AppleActionOnDoubleClick") {
    case "Minimize": window.performMiniaturize(nil)
    case "None": break
    default: window.performZoom(nil)
    }
  }

  private func setAllowScreenCapture(_ allow: Bool) {
    let type: NSWindow.SharingType = allow ? .readOnly : .none
    window.sharingType = type
    panel.sharingType = type
  }

  // MARK: - 系统锁屏、睡眠、切换用户

  private func observeSystemLock() {
    let workspace = NSWorkspace.shared.notificationCenter
    for name in [
      NSWorkspace.willSleepNotification, NSWorkspace.sessionDidResignActiveNotification,
    ] {
      workspace.addObserver(self, selector: #selector(systemLocked), name: name, object: nil)
    }
    let distributed = DistributedNotificationCenter.default()
    distributed.addObserver(
      self, selector: #selector(systemLocked), name: .init("com.apple.screenIsLocked"), object: nil)
    for (center, name) in [
      (workspace, NSWorkspace.didWakeNotification),
      (workspace, NSWorkspace.sessionDidBecomeActiveNotification),
      (distributed, Notification.Name("com.apple.screenIsUnlocked")),
    ] as [(NotificationCenter, Notification.Name)] {
      center.addObserver(self, selector: #selector(systemUnlocked), name: name, object: nil)
    }
  }

  private var unlockCheck: Timer?

  @objc private func systemLocked(_ notification: Notification) {
    unlockCheck?.invalidate()
    unlockCheck = nil
    clipboard.suspended = true
    panel.close()
    channel.invokeMethod("systemLocked", arguments: nil)
  }

  /// 睡醒、切回这个用户时多半还停在锁屏上，锁屏解开的通知到达时状态也可能还没变。
  /// 每秒看一次，直到真的解开，漏掉的话剪贴板会一直停着
  @objc private func systemUnlocked(_ notification: Notification) {
    guard clipboard.suspended, !checkUnlocked(), unlockCheck == nil else { return }
    unlockCheck = .scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
      _ = self?.checkUnlocked()
    }
  }

  private func checkUnlocked() -> Bool {
    let session = CGSessionCopyCurrentDictionary() as? [String: Any]
    let locked = session?["CGSSessionScreenIsLocked"] as? Bool ?? false
    let onConsole = session?[kCGSessionOnConsoleKey as String] as? Bool ?? true
    guard !locked, onConsole else { return false }
    unlockCheck?.invalidate()
    unlockCheck = nil
    clipboard.suspended = false
    channel.invokeMethod("systemUnlocked", arguments: nil)
    return true
  }

  // MARK: - 登录时打开

  private var canOpenAtLogin: Bool {
    if #available(macOS 13, *) { return true }
    return false
  }

  private var openAtLogin: Bool {
    if #available(macOS 13, *) { return SMAppService.mainApp.status == .enabled }
    return false
  }

  private func setOpenAtLogin(_ value: Bool) -> Bool {
    guard #available(macOS 13, *) else { return false }
    do {
      if value {
        try SMAppService.mainApp.register()
      } else {
        try SMAppService.mainApp.unregister()
      }
    } catch {
      NSLog("Open at login failed: \(error.localizedDescription)")
    }
    return openAtLogin
  }

  // MARK: - 菜单栏图标和小窗

  private func setShowInMenuBar(_ show: Bool) {
    if !show {
      if let statusItem { NSStatusBar.system.removeStatusItem(statusItem) }
      statusItem = nil
      return
    }
    guard statusItem == nil else { return }
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    item.button?.image = Glyph.image("key", size: 18, stroke: 2.2)
    item.button?.toolTip = Self.appName
    item.button?.setAccessibilityLabel(Self.appName)
    item.button?.target = self
    item.button?.action = #selector(statusItemClicked)
    item.button?.sendAction(on: [.leftMouseDown, .rightMouseDown])
    statusItem = item
  }

  @objc private func statusItemClicked() {
    let event = NSApp.currentEvent
    let secondary =
      event?.type == .rightMouseDown || event?.modifierFlags.contains(.control) == true
    guard secondary, let button = statusItem?.button else {
      // 刚因为点到图标外面而关掉：这一下就是点图标，不要又打开
      if Date().timeIntervalSince(panel.closedAt) < 0.2 { return }
      return togglePanel()
    }
    panel.close()
    let menu = NSMenu()
    menu.addItem(item("openWindow", #selector(openWindow)))
    menu.addItem(item("lock", #selector(menuAction), id: "lock"))
    menu.addItem(.separator())
    menu.addItem(item("quit", #selector(NSApplication.terminate), target: NSApp))
    menu.popUp(positioning: nil, at: NSPoint(x: 0, y: button.bounds.height + 6), in: button)
  }

  private func togglePanel() {
    guard ready else { return }
    if panel.isVisible { return panel.close() }
    panel.open(under: statusItem?.button)
  }

  // MARK: - 应用菜单

  private static let appName =
    Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? "Keystow"

  /// Dart 端给出文案之前先用英文
  private static let fallback = [
    "about": "About Keystow", "settings": "Settings…", "services": "Services",
    "hide": "Hide Keystow", "hideOthers": "Hide Others", "showAll": "Show All",
    "quit": "Quit Keystow", "file": "File", "newItem": "New Item", "lock": "Lock",
    "closeWindow": "Close Window", "edit": "Edit", "undo": "Undo", "redo": "Redo", "cut": "Cut",
    "copy": "Copy", "paste": "Paste", "selectAll": "Select All", "find": "Find", "view": "View",
    "fullScreen": "Enter Full Screen", "window": "Window", "minimize": "Minimize", "zoom": "Zoom",
    "openWindow": "Open Main Window", "bringAllToFront": "Bring All to Front",
  ]

  private func title(_ key: String) -> String { titles[key] ?? Self.fallback[key] ?? key }

  private func item(
    _ key: String, _ action: Selector?, _ shortcut: String = "",
    _ modifiers: NSEvent.ModifierFlags = .command, target: AnyObject? = nil, id: String? = nil
  ) -> NSMenuItem {
    let item = NSMenuItem(title: title(key), action: action, keyEquivalent: shortcut)
    item.keyEquivalentModifierMask = modifiers
    item.target = target ?? self
    item.representedObject = id
    return item
  }

  private func buildMenu() {
    // 不让系统自己再加一条系统语言的全屏菜单
    UserDefaults.standard.register(defaults: ["NSFullScreenMenuItemEverywhere": false])
    let main = NSMenu()
    func add(_ key: String, _ items: [NSMenuItem]) -> NSMenu {
      let menu = NSMenu(title: title(key))
      items.forEach(menu.addItem)
      let holder = NSMenuItem(title: title(key), action: nil, keyEquivalent: "")
      holder.submenu = menu
      main.addItem(holder)
      return menu
    }
    let services = NSMenuItem(title: title("services"), action: nil, keyEquivalent: "")
    services.submenu = NSMenu(title: title("services"))
    _ = add("about", [
      item("about", #selector(NSApplication.orderFrontStandardAboutPanel(_:)), target: NSApp),
      .separator(),
      item("settings", #selector(menuAction), ",", id: "settings"),
      .separator(),
      services,
      .separator(),
      item("hide", #selector(NSApplication.hide), "h", target: NSApp),
      item("hideOthers", #selector(NSApplication.hideOtherApplications), "h", [.command, .option],
        target: NSApp),
      item("showAll", #selector(NSApplication.unhideAllApplications), target: NSApp),
      .separator(),
      item("quit", #selector(NSApplication.terminate), "q", target: NSApp),
    ])
    _ = add("file", [
      item("newItem", #selector(menuAction), "n", id: "newItem"),
      .separator(),
      item("lock", #selector(menuAction), "l", id: "lock"),
      .separator(),
      item("closeWindow", #selector(closeFront), "w"),
    ])
    _ = add("edit", [
      item("undo", #selector(editAction), "z", id: "undo:"),
      item("redo", #selector(editAction), "z", [.command, .shift], id: "redo:"),
      .separator(),
      item("cut", #selector(editAction), "x", id: "cut:"),
      item("copy", #selector(editAction), "c", id: "copy:"),
      item("paste", #selector(editAction), "v", id: "paste:"),
      item("selectAll", #selector(editAction), "a", id: "selectAll:"),
      .separator(),
      item("find", #selector(menuAction), "f", id: "find"),
    ])
    _ = add("view", [
      // 直接用 toggleFullScreen: 的话，系统会把标题换成系统语言
      item("fullScreen", #selector(toggleFullScreen), "f", [.command, .control])
    ])
    NSApp.windowsMenu = add("window", [
      item("minimize", #selector(NSWindow.performMiniaturize), "m", target: window),
      item("zoom", #selector(NSWindow.performZoom), target: window),
      .separator(),
      item("openWindow", #selector(openWindow), "0"),
      item("bringAllToFront", #selector(NSApplication.arrangeInFront), target: NSApp),
    ])
    NSApp.servicesMenu = services.submenu
    NSApp.mainMenu = main
  }

  func validateMenuItem(_ item: NSMenuItem) -> Bool {
    switch item.representedObject as? String {
    case "newItem", "lock", "find", "settings": return unlocked
    default: return true
    }
  }

  @objc private func openWindow() { showMainWindow() }
  @objc private func toggleFullScreen() { window.toggleFullScreen(nil) }

  @objc private func menuAction(_ sender: NSMenuItem) {
    guard let id = sender.representedObject as? String else { return }
    if id != "lock" { showMainWindow() }
    channel.invokeMethod("menu", arguments: id)
  }

  @objc private func closeFront() {
    if panel.isKeyWindow { return panel.close() }
    NSApp.keyWindow?.performClose(nil)
  }

  /// Flutter 的输入框不认系统的编辑命令，在主窗口里交给 Dart 处理
  @objc private func editAction(_ sender: NSMenuItem) {
    guard let id = sender.representedObject as? String else { return }
    if window.isKeyWindow {
      channel.invokeMethod("edit", arguments: id)
    } else {
      NSApp.sendAction(Selector(id), to: nil, from: sender)
    }
  }
}

extension NSColor {
  convenience init(argb: Int) {
    self.init(
      srgbRed: CGFloat(argb >> 16 & 0xFF) / 255, green: CGFloat(argb >> 8 & 0xFF) / 255,
      blue: CGFloat(argb & 0xFF) / 255, alpha: CGFloat(argb >> 24 & 0xFF) / 255)
  }
}
