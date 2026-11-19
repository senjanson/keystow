import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:flutter/foundation.dart';

import '../../l10n/generated/app_localizations.dart';

/// 生物识别服务封装
class BiometricService {
  static final _auth = LocalAuthentication();

  /// Android 弹窗上的文案。插件默认只有英文，按当前语言替换。
  static AndroidAuthMessages? _androidMessages;

  /// 语言变化时由 App 调用。
  static void localize(AppLocalizations loc) {
    _androidMessages = AndroidAuthMessages(
      signInTitle: loc.bioPromptTitle,
      biometricHint: loc.bioPromptHint,
      biometricNotRecognized: loc.bioNotRecognized,
      biometricSuccess: loc.bioSuccess,
      biometricRequiredTitle: loc.bioRequiredTitle,
      cancelButton: loc.commonCancel,
      deviceCredentialsRequiredTitle: loc.bioScreenLockRequiredTitle,
      deviceCredentialsSetupDescription: loc.bioScreenLockSetupDescription,
      goToSettingsButton: loc.bioGoToSettings,
      goToSettingsDescription: loc.bioGoToSettingsDescription,
    );
  }

  /// 检查设备是否支持生物识别
  static Future<bool> isAvailable() async {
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
  static Future<bool> authenticate({
    required String reason,
  }) async {
    final androidMessages = _androidMessages;
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        // iOS 的文案由系统按语言给出，不在这里传，用插件默认值
        authMessages: [
          if (androidMessages != null) androidMessages,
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
