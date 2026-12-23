import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/glass.dart';

/// 页签条和“+”圆按钮的高度，两者对齐。
const double _kNavHeight = 64;

/// 页签条和“+”之间的间距。
const double _kPlusGap = 12;

/// 平板、横屏上导航不跟着拉满
const double _kNavMaxWidth = 402 - kHPadding * 2;

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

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
      bottomNavigationBar: SizedBox(height: baseNavBottom + _kNavHeight),
      body: Stack(
        children: [
          Positioned.fill(
            child: MediaQuery(
              data: mq.copyWith(
                padding: mq.padding.copyWith(bottom: navContentPadding),
              ),
              child: child,
            ),
          ),
          // 导航条背后从透明渐变到页面底色，列表滚到底下时不和页签文字叠在一起
          if (!keyboardUp)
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
                      plusLabel: AppLocalizations.of(context).vaultA11yNewItem,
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
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _kNavMaxWidth),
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
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: _kPlusGap),
          GlassTapTarget(
            label: plusLabel,
            onTap: onPlus,
            child: Container(
              width: _kNavHeight,
              height: _kNavHeight,
              decoration: BoxDecoration(
                color: skin.accent,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.add_rounded, size: 30, color: skin.onAccent),
            ),
          ),
        ],
      ),
    );
  }
}

/// 一个页签：图标在上、文字在下。三项等宽，长译文缩小显示而不是截断。
class _NavItem extends StatelessWidget {
  final _TabItem tab;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final fg = selected ? skin.onNavBarSelected : skin.navBarIdle;
    return GlassTapTarget(
      label: tab.label,
      selected: selected,
      onTap: onTap,
      child: SizedBox(
        height: _kNavHeight,
        child: Center(
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            height: _kNavHeight - 10,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: selected
                  ? skin.navBarSelected
                  : skin.navBarSelected.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(kPillRadius),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(tab.icon, size: 21, color: fg),
                  const SizedBox(height: 2),
                  Text(
                    tab.label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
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
