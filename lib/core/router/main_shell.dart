import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/glass.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  List<_TabItem> _buildTabs(AppLocalizations loc) => <_TabItem>[
        _TabItem(label: loc.navVault, icon: Icons.lock_outline, path: '/vault'),
        _TabItem(
          label: loc.navGenerator,
          icon: Icons.auto_awesome_outlined,
          path: '/generator',
        ),
        _TabItem(
          label: loc.navHealth,
          icon: Icons.shield_outlined,
          path: '/health',
        ),
        _TabItem(
          label: loc.navSettings,
          icon: Icons.settings_outlined,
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
    // tab bar 距屏幕底部：iPhone 用 viewPadding.bottom-24（紧贴 home indicator
    // 上方约 10px），其他设备 16 兜底。
    final baseNavBottom = math.max(16.0, mq.viewPadding.bottom - 24);
    // 键盘弹起时把 tab bar 收起来。跟着键盘上移的话，它会浮在键盘上方挡住搜索结果，
    // 输入时也容易误触切走页面。
    final keyboardUp = mq.viewInsets.bottom > 0;
    // 给内容留出的下边距：tab bar 高度 + 距底间距 + 一点呼吸
    const navPillHeight = 44.0;
    final navContentPadding = baseNavBottom + navPillHeight + 8;

    // resizeToAvoidBottomInset: false —— 让嵌套的子 Scaffold（如 vault_list）
    // 自己处理键盘，避免双重 resize 露出 window 后的黑底。
    // 用 Stack + Positioned 做绝对定位，避免 Scaffold.bottomNavigationBar
    // slot 在 ScreenAdapter 缩放下表现异常（曾出现 tab bar 被推到屏幕中间）。
    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: false,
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
          Positioned(
            left: 0,
            right: 0,
            bottom: baseNavBottom,
            child: IgnorePointer(
              ignoring: keyboardUp,
              child: AnimatedOpacity(
                opacity: keyboardUp ? 0 : 1,
                duration: const Duration(milliseconds: 120),
                child: Center(
                  child: _FloatingNavBar(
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

class _FloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final List<_TabItem> tabs;
  final ValueChanged<int> onTap;
  final VoidCallback onPlus;
  final String plusLabel;

  const _FloatingNavBar({
    required this.currentIndex,
    required this.tabs,
    required this.onTap,
    required this.onPlus,
    required this.plusLabel,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(kPillRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          // 上下不留内边距：按钮的点按区占满整条高度（44），视觉和原来的 4 边距一样
          padding: const EdgeInsets.fromLTRB(4, 0, 2, 0),
          decoration: BoxDecoration(
            color: const Color(0xC7FFFFFF), // ≈ rgba(255,255,255,0.78)
            borderRadius: BorderRadius.circular(kPillRadius),
            border: Border.all(color: GlassColors.ink06, width: 0.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x2E000000),
                blurRadius: 30,
                offset: Offset(0, 10),
                spreadRadius: -8,
              ),
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < tabs.length; i++)
                _NavItem(
                  tab: tabs[i],
                  selected: i == currentIndex,
                  onTap: () => onTap(i),
                ),
              _PlusButton(onTap: onPlus, label: plusLabel),
            ],
          ),
        ),
      ),
    );
  }
}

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
    return GlassTapTarget(
      label: tab.label,
      selected: selected,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Center(
          widthFactor: 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: EdgeInsets.symmetric(
              horizontal: selected ? 14 : 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: selected ? GlassColors.ink : Colors.transparent,
              borderRadius: BorderRadius.circular(kPillRadius),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  tab.icon,
                  size: 18,
                  color: selected ? Colors.white : GlassColors.ink50,
                ),
                if (selected) ...[
                  const SizedBox(width: 5),
                  Text(
                    tab.label,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                      letterSpacing: -0.1,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlusButton extends StatelessWidget {
  final VoidCallback onTap;
  final String label;
  const _PlusButton({required this.onTap, required this.label});

  @override
  Widget build(BuildContext context) {
    // 圆 36，点按区 40×44：左右各 2 的留白顶替原来按钮前的间隔和导航栏右内边距
    return GlassTapTarget(
      label: label,
      onTap: onTap,
      child: SizedBox(
        width: 40,
        height: 44,
        child: Center(
          child: Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: GlassColors.ink,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.add_rounded, size: 20, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
