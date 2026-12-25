import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private static let frameName = "KeystowMainWindow"

  /// 锁定后窗口第一次露面时盖在上面，等 Flutter 画出新的一帧再撤掉。
  /// 窗口藏着时 Flutter 不出帧，不盖的话会闪一下锁定前的内容
  private var cover: NSView?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    contentViewController = flutterViewController

    styleMask.insert(.fullSizeContentView)
    titlebarAppearsTransparent = true
    titleVisibility = .hidden
    // 空的工具栏把标题栏撑高，红黄绿按钮跟着往下移，和左侧导航的留白对齐
    toolbar = NSToolbar()
    toolbarStyle = .unifiedCompact
    title = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? "Keystow"
    isReleasedWhenClosed = false
    isRestorable = false
    tabbingMode = .disallowed
    collectionBehavior.insert(.fullScreenPrimary)

    minSize = NSSize(width: 800, height: 600)
    if !setFrameUsingName(Self.frameName) {
      setContentSize(NSSize(width: 1080, height: 740))
      center()
    }
    setFrameAutosaveName(Self.frameName)

    RegisterGeneratedPlugins(registry: flutterViewController)
    (NSApp.delegate as? AppDelegate)?.attach(
      window: self, messenger: flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }

  /// 登录时自动打开不显示窗口，引擎不会自己启动
  func runEngine() {
    _ = (contentViewController as? FlutterViewController)?.engine.run(withEntrypoint: nil)
  }

  func showCover(color: NSColor) {
    guard cover == nil, let content = contentView else { return }
    let view = NSView(frame: content.bounds)
    view.autoresizingMask = [.width, .height]
    view.wantsLayer = true
    view.layer?.backgroundColor = color.cgColor
    content.addSubview(view)
    cover = view
  }

  func hideCover() {
    cover?.removeFromSuperview()
    cover = nil
  }
}
