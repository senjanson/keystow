import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart'
    show OverScrollHeaderStretchConfiguration, RenderSliverPersistentHeader;

import '../../../../core/theme/glass.dart';
import '../../../../core/theme/keys/key_art.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 顶部的按钮行高，也是收起后顶栏去掉安全区的高度减去下边距
const double _kBarHeight = 56;

/// 内容面板的圆角，面板的上沿画在头图里
const double _kPanelRadius = 34;

const double _kTitleSide = 22;
const double _kTitleTop = 54;
const double _kTitleSize = 46;
const double _kSmallTitleSize = 20;

/// 收起到这个比例时，收藏和更多开始让位给小标题；到 [_kBarEnd] 完全收好。
const double _kBarStart = .6;
const double _kBarEnd = .95;

/// 详情页的滚动区：头图加内容。
///
/// 内容再短也能把头图完全收起，手指停在按钮收到一半的地方时自动滑到头。
class VaultItemDetailScroll extends StatefulWidget {
  final VaultItemDetailHero hero;
  final Widget child;

  const VaultItemDetailScroll({
    super.key,
    required this.hero,
    required this.child,
  });

  @override
  State<VaultItemDetailScroll> createState() => _VaultItemDetailScrollState();
}

class _VaultItemDetailScrollState extends State<VaultItemDetailScroll> {
  final _controller = ScrollController();
  final _heroKey = GlobalKey();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _onScrollEnd(ScrollEndNotification n) {
    if (n.depth != 0) return false;
    final header = _heroKey.currentContext?.findRenderObject();
    if (header is! RenderSliverPersistentHeader) return false;
    final range = header.maxExtent - header.minExtent;
    final p = _controller.offset / range;
    if (p <= _kBarStart || p >= _kBarEnd) return false;
    final target = range * (p < (_kBarStart + 1) / 2 ? _kBarStart : 1);
    // 滚动刚结束的通知里不能马上再滚
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.jumpTo(target);
      } else {
        _controller.animateTo(
          target,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return NotificationListener<ScrollEndNotification>(
      onNotification: _onScrollEnd,
      child: LayoutBuilder(
        builder: (context, c) => CustomScrollView(
          controller: _controller,
          slivers: [
            KeyedSubtree(key: _heroKey, child: widget.hero),
            SliverToBoxAdapter(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max(
                    0,
                    c.maxHeight - math.max(padding.top, 10) - _kBarHeight,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.only(bottom: padding.bottom + 24),
                  child: widget.child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 详情页头图：条目的色块、斜穿的大钥匙和标题。往上滚时收成一条同色顶栏，
/// 大钥匙跟着缩小、转平，停在“编辑”前面。
///
/// 由 [VaultItemDetailScroll] 放在滚动区的第一个。
class VaultItemDetailHero extends StatelessWidget {
  final String title;
  final String subtitle;
  final KeyShape shape;
  final KeyPalette palette;

  /// 色块颜色，深色模式比 [KeyPalette.ground] 略暗
  final Color ground;
  final bool isFavorite;
  final VoidCallback onBack;
  final VoidCallback onToggleFavorite;
  final VoidCallback onEdit;
  final Widget more;

  const VaultItemDetailHero({
    super.key,
    required this.title,
    required this.subtitle,
    required this.shape,
    required this.palette,
    required this.ground,
    required this.isFavorite,
    required this.onBack,
    required this.onToggleFavorite,
    required this.onEdit,
    required this.more,
  });

  @override
  Widget build(BuildContext context) {
    // 大标题本身已经很大，再放大到两三倍会占满整屏
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Builder(builder: _buildSliver),
    );
  }

  Widget _buildSliver(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final top = math.max(MediaQuery.paddingOf(context).top, 10.0);
    final maxWidth = screen.width - _kTitleSide * 2;

    Size measure(String text, TextStyle style, int maxLines, double width) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: maxLines,
      )..layout(maxWidth: width);
      final size = painter.size;
      painter.dispose();
      return size;
    }

    final titleStyle = _titleStyle(context);
    final oneLine = measure(title, titleStyle, 1, double.infinity);
    final titleSize = oneLine.width <= maxWidth
        ? oneLine
        // 和 FitTitle 折行后的字号一致
        : measure(
            title,
            titleStyle.copyWith(fontSize: _kTitleSize * .78, height: 1.16),
            2,
            maxWidth,
          );
    final subtitleSize = subtitle.isEmpty
        ? Size.zero
        : measure(subtitle, _subtitleStyle, 1, maxWidth);
    final textBottom =
        top + _kTitleTop + titleSize.height + 2 + subtitleSize.height;

    // 设计稿是 874 高的屏幕配 304，矮屏按比例缩，但至少留出放钥匙的地方
    final body = math.max(
      (screen.height * .36).clamp(200.0, 304.0),
      textBottom - top + 110,
    );
    final heroBottom = top + body;

    // 各种柄宽窄不同，按柄宽折算，画出来差不多大
    final halfWidth = shape.body.getBounds().width / 2;
    final big = (75 / halfWidth).clamp(1.1, 1.7) * (body / 304).clamp(.7, 1.0);
    var pose = KeyPose(
      screen.width - 124,
      heroBottom - 160 * (body / 304).clamp(.7, 1.0),
      50,
      big,
    );
    final textRight =
        _kTitleSide + math.max(titleSize.width, subtitleSize.width);
    if (textRight > pose.x - halfWidth * big - 8) {
      // 标题伸到钥匙下面会看不清：钥匙缩小，挪到文字下方
      final small =
          ((heroBottom - textBottom) / 2.4 / halfWidth).clamp(.5, big);
      pose = KeyPose(
        screen.width - 40 - halfWidth * small,
        textBottom + 10 + halfWidth * small,
        58,
        small,
      );
    }

    final editWidth = measure(
          AppLocalizations.of(context).commonEdit,
          VaultHeroEditButton.styleOf(palette.ink),
          1,
          _kEditMaxLabel,
        ).width +
        36;
    final barKeyX = screen.width - kHPadding - editWidth - 8 - 88;
    final smallTitle =
        measure(title, _smallTitleStyle(context), 1, double.infinity).width;

    return SliverPersistentHeader(
      pinned: true,
      delegate: _HeroDelegate(
        hero: this,
        top: top,
        body: body,
        pose: pose,
        barPose: KeyPose(barKeyX, top + 20, -90, .3),
        // 名字长时顶栏放不下钥匙，把地方让给名字
        keyInBar: kHPadding + kMinTapTarget + 8 + smallTitle + 24 < barKeyX,
      ),
    );
  }

  TextStyle _titleStyle(BuildContext context) => context.userTitle(
        _kTitleSize,
        color: palette.ink,
        height: 50 / 46,
        letterSpacing: -1.6,
      );

  TextStyle _smallTitleStyle(BuildContext context) =>
      context.userTitle(_kSmallTitleSize, color: palette.ink);

  TextStyle get _subtitleStyle => TextStyle(
        fontSize: 16,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: palette.ink,
      );
}

/// 色块上的“编辑”按钮，Duo 的详情也用它。
class VaultHeroEditButton extends StatelessWidget {
  final Color ink;
  final VoidCallback onTap;
  const VaultHeroEditButton({
    super.key,
    required this.ink,
    required this.onTap,
  });

  static TextStyle styleOf(Color ink) =>
      TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: ink);

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).commonEdit;
    return GlassTapTarget(
      label: label,
      onTap: onTap,
      child: GlassPill(
        onTap: onTap,
        color: tileButtonFill(ink),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _kEditMaxLabel),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, maxLines: 1, style: styleOf(ink)),
          ),
        ),
      ),
    );
  }
}

/// “编辑”两个字的最大宽度，译文更长时整体缩小
const double _kEditMaxLabel = 96;

class _HeroDelegate extends SliverPersistentHeaderDelegate {
  final VaultItemDetailHero hero;
  final double top;
  final double body;
  final KeyPose pose;
  final KeyPose barPose;
  final bool keyInBar;

  _HeroDelegate({
    required this.hero,
    required this.top,
    required this.body,
    required this.pose,
    required this.barPose,
    required this.keyInBar,
  });

  @override
  double get minExtent => top + _kBarHeight;

  @override
  double get maxExtent => top + body + _kPanelRadius;

  /// 下拉回弹时色块跟着拉长，不露出底色
  @override
  final stretchConfiguration = OverScrollHeaderStretchConfiguration();

  @override
  Widget build(BuildContext context, double shrink, bool overlapsContent) {
    return LayoutBuilder(builder: (context, c) {
      final range = maxExtent - minExtent;
      final p = (shrink / range).clamp(0.0, 1.0);
      final cap = (c.maxHeight - minExtent).clamp(0.0, _kPanelRadius);
      final bigTitle = 1 - ((shrink - 20) / 90).clamp(0.0, 1.0);
      final bar = ((p - _kBarStart) / (_kBarEnd - _kBarStart)).clamp(0.0, 1.0);
      final ink = hero.palette.ink;
      double mix(double a, double b) => lerpDouble(a, b, p)!;

      return ClipRect(
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: hero.ground)),
            Positioned.fill(
              child: Opacity(
                opacity: keyInBar ? 1 : 1 - bar,
                child: KeyArt(
                  shape: hero.shape,
                  palette: hero.palette,
                  pose: KeyPose(
                    mix(pose.x, barPose.x),
                    mix(pose.y, barPose.y),
                    mix(pose.angle, barPose.angle),
                    mix(pose.scale, barPose.scale),
                  ),
                  size: Size(c.maxWidth, c.maxHeight),
                  shadowOffset: const Offset(10, 14),
                ),
              ),
            ),
            if (bigTitle > 0)
              PositionedDirectional(
                start: _kTitleSide,
                end: _kTitleSide,
                top: top + _kTitleTop - shrink * .5,
                child: Opacity(
                  opacity: bigTitle,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: FitTitle(
                          hero.title,
                          style: hero._titleStyle(context),
                        ),
                      ),
                      if (hero.subtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          hero.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textDirection: TextDirection.ltr,
                          style: hero._subtitleStyle,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            // 面板的圆角上沿：收到顶栏时跟着变平
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: cap,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.skin.bg,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(cap),
                  ),
                ),
              ),
            ),
            Positioned(
              left: kHPadding,
              right: kHPadding,
              top: top,
              child: Row(
                children: [
                  GlassIconButton(
                    icon: Icons.arrow_back_rounded,
                    label: AppLocalizations.of(context).vaultA11yBack,
                    onTap: hero.onBack,
                    onColor: ink,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: bar == 0
                        ? const SizedBox.shrink()
                        : Opacity(
                            opacity: bar,
                            child: Semantics(
                              header: true,
                              child: Text(
                                hero.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: hero._smallTitleStyle(context),
                              ),
                            ),
                          ),
                  ),
                  _Collapsing(
                    amount: bar,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: 8),
                      child: GlassIconButton(
                        icon: hero.isFavorite
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        label: hero.isFavorite
                            ? AppLocalizations.of(context).vaultA11yUnfavorite
                            : AppLocalizations.of(context).vaultA11yFavorite,
                        onTap: hero.onToggleFavorite,
                        onColor: ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  VaultHeroEditButton(ink: ink, onTap: hero.onEdit),
                  _Collapsing(
                    amount: bar,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: 8),
                      child: hero.more,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  @override
  bool shouldRebuild(covariant _HeroDelegate old) => true;
}

/// 收成顶栏时让出位置的按钮：[amount] 从 0 到 1 时变窄并淡出，过半就不能点。
class _Collapsing extends StatelessWidget {
  final double amount;
  final Widget child;
  const _Collapsing({required this.amount, required this.child});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: amount > .5,
      child: ExcludeSemantics(
        excluding: amount > .5,
        child: ClipRect(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1 - amount,
            heightFactor: 1,
            child: Opacity(opacity: 1 - amount, child: child),
          ),
        ),
      ),
    );
  }
}
