import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import '../layout/duo_layout.dart';
import '../theme/fit_label.dart';
import '../theme/glass.dart';

/// 页签条和“+”圆按钮的高度，两者对齐。
const double _kNavHeight = 64;

/// 页签条和“+”之间的间距。
const double _kPlusGap = 12;

/// 平板、横屏上导航不跟着拉满
const double _kNavMaxWidth = 402 - kHPadding * 2;

/// Duo 展开竖放时图标和文字并排，放宽一些，“Einstellungen”“Хранилище”才放得下
const double _kNavMaxWidthInline = 480;

List<_TabItem> _buildTabs(AppLocalizations loc) => <_TabItem>[
      _TabItem(label: loc.navVault, icon: Icons.key_rounded, path: '/vault'),
      _TabItem(
        label: loc.navGenerator,
        icon: Icons.auto_awesome_outlined,
        path: '/generator',
      ),
      _TabItem(
        label: loc.navSettings,
        icon: Icons.tune_rounded,
        path: '/settings',
      ),
    ];

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  int _currentIndex(BuildContext context, List<_TabItem> tabs) {
    // Shell 的 matchedLocation 在 push 后不变，uri 才是当前实际路径。
    final location = GoRouterState.of(context).uri.path;
    for (int i = 0; i < tabs.length; i++) {
      if (location.startsWith(tabs[i].path)) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _buildTabs(AppLocalizations.of(context));
    final index = _currentIndex(context, tabs);
    final mq = MediaQuery.of(context);
    final duo = DuoLayout.of(context);
    // 导航竖在状态条里，不占内容的高度
    final rail = duo.hasStrip;
    // 距屏幕底部：有 home indicator 的 iPhone 是 28，其他设备 16 兜底
    final baseNavBottom = math.max(16.0, mq.viewPadding.bottom - 6);
    // 键盘弹起时把 tab bar 收起来。跟着键盘上移的话，它会浮在键盘上方挡住搜索结果，
    // 输入时也容易误触切走页面。
    final keyboardUp = mq.viewInsets.bottom > 0;
    // 给内容留出的下边距：tab bar 高度 + 距底间距 + 一点呼吸
    final navContentPadding = baseNavBottom + _kNavHeight + 8;

    // resizeToAvoidBottomInset: false —— 让嵌套的子 Scaffold（如 vault_list）
    // 自己处理键盘，避免双重 resize 露出 window 后的黑底。
    // 用 Stack + Positioned 做绝对定位，避免 Scaffold.bottomNavigationBar
    // slot 在 ScreenAdapter 缩放下表现异常（曾出现 tab bar 被推到屏幕中间）。
    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: false,
      // 透明占位，只用来让“已复制”这类提示停在导航条上面，不盖住它
      extendBody: true,
      bottomNavigationBar:
          rail ? null : SizedBox(height: baseNavBottom + _kNavHeight),
      body: Stack(
        children: [
          Positioned.fill(
            child: MediaQuery(
              data: mq.copyWith(
                padding: rail
                    ? mq.padding
                    : mq.padding.copyWith(bottom: navContentPadding),
              ),
              child: child,
            ),
          ),
          // 导航条背后从透明渐变到页面底色，列表滚到底下时不和页签文字叠在一起
          if (!keyboardUp && !rail)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: baseNavBottom + _kNavHeight + 36,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0, .62],
                      colors: [
                        context.skin.bg.withValues(alpha: 0),
                        context.skin.bg,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (rail) DuoRail(currentIndex: index),
          if (!rail)
            Positioned(
              left: 0,
              right: 0,
              bottom: baseNavBottom,
              child: IgnorePointer(
                ignoring: keyboardUp,
                child: AnimatedOpacity(
                  opacity: keyboardUp ? 0 : 1,
                  duration: const Duration(milliseconds: 120),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: kHPadding),
                    child: Center(
                      child: _NavBar(
                        currentIndex: index,
                        tabs: tabs,
                        onTap: (i) => context.go(tabs[i].path),
                        onPlus: () => context.push('/vault/edit'),
                        plusLabel:
                            AppLocalizations.of(context).vaultA11yNewItem,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 竖在状态条里的导航：页签在上，“+”在下，避开摄像头和状态栏。
///
/// 要直接放在铺满窗口的 `Stack` 里。没有状态条的形态什么也不显示。
/// 壳外面的页面（例如合上时的详情页）也可以放一条。
class DuoRail extends StatelessWidget {
  final int currentIndex;
  const DuoRail({super.key, required this.currentIndex});

  /// 几乎占满状态条（84 宽），中线和系统状态栏的时间大致对齐。
  /// 再窄的话“Einstellungen”“Хранилище”这类长词只能缩到 10 号字以下。
  static const double width = 76;
  static const double sideGap = 8;

  /// 页签条的内边距
  static const double _inset = 4;

  /// 页签条和选中底色的圆角。不用整条胶囊：两头是半圆的话，选中底色也只能是圆的，
  /// “Einstellungen”这类长词的字脚会伸出底色
  static const double _radius = 28;
  static const double _itemRadius = _radius - _inset;
  static const double _itemHeight = 62;

  @override
  Widget build(BuildContext context) {
    final duo = DuoLayout.of(context);
    if (!duo.hasStrip) return const SizedBox.shrink();
    final skin = context.skin;
    final loc = AppLocalizations.of(context);
    final tabs = _buildTabs(loc);
    final keyboardUp = MediaQuery.viewInsetsOf(context).bottom > 0;
    final free = duo.stripFree;
    final below = duo.size.height - free.bottom;
    final bottom = below > 0 ? below + 14 : 36.0;
    return Positioned(
      left: duo.stripOnRight ? null : sideGap,
      right: duo.stripOnRight ? sideGap : null,
      top: free.top + 8,
      bottom: bottom,
      width: width,
      child: IgnorePointer(
        ignoring: keyboardUp,
        child: AnimatedOpacity(
          opacity: keyboardUp ? 0 : 1,
          duration: const Duration(milliseconds: 120),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: width,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(_inset),
                    decoration: BoxDecoration(
                      color: skin.navBarFill,
                      borderRadius: BorderRadius.circular(_radius),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < tabs.length; i++) ...[
                          if (i > 0) const SizedBox(height: 2),
                          _NavItem(
                            tab: tabs[i],
                            selected: i == currentIndex,
                            onTap: () => context.go(tabs[i].path),
                            style: _NavItemStyle.rail,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  // 和底部导航的“+”一样大
                  _PlusButton(
                    size: _kNavHeight,
                    label: loc.vaultA11yNewItem,
                    onTap: () => context.push('/vault/edit'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabItem {
  final String label;
  final IconData icon;
  final String path;
  const _TabItem({
    required this.label,
    required this.icon,
    required this.path,
  });
}

/// 底部导航：左边黑色页签条，右边单独的朱红“+”。
class _NavBar extends StatelessWidget {
  final int currentIndex;
  final List<_TabItem> tabs;
  final ValueChanged<int> onTap;
  final VoidCallback onPlus;
  final String plusLabel;

  const _NavBar({
    required this.currentIndex,
    required this.tabs,
    required this.onTap,
    required this.onPlus,
    required this.plusLabel,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final inline = DuoLayout.of(context).isTall;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: inline ? _kNavMaxWidthInline : _kNavMaxWidth,
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: _kNavHeight,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: skin.navBarFill,
                borderRadius: BorderRadius.circular(kPillRadius),
              ),
              child: Row(
                children: [
                  for (var i = 0; i < tabs.length; i++)
                    Expanded(
                      child: _NavItem(
                        tab: tabs[i],
                        selected: i == currentIndex,
                        onTap: () => onTap(i),
                        style: inline
                            ? _NavItemStyle.inline
                            : _NavItemStyle.stacked,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: _kPlusGap),
          _PlusButton(size: _kNavHeight, label: plusLabel, onTap: onPlus),
        ],
      ),
    );
  }
}

class _PlusButton extends StatelessWidget {
  final double size;
  final String label;
  final VoidCallback onTap;
  const _PlusButton({
    required this.size,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return GlassTapTarget(
      label: label,
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: skin.accent, shape: BoxShape.circle),
        child: Icon(Icons.add_rounded, size: 30, color: skin.onAccent),
      ),
    );
  }
}

enum _NavItemStyle {
  /// 底部导航：图标在上、文字在下
  stacked,

  /// 展开竖放的底部导航：图标和文字并排
  inline,

  /// 竖排导航里的一格
  rail,
}

/// 一个页签。各项等宽；长译文先折成两行，再略缩小（最小 10 号字），不截断。
/// 只缩文字，图标保持原大。
class _NavItem extends StatelessWidget {
  final _TabItem tab;
  final bool selected;
  final VoidCallback onTap;
  final _NavItemStyle style;

  const _NavItem({
    required this.tab,
    required this.selected,
    required this.onTap,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final fg = selected ? skin.onNavBarSelected : skin.navBarIdle;
    final rail = style == _NavItemStyle.rail;
    final inline = style == _NavItemStyle.inline;
    final height = rail ? DuoRail._itemHeight : _kNavHeight;
    return GlassTapTarget(
      label: tab.label,
      selected: selected,
      onTap: onTap,
      child: SizedBox(
        height: height,
        child: Center(
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            height: rail ? height : height - 10,
            width: double.infinity,
            // 竖排导航很窄，文字尽量贴边
            padding: EdgeInsets.symmetric(horizontal: rail ? 2 : 6),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected
                  ? skin.navBarSelected
                  : skin.navBarSelected.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(
                rail ? DuoRail._itemRadius : kPillRadius,
              ),
            ),
            child: Flex(
              direction: inline ? Axis.horizontal : Axis.vertical,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(tab.icon, size: 21, color: fg),
                SizedBox(width: inline ? 7 : 0, height: 2),
                Flexible(
                  child: FitLabel(
                    tab.label,
                    // 10 号字，iOS 自带页签栏的字号
                    minScale: inline ? .85 : 10 / 12,
                    style: TextStyle(
                      fontSize: inline ? 14 : 12,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
