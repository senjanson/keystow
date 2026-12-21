import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 自动填充的状态查询和跳转系统设置：Android 是自动填充服务（B25），iOS 是
/// 「自动填充与密码」里的 Keystow 扩展（原生在 AppDelegate.swift）。
class AutofillStatusService {
  AutofillStatusService._();

  @visibleForTesting
  static const channel = MethodChannel('com.sen.password_vault/autofill_status');

  /// 测试用：覆盖 [isSupported] 的平台判断。
  @visibleForTesting
  static bool? debugIsSupportedOverride;

  /// 当前平台是否有这个入口（Android 和 iOS）。
  static bool get isSupported =>
      debugIsSupportedOverride ??
      (!kIsWeb && (Platform.isAndroid || Platform.isIOS));

  /// 本 App 是否已被选为系统的自动填充服务。查询失败时返回 false。
  static Future<bool> isEnabled() async {
    if (!isSupported) return false;
    try {
      return await channel.invokeMethod<bool>('isEnabled') ?? false;
    } catch (e, st) {
      debugPrint('Query autofill status failed: $e\n$st');
      return false;
    }
  }

  /// 打开系统的自动填充服务设置页（选择本 App 为自动填充服务）。
  ///
  /// 本 App 已经是自动填充服务时，系统可能直接返回、不显示页面。
  static Future<void> openSystemSettings() async {
    if (!isSupported) return;
    try {
      await channel.invokeMethod<bool>('openSettings');
    } catch (e, st) {
      debugPrint('Open autofill settings failed: $e\n$st');
    }
  }
}
