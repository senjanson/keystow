import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../core/theme/screen_adapter.dart';

/// 换一个空的输入框控制器。
///
/// 只清文字的话，撤销记录还在，按一下 Ctrl/⌘+Z 或摇一摇，密码就回来了。换了控制器，
/// 输入框会丢掉撤销记录，焦点和键盘不受影响。在 setState 里调用，用返回的那个。
TextEditingController replaceSecretController(TextEditingController old) {
  // 撤销记录隔 500 毫秒才写一次，换控制器取消不了还没写的那次。先清空，让它写空的
  old.clear();
  // 这一帧的输入框还在用旧的
  WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  return TextEditingController();
}

/// 输了一半的主密码不能一直留在输入框里：离开 App 后清掉，否则别人拿到设备点一下
/// “显示”就能看到。
///
/// 手机上进了后台马上清。面容弹窗、下拉控制中心只会到 inactive，不算离开。电脑上切到
/// 别的窗口去查密码很常见，过 [desktopGrace] 还没回来才清，系统锁屏、睡眠时马上清。
class AwayClear {
  AwayClear(this._clear) {
    systemLocks.addListener(_clear);
  }

  /// 电脑锁屏、睡眠时由 MacDesktopHost、SystemLockHost 加一
  static final systemLocks = ValueNotifier(0);

  static const desktopGrace = Duration(seconds: 60);

  final VoidCallback _clear;
  Timer? _timer;
  DateTime? _leftAt;

  void onLifecycleChanged(AppLifecycleState state) {
    if (!ScreenAdapter.isDesktop) {
      if (state == AppLifecycleState.hidden ||
          state == AppLifecycleState.paused) {
        _clear();
      }
      return;
    }
    if (state != AppLifecycleState.resumed) {
      _leftAt ??= DateTime.now();
      _timer ??= Timer(desktopGrace, _clear);
      return;
    }
    final leftAt = _leftAt;
    _stop();
    // 电脑睡眠时计时器不走，按时间再算一次
    if (leftAt != null &&
        DateTime.now().difference(leftAt).abs() >= desktopGrace) {
      _clear();
    }
  }

  void dispose() {
    systemLocks.removeListener(_clear);
    _stop();
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _leftAt = null;
  }
}
