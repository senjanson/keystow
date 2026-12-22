import Foundation
import UIKit

/// 主 App 写给自动填充的选项，`vault.db.autofill`，格式见 autofill_options_store.dart。
/// 文件不存在、读不了或内容不对时都按默认值（关闭）。
struct AutofillOptions: Equatable {
  /// 填密码时顺便把当前验证码复制到剪贴板。
  var copyOneTimeCode = false

  static func read(from files: VaultFiles) -> AutofillOptions {
    guard let data = try? Data(contentsOf: files.autofillOptions),
      let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    else {
      return AutofillOptions()
    }
    return AutofillOptions(copyOneTimeCode: StrictJSON.isTrue(json["copyOneTimeCode"]))
  }
}

/// 复制验证码：不经通用剪贴板同步到其他设备，60 秒后系统自动清掉（和主 App 复制密码一样，
/// 见 AppDelegate.swift 的 `setSensitiveText`）。
enum OneTimeCodeClipboard {
  static let lifetime: TimeInterval = 60

  static func copy(_ code: String) {
    UIPasteboard.general.setItems(
      [["public.utf8-plain-text": code]],
      options: [.localOnly: true, .expirationDate: Date().addingTimeInterval(lifetime)])
  }
}
