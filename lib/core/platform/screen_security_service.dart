import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../database/app_database.dart';

/// Android 前台截屏 / 录屏控制（FLAG_SECURE）。默认禁止截屏。
///
/// 约定：设置存在 app_settings 的 [settingKey]，值为 'true' / 'false'，缺省为
/// 'false'（不允许截屏）。其他平台上这些方法什么都不做。
///
/// 原生侧（MainActivity）启动时就加上 FLAG_SECURE。解锁后按设置应用，锁定时恢复禁止
/// （见 App 根部对解锁状态的监听），未解锁时一直保持安全默认。
class ScreenSecurityService {
  ScreenSecurityService._();

  static const settingKey = 'allowScreenshots';

  @visibleForTesting
  static const channel = MethodChannel('com.sen.password_vault/screen_security');

  /// 测试用：覆盖 [isSupported] 的平台判断。
  @visibleForTesting
  static bool? debugIsSupportedOverride;

  /// 当前平台是否支持这个开关（只有 Android）。
  static bool get isSupported =>
      debugIsSupportedOverride ?? (!kIsWeb && Platform.isAndroid);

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
    if (!isSupported) return;
    try {
      await channel.invokeMethod<void>('setSecure', {
        'secure': !allowScreenshots,
      });
    } catch (e, st) {
      // 失败时原生侧保持原状；默认是禁止截屏，不会因此变得不安全
      debugPrint('Apply screen security failed: $e\n$st');
    }
  }

  /// 解锁后调用：按用户设置应用。读设置失败时保持禁止截屏。
  static Future<void> applyUserSetting(AppDatabase db) async {
    if (!isSupported) return;
    var allow = false;
    try {
      allow = await readAllowScreenshots(db);
    } catch (e, st) {
      debugPrint('Read allowScreenshots failed: $e\n$st');
    }
    await apply(allow);
  }
}
