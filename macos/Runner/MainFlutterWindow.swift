import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController

    // 最小窗口尺寸
    self.minSize = NSSize(width: 800, height: 600)

    // 若初始尺寸过小，则重置为合理默认值并居中
    if self.frame.width < 800 || self.frame.height < 600 {
      self.setContentSize(NSSize(width: 1024, height: 768))
      self.center()
    } else {
      self.setFrame(self.frame, display: true)
    }

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
