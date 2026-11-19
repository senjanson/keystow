/// Android 自动填充服务的状态查询和跳转系统设置（B25）。
class AutofillStatusService {
  AutofillStatusService._();

  /// 当前平台是否有这个入口（只有 Android）。
  static bool get isSupported => false; // TODO(B25): Platform.isAndroid

  /// 本 App 是否已被选为系统的自动填充服务。
  static Future<bool> isEnabled() async => false; // TODO(B25)

  /// 打开系统的自动填充服务设置页。
  static Future<void> openSystemSettings() async {} // TODO(B25)
}
