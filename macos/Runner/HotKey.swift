import Carbon.HIToolbox
import Cocoa

/// 全局快捷键。`RegisterEventHotKey` 在沙盒里可用，不需要辅助功能权限。
final class HotKey {
  var onPressed: (() -> Void)?

  private var ref: EventHotKeyRef?
  private var handler: EventHandlerRef?
  private var nextId: UInt32 = 1
  private var current: String?

  /// 换成 [text]（形如 `alt+meta+k`，空字符串是不用快捷键）。注册不上时保留原来的，返回 false
  func set(_ text: String) -> Bool {
    if text.isEmpty {
      if let ref { UnregisterEventHotKey(ref) }
      ref = nil
      current = nil
      return true
    }
    if text == current { return true }
    guard let (code, modifiers) = Self.parse(text), !Self.usedBySystem(code, modifiers) else {
      return false
    }
    installHandler()
    // 默认允许几个 App 注册同一个组合，按下时都会收到。加上 exclusive，别人占了就注册失败
    var new: EventHotKeyRef?
    let id = EventHotKeyID(signature: OSType(0x4B_53_54_57), id: nextId)  // 'KSTW'
    let status = RegisterEventHotKey(
      code, modifiers, id, GetEventDispatcherTarget(), OptionBits(kEventHotKeyExclusive), &new)
    guard status == noErr, let new else { return false }
    if let ref { UnregisterEventHotKey(ref) }
    nextId += 1
    ref = new
    current = text
    return true
  }

  private func installHandler() {
    guard handler == nil else { return }
    var spec = EventTypeSpec(
      eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
    InstallEventHandler(
      GetEventDispatcherTarget(),
      { _, _, context in
        guard let context else { return noErr }
        Unmanaged<HotKey>.fromOpaque(context).takeUnretainedValue().onPressed?()
        return noErr
      }, 1, &spec, Unmanaged.passUnretained(self).toOpaque(), &handler)
  }

  // MARK: - 解析

  private static func parse(_ text: String) -> (UInt32, UInt32)? {
    var modifiers = 0
    var code: Int?
    for part in text.lowercased().split(separator: "+") {
      switch part {
      case "meta": modifiers |= cmdKey
      case "alt": modifiers |= optionKey
      case "ctrl": modifiers |= controlKey
      case "shift": modifiers |= shiftKey
      default:
        guard code == nil else { return nil }
        code = keyCode(for: String(part))
      }
    }
    // 只有 Shift 或没有修饰键会抢走正常打字
    guard let code, modifiers & (cmdKey | optionKey | controlKey) != 0 else { return nil }
    return (UInt32(code), UInt32(modifiers))
  }

  private static let named: [String: Int] = [
    "space": kVK_Space, "enter": kVK_Return, "tab": kVK_Tab,
    "f1": kVK_F1, "f2": kVK_F2, "f3": kVK_F3, "f4": kVK_F4, "f5": kVK_F5, "f6": kVK_F6,
    "f7": kVK_F7, "f8": kVK_F8, "f9": kVK_F9, "f10": kVK_F10, "f11": kVK_F11, "f12": kVK_F12,
  ]

  /// 按当前键盘布局找字母对应的键：法语、德语键盘上字母的位置和美式不同
  private static func keyCode(for key: String) -> Int? {
    if let code = named[key] { return code }
    guard key.count == 1,
      let source = TISCopyCurrentASCIICapableKeyboardLayoutInputSource()?.takeRetainedValue(),
      let raw = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData)
    else { return nil }
    let data = Unmanaged<CFData>.fromOpaque(raw).takeUnretainedValue() as Data
    return data.withUnsafeBytes { bytes -> Int? in
      guard let layout = bytes.bindMemory(to: UCKeyboardLayout.self).baseAddress else { return nil }
      for code in 0..<64 {
        var dead: UInt32 = 0
        var length = 0
        var chars = [UniChar](repeating: 0, count: 4)
        let status = UCKeyTranslate(
          layout, UInt16(code), UInt16(kUCKeyActionDisplay), 0, UInt32(LMGetKbdType()),
          OptionBits(kUCKeyTranslateNoDeadKeysBit), &dead, chars.count, &length, &chars)
        if status == noErr, length > 0,
          String(utf16CodeUnits: chars, count: length).lowercased() == key
        {
          return code
        }
      }
      return nil
    }
  }

  /// 系统自己的快捷键（聚焦搜索、截屏、切换输入法）：注册会成功，但按了没反应
  private static func usedBySystem(_ code: UInt32, _ modifiers: UInt32) -> Bool {
    var list: Unmanaged<CFArray>?
    guard CopySymbolicHotKeys(&list) == noErr,
      let keys = list?.takeRetainedValue() as? [[String: Any]]
    else { return false }
    return keys.contains {
      ($0[kHISymbolicHotKeyEnabled] as? Bool) == true
        && ($0[kHISymbolicHotKeyCode] as? Int) == Int(code)
        && ($0[kHISymbolicHotKeyModifiers] as? Int) == Int(modifiers)
    }
  }
}
