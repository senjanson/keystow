import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 安全剪贴板服务
///
/// 复制密码后在指定时间内自动清除剪贴板内容。
///
/// 切到后台时不能立即清除：移动端的主要用法就是“复制 → 切到其他 App → 粘贴”，
/// 进后台就清空会让复制功能形同虚设，也会误删用户在别处复制的内容。
class ClipboardService {
  static Timer? _clearTimer;
  static DateTime? _clearAt;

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
    _clearAt = null;

    try {
      await Clipboard.setData(ClipboardData(text: text));
    } catch (e, st) {
      debugPrint('Clipboard copy failed: $e\n$st');
      return false;
    }

    if (clearAfterSeconds > 0) {
      final delay = Duration(seconds: clearAfterSeconds);
      _clearAt = DateTime.now().add(delay);
      _clearTimer = Timer(delay, clear);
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
    _clearAt = null;
    try {
      await Clipboard.setData(const ClipboardData(text: ' '));
      await Clipboard.setData(const ClipboardData(text: ''));
    } catch (e, st) {
      debugPrint('Clipboard clear failed: $e\n$st');
    }
  }

  /// App 回到前台时调用：后台期间系统可能挂起 Timer，已到期但没清的在这里补清。
  static Future<void> onAppResumed() async {
    final clearAt = _clearAt;
    if (clearAt != null && !DateTime.now().isBefore(clearAt)) {
      await clear();
    }
  }
}
