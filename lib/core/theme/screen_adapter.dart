import 'dart:collection';
import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// 无侵入式屏幕适配
///
/// 通过自定义 [WidgetsFlutterBinding] 改两处：
///
/// 1. [createViewConfigurationFor]：把 `devicePixelRatio` 乘以
///    `realLogicalWidth / 375`，让 RenderView 的逻辑宽度恒等于设计稿
///    宽度。所有写死的 `width / fontSize / padding` 都按比例渲染，无需
///    改业务代码。
///
/// 2. [initInstances]：接管引擎的 pointer 数据，用同一个缩放后的 dpr 转换
///    成事件。框架默认用 [FlutterView] 的原始 dpr，得到的坐标和渲染坐标系
///    差一个 scale 倍，光标落点、Slider 取值、滚动距离都会偏。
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

  /// 渲染和 pointer 事件共用的 dpr，两边必须一致。
  static double _scaledDevicePixelRatio(FlutterView view) {
    final double originalDpr = view.devicePixelRatio;
    return originalDpr * scaleFor(view.physicalSize.width / originalDpr);
  }

  @override
  ViewConfiguration createViewConfigurationFor(RenderView renderView) {
    final FlutterView view = renderView.flutterView;
    final double logicalWidth = view.physicalSize.width / view.devicePixelRatio;
    if (logicalWidth <= 0) {
      return super.createViewConfigurationFor(renderView);
    }
    final double newDpr = _scaledDevicePixelRatio(view);
    return ViewConfiguration(
      physicalConstraints: BoxConstraints.tight(view.physicalSize),
      logicalConstraints:
          BoxConstraints.tight(view.physicalSize) / newDpr,
      devicePixelRatio: newDpr,
    );
  }

  @override
  void initInstances() {
    super.initInstances();
    // 不在 handlePointerEvent 里改事件：各事件的 copyWith 会丢字段（PanZoom 的
    // pointer、Move 的 platformData），也改不了 scrollDelta。这里只换 dpr，
    // 所有坐标类字段都由框架的 converter 统一换算。
    platformDispatcher.onPointerDataPacket = _handleScaledPointerData;
  }

  /// 对应 GestureBinding 的私有队列：事件被锁定时先存着，解锁后再分发。
  final Queue<PointerEvent> _pendingScaledEvents = Queue<PointerEvent>();

  void _handleScaledPointerData(PointerDataPacket packet) {
    try {
      _pendingScaledEvents.addAll(
        PointerEventConverter.expand(packet.data, _scaledDprForView),
      );
      if (!locked) {
        _flushScaledEvents();
      }
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'gestures library',
          context: ErrorDescription('while handling a pointer data packet'),
        ),
      );
    }
  }

  double? _scaledDprForView(int viewId) {
    final FlutterView? view = platformDispatcher.view(id: viewId);
    return view == null ? null : _scaledDevicePixelRatio(view);
  }

  void _flushScaledEvents() {
    while (_pendingScaledEvents.isNotEmpty) {
      handlePointerEvent(_pendingScaledEvents.removeFirst());
    }
  }

  @override
  void unlocked() {
    super.unlocked();
    _flushScaledEvents();
  }
}

/// 把 MediaQuery 的 size / padding / viewPadding 一并按相同 scale 缩，
/// 避免业务里读到的 MediaQuery 数值和 binding 改写后的渲染坐标系对不上
/// （否则 SafeArea / MainShell 等位置会出现 ~scale 倍的尺寸偏差导致
/// overflow）。同时限制系统字体缩放，避免定高控件里的文字溢出。
///
/// 用法：在 [MaterialApp.builder] 里 `return ScreenAdapterMediaQuery(child: child!);`。
class ScreenAdapterMediaQuery extends StatelessWidget {
  const ScreenAdapterMediaQuery({super.key, required this.child});

  final Widget child;

  static const double _minTextScale = 1.0;
  static const double _maxTextScale = 1.2;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final s = ScreenAdapter.scaleFor(mq.size.width);
    return MediaQuery(
      data: mq.copyWith(
        size: Size(mq.size.width / s, mq.size.height / s),
        viewPadding: _div(mq.viewPadding, s),
        padding: _div(mq.padding, s),
        viewInsets: _div(mq.viewInsets, s),
        systemGestureInsets: _div(mq.systemGestureInsets, s),
        // showDialog、菜单靠它避开折叠屏铰链，不缩放的话会算错弹窗该放在哪一半。
        displayFeatures: [
          for (final feature in mq.displayFeatures)
            DisplayFeature(
              bounds: Rect.fromLTRB(
                feature.bounds.left / s,
                feature.bounds.top / s,
                feature.bounds.right / s,
                feature.bounds.bottom / s,
              ),
              type: feature.type,
              state: feature.state,
            ),
        ],
        textScaler: mq.textScaler.clamp(
          minScaleFactor: _minTextScale,
          maxScaleFactor: _maxTextScale,
        ),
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
