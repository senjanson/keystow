import 'package:flutter/foundation.dart';

/// 本 App 自己打开的系统界面（文件选择器、相册、裁剪页）开着时，放宽自动锁定。
///
/// 这些界面开着时 App 在后台（Android），或者还在前台但收不到触摸（iOS、桌面），
/// 自动锁定照常计时。默认 30 秒，找个文件很容易超过；锁定后发起选择的页面被销毁，
/// 选好的文件没人接，流程就无声无息地断了。
///
/// 放宽有上限 [maxHold]：选择器开着、人却走开了，过了这个时间照样锁。
/// 「不锁定」不受影响；设置的超时比上限长时按设置的算。
class AutoLockHold {
  AutoLockHold._();

  static const _defaultMaxHold = Duration(minutes: 5);

  @visibleForTesting
  static Duration? debugMaxHold;

  static Duration get maxHold => debugMaxHold ?? _defaultMaxHold;

  static final ValueNotifier<int> _depth = ValueNotifier(0);

  /// 开始和结束时各通知一次。
  static Listenable get changes => _depth;

  static bool get active => _depth.value > 0;

  /// [open] 打开系统界面并等它返回，这期间放宽自动锁定。
  static Future<T> during<T>(Future<T> Function() open) async {
    _depth.value++;
    try {
      return await open();
    } finally {
      _depth.value--;
    }
  }
}
