import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// 无侵入式屏幕适配
///
/// 通过自定义 [WidgetsFlutterBinding] 重写两个钩子：
///
/// 1. [createViewConfigurationFor]：把 `devicePixelRatio` 乘以
///    `realLogicalWidth / 375`，让 RenderView 的逻辑宽度恒等于设计稿
///    宽度。所有写死的 `width / fontSize / padding` 都按比例渲染，无需
///    改业务代码。
///
/// 2. [hitTestInView]：渲染坐标系被缩了，但 pointer 事件的位置仍然来
///    自 [FlutterView] 的原始 dpr，两者会差一个 scale 倍。这里把
///    pointer position 也按相同比例缩，保证点击位置准确（否则右下角
///    的 FAB / 底部导航会"点不到"）。
///
/// 配合 [ScreenAdapterMediaQuery] 在 [MaterialApp.builder] 里把
/// `MediaQuery.size / padding / viewPadding / viewInsets` 也同步缩，
/// 避免业务读到的 MediaQuery 跟渲染坐标系对不上。
class ScreenAdapter extends WidgetsFlutterBinding {
  /// 设计稿宽度（pt / dp）
  static double designWidth = 375.0;

  /// scale 上限（避免平板/折叠屏上字体过大）
  static double maxScale = 1.4;

  /// scale 下限（避免极窄屏字体过小）
  static double minScale = 0.85;

  static WidgetsBinding ensureInitialized() {
    if (!_initialized) {
      ScreenAdapter();
      _initialized = true;
    }
    return WidgetsBinding.instance;
  }

  static bool _initialized = false;

  /// 根据当前逻辑宽度计算 scale（与 binding 内部使用同一公式）
  static double scaleFor(double logicalWidth) {
    if (logicalWidth <= 0) return 1.0;
    return (logicalWidth / designWidth).clamp(minScale, maxScale);
  }

  @override
  ViewConfiguration createViewConfigurationFor(RenderView renderView) {
    final FlutterView view = renderView.flutterView;
    final double originalDpr = view.devicePixelRatio;
    final double logicalWidth = view.physicalSize.width / originalDpr;
    if (logicalWidth <= 0) {
      return super.createViewConfigurationFor(renderView);
    }
    final double scale = scaleFor(logicalWidth);
    final double newDpr = originalDpr * scale;
    return ViewConfiguration(
      physicalConstraints: BoxConstraints.tight(view.physicalSize),
      logicalConstraints:
          BoxConstraints.tight(view.physicalSize) / newDpr,
      devicePixelRatio: newDpr,
    );
  }

  @override
  void hitTestInView(HitTestResult result, Offset position, int viewId) {
    // 找到对应的 RenderView，把 pointer 位置缩到与渲染坐标系一致再
    // 交给 super 完成命中测试。super.hitTestInView 内部会调用
    // _viewIdToRenderView[viewId]?.hitTest(...) 以及 GestureBinding
    // 的 add-self；我们只需要修正传入的 position。
    Offset adjusted = position;
    for (final renderView in renderViews) {
      if (renderView.flutterView.viewId == viewId) {
        final double origDpr = renderView.flutterView.devicePixelRatio;
        final double newDpr = renderView.configuration.devicePixelRatio;
        if (origDpr > 0 && newDpr > 0 && newDpr != origDpr) {
          final double ratio = newDpr / origDpr;
          adjusted = position / ratio;
        }
        break;
      }
    }
    super.hitTestInView(result, adjusted, viewId);
  }
}

/// 把 MediaQuery 的 size / padding / viewPadding 一并按相同 scale 缩，
/// 避免业务里读到的 MediaQuery 数值和 binding 改写后的渲染坐标系对不上
/// （否则 SafeArea / MainShell 等位置会出现 ~scale 倍的尺寸偏差导致
/// overflow）。
///
/// 用法：在 [MaterialApp.builder] 里 `return ScreenAdapterMediaQuery(child: child!);`。
class ScreenAdapterMediaQuery extends StatelessWidget {
  const ScreenAdapterMediaQuery({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final s = ScreenAdapter.scaleFor(mq.size.width);
    if (s == 1.0) return child;
    return MediaQuery(
      data: mq.copyWith(
        size: Size(mq.size.width / s, mq.size.height / s),
        viewPadding: _div(mq.viewPadding, s),
        padding: _div(mq.padding, s),
        viewInsets: _div(mq.viewInsets, s),
        systemGestureInsets: _div(mq.systemGestureInsets, s),
      ),
      child: child,
    );
  }

  static EdgeInsets _div(EdgeInsets e, double s) => EdgeInsets.fromLTRB(
        e.left / s,
        e.top / s,
        e.right / s,
        e.bottom / s,
      );
}
