import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../theme/screen_adapter.dart';
import 'mac_desktop_shell.dart';

/// Mac 上内容铺到了标题栏下面，窗口最上面一条的空白要能拖动窗口、双击缩放。
/// Windows、Linux 用系统的标题栏，不用管。
///
/// 包在整个界面外面：手势竞争时里层优先，按钮、输入框照常用，只有点在空白处才轮到这里。
class WindowDragArea extends StatefulWidget {
  const WindowDragArea({super.key, required this.child});

  final Widget child;

  /// 能拖动的高度（系统点数），到页面标题行为止
  static const height = 62.0;

  @override
  State<WindowDragArea> createState() => _WindowDragAreaState();
}

class _WindowDragAreaState extends State<WindowDragArea> {
  Duration? _lastTap;
  Offset _lastTapAt = Offset.zero;
  Duration _downAt = Duration.zero;

  /// 不用 onDoubleTap：它会让底下所有按钮的单击都等 300 毫秒
  void _onTapUp(TapUpDetails details) {
    final last = _lastTap;
    final near = (details.globalPosition - _lastTapAt).distance < kDoubleTapSlop;
    if (last != null && near && _downAt - last < kDoubleTapTimeout) {
      _lastTap = null;
      MacDesktopShell.channel.invokeMethod<void>('zoomWindow');
      return;
    }
    _lastTap = _downAt;
    _lastTapAt = details.globalPosition;
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.macOS) {
      return widget.child;
    }
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (e) => _downAt = e.timeStamp,
      child: RawGestureDetector(
        behavior: HitTestBehavior.translucent,
        gestures: {
          _TopPan: GestureRecognizerFactoryWithHandlers<_TopPan>(
            _TopPan.new,
            (r) => r.onStart = (_) =>
                MacDesktopShell.channel.invokeMethod<void>('dragWindow'),
          ),
          _TopTap: GestureRecognizerFactoryWithHandlers<_TopTap>(
            _TopTap.new,
            (r) => r.onTapUp = _onTapUp,
          ),
        },
        child: widget.child,
      ),
    );
  }
}

bool _onTop(PointerDownEvent event) =>
    event.position.dy < WindowDragArea.height / ScreenAdapter.desktopScale;

class _TopPan extends PanGestureRecognizer {
  @override
  bool isPointerAllowed(PointerEvent event) =>
      event is PointerDownEvent &&
      event.kind == PointerDeviceKind.mouse &&
      _onTop(event) &&
      super.isPointerAllowed(event);
}

class _TopTap extends TapGestureRecognizer {
  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      event.kind == PointerDeviceKind.mouse &&
      _onTop(event) &&
      super.isPointerAllowed(event);
}
