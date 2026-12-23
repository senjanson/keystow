import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

import '../../l10n/generated/app_localizations.dart';
import '../theme/app_theme.dart';
import '../theme/glass.dart';
import '../theme/keys/key_art.dart';
import 'duo_layout.dart';

/// 二级页展开后的样子：一页是色块封面，另一页是内容。只在 [DuoLayout.isBook] 时用。
///
/// [content] 换形态时要保住滚动位置和输入的话，由页面自己用 `GlobalKey` 包住。
class DuoCoverSpread extends StatelessWidget {
  /// 封面底色
  final Color ground;
  final Widget cover;
  final Widget content;
  final Color? contentColor;

  const DuoCoverSpread({
    super.key,
    required this.ground,
    required this.cover,
    required this.content,
    this.contentColor,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final duo = DuoLayout.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // 状态栏竖在边上，图标颜色跟着它下面那一页走
    final under = duo.stripOnRight == rtl ? ground : contentColor ?? skin.bg;
    final darkIcons = under.computeLuminance() > .2;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyleFor(skin).copyWith(
        statusBarIconBrightness: darkIcons ? Brightness.dark : Brightness.light,
        statusBarBrightness: darkIcons ? Brightness.light : Brightness.dark,
      ),
      child: BookPages(
        startColor: ground,
        endColor: contentColor ?? skin.bg,
        start: cover,
        end: content,
      ),
    );
  }
}

/// 合上横放、半开立着弹出键盘时的左右两栏。靠中间的一侧不留安全区。
class DuoSideBySide extends StatelessWidget {
  final Widget start;
  final Widget end;
  final int startFlex;
  final int endFlex;

  const DuoSideBySide({
    super.key,
    required this.start,
    required this.end,
    this.startFlex = 1,
    this.endFlex = 1,
  });

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final padding = MediaQuery.paddingOf(context);
    final width = MediaQuery.sizeOf(context).width;
    // 状态栏那一条不算进比例里，它在哪边两栏都一样宽
    final room = math.max(0.0, width - padding.left - padding.right);
    Widget half(Widget child, {required bool left}) => MediaQuery.removePadding(
          context: context,
          removeLeft: !left,
          removeRight: left,
          child: child,
        );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: room * startFlex / (startFlex + endFlex) +
              (rtl ? padding.right : padding.left),
          child: half(start, left: !rtl),
        ),
        Expanded(child: half(end, left: rtl)),
      ],
    );
  }
}

/// 把 [child] 垫到键盘上面，底色仍铺到键盘后面。
/// 用在 `resizeToAvoidBottomInset: false` 的页面里。
class DuoAboveKeyboard extends StatelessWidget {
  final Widget child;
  const DuoAboveKeyboard({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: child,
      );
}

/// 色块封面：返回按钮、特粗大标题、一两句概况、一把大钥匙，底下可以放一个主按钮。
/// 底色由外面给（[DuoCoverSpread.ground]）。
class DuoCover extends StatelessWidget {
  /// 写在色块上的文字、图标颜色
  final Color ink;
  final String title;
  final double titleSize;
  final String? subtitle;

  /// 不给就不显示返回按钮
  final VoidCallback? onBack;
  final List<Widget> actions;

  /// 说明下面的概况，左右边距已经留好
  final Widget? summary;

  /// 占满剩下的地方，一般是 [DuoCoverArt]
  final Widget art;

  /// 固定在底部的按钮
  final Widget? footer;

  const DuoCover({
    super.key,
    required this.ink,
    required this.title,
    this.titleSize = 52,
    this.subtitle,
    this.onBack,
    this.actions = const [],
    this.summary,
    required this.art,
    this.footer,
  });

  static const double side = 32;

  @override
  Widget build(BuildContext context) {
    final hasBar = onBack != null || actions.isNotEmpty;
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasBar)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
              child: Row(
                children: [
                  if (onBack != null)
                    GlassIconButton(
                      icon: Icons.arrow_back_rounded,
                      label: AppLocalizations.of(context).vaultA11yBack,
                      onColor: ink,
                      onTap: onBack,
                    ),
                  const Spacer(),
                  for (final a in actions) ...[const SizedBox(width: 8), a],
                ],
              ),
            ),
          Expanded(
            // 字号调得很大时封面放不下，可以滚
            child: CustomScrollView(
              primary: false,
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(side, hasBar ? 22 : 36, side, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: FitTitle(
                            title,
                            maxLines: 3,
                            style: context.appTitle(
                              titleSize,
                              color: ink,
                              height: 1.12,
                              letterSpacing: titleSize * -.03,
                            ),
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            subtitle!,
                            style: TextStyle(
                              fontSize: 16,
                              height: 1.45,
                              fontWeight: FontWeight.w600,
                              color: ink,
                            ),
                          ),
                        ],
                        if (summary != null) summary!,
                      ],
                    ),
                  ),
                ),
                SliverFillRemaining(hasScrollBody: false, child: art),
              ],
            ),
          ),
          if (footer != null)
            Padding(
              padding: EdgeInsets.fromLTRB(
                side,
                12,
                side,
                math.max(20, MediaQuery.paddingOf(context).bottom),
              ),
              child: footer,
            ),
        ],
      ),
    );
  }
}

/// 封面上的一把钥匙，`pose` 用 [DuoCoverArt.canvas] 的坐标。
typedef CoverKey = ({
  KeyShape shape,
  KeyPalette palette,
  KeyPose pose,
  double opacity,
});

/// 封面上的钥匙：整幅按比例放进剩下的地方，太矮就不画。纯装饰。
class DuoCoverArt extends StatelessWidget {
  final List<CoverKey> keys;
  final double shadowOpacity;

  const DuoCoverArt({
    super.key,
    required this.keys,
    this.shadowOpacity = .15,
  });

  /// 一把斜放的大钥匙
  DuoCoverArt.single({
    super.key,
    required KeyShape shape,
    required KeyPalette palette,
    this.shadowOpacity = .15,
  }) : keys = [
          (
            shape: shape,
            palette: palette,
            pose: const KeyPose(322, 84, 54, 1.42),
            opacity: 1,
          ),
        ];

  static const canvas = Size(412, 300);

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size.infinite,
              painter: _CoverPainter(
                keys: keys,
                shadowOpacity: shadowOpacity,
                mirrored: Directionality.of(context) == TextDirection.rtl,
              ),
            ),
          ),
        ),
      );
}

class _CoverPainter extends CustomPainter {
  final List<CoverKey> keys;
  final double shadowOpacity;
  final bool mirrored;

  const _CoverPainter({
    required this.keys,
    required this.shadowOpacity,
    required this.mirrored,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const box = DuoCoverArt.canvas;
    if (size.height < 90) return;
    final scale = math.min(
      (size.width - 32) / box.width,
      (size.height - 24) / box.height,
    );
    canvas.save();
    if (mirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    canvas
      ..translate(
        size.width - 16 - box.width * scale,
        (size.height - box.height * scale) / 2,
      )
      ..scale(scale);
    for (final k in keys) {
      if (k.opacity < 1) {
        canvas.saveLayer(
          null,
          Paint()..color = Color.fromRGBO(0, 0, 0, k.opacity),
        );
      }
      KeyArtPainter(
        shape: k.shape,
        palette: k.palette,
        pose: k.pose,
        shadowOpacity: shadowOpacity,
      ).paint(canvas, box);
      if (k.opacity < 1) canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CoverPainter old) =>
      !listEquals(old.keys, keys) ||
      old.shadowOpacity != shadowOpacity ||
      old.mirrored != mirrored;
}

/// 普通二级页的页头：和 [GlassPageHeader] 一样，合上横放时压成一行，把高度让给内容。
class DuoPageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final VoidCallback? onBack;

  const DuoPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    if (DuoLayout.of(context).form != DuoForm.closedWide) {
      return GlassPageHeader(
        title: title,
        subtitle: subtitle,
        actions: actions,
        onBack: onBack,
      );
    }
    final skin = context.skin;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(kHPadding, 0, kHPadding, 10),
        child: Row(
          children: [
            GlassIconButton(
              icon: Icons.arrow_back_rounded,
              label: AppLocalizations.of(context).vaultA11yBack,
              onTap: onBack ?? () => GlassPageHeader.back(context),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: FitTitle(
                      title,
                      style: context.appTitle(
                        26,
                        color: skin.textPrimary,
                        height: 1.2,
                      ),
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.35,
                        fontWeight: FontWeight.w500,
                        color: skin.textTertiary,
                      ),
                    ),
                ],
              ),
            ),
            for (final a in actions) ...[const SizedBox(width: 8), a],
          ],
        ),
      ),
    );
  }
}

/// 换形态后列表停在原来那几行：列数、列表里头图的高度变了，偏移量跟着换算。
class RowScrollController extends ScrollController {
  Object? _layout;
  int _columns = 1;

  /// 头图以下滚过的距离，按一列算。列表变短被截过，再变长时还要用原来的
  double _rows = 0;
  double? _landed;

  /// 最近一次量到的头图高度：滚远后头图会被列表回收，量不到
  double _header = 0;

  /// 在列表所在页面的 build 里调用。[layout] 变了才换算；[header] 量列表里头图的高度，
  /// 没画出来时返回 null。
  void arrange({
    required Object layout,
    int columns = 1,
    double? Function()? header,
  }) {
    final changed = _layout != null && _layout != layout;
    final oldColumns = _columns;
    _layout = layout;
    _columns = columns;
    if (!changed || !hasClients) {
      _afterFrame(() => _header = header?.call() ?? _header);
      return;
    }
    final from = offset;
    final oldHeader = _header;
    final landed = _landed;
    if (landed == null || (from - landed).abs() > 1) {
      _rows = math.max<double>(0, from - oldHeader) * oldColumns;
    }
    void land() {
      if (!hasClients || _layout != layout) return;
      _header = header?.call() ?? _header;
      final double target =
          _rows > 0 ? _header + _rows / _columns : math.min(from, _header);
      final to = math.min(target, position.maxScrollExtent);
      _landed = to;
      if ((offset - to).abs() > .5) jumpTo(to);
    }

    _afterFrame(() {
      if (!hasClients || header == null || header() != null) return land();
      // 头图滚远了没画出来，回到顶上量一次新高度再跳回去
      jumpTo(0);
      _afterFrame(land);
    });
  }

  static void _afterFrame(VoidCallback run) => WidgetsBinding.instance
    ..addPostFrameCallback((_) => run())
    ..ensureVisualUpdate();
}

extension KeyBoxHeight on GlobalKey {
  /// 这个 key 所在的组件现在的高度，没画出来时是 null
  double? get boxHeight {
    final box = currentContext?.findRenderObject();
    return box is RenderBox && box.hasSize ? box.size.height : null;
  }
}
