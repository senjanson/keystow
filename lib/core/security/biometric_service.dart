import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';
import 'package:flutter/foundation.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/line_break.dart';
import 'auto_lock_hold.dart';

/// 生物识别服务封装
class BiometricService {
  static final _auth = LocalAuthentication();

  /// Android 弹窗上的文案。插件默认只有英文，按当前语言替换。
  static AndroidAuthMessages? _androidMessages;

  /// iOS 上“没录入 → 去设置”“失败太多次被锁定”两个弹窗是插件自己弹的，
  /// 默认只有英文（Face ID / Touch ID 的系统弹窗才由系统按语言给出）。
  static IOSAuthMessages? _iosMessages;

  /// 语言变化时由 App 调用。
  static void localize(AppLocalizations loc) {
    // 弹窗由系统排版，不需要 App 文案里的断行控制符
    const f = stripLineBreakHints;
    _androidMessages = AndroidAuthMessages(
      signInTitle: f(loc.bioPromptTitle),
      biometricHint: f(loc.bioPromptHint),
      biometricNotRecognized: f(loc.bioNotRecognized),
      biometricSuccess: f(loc.bioSuccess),
      biometricRequiredTitle: f(loc.bioRequiredTitle),
      cancelButton: f(loc.commonCancel),
      deviceCredentialsRequiredTitle: f(loc.bioScreenLockRequiredTitle),
      deviceCredentialsSetupDescription: f(loc.bioScreenLockSetupDescription),
      goToSettingsButton: f(loc.bioGoToSettings),
      goToSettingsDescription: f(loc.bioGoToSettingsDescription),
    );
    _iosMessages = IOSAuthMessages(
      lockOut: f(loc.bioLockedOut),
      goToSettingsButton: f(loc.bioGoToSettings),
      goToSettingsDescription: f(loc.bioGoToSettingsDescription),
      cancelButton: f(loc.commonCancel),
    );
  }

  /// 插件不支持 Linux，那里只能用主密码
  static bool get isSupported => defaultTargetPlatform != TargetPlatform.linux;

  /// 检查设备是否支持生物识别
  static Future<bool> isAvailable() async {
    if (!isSupported) return false;
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isDeviceSupported = await _auth.isDeviceSupported();
      return canCheck && isDeviceSupported;
    } catch (e, st) {
      debugPrint('Biometric availability check failed: $e\n$st');
      return false;
    }
  }

  /// 获取可用的生物识别类型
  static Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (e, st) {
      debugPrint('Get available biometrics failed: $e\n$st');
      return [];
    }
  }

  /// 发起生物识别认证
  ///
  /// 返回 true 表示认证通过。[reason] 必须由调用方传入本地化字符串
  /// （会显示在系统弹出的生物识别对话框上）。
  ///
  /// 只接受生物识别，不降级到手机锁屏密码：知道锁屏密码的人不能借此打开密码库。
  /// 认证失败或取消时返回 false，调用方回到主密码。自动填充的认证页
  /// （AutofillAuthActivity.kt）同样不接受锁屏密码。
  static Future<bool> authenticate({required String reason}) {
    // 电脑上切到别的 App 就算离开，设成“立即”锁定时触控 ID 的弹窗一出来就锁了
    return defaultTargetPlatform == TargetPlatform.macOS
        ? AutoLockHold.during(() => _authenticate(reason))
        : _authenticate(reason);
  }

  static Future<bool> _authenticate(String reason) async {
    final androidMessages = _androidMessages;
    final iosMessages = _iosMessages;
    try {
      return await _auth.authenticate(
        localizedReason: stripLineBreakHints(reason),
        authMessages: [
          if (androidMessages != null) androidMessages,
          if (iosMessages != null) iosMessages,
        ],
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } catch (e, st) {
      debugPrint('Biometric authentication failed: $e\n$st');
      return false;
    }
  }
}
