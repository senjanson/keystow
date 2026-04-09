import 'dart:async';

import 'package:flutter/services.dart';

/// 安全剪贴板服务
///
/// 复制密码后在指定时间内自动清除剪贴板内容
class ClipboardService {
  static Timer? _clearTimer;

  /// 将文本复制到剪贴板，并在 [clearAfterSeconds] 秒后自动清除
  ///
  /// [clearAfterSeconds] 为 0 时不自动清除
  static Future<void> copyWithAutoClear(
    String text, {
    int clearAfterSeconds = 30,
  }) async {
    // 取消上次计时器
    _clearTimer?.cancel();
    _clearTimer = null;

    await Clipboard.setData(ClipboardData(text: text));

    if (clearAfterSeconds > 0) {
      _clearTimer = Timer(Duration(seconds: clearAfterSeconds), clear);
    }
  }

  /// 立即清除剪贴板
  static Future<void> clear() async {
    _clearTimer?.cancel();
    _clearTimer = null;
    await Clipboard.setData(const ClipboardData(text: ''));
  }

  /// App 进入后台时调用，立即清除剪贴板
  static Future<void> onAppPaused() async {
    await clear();
  }
}
