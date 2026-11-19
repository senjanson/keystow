import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../theme/app_skin.dart';
import 'session_manager.dart';

/// iOS 离开前台时盖住已解锁的内容，避免密码出现在系统任务切换器的缩略图里。
///
/// 必须在 inactive 时盖上：进入 hidden 和 paused 后框架不再出帧，setState 画不出来。
/// 所以这个办法只适合 iOS。Android 和 macOS 失去焦点也会进入 inactive（比如分屏），
/// 这时窗口还开着，用户正需要看着它操作；Android 的缩略图由 MainActivity 处理。
/// 未解锁时屏幕上没有敏感内容，不盖，免得 Face ID 弹窗时闪烁。
class PrivacyShield extends ConsumerStatefulWidget {
  final Widget child;

  const PrivacyShield({super.key, required this.child});

  @override
  ConsumerState<PrivacyShield> createState() => _PrivacyShieldState();
}

class _PrivacyShieldState extends ConsumerState<PrivacyShield>
    with WidgetsBindingObserver {
  bool _inBackground = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final inBackground = defaultTargetPlatform == TargetPlatform.iOS &&
        state != AppLifecycleState.resumed &&
        state != AppLifecycleState.detached;
    if (inBackground != _inBackground) {
      setState(() => _inBackground = inBackground);
    }
  }

  @override
  Widget build(BuildContext context) {
    final unlocked = ref.watch(vaultStatusProvider) == VaultStatus.unlocked;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_inBackground && unlocked)
          // 在 MaterialApp.builder 里，能拿到当前皮肤
          ColoredBox(
            key: const ValueKey('privacy-shield'),
            color: context.skin.bgTop,
            child: Center(
              child: Icon(
                Icons.lock_rounded,
                size: 48,
                color: context.skin.textDisabled,
              ),
            ),
          ),
      ],
    );
  }
}
