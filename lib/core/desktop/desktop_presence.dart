import 'package:flutter/foundation.dart';

/// 电脑上主窗口之外的操作，自动锁定要一起算（见 app.dart）。
class DesktopPresence {
  DesktopPresence._();

  static final _Activity _activity = _Activity();

  /// 在小窗里按键、点击时通知
  static Listenable get activity => _activity;

  static void touch() => _activity.notify();

  /// 小窗开着：人还在用，「立即」锁定要等它关掉
  static final ValueNotifier<bool> panelOpen = ValueNotifier(false);
}

class _Activity extends ChangeNotifier {
  void notify() => notifyListeners();
}
