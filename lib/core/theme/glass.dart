import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import 'app_skin.dart';

export 'app_skin.dart';

/// Liquid Glass 设计令牌与共享组件
///
/// 所有页面共用同一套间距/控件，颜色一律从 `context.skin`（[AppSkin]）取。
/// 组件名保留 Glass 前缀，实际材质由 `skin.surfaceMaterial` 决定。

// ── 字体常量 ───────────────────────────────────────────────────────────

const String kMonoFamily = 'monospace';

// ── 常用半径 ───────────────────────────────────────────────────────────

const double kCardRadius = 16.0;
const double kPillRadius = 100.0;
const double kHPadding = 16.0;

/// 按皮肤材质包一层毛玻璃：glass 时模糊背后内容，solid 时不建 [BackdropFilter]。
Widget glassSurfaceBlur(AppSkin skin, Widget child) {
  if (skin.surfaceMaterial == SkinSurfaceMaterial.solid) return child;
  return BackdropFilter(
    filter: ImageFilter.blur(sigmaX: skin.blurSigma, sigmaY: skin.blurSigma),
    child: child,
  );
}

// ── 背景 ──────────────────────────────────────────────────────────────

class GlassBackground extends StatelessWidget {
  final Widget child;
  const GlassBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final decoration = skin.backgroundStyle == SkinBackgroundStyle.plain
        ? BoxDecoration(color: skin.bgTop)
        : BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [skin.bgTop, skin.bgBottom],
            ),
          );
    return Stack(
      children: [
        Positioned.fill(child: DecoratedBox(decoration: decoration)),
        if (skin.backgroundStyle == SkinBackgroundStyle.aurora &&
            skin.auroraColors.isNotEmpty)
          Positioned.fill(child: _AuroraBlobs(colors: skin.auroraColors)),
        child,
      ],
    );
  }
}

/// 极光光斑：几个从中心向外淡出的大圆（径向渐变本身就是柔边，不用再模糊）。
/// 位置按页面尺寸比例摆，静止不动；包一层 RepaintBoundary，滚动时不重绘。
class _AuroraBlobs extends StatelessWidget {
  final List<Color> colors;
  const _AuroraBlobs({required this.colors});

  /// (中心 x, 中心 y, 直径) 都按页面宽度的比例，y 按高度
  static const _spots = [
    (0.05, 0.02, 1.25),
    (0.95, 0.16, 1.05),
    (0.20, 0.62, 1.15),
    (0.90, 0.92, 1.0),
  ];

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth;
            final h = c.maxHeight;
            return Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                for (var i = 0; i < _spots.length; i++)
                  Positioned(
                    left: _spots[i].$1 * w - _spots[i].$3 * w / 2,
                    top: _spots[i].$2 * h - _spots[i].$3 * w / 2,
                    width: _spots[i].$3 * w,
                    height: _spots[i].$3 * w,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            colors[i % colors.length],
                            colors[i % colors.length].withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// 吸顶栏（页头、吸顶搜索区）的底：实色皮肤铺 `bgTop`；玻璃皮肤铺半透明 `bgTop`
/// 再模糊背后内容，光斑能透出来又不影响读字。[opacity] 0～1，用于随滚动渐显。
Widget glassBarBackground(
  AppSkin skin, {
  required Widget child,
  double opacity = 1,
}) {
  if (skin.surfaceMaterial == SkinSurfaceMaterial.solid || opacity <= 0) {
    return ColoredBox(
      color: skin.bgTop.withValues(alpha: opacity.clamp(0.0, 1.0)),
      child: child,
    );
  }
  return ClipRect(
    child: BackdropFilter(
      filter: ImageFilter.blur(
        sigmaX: skin.blurSigma * opacity,
        sigmaY: skin.blurSigma * opacity,
      ),
      child: ColoredBox(
        color: skin.bgTop.withValues(alpha: 0.82 * opacity.clamp(0.0, 1.0)),
        child: child,
      ),
    ),
  );
}

// ── 玻璃药丸（带子内容） ───────────────────────────────────────────────

class GlassPill extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  const GlassPill({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return ClipRRect(
      borderRadius: BorderRadius.circular(kPillRadius),
      child: glassSurfaceBlur(
        skin,
        Material(
          color: skin.surfacePill,
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              padding: padding ?? const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(kPillRadius),
                border: Border.all(color: skin.surfaceBorder, width: 0.5),
              ),
              alignment: Alignment.center,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

// ── 玻璃图标药丸（圆角矩形 pill 内嵌 icon） ────────────────────────────

class GlassIconPill extends StatelessWidget {
  final IconData icon;
  final double iconSize;
  final VoidCallback? onTap;
  const GlassIconPill({
    super.key,
    required this.icon,
    this.iconSize = 17,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassPill(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Icon(icon, size: iconSize, color: context.skin.textSecondary),
    );
  }
}

/// 带读屏标签的图标药丸按钮：看得见的药丸 32 高，外面一圈透明点按区，
/// 整块至少 [kMinTapTarget]×[kMinTapTarget]。一排并列时不用再留间距。
class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final double iconSize;

  /// 药丸外的透明点按区：上下 4、左右 3
  static const hitPadding = EdgeInsets.symmetric(horizontal: 3, vertical: 4);

  const GlassIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconSize = 17,
  });

  @override
  Widget build(BuildContext context) {
    return GlassTapTarget(
      label: label,
      onTap: onTap,
      child: Padding(
        padding: hitPadding,
        child: GlassIconPill(icon: icon, iconSize: iconSize, onTap: onTap),
      ),
    );
  }
}

// ── 玻璃卡片 ───────────────────────────────────────────────────────────

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry? padding;
  const GlassCard({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.symmetric(horizontal: kHPadding),
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final radius = BorderRadius.circular(kCardRadius);
    final glass = skin.surfaceMaterial == SkinSurfaceMaterial.glass;
    return Padding(
      padding: margin,
      // 阴影画在裁剪外面，否则会被 ClipRRect 裁掉（纸感皮肤靠它显出卡片）
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: skin.surfaceShadow,
              offset: const Offset(0, 2),
              blurRadius: 6,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: glassSurfaceBlur(
            skin,
            DecoratedBox(
              decoration: BoxDecoration(
                color: skin.surface,
                borderRadius: radius,
                border: Border.all(color: skin.surfaceBorder, width: 0.5),
              ),
              // 玻璃卡片顶部一道从上往下淡出的高光
              position: DecorationPosition.background,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: glass && skin.surfaceHighlight.a > 0
                    ? BoxDecoration(
                        borderRadius: radius,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0, 0.35],
                          colors: [
                            skin.surfaceHighlight,
                            skin.surfaceHighlight.withValues(alpha: 0),
                          ],
                        ),
                      )
                    : const BoxDecoration(),
                child: padding == null
                    ? child
                    : Padding(padding: padding!, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── 大标题 ────────────────────────────────────────────────────────────

class GlassLargeTitle extends StatelessWidget {
  final String label;
  final String? subtitle;

  const GlassLargeTitle({
    super.key,
    required this.label,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
            color: skin.textPrimary,
            fontFamily: skin.titleFontFamily,
            height: 1.0,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: TextStyle(
              fontSize: 12,
              color: skin.textTertiary,
              letterSpacing: 0.04,
              fontFamily: kMonoFamily,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ],
    );
  }
}

/// 页签首页的大标题页头（sliver）：上面一行工具栏（左 [leading]、右 [actions]），
/// 下面是 30 号大标题。往上滚时大标题淡出收起，工具栏吸顶，中间渐显 15 号小标题。
///
/// 高度是固定的逻辑高度（工具栏 44 + 标题区 44，有副标题再加 20），
/// 大标题用 `FittedBox` 缩放兜底，系统字号调大时也不会溢出。
/// 放在 `CustomScrollView.slivers` 的第一个；页面自己处理顶部安全区。
class GlassSliverLargeTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;

  const GlassSliverLargeTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
  });

  static const double toolbarHeight = 44;

  @override
  Widget build(BuildContext context) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _LargeTitleDelegate(
        title: title,
        subtitle: subtitle,
        leading: leading,
        actions: actions,
        skin: context.skin,
      ),
    );
  }
}

class _LargeTitleDelegate extends SliverPersistentHeaderDelegate {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final AppSkin skin;

  _LargeTitleDelegate({
    required this.title,
    required this.subtitle,
    required this.leading,
    required this.actions,
    required this.skin,
  });

  double get _titleExtent => subtitle == null ? 44 : 64;

  @override
  double get minExtent => GlassSliverLargeTitle.toolbarHeight;

  @override
  double get maxExtent => GlassSliverLargeTitle.toolbarHeight + _titleExtent;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    final shrink = shrinkOffset.clamp(0.0, _titleExtent);
    final progress = shrink / _titleExtent;
    final smallTitleOpacity = ((progress - 0.6) / 0.4).clamp(0.0, 1.0);
    // 展开时透明，露出页面背景；收起后铺底色，列表从下面滚过不会透出来
    return glassBarBackground(
      skin,
      opacity: progress,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // 大标题区在工具栏下方单独裁剪：往上收起时滑进裁剪边界消失，
          // 不会叠到工具栏的按钮下面（工具栏底可能是半透明的）
          Positioned(
            left: 0,
            right: 0,
            top: GlassSliverLargeTitle.toolbarHeight,
            bottom: 0,
            child: ClipRect(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: kHPadding + 4,
                    right: kHPadding,
                    top: -shrink,
                    height: _titleExtent,
                    child: Opacity(
                      opacity: (1 - progress * 1.4).clamp(0.0, 1.0),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2, bottom: 10),
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.bottomLeft,
                            child: GlassLargeTitle(
                              label: title,
                              subtitle: subtitle,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: GlassSliverLargeTitle.toolbarHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: kHPadding - 3),
              child: Row(
                children: [
                  if (leading != null) leading!,
                  Expanded(
                    child: Opacity(
                      opacity: smallTitleOpacity,
                      child: ExcludeSemantics(
                        excluding: smallTitleOpacity == 0,
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: skin.textPrimary,
                            fontFamily: skin.titleFontFamily,
                          ),
                        ),
                      ),
                    ),
                  ),
                  ...actions,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _LargeTitleDelegate old) =>
      old.title != title ||
      old.subtitle != subtitle ||
      old.leading != leading ||
      old.actions != actions ||
      old.skin != skin;
}

// ── 二级页页头 ────────────────────────────────────────────────────────

/// 二级页页头：左返回图标、居中 15 号标题、右侧操作插槽。
///
/// 返回和操作都要求至少 [kMinTapTarget] 的点按区；[actions] 里的按钮建议用
/// [GlassIconButton]。返回默认先走 go_router，没有就走 Navigator。
class GlassPageHeader extends StatelessWidget {
  final String title;
  final List<Widget> actions;
  final VoidCallback? onBack;

  /// 不显示返回按钮（极少用：例如流程里不允许后退的页面）
  final bool showBack;

  const GlassPageHeader({
    super.key,
    required this.title,
    this.actions = const [],
    this.onBack,
    this.showBack = true,
  });

  void _defaultBack(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    if (router != null && router.canPop()) {
      router.pop();
    } else {
      Navigator.maybePop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final back = showBack
        ? GlassIconButton(
            icon: Icons.arrow_back_rounded,
            label: AppLocalizations.of(context).vaultA11yBack,
            onTap: onBack ?? () => _defaultBack(context),
          )
        : null;
    // 两侧等宽，标题才能真正居中
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding - 3, 4, kHPadding - 3, 2),
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: back ?? const SizedBox.shrink(),
              ),
            ),
            Flexible(
              flex: 3,
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: skin.textPrimary,
                ),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: Row(mainAxisSize: MainAxisSize.min, children: actions),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 段落标题：UPPERCASE 单语 ──────────────────────────────────────────

class GlassSectionTitle extends StatelessWidget {
  final String label;

  const GlassSectionTitle({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding + 4, 18, kHPadding + 4, 8),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: context.skin.textTertiary,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

// ── 设置/列表通用行 ──────────────────────────────────────────────────
//
// 单语版：传 [label] 即可。如需在主标题下方加副信息（极少数场景），用 [subtitle]。
class GlassRow extends StatelessWidget {
  final IconData? icon;
  final Widget? customLeading;
  final String label;
  final String? subtitle;
  final String? detail;
  final Widget? trailing;
  final bool showChevron;
  final bool isLast;
  final VoidCallback? onTap;

  const GlassRow({
    super.key,
    this.icon,
    this.customLeading,
    required this.label,
    this.subtitle,
    this.detail,
    this.trailing,
    this.showChevron = false,
    this.isLast = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final leading = customLeading ??
        (icon != null
            ? Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: skin.fillSubtle,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(icon, size: 16, color: skin.textPrimary),
              )
            : null);

    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: isLast
              ? null
              : Border(
                  bottom: BorderSide(color: skin.divider, width: 0.5),
                ),
        ),
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            if (leading != null) ...[
              leading,
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      color: skin.textPrimary,
                      letterSpacing: -0.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 12,
                        color: skin.textDisabled,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            if (detail != null) ...[
              const SizedBox(width: 8),
              // 分类名之类的值可能很长，不能把左边的标签挤没或撑出屏幕。要占满右半边
              // 并靠右，否则文字短时后面的箭头和开关跟着左移，各行对不齐
              Expanded(
                child: Text(
                  detail!,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: skin.textTertiary,
                    fontFamily: kMonoFamily,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
            if (showChevron) ...[
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: skin.textDisabled,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── 开关（强调色底 + 滑块） ──────────────────────────────────────────

class GlassSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  const GlassSwitch({super.key, required this.value, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return GestureDetector(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        width: 46,
        height: 28,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: value ? skin.accent : skin.fillStrong,
          borderRadius: BorderRadius.circular(kPillRadius),
        ),
        child: Stack(
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeInOut,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: skin.onAccent,
                  borderRadius: BorderRadius.circular(kPillRadius),
                  boxShadow: [
                    BoxShadow(
                      color: skin.surfaceShadow.withValues(alpha: 0.15),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 图标按钮的点按区 ─────────────────────────────────────────────────

/// 只有图标的按钮：读屏读出 [label]，[child] 整块（含图标四周留白）都能点。
///
/// 点按区大小由 [child] 决定，图标按钮至少给到 [kMinTapTarget]×[kMinTapTarget]，
/// 图标本身的视觉大小不变。
class GlassTapTarget extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Widget child;
  final bool? selected;

  const GlassTapTarget({
    super.key,
    required this.label,
    required this.onTap,
    required this.child,
    this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: child,
      ),
    );
  }
}

/// 图标按钮点按区的最小边长。
const double kMinTapTarget = 40;
