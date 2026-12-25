import 'dart:collection';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// 无侵入式屏幕适配
///
/// 通过自定义 [WidgetsFlutterBinding] 改两处：
///
/// 1. [createViewConfigurationFor]：把 `devicePixelRatio` 乘以
///    `realLogicalWidth / designWidth`，让 RenderView 的逻辑宽度恒等于设计稿
///    宽度。所有写死的 `width / fontSize / padding` 都按比例渲染，无需
///    改业务代码。
///
/// 2. [initInstances]：接管引擎的 pointer 数据，用同一个缩放后的 dpr 转换
///    成事件。框架默认用 [FlutterView] 的原始 dpr，得到的坐标和渲染坐标系
///    差一个 scale 倍，光标落点、Slider 取值、滚动距离都会偏。
///
/// 3. [createBinaryMessenger]：反方向，发给引擎的全局坐标乘回 scale，
///    见 [ScaledEngineMessenger]。
///
/// 配合 [ScreenAdapterMediaQuery] 在 [MaterialApp.builder] 里把
/// `MediaQuery.size / padding / viewPadding / viewInsets` 也同步缩，
/// 避免业务读到的 MediaQuery 跟渲染坐标系对不上。
class ScreenAdapter extends WidgetsFlutterBinding {
  /// 设计稿宽度（pt / dp）
  static double designWidth = 402.0;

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

  /// iPhone Duo 的两块屏幕。普通 iPhone 的长边至少是短边的 1.77 倍，
  /// Duo 内外屏都不到 1.5 倍，所以按形状认，不认机型。
  static bool isFoldable(Size size) =>
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.iOS &&
      size.shortestSide >= 440 &&
      size.longestSide < size.shortestSide * 1.6;

  /// 电脑上用鼠标点，界面稿的字号、行高、按钮都是手机的 0.88 倍。
  /// 比例固定，窗口拉大只是多放内容
  static const double desktopScale = 0.88;

  static bool get isDesktop =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.macOS ||
          defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux);

  /// 快捷键的主修饰键：Mac 是 ⌘，其他电脑是 Ctrl。
  static bool get usesCommandKey =>
      defaultTargetPlatform == TargetPlatform.macOS;

  /// 启动时定方向：普通手机锁竖屏，Duo 跟着手机转。
  ///
  /// 整个手机界面按 375 宽的竖屏设计稿写死尺寸，横屏时高度只剩不到 300，锁屏和
  /// 表单都会溢出。Duo 展开后横着才有左右两页，不能锁。
  /// 这时窗口大小可能还没报上来，那就先锁上，等第一帧由 `DuoScope` 放开。
  static Future<void> lockOrientation() {
    // 只看窗口不看屏幕：在 iPad 上兼容运行时，屏幕的形状也像 Duo
    final bool foldable = WidgetsBinding.instance.platformDispatcher.views
        .any((v) => isFoldable(v.physicalSize / v.devicePixelRatio));
    return foldable
        ? unlockOrientation()
        : SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  /// 空列表是不限制，以 Info.plist 里写的为准。
  static Future<void> unlockOrientation() =>
      SystemChrome.setPreferredOrientations(const []);

  /// Duo 的屏幕宽是为了多放内容，不跟着放大；电脑见 [desktopScale]；
  /// 其余设备按宽度缩放。
  static double scaleForSize(Size size) => isDesktop
      ? desktopScale
      : isFoldable(size)
          ? 1.0
          : scaleFor(size.width);

  /// 渲染和 pointer 事件共用的 dpr，两边必须一致。
  static double _scaledDevicePixelRatio(FlutterView view) {
    final double originalDpr = view.devicePixelRatio;
    return originalDpr * scaleForSize(view.physicalSize / originalDpr);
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
      logicalConstraints: BoxConstraints.tight(view.physicalSize) / newDpr,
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

  // 发给引擎的位置也要换回原始坐标系：引擎按原始 dpr 理解这些数，不换算的话
  // iOS 的复制粘贴菜单、macOS 的输入法候选框都会偏到 1/scale 的位置。
  @override
  BinaryMessenger createBinaryMessenger() =>
      ScaledEngineMessenger(super.createBinaryMessenger(), _currentScale);

  double _currentScale() {
    final FlutterView? view = platformDispatcher.implicitView;
    if (view == null || view.devicePixelRatio <= 0) return 1.0;
    return _scaledDevicePixelRatio(view) / view.devicePixelRatio;
  }
}

/// 把发给引擎的消息里的全局坐标从渲染坐标系换回引擎的坐标系，其余原样转发。
///
/// 只有两处是全局坐标：输入框的 transform（引擎用它算输入法候选框、iOS 自动纠错
/// 高亮和 Android 自动填充的位置）和 iOS 系统编辑菜单的 targetRect。
/// caret、marked text、选区这些矩形是输入框的局部坐标，由 transform 换算，不用改。
@visibleForTesting
class ScaledEngineMessenger implements BinaryMessenger {
  ScaledEngineMessenger(this._inner, this._scale);

  final BinaryMessenger _inner;
  final double Function() _scale;

  static const JSONMethodCodec _codec = JSONMethodCodec();

  @override
  Future<void> handlePlatformMessage(
    String channel,
    ByteData? data,
    PlatformMessageResponseCallback? callback,
  ) {
    // ignore: deprecated_member_use
    return _inner.handlePlatformMessage(channel, data, callback);
  }

  @override
  Future<ByteData?>? send(String channel, ByteData? message) =>
      _inner.send(channel, _rewrite(channel, message));

  @override
  void setMessageHandler(String channel, MessageHandler? handler) =>
      _inner.setMessageHandler(channel, handler);

  ByteData? _rewrite(String channel, ByteData? message) {
    if (message == null) return message;
    if (channel != SystemChannels.textInput.name &&
        channel != SystemChannels.platform.name) {
      return message;
    }
    final double s = _scale();
    if (s == 1.0) return message;
    try {
      final MethodCall call = _codec.decodeMethodCall(message);
      final Object? args = call.arguments;
      if (args is! Map) return message;
      switch (call.method) {
        case 'TextInput.setEditableSizeAndTransform':
          final Object? transform = args['transform'];
          if (transform is! List || transform.length != 16) return message;
          // 列主序，i % 4 是行号；前两行是输出的 x、y，左乘 diag(s, s, 1, 1)。
          final scaled = [
            for (var i = 0; i < 16; i++)
              i % 4 < 2 ? (transform[i] as num) * s : transform[i],
          ];
          return _codec.encodeMethodCall(
            MethodCall(call.method, {...args, 'transform': scaled}),
          );
        case 'ContextMenu.showSystemContextMenu':
          final Object? rect = args['targetRect'];
          if (rect is! Map) return message;
          return _codec.encodeMethodCall(
            MethodCall(call.method, {
              ...args,
              'targetRect': {
                for (final e in rect.entries) e.key: (e.value as num) * s,
              },
            }),
          );
      }
    } catch (_) {
      // 解不开就原样发，最多位置不准，不能把消息弄丢
    }
    return message;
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
    final s = ScreenAdapter.scaleForSize(mq.size);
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
