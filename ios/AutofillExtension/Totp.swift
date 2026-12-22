import CryptoKit
import Foundation

/// 一个 TOTP 配置：密钥加算法、位数、周期。解析规则和算法与 totp.dart 的 `TotpConfig` 一致，
/// 两边靠 test/fixtures/autofill/totp_vectors.json 对齐，改一边要改另一边。
///
/// 条目里的 totp 字段有两种存法：纯 Base32 密钥（默认 SHA1/6 位/30 秒），或完整的
/// `otpauth://totp/...` URI。格式不对、参数不支持时解析返回 nil，不会算出错误的验证码。
struct TotpConfig: Equatable {
  enum Algorithm: String {
    case sha1 = "SHA1"
    case sha256 = "SHA256"
    case sha512 = "SHA512"
  }

  let algorithm: Algorithm
  let digits: Int
  /// 秒。
  let period: Int64
  /// 解码后的密钥，最后一份配置释放时清零。
  private let key: SecretBytes

  init?(_ raw: String) {
    let value = raw.trimmingCharacters(in: Self.whitespace)
    if value.lowercased().hasPrefix("otpauth:") {
      guard let params = Self.totpParameters(value), let secret = params["secret"],
        let key = Self.decodeSecret(secret),
        let algorithm = Algorithm(rawValue: params["algorithm"]?.uppercased() ?? "SHA1"),
        let digits = Self.integer(params["digits"] ?? "6"), (1...10).contains(digits),
        let period = Self.integer(params["period"] ?? "30"), period > 0
      else {
        return nil
      }
      self.key = key
      self.algorithm = algorithm
      self.digits = Int(digits)
      self.period = period
    } else {
      guard let key = Self.decodeSecret(value) else { return nil }
      self.key = key
      algorithm = .sha1
      digits = 6
      period = 30
    }
  }

  /// 提前清零密钥。之后算出来的验证码是错的，不能再用。
  func wipe() {
    key.wipe()
  }

  // MARK: - 计算

  /// [milliseconds]（Unix 毫秒）时刻的验证码，前面补零。
  func code(atMilliseconds milliseconds: Int64) -> String {
    let counter = UInt64(max(0, milliseconds / 1000 / period)).bigEndian
    let mac = withUnsafeBytes(of: counter) { authenticationCode(for: Data($0)) }
    // RFC 4226 的动态截断
    let offset = Int(mac[mac.count - 1] & 0x0f)
    let binary = mac[offset..<offset + 4].reduce(UInt64(0)) { $0 << 8 | UInt64($1) } & 0x7fff_ffff
    let modulus = (0..<digits).reduce(UInt64(1)) { result, _ in result * 10 }
    let code = String(binary % modulus)
    return String(repeating: "0", count: digits - code.count) + code
  }

  /// 当前验证码还能用多少秒。
  func secondsLeft(atMilliseconds milliseconds: Int64) -> Int64 {
    period - (milliseconds / 1000) % period
  }

  private func authenticationCode(for message: Data) -> [UInt8] {
    let key = SymmetricKey(data: self.key)
    switch algorithm {
    case .sha1:
      return Array(HMAC<Insecure.SHA1>.authenticationCode(for: message, using: key))
    case .sha256: return Array(HMAC<SHA256>.authenticationCode(for: message, using: key))
    case .sha512: return Array(HMAC<SHA512>.authenticationCode(for: message, using: key))
    }
  }

  /// 同一份密钥才算相等，不比较密钥内容。
  static func == (a: TotpConfig, b: TotpConfig) -> Bool {
    a.key === b.key && a.algorithm == b.algorithm && a.digits == b.digits && a.period == b.period
  }

  // MARK: - 解析

  /// Dart 的 `trim()` 和正则 `\s` 认的空白，包括网页上复制来的不换行空格。
  private static let whitespace = CharacterSet.whitespacesAndNewlines
    .union(CharacterSet(charactersIn: "\u{FEFF}"))

  /// `otpauth://totp/标签?参数` 里的参数，不是这种 URI 时返回 nil。
  ///
  /// 不用 `URLComponents`：标签带空格、中文，或者不是合法 UTF-8 时它可能整个返回 nil，
  /// Dart 的 `Uri.parse` 更宽松。
  private static func totpParameters(_ uri: String) -> [String: String]? {
    let rest = uri.dropFirst("otpauth:".count).prefix { $0 != "#" }
    guard rest.hasPrefix("//") else { return nil }
    let parts = rest.dropFirst(2).split(
      separator: "?", maxSplits: 1, omittingEmptySubsequences: false)
    guard parts.count == 2, parts[0].prefix(while: { $0 != "/" }).lowercased() == "totp" else {
      return nil
    }

    var params: [String: String] = [:]
    for pair in parts[1].split(separator: "&") {
      let sides = pair.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
      guard let name = decodeQuery(sides[0]),
        let value = decodeQuery(sides.count == 2 ? sides[1] : "")
      else {
        return nil
      }
      // 重复的参数后面的算数
      params[name] = value
    }
    return params
  }

  /// 查询串解码：`+` 是空格，`%XX` 是字节，落单的 `%` 原样留着。解出来不是 UTF-8 时返回 nil。
  private static func decodeQuery(_ text: Substring) -> String? {
    let input = Array(text.utf8)
    var output: [UInt8] = []
    var i = 0
    while i < input.count {
      if input[i] == UInt8(ascii: "%"), i + 2 < input.count,
        let high = hexValue(input[i + 1]), let low = hexValue(input[i + 2])
      {
        output.append(high << 4 | low)
        i += 3
      } else {
        output.append(input[i] == UInt8(ascii: "+") ? UInt8(ascii: " ") : input[i])
        i += 1
      }
    }
    return String(bytes: output, encoding: .utf8)
  }

  private static func hexValue(_ byte: UInt8) -> UInt8? {
    switch byte {
    case UInt8(ascii: "0")...UInt8(ascii: "9"): return byte - UInt8(ascii: "0")
    case UInt8(ascii: "a")...UInt8(ascii: "f"): return byte - UInt8(ascii: "a") + 10
    case UInt8(ascii: "A")...UInt8(ascii: "F"): return byte - UInt8(ascii: "A") + 10
    default: return nil
    }
  }

  private static func integer(_ text: String) -> Int64? {
    Int64(text.trimmingCharacters(in: whitespace))
  }

  /// 去掉空白和连字符后按 Base32 解码。有别的字符、`=` 不在结尾、长度不对（会丢字符）
  /// 或者解出来是空的，都返回 nil。
  private static func decodeSecret(_ secret: String) -> SecretBytes? {
    var characters = secret.uppercased().unicodeScalars.filter {
      $0 != "-" && !whitespace.contains($0)
    }
    while characters.last == "=" { characters.removeLast() }
    guard !characters.isEmpty, ![1, 3, 6].contains(characters.count % 8) else { return nil }

    // 直接写进要清零的缓冲区，不留中间副本
    let key = SecretBytes([UInt8](repeating: 0, count: characters.count * 5 / 8))
    var buffer: UInt32 = 0
    var bits = 0
    var written = 0
    let isValid = key.withMutableBytes { output -> Bool in
      for character in characters {
        let value: UInt32
        switch character {
        case "A"..."Z": value = character.value - 65
        case "2"..."7": value = character.value - 50 + 26
        default: return false
        }
        buffer = (buffer << 5 | value) & 0xfff
        bits += 5
        if bits >= 8 {
          bits -= 8
          output[written] = UInt8(truncatingIfNeeded: buffer >> UInt32(bits))
          written += 1
        }
      }
      return true
    }
    return isValid ? key : nil
  }
}
