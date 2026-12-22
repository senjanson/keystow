import AuthenticationServices
import Flutter
import UIKit

/// 通道 `com.sen.password_vault/autofill_status` 的 iOS 实现（Dart 侧是
/// `AutofillStatusService` 和 `CredentialIdentityChannel`）：
/// - `isEnabled`：系统「自动填充与密码」里是否打开了 Keystow；
/// - `openSettings`：iOS 17 起直接打开「自动填充与密码」，更早的系统打开本 App 的设置页；
/// - `replaceCredentialIdentities`：整体替换键盘上方的建议（域名 + 用户名 + 条目 id，不含密码、
///   验证码和密钥）。
///   没打开 Keystow 时系统不接受写入，直接忽略。
enum CredentialIdentitySync {
  static func register(binaryMessenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "com.sen.password_vault/autofill_status", binaryMessenger: binaryMessenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "isEnabled":
        ASCredentialIdentityStore.shared.getState { state in
          DispatchQueue.main.async { result(state.isEnabled) }
        }
      case "openSettings":
        openSettings(result: result)
      case "replaceCredentialIdentities":
        guard let json = call.arguments as? String, let identities = parse(json) else {
          result(FlutterError(code: "BAD_ARGS", message: "expected a JSON array", details: nil))
          return
        }
        replace(with: identities, result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  /// `[{"domain": "...", "user": "...", "recordId": "...", "oneTimeCode": true}]` → 系统的
  /// 凭据标识。`oneTimeCode` 只有验证码的建议才带，iOS 18 以下没有这种建议，跳过。缺字段的跳过。
  /// 返回类型用 `NSObject`：两种标识共同的协议 `ASCredentialIdentity` 要 iOS 17。
  static func parse(_ json: String) -> [NSObject]? {
    guard let data = json.data(using: .utf8),
      let array = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]]
    else {
      return nil
    }
    return array.compactMap { entry in
      guard let domain = entry["domain"] as? String, !domain.isEmpty,
        let recordId = entry["recordId"] as? String
      else {
        return nil
      }
      let service = ASCredentialServiceIdentifier(identifier: domain, type: .domain)
      let user = entry["user"] as? String ?? ""
      if entry["oneTimeCode"] as? Bool == true {
        guard #available(iOS 18.0, *) else { return nil }
        return ASOneTimeCodeCredentialIdentity(
          serviceIdentifier: service, label: user, recordIdentifier: recordId)
      }
      return ASPasswordCredentialIdentity(
        serviceIdentifier: service, user: user, recordIdentifier: recordId)
    }
  }

  private static func replace(
    with identities: [NSObject], result: @escaping FlutterResult
  ) {
    let store = ASCredentialIdentityStore.shared
    store.getState { state in
      guard state.isEnabled else {
        DispatchQueue.main.async { result(false) }
        return
      }
      let done: (Bool, Error?) -> Void = { success, error in
        // 错误描述里可能带着用户名，只记错误域和代码，不往 Dart 传
        if let error = error as NSError? {
          NSLog("Replace credential identities failed: \(error.domain) \(error.code)")
        }
        DispatchQueue.main.async { result(success) }
      }
      if #available(iOS 17.0, *) {
        store.replaceCredentialIdentities(
          identities.compactMap { $0 as? ASCredentialIdentity }, completion: done)
      } else {
        store.replaceCredentialIdentities(
          with: identities.compactMap { $0 as? ASPasswordCredentialIdentity }, completion: done)
      }
    }
  }

  private static func openSettings(result: @escaping FlutterResult) {
    if #available(iOS 17.0, *) {
      ASSettingsHelper.openCredentialProviderAppSettings { error in
        DispatchQueue.main.async {
          if error == nil {
            result(true)
          } else {
            openAppSettings(result: result)
          }
        }
      }
    } else {
      openAppSettings(result: result)
    }
  }

  private static func openAppSettings(result: @escaping FlutterResult) {
    guard let url = URL(string: UIApplication.openSettingsURLString) else {
      result(false)
      return
    }
    UIApplication.shared.open(url) { opened in result(opened) }
  }
}
