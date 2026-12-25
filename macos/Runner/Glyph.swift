import Cocoa

/// 界面稿里的线条图标（24×24 画布），由系统把 SVG 画出来，颜色由使用的地方染。
enum Glyph {
  private static let paths = [
    "search": #"<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4.5 4.5"/>"#,
    "copy": #"<rect x="8.5" y="8.5" width="11.5" height="11.5" rx="3"/><path d="M15.5 8.5V7a3 3 0 0 0-3-3H7a3 3 0 0 0-3 3v5.5a3 3 0 0 0 3 3h1.5"/>"#,
    "lock": #"<rect x="5" y="10.5" width="14" height="9.5" rx="3"/><path d="M8 10.5V8a4 4 0 0 1 8 0v2.500"/>"#,
    "key": #"<circle cx="8" cy="15.5" r="4"/><path d="M11 12.5L19 4.5M15.5 8l3 3"/>"#,
    "arrow": #"<path d="M5 12h14M13 6l6 6-6 6"/>"#,
    "computer": #"<rect x="4.5" y="5" width="15" height="10.5" rx="2.2"/><path d="M2.5 19h19"/>"#,
    "phone": #"<rect x="6" y="3.5" width="12" height="17" rx="3"/><path d="M10 17.5h4"/>"#,
    "login": #"<circle cx="12" cy="12" r="8.5"/><path d="M3.5 12h17M12 3.5c2.6 2.6 3.6 5.4 3.6 8.5s-1 5.900-3.600 8.500c-2.600-2.600-3.600-5.400-3.600-8.500s1-5.900 3.600-8.500z"/>"#,
    "card": #"<rect x="3" y="5.5" width="18" height="13" rx="3"/><path d="M3 10h18M6.5 15h3"/>"#,
    "identity": #"<circle cx="12" cy="8.5" r="3.8"/><path d="M5 19.5c1-3.8 3.7-5.300 7-5.300s6 1.500 7 5.300"/>"#,
    "secureNote": #"<path d="M5 6h14M5 11h14M5 16h8"/>"#,
  ]

  private static var cache: [String: NSImage] = [:]

  static func image(_ name: String, size: CGFloat, stroke: CGFloat = 2) -> NSImage {
    let key = "\(name)-\(size)-\(stroke)"
    if let image = cache[key] { return image }
    let svg = """
      <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" \
      fill="none" stroke="#000" stroke-width="\(stroke)" stroke-linecap="round" \
      stroke-linejoin="round">\(paths[name] ?? "")</svg>
      """
    let image = NSImage(data: Data(svg.utf8)) ?? NSImage()
    image.size = NSSize(width: size, height: size)
    image.isTemplate = true
    cache[key] = image
    return image
  }
}
