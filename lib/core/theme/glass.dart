import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import 'app_skin.dart';
import 'app_text.dart';
import 'screen_adapter.dart';

export 'app_skin.dart';
export 'app_text.dart';
export 'key_controls.dart';

/// “钥匙墙”的公用控件：纯色块、大圆角、特粗标题，不用毛玻璃和渐变。
///
/// 颜色一律从 `context.skin` 取。间距用带方向的写法（`EdgeInsetsDirectional`、
/// `AlignmentDirectional`），文字容器只定最小高度，为长译文和从右往左的语言留余地。

const double kCardRadius = 22.0;
const double kPillRadius = 100.0;

/// 页面左右边距
const double kHPadding = 20.0;

/// 图标按钮点按区的最小边长。
const double kMinTapTarget = 44;

// ── 背景 ──────────────────────────────────────────────────────────────

class GlassBackground extends StatelessWidget {
  final Widget child;
  const GlassBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: context.skin.bg, child: child);
}

// ── 药丸（带子内容） ───────────────────────────────────────────────────

class GlassPill extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;

  /// 默认用浅底；放在彩色色块上时传半透明白
  final Color? color;
  const GlassPill({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color ?? context.skin.surfacePill,
      borderRadius: BorderRadius.circular(kPillRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minWidth: kMinTapTarget,
            minHeight: kMinTapTarget,
          ),
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 18),
          child: Center(widthFactor: 1, heightFactor: 1, child: child),
        ),
      ),
    );
  }
}

/// 圆形图标底，44 见方。
class GlassIconPill extends StatelessWidget {
  final IconData icon;
  final double iconSize;
  final VoidCallback? onTap;
  final Color? color;
  final Color? iconColor;
  const GlassIconPill({
    super.key,
    required this.icon,
    this.iconSize = 21,
    this.onTap,
    this.color,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return GlassPill(
      onTap: onTap,
      padding: EdgeInsets.zero,
      color: color,
      child: Icon(
        icon,
        size: iconSize,
        color: iconColor ?? context.skin.textPrimary,
      ),
    );
  }
}

/// 带读屏标签的圆形图标按钮，44 见方。并排时自己留 8 的间距。
class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final double iconSize;

  /// 放在彩色色块上时传色块的文字色，底色自动用半透明白
  final Color? onColor;

  const GlassIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconSize = 21,
    this.onColor,
  });

  @override
  Widget build(BuildContext context) {
    return GlassTapTarget(
      label: label,
      onTap: onTap,
      child: GlassIconPill(
        icon: icon,
        iconSize: iconSize,
        onTap: onTap,
        iconColor: onColor,
        color: onColor == null ? null : tileButtonFill(onColor!),
      ),
    );
  }
}

/// 彩色色块上按钮的底色：深字的色块垫半透明白，浅字的色块垫更淡的白。
Color tileButtonFill(Color ink) => ink.computeLuminance() > .5
    ? const Color(0x26FFFFFF)
    : const Color(0x99FFFFFF);

// ── 卡片 ───────────────────────────────────────────────────────────────

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  const GlassCard({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.symmetric(horizontal: kHPadding),
    this.padding,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Padding(
      padding: margin,
      child: Material(
        color: color ?? skin.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kCardRadius),
          side: color == null
              ? BorderSide(color: skin.surfaceBorder)
              : BorderSide.none,
        ),
        child:
            padding == null ? child : Padding(padding: padding!, child: child),
      ),
    );
  }
}

// ── 页头 ──────────────────────────────────────────────────────────────

/// 页签首页的大标题页头（sliver）：标题和操作在同一行。
/// 往上滚时标题从 36 号缩到 22 号并吸顶，底下铺页面底色。
///
/// 放在 `CustomScrollView.slivers` 的第一个；页面自己处理顶部安全区。
class GlassSliverLargeTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;

  const GlassSliverLargeTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
  });

  static const double collapsedHeight = 56;
  static const double expandedHeight = 64;

  @override
  Widget build(BuildContext context) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _LargeTitleDelegate(
        title: title,
        subtitle: subtitle,
        actions: actions,
        skin: context.skin,
      ),
    );
  }
}

class _LargeTitleDelegate extends SliverPersistentHeaderDelegate {
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final AppSkin skin;

  _LargeTitleDelegate({
    required this.title,
    required this.subtitle,
    required this.actions,
    required this.skin,
  });

  double get _subtitleExtent => subtitle == null ? 0 : 22;

  @override
  double get minExtent => GlassSliverLargeTitle.collapsedHeight;

  @override
  double get maxExtent =>
      GlassSliverLargeTitle.expandedHeight + _subtitleExtent;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    final range = maxExtent - minExtent;
    final progress = (shrinkOffset / range).clamp(0.0, 1.0);
    return ColoredBox(
      color: skin.bg,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: kHPadding,
          end: kHPadding,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          maxLines: 1,
                          style: context.appTitle(
                            36 - 12 * progress,
                            color: skin.textPrimary,
                            letterSpacing: -.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (subtitle != null && progress < 1)
                    Opacity(
                      opacity: 1 - progress,
                      child: SizedBox(
                        height: _subtitleExtent * (1 - progress),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            subtitle!,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: skin.textTertiary,
                            ),
                          ),
                        ),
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

  @override
  bool shouldRebuild(covariant _LargeTitleDelegate old) =>
      old.title != title ||
      old.subtitle != subtitle ||
      old.actions != actions ||
      old.skin != skin;
}

/// 二级页页头：第一行是圆形返回和右侧操作，第二行是大标题和可选的说明。
///
/// 返回默认先走 go_router，没有就走 Navigator。
class GlassPageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final VoidCallback? onBack;

  /// 不显示返回按钮（极少用：例如流程里不允许后退的页面）
  final bool showBack;

  const GlassPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.onBack,
    this.showBack = true,
  });

  static void back(BuildContext context) {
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
    // 放进列表时返回按钮、标题、说明会并成一个读屏节点，这里分开
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(kHPadding, 4, kHPadding, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (showBack)
                  GlassIconButton(
                    icon: Icons.arrow_back_rounded,
                    label: AppLocalizations.of(context).vaultA11yBack,
                    onTap: onBack ?? () => back(context),
                  ),
                const Spacer(),
                for (final a in actions) ...[const SizedBox(width: 8), a],
              ],
            ),
            const SizedBox(height: 14),
            Semantics(
              header: true,
              child: FitTitle(
                title,
                maxLines: 3,
                style: context.appTitle(
                  34,
                  color: skin.textPrimary,
                  letterSpacing: -.5,
                ),
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                  color: skin.textTertiary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── 段落标题 ──────────────────────────────────────────────────────────

class GlassSectionTitle extends StatelessWidget {
  final String label;

  /// 靠行尾的说明，例如“1 项”
  final String? trailing;

  /// [trailing] 是一句话而不是数量：放不下时在自己那边换行，最多占四成宽，
  /// 不把 [label] 挤断
  final bool wrapTrailing;

  const GlassSectionTitle({
    super.key,
    required this.label,
    this.trailing,
    this.wrapTrailing = false,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final title = Semantics(
      header: true,
      child: Text(
        label,
        style: context.appTitle(19, color: skin.textPrimary),
      ),
    );
    final note = trailing == null
        ? null
        : Text(
            trailing!,
            textAlign: wrapTrailing ? TextAlign.end : null,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: skin.textTertiary,
            ),
          );
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding, 22, kHPadding, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (wrapTrailing) ...[
            Flexible(flex: 3, child: title),
            const SizedBox(width: 12),
            if (note != null) Flexible(flex: 2, child: note),
          ] else ...[
            Expanded(child: title),
            if (note != null) note,
          ],
        ],
      ),
    );
  }
}

// ── 设置/列表通用行 ──────────────────────────────────────────────────

/// 一行设置：图标、标题（可带说明）、当前值、开关或箭头，行间一条细线。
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
        (icon == null ? null : Icon(icon, size: 21, color: skin.textPrimary));

    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: isLast
            ? null
            : BoxDecoration(
                border: Border(bottom: BorderSide(color: skin.divider)),
              ),
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            if (leading != null) ...[leading, const SizedBox(width: 14)],
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                      color: skin.textPrimary,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                        color: skin.textTertiary,
                      ),
                    ),
                ],
              ),
            ),
            if (detail != null) ...[
              const SizedBox(width: 8),
              // 值可能很长，不能把左边的标签挤没；占满剩下的宽度并靠行尾，
              // 否则文字短时后面的箭头跟着移动，各行对不齐
              Expanded(
                flex: 2,
                child: Text(
                  detail!,
                  textAlign: TextAlign.end,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: skin.textTertiary,
                  ),
                ),
              ),
            ],
            if (trailing != null) ...[const SizedBox(width: 10), trailing!],
            if (showChevron) ...[
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: skin.textTertiary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── 开关 ──────────────────────────────────────────────────────────────

class GlassSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  const GlassSwitch({super.key, required this.value, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final toggle = GestureDetector(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        width: 52,
        height: 32,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? skin.accent : skin.fillStrong,
          borderRadius: BorderRadius.circular(kPillRadius),
        ),
        child: Stack(
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeInOut,
              alignment: value
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(kPillRadius),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    // iOS 上没写明能用的开关，读屏会念成不可用
    return onChanged == null ? toggle : Semantics(enabled: true, child: toggle);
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
      enabled: onTap != null,
      selected: selected,
      label: label,
      // 下面去掉了子节点的语义，点击动作要在这里补上，读屏才知道能点
      onTap: onTap,
      excludeSemantics: true,
      child: DesktopHover(
        enabled: onTap != null,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: child,
        ),
      ),
    );
  }
}

/// 电脑上鼠标移到能点的东西上：光标变手形，内容变淡一点。手机上原样显示 [child]。
class DesktopHover extends StatefulWidget {
  final bool enabled;
  final Widget child;
  const DesktopHover({super.key, this.enabled = true, required this.child});

  @override
  State<DesktopHover> createState() => _DesktopHoverState();
}

class _DesktopHoverState extends State<DesktopHover> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    if (!ScreenAdapter.isDesktop) return widget.child;
    return MouseRegion(
      cursor: widget.enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Opacity(
        opacity: _hovered && widget.enabled ? .72 : 1,
        child: widget.child,
      ),
    );
  }
}
