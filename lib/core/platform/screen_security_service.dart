import '../database/app_database.dart';

/// Android 前台截屏 / 录屏控制（FLAG_SECURE）。默认禁止截屏。
///
/// 约定：设置存在 app_settings 的 [settingKey]，值为 'true' / 'false'，缺省为
/// 'false'（不允许截屏）。其他平台上这些方法什么都不做。
class ScreenSecurityService {
  ScreenSecurityService._();

  static const settingKey = 'allowScreenshots';

  /// 当前平台是否支持这个开关（只有 Android）。
  static bool get isSupported => false; // TODO(B3): Platform.isAndroid

  /// 读取用户设置；读不到时返回 false。
  static Future<bool> readAllowScreenshots(AppDatabase db) async =>
      (await db.getSetting(settingKey)) == 'true';

  /// 保存设置并立刻应用到当前窗口。
  static Future<void> setAllowScreenshots(AppDatabase db, bool allow) async {
    await db.setSetting(settingKey, allow ? 'true' : 'false');
    await apply(allow);
  }

  /// 只应用到当前窗口，不改设置。
  static Future<void> apply(bool allowScreenshots) async {
    // TODO(B3): 调原生 MethodChannel
  }
}
