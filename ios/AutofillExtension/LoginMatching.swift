import AuthenticationServices
import Foundation

/// 条目网址和请求方的匹配规则，照 Android `DbHelper.kt` 的 `UrlMatcher`：
/// - 主机名去掉首尾空白、转小写、去掉结尾的点、去掉开头的 `www.`，之后至少要含一个点
///   （避免保存的 `com` 匹配所有网站）；
/// - 请求的域名等于保存的主机名，或者是它的子域名，才算匹配；反过来（保存的是子域名、
///   请求的是上级域名）不算；
/// - `androidapp://`、`android://`（Chrome 导出的写法）开头的网址是 Android App，iOS 上忽略；
/// - 反斜杠和浏览器一样当成 `/`，不然 `https://a.com\@b.com` 会被认成 b.com。
enum LoginMatcher {
  /// 系统传来的网站：`.URL` 取主机名，`.domain` 直接当域名。都规范化，去重。
  static func requestedDomains(_ identifiers: [ASCredentialServiceIdentifier]) -> [String] {
    var domains: [String] = []
    for identifier in identifiers {
      let domain: String?
      switch identifier.type {
      case .URL: domain = savedHost(identifier.identifier)
      case .domain: domain = normalizeHost(identifier.identifier)
      // 新系统的 `.app`（App 的 bundle ID）等其他类型没有网址可比
      default: domain = nil
      }
      if let domain = domain, !domains.contains(domain) { domains.append(domain) }
    }
    return domains
  }

  static func matches(urls: [String], domains: [String]) -> Bool {
    guard !domains.isEmpty else { return false }
    return urls.contains { url in
      guard let host = savedHost(url) else { return false }
      return domains.contains { $0 == host || $0.hasSuffix("." + host) }
    }
  }

  /// 保存的网址里的主机名（已规范化）。scheme 可以不写。
  static func savedHost(_ url: String) -> String? {
    let trimmed = url.trimmingCharacters(in: .whitespacesAndNewlines)
    let lowercased = trimmed.lowercased()
    if trimmed.isEmpty || lowercased.hasPrefix("androidapp://")
      || lowercased.hasPrefix("android://")
    {
      return nil
    }
    guard let host = authorityHost(trimmed) else { return nil }
    return normalizeHost(host)
  }

  static func normalizeHost(_ host: String) -> String? {
    var h = host.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    while h.hasSuffix(".") { h.removeLast() }
    if h.hasPrefix("www.") { h.removeFirst(4) }
    return h.contains(".") ? h : nil
  }

  /// 照 RFC 3986 拆出 authority 里的主机名：`[scheme://][userinfo@]host[:port]/path?query#fragment`。
  /// 只认开头的 scheme：查询参数里可能也有网址（`example.com/login?next=https://…`）。
  /// 不用 `URLComponents`：它遇到空格、中文域名等会整个返回 nil，Android 的 `Uri.parse` 更宽松。
  private static func authorityHost(_ url: String) -> String? {
    // 按码点看，不按字符：分隔符后面跟着组合记号时会并成一个字符，认不出来
    var authority = url.unicodeScalars[...]
    if let scheme = url.range(
      of: "^[a-zA-Z][a-zA-Z0-9+.\\-]*://", options: .regularExpression)
    {
      authority = url.unicodeScalars[scheme.upperBound...]
    }
    if let end = authority.firstIndex(where: { "/\\?#".unicodeScalars.contains($0) }) {
      authority = authority[..<end]
    }
    if let at = authority.lastIndex(of: "@") {
      authority = authority[authority.index(after: at)...]
    }
    if authority.first == "[" {
      // IPv6 字面量，没有点，规范化时会被丢掉
      guard let close = authority.firstIndex(of: "]") else { return nil }
      return String(authority[authority.index(after: authority.startIndex)..<close])
    }
    if let colon = authority.lastIndex(of: ":") {
      authority = authority[..<colon]
    }
    return authority.isEmpty ? nil : String(authority)
  }
}

/// 列表的数据：匹配的一组排前面，其余的在“其他登录”，各组按 `updated_at` 倒序；
/// 搜索按标题、用户名、网址过滤，不区分大小写。
struct LoginList: Equatable {
  struct Section: Equatable {
    enum Kind: Equatable { case suggested, other }
    let kind: Kind
    let entries: [LoginEntry]
  }

  let suggested: [LoginEntry]
  let other: [LoginEntry]

  init(entries: [LoginEntry], domains: [String]) {
    let sorted = entries.sorted { $0.updatedAt > $1.updatedAt }
    var suggested: [LoginEntry] = []
    var other: [LoginEntry] = []
    for entry in sorted {
      if LoginMatcher.matches(urls: entry.urls, domains: domains) {
        suggested.append(entry)
      } else {
        other.append(entry)
      }
    }
    self.suggested = suggested
    self.other = other
  }

  private init(suggested: [LoginEntry], other: [LoginEntry]) {
    self.suggested = suggested
    self.other = other
  }

  var isEmpty: Bool { suggested.isEmpty && other.isEmpty }

  /// 不为空的组，按显示顺序。
  var sections: [Section] {
    var result: [Section] = []
    if !suggested.isEmpty { result.append(Section(kind: .suggested, entries: suggested)) }
    if !other.isEmpty { result.append(Section(kind: .other, entries: other)) }
    return result
  }

  func filtered(by query: String) -> LoginList {
    let query = query.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !query.isEmpty else { return self }
    let keep: (LoginEntry) -> Bool = { entry in
      ([entry.title, entry.username] + entry.urls).contains {
        $0.range(of: query, options: [.caseInsensitive]) != nil
      }
    }
    return LoginList(suggested: suggested.filter(keep), other: other.filter(keep))
  }
}
