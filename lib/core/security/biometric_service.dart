import 'package:local_auth/local_auth.dart';

/// 生物识别服务封装
class BiometricService {
  static final _auth = LocalAuthentication();

  /// 检查设备是否支持生物识别
  static Future<bool> isAvailable() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isDeviceSupported = await _auth.isDeviceSupported();
      return canCheck && isDeviceSupported;
    } catch (_) {
      return false;
    }
  }

  /// 获取可用的生物识别类型
  static Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (_) {
      return [];
    }
  }

  /// 发起生物识别认证
  ///
  /// 返回 true 表示认证通过
  static Future<bool> authenticate({
    String reason = '验证身份以解锁密码库',
  }) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: false, // 允许降级到设备密码
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }
}
