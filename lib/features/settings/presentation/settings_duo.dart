import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

import '../../../core/layout/book_bookmark.dart';
import '../../../core/layout/book_tile.dart';
import '../../../core/layout/duo_cover.dart';
import '../../../core/layout/duo_layout.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/keys/key_art.dart';
import '../../../l10n/generated/app_localizations.dart';

/// 设置页在 iPhone Duo 上用的件：左页的分组和书签、右页的色块、二级页的外壳。

/// 设置的分组，顺序就是页面上的顺序。
enum SettingsGroup {
  general(Icons.language_rounded),
  security(Icons.shield_outlined),
  vault(Icons.key_rounded),
  backup(Icons.cloud_outlined),
  data(Icons.swap_vert_rounded),
  about(Icons.info_outline_rounded);

  final IconData icon;
  const SettingsGroup(this.icon);

  String label(AppLocalizations loc) => switch (this) {
        general => loc.settingsSectionGeneral,
        security => loc.settingsSectionSecurity,
        vault => loc.settingsSectionVault,
        backup => loc.desktopSectionBackup,
        data => loc.settingsSectionData,
        about => loc.settingsSectionAbout,
      };
}

/// 一组的颜色和钥匙。
class SettingsGroupLook {
  final KeyPalette palette;

  /// 深色界面里的底色，压暗一档不刺眼
  final Color darkGround;
  final KeyBow bow;
  const SettingsGroupLook._(this.palette, this.darkGround, this.bow);

  static SettingsGroupLook of(SettingsGroup group) => switch (group) {
        SettingsGroup.general => const SettingsGroupLook._(
            KeyPalette.yellow,
            Color(0xFFE3B530),
            KeyBow.flower,
          ),
        SettingsGroup.security => const SettingsGroupLook._(
            KeyPalette.blue,
            Color(0xFF9DBFF2),
            KeyBow.heart,
          ),
        SettingsGroup.vault => const SettingsGroupLook._(
            KeyPalette.violet,
            Color(0xFFB9A2EE),
            KeyBow.ring,
          ),
        SettingsGroup.backup => const SettingsGroupLook._(
            KeyPalette.mint,
            Color(0xFF9AD8AC),
            KeyBow.doubleRing,
          ),
        SettingsGroup.data => const SettingsGroupLook._(
            KeyPalette.peach,
            Color(0xFFF0BF8D),
            KeyBow.quad,
          ),
        SettingsGroup.about => const SettingsGroupLook._(
            KeyPalette.pink,
            Color(0xFFF2AAC1),
            KeyBow.drop,
          ),
      };

  Color groundOf(AppSkin skin) => skin.isDark ? darkGround : palette.ground;

  KeyShape get shape => KeyShape.build(bow, 'settings-${bow.name}');
}

/// 右页的色块铺到状态条下面时，时间和信号的颜色跟着色块上的文字走。
/// 状态条压在左页上时不改。
class DuoTileStatusBar extends StatelessWidget {
  final Color ink;
  final Widget child;
  const DuoTileStatusBar({super.key, required this.ink, required this.child});

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    var style = AppTheme.overlayStyleFor(context.skin);
    if (DuoLayout.of(context).stripOnRight != rtl) {
      final lightInk = ink.computeLuminance() > .5;
      style = style.copyWith(
        statusBarIconBrightness: lightInk ? Brightness.light : Brightness.dark,
        statusBarBrightness: lightInk ? Brightness.dark : Brightness.light,
      );
    }
    return AnnotatedRegion<SystemUiOverlayStyle>(value: style, child: child);
  }
}

/// 展开竖放时内容居中，最宽 600；窄的形态不受影响。
class DuoCentered extends StatelessWidget {
  final Widget child;
  const DuoCentered({super.key, required this.child});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) => Padding(
          padding: EdgeInsets.symmetric(
            horizontal: math.max(0, (c.maxWidth - 600 - kHPadding * 2) / 2),
          ),
          child: child,
        ),
      );
}

/// 一次排好的一列内容，每一项各读各的，不合并成一段。
class SettingsReadingColumn extends StatelessWidget {
  final List<Widget> children;
  const SettingsReadingColumn({super.key, required this.children});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final child in children)
            Semantics(container: true, child: child),
        ],
      );
}

/// 左页：大标题和分组。选中的那组是书签，和右页连成一片。
class SettingsGroupList extends StatelessWidget {
  final String title;

  /// 组、名称、一行说明、要不要用户处理
  final List<(SettingsGroup, String, String, bool)> groups;
  final SettingsGroup current;
  final ValueChanged<SettingsGroup> onSelected;

  const SettingsGroupList({
    super.key,
    required this.title,
    required this.groups,
    required this.current,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final safe = MediaQuery.paddingOf(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final outer = rtl ? safe.right : safe.left;
    final inner = rtl ? safe.left : safe.right;
    final desktop = DuoLayout.of(context).isDesktop;
    return SingleChildScrollView(
      primary: false,
      // 书签要画到分界线上，不能在页边裁掉
      clipBehavior: Clip.none,
      padding: EdgeInsets.only(top: safe.top + 6, bottom: safe.bottom + 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: outer + (desktop ? 16 : 28),
              end: inner + 24,
              bottom: desktop ? 26 : 34,
            ),
            child: Semantics(
              header: true,
              child: FitTitle(
                title,
                style: context.appTitle(
                  desktop ? 32 : 36,
                  color: skin.textPrimary,
                  letterSpacing: -.5,
                ),
              ),
            ),
          ),
          for (final (group, label, summary, warning) in groups) ...[
            _GroupTab(
              group: group,
              label: label,
              summary: summary,
              warning: warning,
              selected: group == current,
              outer: outer,
              inner: inner,
              onTap: () => onSelected(group),
            ),
            if (desktop) const SizedBox(height: 7),
          ],
        ],
      ),
    );
  }
}

class _GroupTab extends StatelessWidget {
  final SettingsGroup group;
  final String label;
  final String summary;
  final bool warning;
  final bool selected;
  final double outer;
  final double inner;
  final VoidCallback onTap;

  const _GroupTab({
    required this.group,
    required this.label,
    required this.summary,
    required this.warning,
    required this.selected,
    required this.outer,
    required this.inner,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final look = SettingsGroupLook.of(group);
    final ink = selected ? look.palette.ink : skin.textPrimary;
    final desktop = DuoLayout.of(context).isDesktop;
    Widget icon = Icon(group.icon, size: desktop ? 23 : 25, color: ink);
    if (desktop) {
      // 图标垫一块这一组的颜色（界面稿 D12）；选中时底色和整行一样，靠描边分开
      icon = Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: look.groundOf(skin),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: look.palette.ink.withValues(alpha: .1)),
        ),
        child: Icon(group.icon, size: 23, color: look.palette.ink),
      );
    }
    return GlassTapTarget(
      label: '$label\n$summary',
      selected: selected,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: outer + (desktop ? 5 : 14)),
        child: BookBookmark(
          color: selected ? look.groundOf(skin) : null,
          inset: 0,
          radius: desktop ? 20 : 24,
          child: Container(
            constraints: BoxConstraints(minHeight: desktop ? 66 : 84),
            padding: desktop
                ? EdgeInsetsDirectional.fromSTEB(11, 8, inner + 18, 8)
                : EdgeInsetsDirectional.fromSTEB(20, 14, inner + 24, 14),
            child: Row(
              children: [
                Badge(
                  isLabelVisible: warning,
                  smallSize: 9,
                  backgroundColor: skin.accent,
                  child: icon,
                ),
                SizedBox(width: desktop ? 13 : 16),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 16.5,
                          height: 1.33,
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        summary,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.35,
                          fontWeight: FontWeight.w500,
                          color: selected ? ink : skin.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (desktop) ...[
                  const SizedBox(width: 10),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: selected ? ink : skin.textTertiary,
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

/// 右页：一把钥匙、特粗组名，下面的卡片里是这一组的设置行。整页一起滚动。
class SettingsGroupPage extends StatelessWidget {
  final String title;

  /// 标题下面一句说明，只有电脑上有
  final String subtitle;
  final SettingsGroupLook look;
  final List<Widget> children;

  const SettingsGroupPage({
    super.key,
    required this.title,
    this.subtitle = '',
    required this.look,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    if (DuoLayout.of(context).isDesktop) {
      return BookTile(
        title: title,
        subtitle: subtitle,
        shape: look.shape,
        palette: look.palette,
        ground: look.groundOf(context.skin),
        userText: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7),
          child: SettingsReadingColumn(children: children),
        ),
      );
    }
    final safe = MediaQuery.paddingOf(context);
    return SingleChildScrollView(
      primary: true,
      padding: EdgeInsets.fromLTRB(safe.left, 0, safe.right, safe.bottom + 16),
      child: Stack(
        children: [
          PositionedDirectional(
            end: 0,
            top: 0,
            child: KeyArt(
              shape: look.shape,
              palette: look.palette,
              pose: const KeyPose(318, 78, 34, 1.05),
              size: const Size(391, 300),
              shadowOpacity: .14,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                constraints: const BoxConstraints(minHeight: 190),
                padding: const EdgeInsetsDirectional.fromSTEB(24, 88, 0, 24),
                alignment: AlignmentDirectional.topStart,
                child: ConstrainedBox(
                  // 长组名换行，不压在钥匙上
                  constraints: const BoxConstraints(maxWidth: 222),
                  child: Semantics(
                    header: true,
                    child: FitTitle(
                      title,
                      maxLines: 3,
                      // 50 号字在 222 宽里，俄语“Безопасность”放大字号后要缩得更多
                      minScale: .4,
                      style: context.appTitle(
                        50,
                        color: look.palette.ink,
                        height: 1.2,
                        letterSpacing: -.5,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Material(
                  color: context.skin.bg,
                  borderRadius: BorderRadius.circular(30),
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: SettingsReadingColumn(children: children),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 设置打开的二级页（外观、导入与导出）。平时是带 [header] 的一列；Duo 展开时左页是
/// 封面，右页是内容。几种排法用的是同一个列表，折叠时滚动位置还在。
class SettingsSubPage extends StatefulWidget {
  final String title;

  /// 封面标题下面的一句概况
  final String? subtitle;

  /// 从哪一组打开的，封面用那一组的颜色和钥匙
  final SettingsGroup group;
  final Widget header;
  final List<Widget> children;

  const SettingsSubPage({
    super.key,
    required this.title,
    this.subtitle,
    required this.group,
    required this.header,
    required this.children,
  });

  @override
  State<SettingsSubPage> createState() => _SettingsSubPageState();
}

class _SettingsSubPageState extends State<SettingsSubPage> {
  final _list = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final duo = DuoLayout.of(context);
    // 右页的安全区和整窗的不一样，要在那一页里面取
    final list = Builder(
      builder: (context) => ListView(
        key: _list,
        padding: EdgeInsets.only(
          top: duo.isBook ? 24 : 0,
          bottom: MediaQuery.paddingOf(context).bottom + 16,
        ),
        children: [
          if (!duo.isBook) widget.header,
          ...widget.children,
        ],
      ),
    );
    final page = SafeArea(
      bottom: false,
      child: duo.isDuo ? DuoCentered(child: list) : list,
    );
    if (!duo.isBook) return page;
    final look = SettingsGroupLook.of(widget.group);
    return DuoCoverSpread(
      ground: look.groundOf(context.skin),
      cover: DuoCover(
        ink: look.palette.ink,
        title: widget.title,
        subtitle: widget.subtitle,
        // 不是 go_router 的路由，直接退本导航器
        onBack: () => Navigator.of(context).maybePop(),
        art: DuoCoverArt.single(shape: look.shape, palette: look.palette),
      ),
      content: page,
    );
  }
}

/// 开源许可页，包一层系统自带的 [LicensePage]。
///
/// Duo 上系统那一页在宽窗口里会自己分成两栏，栏和栏的分界不在折痕上；展开时把它放进
/// 右页，仍是单列。
///
/// 包名和许可正文都是英文，整页固定从左往右排：阿拉伯语下按从右往左排时，双向文字
/// 算法会把“_fe_analyzer_shared”这类下划线开头的包名显示成“fe_analyzer_shared_”。
class SettingsLicensesPage extends StatefulWidget {
  final String version;
  const SettingsLicensesPage({super.key, required this.version});

  @override
  State<SettingsLicensesPage> createState() => _SettingsLicensesPageState();
}

class _SettingsLicensesPageState extends State<SettingsLicensesPage> {
  final _page = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final page = Directionality(
      textDirection: TextDirection.ltr,
      child: LicensePage(key: _page, applicationVersion: widget.version),
    );
    if (!DuoLayout.of(context).isBook) return page;
    final look = SettingsGroupLook.of(SettingsGroup.about);
    return Scaffold(
      body: DuoCoverSpread(
        ground: look.groundOf(context.skin),
        cover: DuoCover(
          ink: look.palette.ink,
          title: AppLocalizations.of(context).settingsLicenses,
          onBack: () => Navigator.of(context).maybePop(),
          art: DuoCoverArt.single(shape: look.shape, palette: look.palette),
        ),
        content: page,
      ),
    );
  }
}
