import AuthenticationServices
import XCTest

/// 匹配规则对照 Android `DbHelper.kt` 的 `UrlMatcher`，以及列表的分组、排序和搜索。
final class AutofillMatchingTests: XCTestCase {
  private func matches(_ saved: String, _ requested: String) -> Bool {
    LoginMatcher.matches(
      urls: [saved], domains: LoginMatcher.normalizeHost(requested).map { [$0] } ?? [])
  }

  func testNormalizeHost() {
    XCTAssertEqual(LoginMatcher.normalizeHost(" WWW.Example.COM. "), "example.com")
    XCTAssertEqual(LoginMatcher.normalizeHost("example.com.."), "example.com")
    XCTAssertEqual(LoginMatcher.normalizeHost("login.example.com"), "login.example.com")
    // 只去掉一次 www.
    XCTAssertEqual(LoginMatcher.normalizeHost("www.www.example.com"), "www.example.com")
    XCTAssertNil(LoginMatcher.normalizeHost("com"), "没有点的不算")
    XCTAssertNil(LoginMatcher.normalizeHost("localhost"))
    XCTAssertNil(LoginMatcher.normalizeHost("www.com"), "去掉 www. 后只剩 com")
    XCTAssertNil(LoginMatcher.normalizeHost(""))
  }

  func testSavedHost() {
    XCTAssertEqual(LoginMatcher.savedHost("https://www.Example.COM./login"), "example.com")
    XCTAssertEqual(LoginMatcher.savedHost("example.com"), "example.com", "没写 scheme 按 https 补")
    XCTAssertEqual(LoginMatcher.savedHost("  example.com/path  "), "example.com")
    XCTAssertEqual(
      LoginMatcher.savedHost("https://user:pw@Login.Example.com:8443/a/b?q=1#frag"),
      "login.example.com")
    XCTAssertEqual(LoginMatcher.savedHost("example.com:8080"), "example.com")
    XCTAssertEqual(LoginMatcher.savedHost("http://example.com?x=1"), "example.com")
    XCTAssertEqual(LoginMatcher.savedHost("https://中文.example.com/"), "中文.example.com")
    XCTAssertNil(LoginMatcher.savedHost("androidapp://com.example.app"))
    XCTAssertNil(LoginMatcher.savedHost("AndroidApp://com.example.app"))
    XCTAssertNil(LoginMatcher.savedHost("com"))
    XCTAssertNil(LoginMatcher.savedHost("https://localhost:3000"))
    XCTAssertNil(LoginMatcher.savedHost("https://[::1]:8080/"))
    XCTAssertNil(LoginMatcher.savedHost(""))
    XCTAssertNil(LoginMatcher.savedHost("   "))
  }

  func testSameDomainAndSubdomainMatch() {
    XCTAssertTrue(matches("example.com", "example.com"))
    XCTAssertTrue(matches("https://www.example.com/login", "example.com"))
    XCTAssertTrue(matches("example.com", "www.example.com"))
    XCTAssertTrue(matches("example.com", "login.example.com"))
    XCTAssertTrue(matches("example.com", "a.b.example.com"))
    XCTAssertTrue(matches("https://example.com:8443/path?q", "accounts.example.com"))
    XCTAssertTrue(matches("EXAMPLE.com", "Login.Example.COM"))
  }

  func testNonMatches() {
    XCTAssertFalse(matches("example.com", "notexample.com"))
    XCTAssertFalse(matches("example.com", "example.com.evil.net"))
    XCTAssertFalse(matches("login.example.com", "example.com"), "保存的是子域名、请求上级域名不算")
    XCTAssertFalse(matches("login.example.com", "other.example.com"))
    XCTAssertFalse(matches("com", "example.com"), "只有 com 的不匹配所有网站")
    XCTAssertFalse(matches("androidapp://example.com", "example.com"))
    XCTAssertFalse(matches("example.org", "example.com"))
    XCTAssertFalse(LoginMatcher.matches(urls: ["example.com"], domains: []))
    XCTAssertFalse(LoginMatcher.matches(urls: [], domains: ["example.com"]))
  }

  func testAnySavedURLCanMatch() {
    XCTAssertTrue(
      LoginMatcher.matches(
        urls: ["androidapp://x.y", "", "https://other.org", "example.com"],
        domains: ["login.example.com"]))
  }

  func testRequestedDomainsFromServiceIdentifiers() {
    let ids = [
      ASCredentialServiceIdentifier(identifier: "https://www.Example.com/login?x=1", type: .URL),
      ASCredentialServiceIdentifier(identifier: "Login.Example.org.", type: .domain),
      ASCredentialServiceIdentifier(identifier: "example.com", type: .domain),
      ASCredentialServiceIdentifier(identifier: "com", type: .domain),
      ASCredentialServiceIdentifier(identifier: "not a url", type: .URL),
    ]
    XCTAssertEqual(LoginMatcher.requestedDomains(ids), ["example.com", "login.example.org"])
    XCTAssertEqual(LoginMatcher.requestedDomains([]), [])
  }

  // MARK: - 列表

  private func entry(
    _ id: String, title: String = "", username: String = "", urls: [String] = [],
    updatedAt: Int64
  ) -> LoginEntry {
    LoginEntry(
      id: id, title: title, username: username, urls: urls, updatedAt: updatedAt,
      encryptedData: "")
  }

  func testGroupsAndSortsByUpdatedAt() {
    let entries = [
      entry("old-match", urls: ["example.com"], updatedAt: 1),
      entry("other-new", urls: ["bank.com"], updatedAt: 50),
      entry("new-match", urls: ["https://login.example.com"], updatedAt: 9),
      entry("other-old", urls: [], updatedAt: 3),
      entry("subdomain-saved", urls: ["deep.login.example.com"], updatedAt: 100),
    ]
    let list = LoginList(entries: entries, domains: ["login.example.com"])
    XCTAssertEqual(list.suggested.map(\.id), ["new-match", "old-match"])
    XCTAssertEqual(list.other.map(\.id), ["subdomain-saved", "other-new", "other-old"])
    XCTAssertEqual(list.sections.map(\.kind), [.suggested, .other])

    let nothingMatches = LoginList(entries: entries, domains: [])
    XCTAssertTrue(nothingMatches.suggested.isEmpty)
    XCTAssertEqual(nothingMatches.sections.map(\.kind), [.other])
    XCTAssertEqual(nothingMatches.other.first?.id, "subdomain-saved")
  }

  func testSearchFiltersByTitleUsernameAndURL() {
    let list = LoginList(
      entries: [
        entry("a", title: "My Bank", username: "alice", urls: ["bank.com"], updatedAt: 3),
        entry("b", title: "Mail", username: "BOB@example.com", urls: ["mail.example.com"], updatedAt: 2),
        entry("c", title: "Forum", username: "carol", urls: ["https://forum.dev/login"], updatedAt: 1),
      ],
      domains: ["mail.example.com"])

    XCTAssertEqual(list.filtered(by: "bank").other.map(\.id), ["a"], "标题")
    XCTAssertEqual(list.filtered(by: "bob@EXAMPLE").suggested.map(\.id), ["b"], "用户名，不区分大小写")
    XCTAssertEqual(list.filtered(by: "FORUM.DEV").other.map(\.id), ["c"], "网址")
    XCTAssertEqual(list.filtered(by: "  ").sections, list.sections, "空白等于没搜")
    let none = list.filtered(by: "zzz")
    XCTAssertTrue(none.isEmpty)
    XCTAssertTrue(none.sections.isEmpty)
    // 搜索后仍保持分组和顺序
    let mixed = list.filtered(by: "a")
    XCTAssertEqual(mixed.suggested.map(\.id), ["b"])
    XCTAssertEqual(mixed.other.map(\.id), ["a", "c"])
  }
}
