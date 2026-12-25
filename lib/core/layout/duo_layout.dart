import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/screen_adapter.dart';

/// 系统报上来的折叠状态，坐标都是窗口坐标。
@immutable
class DuoPosture {
  /// 折痕，只有半开时有值。
  final Rect? fold;

  /// 摄像头、状态栏占住的地方。空的是没有或不知道。
  final List<Rect> covered;

  const DuoPosture({this.fold, this.covered = const []});

  /// 原生给的 `{fold: [左,上,宽,高], covered: [[…], …]}`，认不出来的都当没有。
  factory DuoPosture.parse(Object? value) {
    if (value is! Map) return const DuoPosture();
    Rect? rect(Object? r) {
      if (r is! List || r.length != 4 || r.any((e) => e is! num)) return null;
      final n = [for (final e in r) (e as num).toDouble()];
      return Rect.fromLTWH(n[0], n[1], n[2], n[3]);
    }

    final covered = value['covered'];
    return DuoPosture(
      fold: rect(value['fold']),
      covered: [
        if (covered is List)
          for (final r in covered)
            if (rect(r) case final Rect box) box,
      ],
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DuoPosture &&
      other.fold == fold &&
      listEquals(other.covered, covered);

  @override
  int get hashCode => Object.hash(fold, Object.hashAll(covered));
}

/// Flutter 的 `MediaQuery.displayFeatures` 拿不到 iPhone Duo 的折痕，
/// 由 SceneDelegate.swift 用系统接口读出来推过来。
final duoPostureProvider =
    NotifierProvider<DuoPostureNotifier, DuoPosture>(DuoPostureNotifier.new);

class DuoPostureNotifier extends Notifier<DuoPosture>
    with WidgetsBindingObserver {
  static const channel = MethodChannel('com.sen.password_vault/posture');

  bool _alive = false;

  @override
  DuoPosture build() {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      return const DuoPosture();
    }
    _alive = true;
    channel.setMethodCallHandler((call) async {
      if (call.method == 'changed') state = DuoPosture.parse(call.arguments);
    });
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() {
      _alive = false;
      channel.setMethodCallHandler(null);
      WidgetsBinding.instance.removeObserver(this);
    });
    unawaited(_read());
    return const DuoPosture();
  }

  /// 转屏时铰链没动，系统不一定通知：尺寸一变就再读一次。
  @override
  void didChangeMetrics() => unawaited(_read());

  Future<void> _read() async {
    try {
      final value =
          DuoPosture.parse(await channel.invokeMethod<Object?>('read'));
      if (_alive) state = value;
    } on MissingPluginException {
      // 测试环境没有原生端
    } on PlatformException {
      // 读不到就当没有折痕
    }
  }
}

enum DuoForm {
  /// 普通手机、平板：界面和以前完全一样
  phone,

  /// 电脑窗口（最小 800×600）：左边竖排导航，右边左右两页，和 [open] 共用一套写法
  desktop,

  /// 合上，外屏竖放（466×678）
  closed,

  /// 合上，外屏横放（678×466）
  closedWide,

  /// 展开横放（951×669），像翻开的书
  open,

  /// 展开竖放（669×951）
  tall,
}

/// 当前窗口按哪种形态排版。由 [DuoScope] 放进树里，用 [DuoLayout.of] 取。
@immutable
class DuoLayout {
  final DuoForm form;

  /// 整个窗口的大小。在 [BookPages] 的一页里，`MediaQuery` 的大小是那一页的。
  final Size size;

  /// 整个窗口的安全区
  final EdgeInsets safe;

  /// 半开时的折痕；完全展开或合上时没有
  final Rect? fold;
  final List<Rect> covered;

  const DuoLayout({
    this.form = DuoForm.phone,
    this.size = Size.zero,
    this.safe = EdgeInsets.zero,
    this.fold,
    this.covered = const [],
  });

  /// 侧边的安全区至少这么宽才是状态栏竖放的那一条
  static const double _minStrip = 72;

  static DuoLayout of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DuoInherited>()?.layout ??
      const DuoLayout();

  /// 电脑上导航占的宽度，在阅读方向的开头
  static const double desktopRail = 98;

  /// Mac 的红黄绿按钮占的高度，窗口内容铺到标题栏下面，导航要让开
  static const double _trafficLights = 54;

  /// [rtl] 只有电脑上用：导航和左页一起换到右边
  factory DuoLayout.resolve(
    MediaQueryData mq,
    DuoPosture posture, {
    bool rtl = false,
  }) {
    final size = mq.size;
    if (ScreenAdapter.isDesktop) {
      return DuoLayout(
        form: DuoForm.desktop,
        size: size,
        safe: mq.viewPadding.copyWith(
          left: rtl ? null : desktopRail,
          right: rtl ? desktopRail : null,
        ),
      );
    }
    if (!ScreenAdapter.isFoldable(size)) {
      return DuoLayout(size: size, safe: mq.viewPadding);
    }
    final wide = size.width > size.height;
    final big = size.shortestSide >= 560;
    return DuoLayout(
      form: big
          ? (wide ? DuoForm.open : DuoForm.tall)
          : (wide ? DuoForm.closedWide : DuoForm.closed),
      size: size,
      safe: mq.viewPadding,
      fold: big ? posture.fold : null,
      covered: posture.covered,
    );
  }

  bool get isDuo => form != DuoForm.phone;

  bool get isDesktop => form == DuoForm.desktop;

  /// 左右两页
  bool get isBook => form == DuoForm.open || isDesktop;

  /// 展开竖放
  bool get isTall => form == DuoForm.tall;

  /// 折痕横着、上半屏立起来
  bool get isLaptop => isTall && fold != null;

  /// 状态栏竖放的那一条的宽度；没有这一条时是 0
  double get strip {
    final side = math.max(safe.left, safe.right);
    return isDuo && side >= _minStrip ? side : 0;
  }

  bool get hasStrip => strip > 0;

  /// 那一条在屏幕右边（横放时可能到左边）
  bool get stripOnRight => safe.right >= safe.left;

  /// 左右两页的分界线
  double get spine {
    if (!isBook) return 0;
    if (isDesktop) {
      // 列表页够用就行，多出来的宽度给详情
      final list = (size.width * .417).clamp(420.0, 530.0);
      return stripOnRight ? size.width - list : list;
    }
    return fold?.center.dx ?? size.width / 2;
  }

  /// 半开时，折痕两侧各要让开多少
  double get foldInset => switch (form) {
        DuoForm.open => (fold?.width ?? 0) / 2,
        DuoForm.tall => (fold?.height ?? 0) / 2,
        _ => 0,
      };

  /// 那一条里没被摄像头和状态栏占住的最长一段
  ({double top, double bottom}) get stripFree {
    if (isDesktop) return (top: _trafficLights, bottom: size.height);
    final left = stripOnRight ? size.width - strip : 0.0;
    final area = Rect.fromLTWH(left, 0, strip, size.height);
    final taken = [
      for (final r in covered)
        if (r.overlaps(area)) r,
    ]..sort((a, b) => a.top.compareTo(b.top));
    // 还没读到时按竖放的状态栏留
    if (taken.isEmpty) {
      return (top: math.min(174.0, size.height / 3), bottom: size.height);
    }
    var best = (top: 0.0, bottom: 0.0);
    var at = 0.0;
    for (final r in [...taken, Rect.fromLTWH(0, size.height, 1, 1)]) {
      if (r.top - at > best.bottom - best.top) {
        best = (top: at, bottom: r.top);
      }
      at = math.max(at, r.bottom);
    }
    return best;
  }

  @override
  bool operator ==(Object other) =>
      other is DuoLayout &&
      other.form == form &&
      other.size == size &&
      other.safe == safe &&
      other.fold == fold &&
      listEquals(other.covered, covered);

  @override
  int get hashCode =>
      Object.hash(form, size, safe, fold, Object.hashAll(covered));
}

/// 电脑上没有左侧导航的页面（建主密码、建库前的恢复页）用它把导航的位置收掉。
/// 手机上原样显示 [child]。
class DesktopWithoutRail extends StatelessWidget {
  final Widget child;
  const DesktopWithoutRail({super.key, required this.child});

  /// 不能是 0：导航在哪一边，左页就在哪一边（见 [DuoLayout.stripOnRight]）
  static const double _edge = 8;

  @override
  Widget build(BuildContext context) {
    final duo = DuoLayout.of(context);
    if (!duo.isDesktop) return child;
    EdgeInsets trim(EdgeInsets e) => e.copyWith(
          left: duo.stripOnRight ? null : _edge,
          right: duo.stripOnRight ? _edge : null,
          // 左上角就是红黄绿按钮，返回按钮要排在它们下面
          top: DuoLayout._trafficLights,
        );
    final mq = MediaQuery.of(context);
    return _DuoInherited(
      layout: DuoLayout(form: duo.form, size: duo.size, safe: trim(duo.safe)),
      child: MediaQuery(
        data: mq.copyWith(
          padding: trim(mq.padding),
          viewPadding: trim(mq.viewPadding),
        ),
        child: child,
      ),
    );
  }
}

class _DuoInherited extends InheritedWidget {
  final DuoLayout layout;
  const _DuoInherited({required this.layout, required super.child});

  @override
  bool updateShouldNotify(_DuoInherited old) => old.layout != layout;
}

/// 算出当前形态放进树里，放在 `MaterialApp.builder` 里。
///
/// Duo 顶上没有安全区，这里补 [topGap]，各页面的页头不会贴着屏幕边。
class DuoScope extends ConsumerStatefulWidget {
  final Widget child;
  const DuoScope({super.key, required this.child});

  static const double topGap = 20;

  @override
  ConsumerState<DuoScope> createState() => _DuoScopeState();
}

class _DuoScopeState extends ConsumerState<DuoScope> {
  bool _unlocked = false;
  Timer? _strayKeyboard;

  /// 折叠时系统可能把旧屏幕上的键盘带回来，这时没有输入框在编辑，
  /// 键盘会白白挡住半页、点哪都收不掉。等一会儿再收，不影响两个输入框之间换焦点。
  void _hideStrayKeyboard() {
    if (!ScreenAdapter.isFoldable(MediaQuery.sizeOf(context)) ||
        MediaQuery.viewInsetsOf(context).bottom <= 0) {
      _strayKeyboard?.cancel();
      _strayKeyboard = null;
      return;
    }
    _strayKeyboard ??= Timer(const Duration(milliseconds: 400), () {
      _strayKeyboard = null;
      final focus = FocusManager.instance.primaryFocus?.context;
      if (focus?.findAncestorStateOfType<EditableTextState>() != null) return;
      unawaited(SystemChannels.textInput.invokeMethod<void>('TextInput.hide'));
    });
  }

  @override
  void dispose() {
    _strayKeyboard?.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _hideStrayKeyboard();
    // 启动时窗口大小还没报上来的话，方向是先锁住的，认出是 Duo 再放开
    if (!_unlocked && ScreenAdapter.isFoldable(MediaQuery.sizeOf(context))) {
      _unlocked = true;
      unawaited(ScreenAdapter.unlockOrientation());
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final layout = DuoLayout.resolve(
      mq,
      ref.watch(duoPostureProvider),
      rtl: Directionality.of(context) == TextDirection.rtl,
    );
    // 形态变化时树的结构不能变，否则折叠一下，正在填的表单就没了
    return _DuoInherited(
      layout: layout,
      child: MediaQuery(
        data: layout.isDuo
            ? mq.copyWith(
                padding: _withTop(mq.padding, layout),
                viewPadding: _withTop(mq.viewPadding, layout),
              )
            : mq,
        child: Theme(
          data: _theme(Theme.of(context), layout),
          child: widget.child,
        ),
      ),
    );
  }

  static EdgeInsets _withTop(EdgeInsets e, DuoLayout layout) => e.copyWith(
        top: math.max(e.top, DuoScope.topGap),
        left: layout.isDesktop ? layout.safe.left : null,
        right: layout.isDesktop ? layout.safe.right : null,
      );

  static ThemeData _theme(ThemeData theme, DuoLayout layout) {
    if (!layout.isDuo) return theme;
    // 展开后提示只占右边那一页，底部弹层的宽度交给 KeySheet
    final onRight = layout.isBook && layout.stripOnRight != layout.isDesktop;
    return theme.copyWith(
      snackBarTheme: theme.snackBarTheme.copyWith(
        insetPadding: EdgeInsets.fromLTRB(
          onRight ? layout.spine + 16 : 16,
          5,
          layout.isBook && !onRight
              ? layout.size.width - layout.spine + 16
              : 16,
          16,
        ),
      ),
      bottomSheetTheme: theme.bottomSheetTheme.copyWith(
        constraints: const BoxConstraints(),
      ),
    );
  }
}

/// 翻开的书：左右两页，分界线正好在折痕上。只在 [DuoLayout.isBook] 时用。
///
/// 每一页里的 `MediaQuery` 大小和安全区都换成这一页自己的，页面照平常那样写就行；
/// 靠状态条的那一页会多出一块安全区，半开时靠折痕的一侧也会让开。
/// [start] 在阅读方向的开头，阿拉伯语时在右边。
class BookPages extends StatelessWidget {
  final Widget start;
  final Widget end;
  final Color? startColor;
  final Color? endColor;

  const BookPages({
    super.key,
    required this.start,
    required this.end,
    this.startColor,
    this.endColor,
  });

  @override
  Widget build(BuildContext context) {
    final duo = DuoLayout.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    Widget page(Widget child, Color? color, {required bool left}) => Positioned(
          left: left ? 0 : duo.spine,
          top: 0,
          bottom: 0,
          width: left ? duo.spine : duo.size.width - duo.spine,
          child: ColoredBox(
            color: color ?? Colors.transparent,
            child: DuoPane(left: left, child: child),
          ),
        );
    return Stack(
      fit: StackFit.expand,
      children: [
        page(start, startColor, left: !rtl),
        page(end, endColor, left: rtl),
      ],
    );
  }
}

/// 把 `MediaQuery` 换成一页自己的大小和安全区。
class DuoPane extends StatelessWidget {
  final bool left;
  final Widget child;
  const DuoPane({super.key, required this.left, required this.child});

  @override
  Widget build(BuildContext context) {
    final duo = DuoLayout.of(context);
    final mq = MediaQuery.of(context);
    EdgeInsets own(EdgeInsets e) => EdgeInsets.fromLTRB(
          left ? e.left : duo.foldInset,
          e.top,
          left ? duo.foldInset : e.right,
          e.bottom,
        );
    return MediaQuery(
      data: mq.copyWith(
        size: Size(
          left ? duo.spine : duo.size.width - duo.spine,
          duo.size.height,
        ),
        padding: own(mq.padding),
        viewPadding: own(mq.viewPadding),
      ),
      child: child,
    );
  }
}

/// 半开立着：上半屏看，下半屏操作，中间让开折痕。只在 [DuoLayout.isLaptop] 时用。
class LaptopPages extends StatelessWidget {
  final Widget top;
  final Widget bottom;
  const LaptopPages({super.key, required this.top, required this.bottom});

  @override
  Widget build(BuildContext context) {
    final duo = DuoLayout.of(context);
    final mq = MediaQuery.of(context);
    final fold = duo.fold!;
    MediaQueryData part(double height, {required bool upper}) => mq.copyWith(
          size: Size(duo.size.width, height),
          padding: upper
              ? mq.padding.copyWith(bottom: 0)
              : mq.padding.copyWith(top: 0),
          viewPadding: upper
              ? mq.viewPadding.copyWith(bottom: 0)
              : mq.viewPadding.copyWith(top: 0),
          viewInsets: upper ? EdgeInsets.zero : mq.viewInsets,
        );
    final lower = duo.size.height - fold.bottom;
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: fold.top,
          child: MediaQuery(data: part(fold.top, upper: true), child: top),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: lower,
          child: MediaQuery(data: part(lower, upper: false), child: bottom),
        ),
      ],
    );
  }
}

/// 弹层、弹窗该让开的地方（窗口坐标）：展开时只占右边那一页，半开立着时只占下半屏。
/// 不含系统安全区。
///
/// 半开立着又弹出键盘（高度 [keyboard]）时，下半屏剩不下多少，改放上半屏。
EdgeInsets duoOverlayInsets(DuoLayout duo, {double keyboard = 0}) {
  if (duo.isBook) {
    // 状态条在哪边，弹层就在哪一页，正好在拇指够得到的导航旁边。
    // 电脑上反过来，放在内容那一页
    return duo.stripOnRight != duo.isDesktop
        ? EdgeInsets.only(left: duo.spine + duo.foldInset)
        : EdgeInsets.only(
            right: duo.size.width - duo.spine + duo.foldInset,
          );
  }
  if (duo.isLaptop) {
    return keyboard > 0
        ? EdgeInsets.only(bottom: duo.size.height - duo.fold!.top)
        : EdgeInsets.only(top: duo.fold!.bottom);
  }
  return EdgeInsets.zero;
}

/// 展开竖放时，状态栏在顶上占住一角，同一高度的内容两侧各要让开多少。
({double left, double right}) duoStatusInsets(DuoLayout duo) {
  if (!duo.isTall) return (left: 0, right: 0);
  // 还没从系统读到时按右上角留
  if (duo.covered.isEmpty) return (left: 0, right: 144);
  var left = 0.0;
  var right = 0.0;
  for (final r in duo.covered) {
    if (r.top >= duo.safe.top) continue;
    if (r.center.dx > duo.size.width / 2) {
      right = right < duo.size.width - r.left ? duo.size.width - r.left : right;
    } else {
      left = left < r.right ? r.right : left;
    }
  }
  return (left: left, right: right);
}
