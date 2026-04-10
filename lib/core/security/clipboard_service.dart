import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 安全剪贴板服务
///
/// 复制密码后在指定时间内自动清除剪贴板内容
class ClipboardService {
  static Timer? _clearTimer;

  /// 将文本复制到剪贴板，并在 [clearAfterSeconds] 秒后自动清除
  ///
  /// [clearAfterSeconds] 为 0 时不自动清除。
  /// 复制失败时返回 false（异常被捕获、计时器不会启动）。
  static Future<bool> copyWithAutoClear(
    String text, {
    int clearAfterSeconds = 30,
  }) async {
    // 取消上次计时器
    _clearTimer?.cancel();
    _clearTimer = null;

    try {
      await Clipboard.setData(ClipboardData(text: text));
    } catch (e, st) {
      debugPrint('Clipboard copy failed: $e\n$st');
      return false;
    }

    if (clearAfterSeconds > 0) {
      _clearTimer = Timer(Duration(seconds: clearAfterSeconds), clear);
    }
    return true;
  }

  /// 立即清除剪贴板
  ///
  /// 某些平台（尤其 iOS 14+）对 `setData('')` 的处理不一致：空字符串会生成
  /// 一条空的剪贴板记录，仍可能触发"已粘贴"提示。先写入单空格再写入空串，
  /// 可覆盖掉原有敏感内容并降低上述提示的概率。
  /// 捕获所有异常避免后台回调中的系统异常冒泡。
  static Future<void> clear() async {
    _clearTimer?.cancel();
    _clearTimer = null;
    try {
      await Clipboard.setData(const ClipboardData(text: ' '));
      await Clipboard.setData(const ClipboardData(text: ''));
    } catch (e, st) {
      debugPrint('Clipboard clear failed: $e\n$st');
    }
  }

  /// App 进入后台时调用，立即清除剪贴板
  static Future<void> onAppPaused() async {
    await clear();
  }
}
