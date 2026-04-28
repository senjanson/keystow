import 'package:local_auth/local_auth.dart';
import 'package:flutter/foundation.dart';

/// 生物识别服务封装
class BiometricService {
  static final _auth = LocalAuthentication();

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
  static Future<bool> authenticate({
    required String reason,
  }) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: false, // 允许降级到设备密码
          stickyAuth: true,
        ),
      );
    } catch (e, st) {
      debugPrint('Biometric authentication failed: $e\n$st');
      return false;
    }
  }
}
