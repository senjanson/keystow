import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/locale/user_error.dart';

/// 打开本 App 在系统设置里的页面（相机权限被拒后让用户去打开）。
///
/// iOS 用 `app-settings:` URL；Mac 直接打开“隐私与安全性 › 相机”；Android 没有不加依赖的 Dart 方案，走原生
/// MethodChannel（MainActivity 里用 ACTION_APPLICATION_DETAILS_SETTINGS 打开）。
/// 打不开时返回 false，由调用方提示用户自己去设置。
class AppSettingsLauncher {
  static const MethodChannel channel = MethodChannel(
    'com.sen.password_vault/app_settings',
  );

  static Future<bool> open({
    TargetPlatform? platform,
    Future<bool> Function(Uri uri)? launch,
  }) async {
    try {
      switch (platform ?? defaultTargetPlatform) {
        case TargetPlatform.iOS:
          return await (launch ?? launchUrl)(Uri.parse('app-settings:'));
        case TargetPlatform.macOS:
          return await (launch ?? launchUrl)(
            Uri.parse(
              'x-apple.systempreferences:'
              'com.apple.preference.security?Privacy_Camera',
            ),
          );
        case TargetPlatform.android:
          return await channel.invokeMethod<bool>('openAppSettings') ?? false;
        default:
          return false;
      }
    } catch (e, st) {
      logUserError(e, st, 'open app settings');
      return false;
    }
  }
}
