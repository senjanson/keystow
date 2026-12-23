import CoreGraphics
import Foundation

/// 一把钥匙和它所在色块的四个颜色，照搬 key_palette.dart，浅色、深色模式共用。
struct KeyPalette: Equatable {
  let name: String
  /// 色块底色（0xRRGGBB，下同）
  let ground: UInt32
  /// 钥匙亮面
  let key: UInt32
  /// 钥匙暗面
  let keyShade: UInt32
  /// 写在色块上的文字，和 `ground` 的对比度不低于 4.5:1
  let ink: UInt32

  /// 底色偏深的几组，投影要加重才看得见。
  var isDark: Bool { self == .forest || self == .navy }

  /// 有内置品牌图标的条目用配好的颜色，其余按编号从固定的几组里取。
  ///
  /// 只看编号和图标名，绝不能传入密码、用户名等内容，理由见 `KeyShape`。
  static func of(itemId: String, brandKey: String?) -> KeyPalette {
    brandKey.flatMap { brands[$0] } ?? forId(itemId)
  }

  static func forId(_ id: String) -> KeyPalette {
    var random = KeyRandom("color" + id)
    return all[Int(random.next() * 12)]
  }

  static let violet = KeyPalette(
    name: "violet", ground: 0xCDB9F5, key: 0x2A2448, keyShade: 0x130F26, ink: 0x1A1530)
  static let coral = KeyPalette(
    name: "coral", ground: 0xFFC4B8, key: 0xE0303B, keyShade: 0xAE1424, ink: 0x3F0A0E)
  static let forest = KeyPalette(
    name: "forest", ground: 0x12452F, key: 0x46E383, keyShade: 0x1FB55B, ink: 0xE9FFF1)
  static let yellow = KeyPalette(
    name: "yellow", ground: 0xF9CB40, key: 0x322B22, keyShade: 0x15110D, ink: 0x2A2110)
  static let blue = KeyPalette(
    name: "blue", ground: 0xBFD8FF, key: 0x1D6CF0, keyShade: 0x0D48B0, ink: 0x0A2147)
  static let pink = KeyPalette(
    name: "pink", ground: 0xFFCADB, key: 0xF0407C, keyShade: 0xBD1956, ink: 0x4A0A22)
  static let mint = KeyPalette(
    name: "mint", ground: 0xBDEBC8, key: 0x12A150, keyShade: 0x087535, ink: 0x06331A)
  static let peach = KeyPalette(
    name: "peach", ground: 0xFFD9B0, key: 0x7C3FF2, keyShade: 0x5422BF, ink: 0x2E1405)
  static let aqua = KeyPalette(
    name: "aqua", ground: 0xBFEBF0, key: 0x0E7C8C, keyShade: 0x08525E, ink: 0x062F36)
  static let navy = KeyPalette(
    name: "navy", ground: 0x1B2A5C, key: 0x8FB4FF, keyShade: 0x5C86E8, ink: 0xEAF0FF)
  static let sand = KeyPalette(
    name: "sand", ground: 0xE9E0D0, key: 0x7A4A2B, keyShade: 0x54301A, ink: 0x2A1F14)
  static let slate = KeyPalette(
    name: "slate", ground: 0xD5D9E0, key: 0x2B3340, keyShade: 0x151A22, ink: 0x161B24)

  /// 顺序参与“编号 → 颜色”的计算，不能改，只能两边一起在末尾追加。
  static let all: [KeyPalette] = [
    .violet, .coral, .forest, .yellow, .blue, .pink,
    .mint, .peach, .aqua, .navy, .sand, .slate,
  ]

  /// 内置品牌图标 → 颜色。
  static let brands: [String: KeyPalette] = [
    "163mail": .coral,
    "1password": .blue,
    "adobe": .coral,
    "airbnb": .coral,
    "alipay": .blue,
    "amazon": .yellow,
    "anthropic": .coral,
    "apple": .sand,
    "atlassian": .yellow,
    "aws": .violet,
    "azure": .blue,
    "baidu": .blue,
    "bilibili": .pink,
    "bitwarden": .blue,
    "blizzard": .blue,
    "canva": .aqua,
    "ccb": .blue,
    "cloudflare": .blue,
    "cmb": .coral,
    "dashlane": .aqua,
    "didi": .peach,
    "digitalocean": .blue,
    "dingding": .blue,
    "discord": .navy,
    "douyin": .coral,
    "dropbox": .blue,
    "ebay": .blue,
    "epic": .navy,
    "facetime": .mint,
    "feishu": .blue,
    "figma": .peach,
    "firebase": .yellow,
    "gcp": .blue,
    "github": .violet,
    "gitlab": .slate,
    "gmail": .coral,
    "google": .blue,
    "heroku": .sand,
    "icbc": .coral,
    "icloud": .blue,
    "instagram": .pink,
    "iqiyi": .mint,
    "jd": .coral,
    "jike": .yellow,
    "jira": .blue,
    "lastpass": .coral,
    "line": .mint,
    "linkedin": .blue,
    "lyft": .pink,
    "mastercard": .coral,
    "meituan": .yellow,
    "meta": .yellow,
    "microsoft": .blue,
    "netease": .coral,
    "netflix": .coral,
    "nintendo": .coral,
    "nordvpn": .navy,
    "notion": .yellow,
    "openai": .violet,
    "outlook": .blue,
    "paypal": .blue,
    "pinduoduo": .coral,
    "playstation": .blue,
    "protonmail": .navy,
    "qq": .coral,
    "qqmail": .yellow,
    "revolut": .navy,
    "riot": .coral,
    "shopify": .mint,
    "signal": .navy,
    "skype": .blue,
    "slack": .pink,
    "spdb": .navy,
    "spotify": .forest,
    "steam": .blue,
    "stripe": .navy,
    "surfshark": .aqua,
    "taobao": .coral,
    "telegram": .blue,
    "tiktok": .aqua,
    "tmall": .coral,
    "trello": .blue,
    "twitter": .slate,
    "twitter_x": .sand,
    "uber": .yellow,
    "vercel": .violet,
    "visa": .blue,
    "wechat": .mint,
    "weibo": .yellow,
    "whatsapp": .mint,
    "wise": .mint,
    "wordpress": .blue,
    "xbox": .mint,
    "xiaohongshu": .coral,
    "yahoo": .violet,
    "youku": .aqua,
    "youtube": .coral,
    "zhihu": .blue,
    "zoom": .blue,
  ]
}
