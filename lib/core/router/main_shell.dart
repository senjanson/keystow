import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/glass.dart';

/// 页签药丸和“+”圆按钮的高度，两者对齐。
const double _kNavHeight = 48;

/// 页签选中底板的高度，药丸上下各留 4。
const double _kNavItemHeight = 40;

/// 药丸和“+”之间的间距。
const double _kPlusGap = 10;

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
    const navPillHeight = _kNavHeight;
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
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: kHPadding),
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

/// 药丸和“+”共用的阴影，颜色从皮肤派生。
List<BoxShadow> _navShadows(AppSkin skin) => [
      BoxShadow(
        color: skin.surfaceShadow.withValues(alpha: 0.18),
        blurRadius: 30,
        offset: const Offset(0, 10),
        spreadRadius: -8,
      ),
      BoxShadow(
        color: skin.surfaceShadow,
        blurRadius: 6,
        offset: const Offset(0, 2),
      ),
    ];

/// 底部导航：左边页签药丸，右边单独的“+”圆按钮。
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 屏幕窄时药丸让出空间，页签文字缩小而不是溢出
        Flexible(
          child: _TabPill(
            currentIndex: currentIndex,
            tabs: tabs,
            onTap: onTap,
          ),
        ),
        const SizedBox(width: _kPlusGap),
        _PlusButton(onTap: onPlus, label: plusLabel),
      ],
    );
  }
}

class _TabPill extends StatelessWidget {
  final int currentIndex;
  final List<_TabItem> tabs;
  final ValueChanged<int> onTap;

  const _TabPill({
    required this.currentIndex,
    required this.tabs,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final radius = BorderRadius.circular(kPillRadius);
    // 上下不留内边距：页签点按区占满整条高度（48），选中底板 40 居中
    Widget pill = Container(
      height: _kNavHeight,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      color: skin.navBarFill,
      // 描边画在前景，不占布局空间，页签点按区才能是完整的 48
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: skin.surfaceBorder, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < tabs.length; i++)
            Flexible(
              child: _NavItem(
                tab: tabs[i],
                selected: i == currentIndex,
                onTap: () => onTap(i),
              ),
            ),
        ],
      ),
    );
    if (skin.surfaceMaterial == SkinSurfaceMaterial.glass) {
      pill = BackdropFilter(
        filter:
            ImageFilter.blur(sigmaX: skin.blurSigma, sigmaY: skin.blurSigma),
        child: pill,
      );
    }
    // 阴影画在裁剪外面，否则会被 ClipRRect 裁掉
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: _navShadows(skin),
      ),
      child: ClipRRect(borderRadius: radius, child: pill),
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
    final skin = context.skin;
    final fg = selected ? skin.onAccent : skin.textSecondary;
    return GlassTapTarget(
      label: tab.label,
      selected: selected,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: kMinTapTarget,
          minHeight: _kNavHeight,
        ),
        child: Center(
          widthFactor: 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            height: _kNavItemHeight,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: selected ? skin.accent : skin.accent.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(kPillRadius),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(tab.icon, size: 18, color: fg),
                const SizedBox(width: 4),
                // 文字常显；放不下（大字号、窄屏）时整体缩小，不截断不溢出
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      tab.label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: fg,
                        letterSpacing: -0.1,
                      ),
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

class _PlusButton extends StatelessWidget {
  final VoidCallback onTap;
  final String label;
  const _PlusButton({required this.onTap, required this.label});

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    // 圆 48，和药丸等高，点按区就是整个圆
    return GlassTapTarget(
      label: label,
      onTap: onTap,
      child: Container(
        width: _kNavHeight,
        height: _kNavHeight,
        decoration: BoxDecoration(
          color: skin.accent,
          shape: BoxShape.circle,
          boxShadow: _navShadows(skin),
        ),
        alignment: Alignment.center,
        child: Icon(Icons.add_rounded, size: 24, color: skin.onAccent),
      ),
    );
  }
}
