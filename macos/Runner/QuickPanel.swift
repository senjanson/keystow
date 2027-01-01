import Cocoa
import SwiftUI

/// 菜单栏小窗。搜索、解密、复制、解锁都在 Dart 端，这里只画界面、收按键。
/// 密码和验证码不会传到这边，传过来的只有标题、用户名和提示文字。
final class QuickPanel: NSPanel {
  let model = QuickPanelModel()
  var onVisibleChanged: ((Bool) -> Void)?
  var send: ((String, Any?) -> Void)? {
    didSet { model.send = send }
  }

  /// 系统的触控 ID 弹窗会抢走焦点，这时不能当成点了外面
  var authenticating = false

  private(set) var closedAt = Date.distantPast
  private var outsideClicks: Any?

  init() {
    super.init(
      contentRect: NSRect(x: 0, y: 0, width: QuickPanelView.width, height: 200),
      styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
    isOpaque = false
    backgroundColor = .clear
    hasShadow = true
    level = .popUpMenu
    hidesOnDeactivate = false
    isReleasedWhenClosed = false
    animationBehavior = .none
    acceptsMouseMovedEvents = true
    // 只跟着当前空间的话，切换空间的动画没放完时打开，小窗会留在旧空间：看不见却占着键盘
    collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
    PanelFonts.register()
    model.onHeight = { [weak self] in self?.setHeight($0) }
    contentView = NSHostingView(rootView: QuickPanelView(model: model))
  }

  override var canBecomeKey: Bool { true }

  func open(under button: NSStatusBarButton?) {
    authenticating = false
    model.reset()
    place(under: button)
    // 先让 Dart 给出最新内容再显示，不闪一下上次的
    send?("panelOpened", nil)
    makeKeyAndOrderFront(nil)
    outsideClicks = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) {
      [weak self] _ in
      guard let self, !self.authenticating else { return }
      self.close()
    }
    onVisibleChanged?(true)
  }

  override func close() {
    guard isVisible else { return }
    if let outsideClicks { NSEvent.removeMonitor(outsideClicks) }
    outsideClicks = nil
    closedAt = Date()
    super.close()
    model.reset()
    send?("panelClosed", nil)
    onVisibleChanged?(false)
  }

  override func resignKey() {
    super.resignKey()
    // 等焦点落定：输入法候选窗之类会让它短暂失去焦点
    DispatchQueue.main.async { [weak self] in
      guard let self, self.isVisible, !self.isKeyWindow, !self.authenticating else { return }
      self.close()
    }
  }

  // MARK: - 位置

  private func place(under button: NSStatusBarButton?) {
    var origin: NSPoint
    let area: NSRect
    if let button, let bar = button.window, let screen = bar.screen {
      let anchor = bar.convertToScreen(button.convert(button.bounds, to: nil))
      area = screen.visibleFrame
      origin = NSPoint(x: anchor.midX - frame.width / 2, y: min(anchor.minY, area.maxY) - 12)
    } else {
      area = (NSScreen.main ?? NSScreen.screens[0]).visibleFrame
      origin = NSPoint(x: area.midX - frame.width / 2, y: area.maxY - 12)
    }
    origin.x = min(max(origin.x, area.minX + 12), area.maxX - frame.width - 12)
    setFrameTopLeftPoint(origin)
  }

  /// 内容变高变矮时顶边不动
  private func setHeight(_ height: CGFloat) {
    guard abs(height - frame.height) > 0.5 else { return }
    setFrame(
      NSRect(x: frame.minX, y: frame.maxY - height, width: frame.width, height: height),
      display: true)
    invalidateShadow()
  }

  // MARK: - 按键

  override func sendEvent(_ event: NSEvent) {
    switch event.type {
    case .keyDown:
      send?("activity", nil)
      if handleKey(event) { return }
    case .flagsChanged:
      model.commandDown = event.modifierFlags.contains(.command)
    case .leftMouseDown:
      send?("activity", nil)
    case .mouseMoved:
      model.selectHovered()
    default: break
    }
    super.sendEvent(event)
  }

  private func handleKey(_ event: NSEvent) -> Bool {
    // 输入法正在选字，回车、上下键、Esc 都归它
    if (firstResponder as? NSTextView)?.hasMarkedText() == true { return false }
    switch event.keyCode {
    case 53:  // Esc
      close()
    case 125 where model.unlocked: model.move(1)
    case 126 where model.unlocked: model.move(-1)
    case 36, 76:  // 回车、小键盘回车
      model.submit(secondary: event.modifierFlags.contains(.command))
    default: return false
    }
    return true
  }

  override func fieldEditor(_ createFlag: Bool, for object: Any?) -> NSText? {
    let editor = super.fieldEditor(createFlag, for: object)
    (editor as? NSTextView)?.insertionPointColor = NSColor(argb: 0xFFF2_482B)
    return editor
  }
}

// MARK: - 数据

final class QuickPanelModel: ObservableObject {
  struct Item: Identifiable, Equatable {
    let id: String
    let title: String
    let subtitle: String
    let asset: String?
    let file: String?
    let glyph: String
    let ground: Int
    let ink: Int
    /// 回车、⌘回车做什么。没有第二种操作时是 nil
    let action: String
    let secondary: String?
  }

  struct Clip: Identifiable, Equatable {
    let id: Int
    let text: String
    let from: String
    let glyph: String
    let ground: Int
    let ink: Int
  }

  @Published private(set) var status = "locked"
  @Published private(set) var colors: [String: Int] = [:]
  @Published private(set) var strings: [String: String] = [:]
  @Published private(set) var fonts: [String: String] = [:]
  @Published private(set) var rtl = false
  @Published private(set) var items: [Item] = []
  @Published private(set) var clips: [Clip] = []
  @Published private(set) var syncText = ""
  @Published private(set) var syncColor = 0
  @Published private(set) var message = ""
  @Published private(set) var messageIsError = false
  @Published private(set) var busy = false
  @Published private(set) var biometric = false
  @Published var selected = 0
  @Published var commandDown = false
  @Published var query = "" {
    didSet {
      guard query != oldValue else { return }
      // 改了搜索词，之前按的回车、上下键就不算了。改回原来的词也要等新的条目
      waiting = []
      itemsQuery = nil
      send?("query", query)
    }
  }
  @Published var password = ""
  /// 每次打开加一，用来把焦点放回输入框
  @Published private(set) var openCount = 0

  var send: ((String, Any?) -> Void)?
  var onHeight: ((CGFloat) -> Void)?

  var unlocked: Bool { status == "unlocked" }

  /// 现在的条目是按哪个搜索词找出来的，还没收到时是 nil
  private var itemsQuery: String?

  /// 条目还没跟上搜索框时按的键，等对得上的条目到了再做，不然会复制到上一次结果的密码
  private enum Key {
    case move(Int)
    /// 回车，值是有没有带 ⌘
    case submit(Bool)
  }
  private var waiting: [Key] = []
  private var stale: Bool { itemsQuery != query }

  func color(_ key: String) -> Color { Color(nsColor: NSColor(argb: colors[key] ?? 0)) }
  func text(_ key: String) -> String { strings[key] ?? "" }

  func reset() {
    clearSearch()
    password = ""
    selected = 0
    hovered = nil
    resting = NSEvent.mouseLocation
    commandDown = false
    message = ""
    openCount += 1
  }

  private func clearSearch() {
    query = ""
    itemsQuery = nil
    waiting = []
  }

  /// 只更新传过来的字段
  func update(_ args: [String: Any]) {
    if let v = args["status"] as? String, v != status {
      status = v
      password = ""
      // Dart 端这时也清掉搜索词，两边要一致
      clearSearch()
      openCount += 1
      // 小窗关着时 Dart 不推送条目和剪贴板，锁定后要自己清掉
      if !unlocked {
        items = []
        clips = []
      }
    }
    if let v = args["colors"] as? [String: Int], v != colors { colors = v }
    if let v = args["strings"] as? [String: String] { strings.merge(v) { $1 } }
    if let v = args["fonts"] as? [String: String], v != fonts { fonts = v }
    if let v = args["rtl"] as? Bool { rtl = v }
    // 搜索词已经改了，旧词的结果晚到了也不用
    if let v = args["items"] as? [[String: Any]], args["query"] as? String == query {
      let old = items.indices.contains(selected) ? items[selected].id : nil
      items = v.compactMap(Self.item)
      resting = NSEvent.mouseLocation
      // 列表自己变了（比如同步来新条目）保持选中的那一条，换了搜索词从头选
      let keep = !stale
      itemsQuery = query
      selected = keep ? items.firstIndex { $0.id == old } ?? 0 : 0
      pressWaiting()
    }
    if let v = args["clips"] as? [[String: Any]] {
      clips = v.enumerated().map { index, m in
        Clip(
          id: index, text: m["text"] as? String ?? "", from: m["from"] as? String ?? "",
          glyph: m["glyph"] as? String ?? "computer", ground: m["ground"] as? Int ?? 0,
          ink: m["ink"] as? Int ?? 0)
      }
    }
    if let v = args["syncText"] as? String { syncText = v }
    if let v = args["syncColor"] as? Int { syncColor = v }
    if let v = args["message"] as? String {
      message = v
      messageIsError = args["error"] as? Bool ?? false
    }
    if args["clearPassword"] as? Bool == true { password = "" }
    if let v = args["busy"] as? Bool { busy = v }
    if let v = args["biometric"] as? Bool { biometric = v }
  }

  private static func item(_ m: [String: Any]) -> Item? {
    guard let id = m["id"] as? String else { return nil }
    return Item(
      id: id, title: m["title"] as? String ?? "", subtitle: m["subtitle"] as? String ?? "",
      asset: m["asset"] as? String, file: m["file"] as? String,
      glyph: m["glyph"] as? String ?? "login", ground: m["ground"] as? Int ?? 0,
      ink: m["ink"] as? Int ?? 0, action: m["action"] as? String ?? "",
      secondary: m["secondary"] as? String)
  }

  // MARK: 操作

  /// 鼠标停在哪一条上，和它上次停住的位置
  private var hovered: String?
  private var resting = NSPoint.zero

  func hover(_ id: String, _ inside: Bool) {
    if inside { hovered = id } else if hovered == id { hovered = nil }
    selectHovered()
  }

  /// 鼠标真的动了才选中它下面那条。小窗刚好在鼠标下面打开、打字后列表换了行，都不算，
  /// 不然回车会复制到别的条目
  func selectHovered() {
    guard NSEvent.mouseLocation != resting,
      let index = items.firstIndex(where: { $0.id == hovered }), index != selected
    else { return }
    selected = index
  }

  private func pressWaiting() {
    let keys = waiting
    waiting = []
    for key in keys {
      switch key {
      case .move(let step): move(step)
      case .submit(let secondary): submit(secondary: secondary)
      }
    }
  }

  func move(_ step: Int) {
    if stale {
      waiting.append(.move(step))
      return
    }
    guard !items.isEmpty else { return }
    resting = NSEvent.mouseLocation
    selected = min(max(selected + step, 0), items.count - 1)
  }

  func submit(secondary: Bool) {
    switch status {
    case "unlocked":
      if stale {
        waiting.append(.submit(secondary))
        return
      }
      guard items.indices.contains(selected) else { return }
      activate(items[selected], secondary: secondary)
    case "locked":
      if password.isEmpty {
        if biometric { unlockWithBiometrics() }
      } else if !busy {
        send?("unlock", password)
      }
    default: send?("openMain", nil)
    }
  }

  /// 用鼠标点：那一行写着什么就做什么，按住 ⌘ 时写的是第二种操作
  func click(_ item: Item) {
    // 已经点了这一条，前面排着的回车不能再去复制别的
    waiting = []
    activate(item, secondary: commandDown && item.secondary != nil)
  }

  func copyClip(_ clip: Clip) {
    waiting = []
    send?("copyClip", clip.id)
  }

  func activate(_ item: Item, secondary: Bool) {
    if secondary && item.secondary == nil { return }
    send?("activate", ["id": item.id, "secondary": secondary])
  }

  func unlockWithBiometrics() {
    if !busy { send?("biometric", nil) }
  }
}

// MARK: - 界面，尺寸和颜色照界面稿 D7

struct QuickPanelView: View {
  static let width: CGFloat = 360
  @ObservedObject var model: QuickPanelModel

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      switch model.status {
      case "unlocked":
        SearchField(model: model)
        ResultList(model: model)
      case "locked":
        UnlockSection(model: model)
      default:
        PanelTitle(model: model, text: model.text("setup"))
      }
      MessageLine(model: model)
      if model.unlocked && !model.clips.isEmpty { ClipSection(model: model) }
      Footer(model: model)
    }
    .padding(14)
    .frame(width: Self.width)
    .background(model.color("bg"))
    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    // 边框画在最上层，和底色同圆角
    .overlay(
      RoundedRectangle(cornerRadius: 22, style: .continuous)
        .strokeBorder(Color(nsColor: NSColor(argb: 0x3380_8080)), lineWidth: 1)
    )
    .fixedSize()
    .background(
      GeometryReader { geometry in
        Color.clear
          .onAppear { model.onHeight?(geometry.size.height) }
          .onChange(of: geometry.size.height) { model.onHeight?($0) }
      }
    )
    .frame(maxHeight: .infinity, alignment: .top)
    .foregroundColor(model.color("ink"))
    .environment(\.layoutDirection, model.rtl ? .rightToLeft : .leftToRight)
  }
}

private struct SearchField: View {
  @ObservedObject var model: QuickPanelModel
  @FocusState private var focused: Bool

  var body: some View {
    HStack(spacing: 9) {
      Image(nsImage: Glyph.image("search", size: 18, stroke: 2.2))
      TextField("", text: $model.query)
        .textFieldStyle(.plain)
        .focused($focused)
        .accessibilityLabel(model.text("search"))
        .background(alignment: .leading) {
          if model.query.isEmpty {
            Text(model.text("search")).foregroundColor(model.color("sub")).lineLimit(1)
              .accessibilityHidden(true)
          }
        }
    }
    .font(model.font(.semibold, 15))
    .padding(.horizontal, 14)
    .frame(height: 44)
    .background(model.color("fill"), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    .onAppear { focused = true }
    .onChange(of: model.openCount) { _ in focused = true }
  }
}

private struct ResultList: View {
  @ObservedObject var model: QuickPanelModel

  var body: some View {
    VStack(spacing: 0) {
      ForEach(model.items) { item in
        let selected = model.items.indices.contains(model.selected)
          && model.items[model.selected].id == item.id
        Button { model.click(item) } label: { ItemRow(model: model, item: item, selected: selected) }
          .buttonStyle(.plain)
          .onHover { model.hover(item.id, $0) }
      }
      if model.items.isEmpty && !model.text("empty").isEmpty {
        Text(model.text("empty"))
          .font(model.font(.medium, 13))
          .foregroundColor(model.color("sub"))
          .frame(maxWidth: .infinity, minHeight: 52)
      }
    }
    .padding(.top, 8)
  }
}

private struct ItemRow: View {
  @ObservedObject var model: QuickPanelModel
  let item: QuickPanelModel.Item
  let selected: Bool

  var body: some View {
    HStack(spacing: 11) {
      ItemIcon(item: item)
      VStack(alignment: .leading, spacing: 0) {
        Text(item.title).font(model.font(.bold, 14.5)).lineLimit(1).frame(height: 19)
        if !item.subtitle.isEmpty {
          Text(item.subtitle).font(model.font(.medium, 12)).lineLimit(1).frame(height: 16)
            .foregroundColor(selected ? ink.opacity(0.8) : model.color("sub"))
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      if selected { Text(hint).font(model.font(.extraBold, 12)).lineLimit(1).fixedSize() }
    }
    .padding(.horizontal, 8)
    .frame(height: 52)
    .foregroundColor(selected ? ink : model.color("ink"))
    .background(
      selected ? Color(nsColor: NSColor(argb: item.ground)) : .clear,
      in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    .contentShape(Rectangle())
  }

  private var ink: Color { Color(nsColor: NSColor(argb: item.ink)) }

  private var hint: String {
    if model.commandDown, let secondary = item.secondary { return "⌘↵ " + secondary }
    return "↵ " + item.action
  }
}

private struct ItemIcon: View {
  let item: QuickPanelModel.Item

  var body: some View {
    let shape = RoundedRectangle(cornerRadius: 34 * 0.3)
    Group {
      if let image = PanelImages.load(asset: item.asset, file: item.file) {
        Image(nsImage: image).resizable().interpolation(.high).scaledToFill()
      } else {
        Color(nsColor: NSColor(argb: item.ground)).overlay(
          Image(nsImage: Glyph.image(item.glyph, size: 18))
            .foregroundColor(Color(nsColor: NSColor(argb: item.ink))))
      }
    }
    .frame(width: 34, height: 34)
    .clipShape(shape)
    .overlay(shape.strokeBorder(Color.black.opacity(0.06), lineWidth: 1))
  }
}

private struct ClipSection: View {
  @ObservedObject var model: QuickPanelModel

  var body: some View {
    VStack(spacing: 0) {
      HStack(alignment: .firstTextBaseline) {
        Text(model.text("clipboard")).font(model.font(.black, 14))
        Spacer()
        Text(model.text("hotkey")).font(model.font(.semibold, 12)).foregroundColor(model.color("sub"))
      }
      .padding(.top, 16)
      .padding(.bottom, 4)
      ForEach(model.clips) { clip in
        VStack(spacing: 0) {
          model.color("line").frame(height: 1)
          HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 12)
              .fill(Color(nsColor: NSColor(argb: clip.ground)))
              .overlay(
                Image(nsImage: Glyph.image(clip.glyph, size: 18))
                  .foregroundColor(Color(nsColor: NSColor(argb: clip.ink))))
              .overlay(
                RoundedRectangle(cornerRadius: 12).strokeBorder(Color.black.opacity(0.06), lineWidth: 1))
              .frame(width: 34, height: 34)
            VStack(alignment: .leading, spacing: 0) {
              Text(clip.text).font(model.font(.bold, 14.5)).lineLimit(1).frame(height: 20)
              Text(clip.from).font(model.font(.medium, 12.5)).lineLimit(1).frame(height: 17)
                .foregroundColor(model.color("sub"))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button { model.copyClip(clip) } label: {
              Image(nsImage: Glyph.image("copy", size: 18))
                .foregroundColor(model.color("sub"))
                .frame(width: 36, height: 36)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(model.text("copy"))
          }
          .frame(height: 59)
        }
      }
    }
  }
}

private struct UnlockSection: View {
  @ObservedObject var model: QuickPanelModel
  @FocusState private var focused: Bool

  var body: some View {
    PanelTitle(model: model, text: model.text("locked"))
    if model.biometric {
      Button(action: model.unlockWithBiometrics) {
        Text(model.text("touchId"))
          .font(model.font(.extraBold, 15))
          .foregroundColor(model.color("onStrong"))
          .frame(maxWidth: .infinity)
          .frame(height: 44)
          .background(
            model.color("strong"), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
          .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .disabled(model.busy)
      .padding(.top, 12)
    }
    HStack(spacing: 9) {
      SecureField("", text: $model.password)
        .textFieldStyle(.plain)
        .focused($focused)
        .accessibilityLabel(model.text("password"))
        .background(alignment: .leading) {
          if model.password.isEmpty {
            Text(model.text("password")).foregroundColor(model.color("sub")).lineLimit(1)
              .accessibilityHidden(true)
          }
        }
      Button { model.submit(secondary: false) } label: {
        Group {
          if model.busy {
            ProgressView().controlSize(.small)
          } else {
            Image(nsImage: Glyph.image("arrow", size: 18, stroke: 2.2)).foregroundColor(
              model.color("onStrong"))
          }
        }
        .frame(width: 34, height: 34)
        .background(
          model.busy ? Color.clear : model.color("strong"),
          in: RoundedRectangle(cornerRadius: 10, style: .continuous))
      }
      .buttonStyle(.plain)
      .accessibilityLabel(model.text("unlock"))
    }
    .font(model.font(.semibold, 15))
    .padding(.leading, 14)
    .padding(.trailing, 5)
    .frame(height: 44)
    .background(model.color("fill"), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    .padding(.top, model.biometric ? 8 : 12)
    .onAppear { focused = true }
    .onChange(of: model.openCount) { _ in focused = true }
  }
}

private struct PanelTitle: View {
  @ObservedObject var model: QuickPanelModel
  let text: String

  var body: some View {
    Text(text).font(model.font(.black, 18)).padding(.horizontal, 4).padding(.top, 6)
      .fixedSize(horizontal: false, vertical: true)
  }
}

private struct MessageLine: View {
  @ObservedObject var model: QuickPanelModel

  var body: some View {
    if !model.message.isEmpty {
      Text(model.message)
        .font(model.font(.semibold, 12.5))
        .foregroundColor(model.color(model.messageIsError ? "danger" : "ok"))
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 4)
        .padding(.top, 8)
    }
  }
}

private struct Footer: View {
  @ObservedObject var model: QuickPanelModel

  var body: some View {
    VStack(spacing: 0) {
      model.color("line").frame(height: 1)
      HStack(spacing: 8) {
        if !model.syncText.isEmpty {
          Circle().fill(Color(nsColor: NSColor(argb: model.syncColor))).frame(width: 8, height: 8)
        }
        Text(model.syncText)
          .font(model.font(.semibold, 12.5))
          .foregroundColor(model.color("sub"))
          .lineLimit(1)
          .frame(maxWidth: .infinity, alignment: .leading)
        Button { model.send?("openMain", nil) } label: {
          Text(model.text("openMain"))
            .font(model.font(.bold, 13))
            .lineLimit(1)
            .padding(.horizontal, 13)
            .frame(height: 36)
            .background(model.color("fill"), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .fixedSize()
        if model.unlocked {
          Button { model.send?("lock", nil) } label: {
            Image(nsImage: Glyph.image("lock", size: 17, stroke: 2.2))
              .frame(width: 36, height: 36)
              .background(
                model.color("fill"), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
          }
          .buttonStyle(.plain)
          .accessibilityLabel(model.text("lock"))
        }
      }
      .padding(.top, 12)
    }
    .padding(.top, model.unlocked ? 6 : 14)
  }
}

// MARK: - 字体和图片，都从 flutter_assets 里读

enum PanelWeight: String {
  case medium, semibold, bold, extraBold, black
}

extension QuickPanelModel {
  /// Dart 端按语言给字体名；[black] 另带一个中日韩阿的特粗标题字体，没有的字再退回系统字体
  func font(_ weight: PanelWeight, _ size: CGFloat) -> Font {
    let base = NSFontDescriptor(fontAttributes: [.name: fonts[weight.rawValue] ?? ""])
    var fallbacks: [NSFontDescriptor] = []
    if weight == .black, let name = fonts["title"] {
      fallbacks.append(NSFontDescriptor(fontAttributes: [.name: name]))
    }
    let descriptor = base.addingAttributes([.cascadeList: fallbacks])
    return Font((NSFont(descriptor: descriptor, size: size) ?? .systemFont(ofSize: size)) as CTFont)
  }
}

private enum PanelFonts {
  static func register() {
    guard let folder = PanelImages.assets?.appendingPathComponent("assets/fonts"),
      let files = try? FileManager.default.contentsOfDirectory(
        at: folder, includingPropertiesForKeys: nil)
    else { return }
    for file in files where file.pathExtension == "ttf" {
      CTFontManagerRegisterFontsForURL(file as CFURL, .process, nil)
    }
  }
}

private enum PanelImages {
  static let assets = Bundle.main.privateFrameworksURL?
    .appendingPathComponent("App.framework/Resources/flutter_assets")

  private static let cache = NSCache<NSString, NSImage>()

  static func load(asset: String?, file: String?) -> NSImage? {
    let url = asset.flatMap { assets?.appendingPathComponent($0) }
      ?? file.map { URL(fileURLWithPath: $0) }
    guard let url else { return nil }
    if let image = cache.object(forKey: url.path as NSString) { return image }
    guard let image = NSImage(contentsOf: url) else { return nil }
    cache.setObject(image, forKey: url.path as NSString)
    return image
  }
}
