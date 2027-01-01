import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/layout/duo_cover.dart';
import '../../../../core/layout/duo_layout.dart';
import '../../../../core/locale/user_error.dart';
import '../../../../core/theme/fit_label.dart';
import '../../../../core/theme/glass.dart';
import '../../../../core/theme/glass_dialog.dart';
import '../../../../core/theme/keys/key_art.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../settings/presentation/settings_duo.dart' show DuoCentered;
import '../../../vault/data/app_settings_launcher.dart';
import '../../domain/sync_models.dart';

/// 手机上“设备与同步”几个页面共用的件。

/// 每种设备也是一把钥匙，颜色和形状固定。
class DeviceLook {
  final KeyPalette palette;

  /// 深色界面里的底色，压暗一档不刺眼
  final Color darkGround;
  final KeyBow bow;
  final String seed;
  final IconData icon;

  const DeviceLook._(
    this.palette,
    this.darkGround,
    this.bow,
    this.seed,
    this.icon,
  );

  static const _mac = DeviceLook._(
    KeyPalette.violet,
    Color(0xFFB9A2EE),
    KeyBow.ring,
    'MacBook Proring',
    Icons.laptop_rounded,
  );
  static const _iphone = DeviceLook._(
    KeyPalette.mint,
    Color(0xFF9AD8AC),
    KeyBow.quad,
    'iPhone 15quad',
    Icons.smartphone_rounded,
  );
  static const _android = DeviceLook._(
    KeyPalette.peach,
    Color(0xFFF0BF8D),
    KeyBow.drop,
    'android',
    Icons.smartphone_rounded,
  );
  static const _windows = DeviceLook._(
    KeyPalette.blue,
    Color(0xFF9DBFF2),
    KeyBow.square,
    '办公室 PCsquare',
    Icons.laptop_rounded,
  );
  static const _linux = DeviceLook._(
    KeyPalette.pink,
    Color(0xFFF2AAC1),
    KeyBow.hex,
    'linux',
    Icons.laptop_rounded,
  );
  static const clipboard = DeviceLook._(
    KeyPalette.yellow,
    Color(0xFFE3B530),
    KeyBow.arch,
    '剪贴板arch',
    Icons.content_copy_rounded,
  );

  /// 添加设备、配对时还不知道对方是什么
  static const add = DeviceLook._(
    KeyPalette.coral,
    Color(0xFFF2A799),
    KeyBow.clover,
    '添加设备clover',
    Icons.add_rounded,
  );

  static DeviceLook of(DevicePlatform platform) => switch (platform) {
        DevicePlatform.macos => _mac,
        DevicePlatform.ios => _iphone,
        DevicePlatform.android => _android,
        DevicePlatform.windows => _windows,
        DevicePlatform.linux => _linux,
      };

  Color groundOf(AppSkin skin) => skin.isDark ? darkGround : palette.ground;

  KeyShape get shape => _shapes[seed] ??= KeyShape.build(bow, seed);
  static final _shapes = <String, KeyShape>{};
}

/// 列表行开头的设备色块。
class DeviceChip extends StatelessWidget {
  final DeviceLook look;
  final double size;
  const DeviceChip(this.look, {super.key, this.size = 46});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: look.groundOf(context.skin),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0x0F000000)),
        ),
        child: Icon(look.icon, size: size * .52, color: look.palette.ink),
      );
}

/// 返回上一页；直接从桌面图标进来、没有上一页时回首页。
void syncBack(BuildContext context) {
  final navigator = Navigator.of(context);
  if (navigator.canPop()) {
    navigator.maybePop();
  } else {
    GoRouter.maybeOf(context)?.go('/vault');
  }
}

/// 提示一句。连着点时换掉上一条，不排队。
void showSyncSnack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

/// 调用同步服务，出错时给通用提示。返回有没有成功。
Future<bool> guardSync(
  BuildContext context,
  String where,
  Future<void> Function() run,
) async {
  final loc = AppLocalizations.of(context);
  try {
    await run();
    return true;
  } catch (e, st) {
    final message = userErrorMessage(loc, e, st, where);
    if (context.mounted) showSyncSnack(context, message);
    return false;
  }
}

/// 输入弹窗提交时出错，换成通用提示显示在弹窗里。
Future<String?> promptError(
  AppLocalizations loc,
  String where,
  Future<String?> Function() run,
) async {
  try {
    return await run();
  } catch (e, st) {
    return userErrorMessage(loc, e, st, where);
  }
}

/// 关掉 [context] 所在的页面，连同盖在上面的弹窗。
void closeRoute(BuildContext context) {
  final route = ModalRoute.of(context);
  if (route == null || !route.isActive) return;
  Navigator.of(context)
    ..popUntil((r) => r == route)
    ..pop();
}

/// 从备份恢复后，用户选了其他设备要不要跟着改：[push] 是跟着改，否则只恢复这台。再
/// 确认一次才做。返回做成了没有。
Future<bool> resumeAfterRestore(
  BuildContext context,
  SyncService service, {
  required bool push,
}) async {
  final loc = AppLocalizations.of(context);
  final yes = await showGlassConfirm(
    context: context,
    title: push ? loc.syncPausedPush : loc.syncPausedOnlyHere,
    content: push ? loc.syncPausedPushBody : loc.syncPausedOnlyHereBody,
    cancelLabel: loc.commonCancel,
    confirmLabel:
        push ? loc.syncPausedPushConfirm : loc.syncPausedOnlyHereConfirm,
    destructive: true,
  );
  if (!yes || !context.mounted) return false;
  return guardSync(
    context,
    'resume after restore',
    () => service.resumeAfterRestore(pushToOthers: push),
  );
}

/// 打开系统设置里本 App 的页面，打不开时说一声。
Future<void> openSyncSettings(BuildContext context) async {
  final opened = await AppSettingsLauncher.open();
  if (opened || !context.mounted) return;
  showSyncSnack(context, AppLocalizations.of(context).syncOpenSettingsFailed);
}

/// 二级页外壳。平时是一行页头、滚动内容、固定在底部的按钮；Duo 展开时左页是封面，
/// 右页是内容和按钮。几种排法用同一个列表，折叠时滚动位置还在。
class SyncPage extends StatefulWidget {
  final String title;
  final DeviceLook look;

  /// 封面标题下面的一句话
  final String? coverSubtitle;
  final ({IconData icon, String label, VoidCallback onTap})? action;
  final VoidCallback? onBack;

  /// 正在合并时不让离开
  final bool showBack;
  final List<Widget> children;

  /// 固定在底部的按钮，上下排
  final List<Widget> footer;

  const SyncPage({
    super.key,
    required this.title,
    required this.look,
    this.coverSubtitle,
    this.action,
    this.onBack,
    this.showBack = true,
    required this.children,
    this.footer = const [],
  });

  @override
  State<SyncPage> createState() => _SyncPageState();
}

class _SyncPageState extends State<SyncPage> {
  final _list = GlobalKey();

  Widget? _action({Color? onColor}) => widget.action == null
      ? null
      : GlassIconButton(
          icon: widget.action!.icon,
          label: widget.action!.label,
          onTap: widget.action!.onTap,
          onColor: onColor,
        );

  @override
  Widget build(BuildContext context) {
    final duo = DuoLayout.of(context);
    final onBack =
        widget.showBack ? widget.onBack ?? () => syncBack(context) : null;
    // 太矮，按钮固定在底部的话内容只剩一条缝，跟着内容滚
    final footerScrolls = duo.form == DuoForm.closedWide ||
        MediaQuery.textScalerOf(context).scale(10) > 16;

    // 右页的安全区和整窗的不一样，要在那一页里面取
    final content = Builder(
      builder: (context) {
        final bottom = math.max(MediaQuery.paddingOf(context).bottom + 6, 24.0);
        final footer = widget.footer.isEmpty
            ? null
            : Padding(
                padding: EdgeInsets.fromLTRB(kHPadding, 8, kHPadding, bottom),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, b) in widget.footer.indexed) ...[
                      if (i > 0) const SizedBox(height: 6),
                      Semantics(container: true, child: b),
                    ],
                  ],
                ),
              );
        return SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  key: _list,
                  padding: EdgeInsets.only(
                    top: duo.isBook ? 24 : 0,
                    bottom: footer == null ? bottom : 16,
                  ),
                  children: [
                    if (!duo.isBook)
                      _SyncHeader(
                        title: widget.title,
                        onBack: onBack,
                        action: _action(),
                      ),
                    for (final child in widget.children)
                      Semantics(
                        container: true,
                        explicitChildNodes: true,
                        child: child,
                      ),
                    if (footerScrolls && footer != null) ...[
                      const SizedBox(height: 12),
                      footer,
                    ],
                  ],
                ),
              ),
              if (!footerScrolls && footer != null) footer,
            ],
          ),
        );
      },
    );
    if (!duo.isBook) {
      return Scaffold(
        body: GlassBackground(
          child: duo.isDuo ? DuoCentered(child: content) : content,
        ),
      );
    }
    final ink = widget.look.palette.ink;
    return Scaffold(
      body: DuoCoverSpread(
        ground: widget.look.groundOf(context.skin),
        cover: DuoCover(
          ink: ink,
          title: widget.title,
          titleSize: 46,
          subtitle: widget.coverSubtitle,
          onBack: onBack,
          actions: [if (_action(onColor: ink) case final a?) a],
          art: DuoCoverArt.single(
            shape: widget.look.shape,
            palette: widget.look.palette,
          ),
        ),
        content: content,
      ),
    );
  }
}

/// 一行页头：返回、标题、右侧按钮。
class _SyncHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final Widget? action;
  const _SyncHeader({required this.title, required this.onBack, this.action});

  @override
  Widget build(BuildContext context) => Semantics(
        container: true,
        explicitChildNodes: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(kHPadding, 0, kHPadding, 16),
          child: Row(
            children: [
              if (onBack != null) ...[
                GlassIconButton(
                  icon: Icons.arrow_back_rounded,
                  label: AppLocalizations.of(context).vaultA11yBack,
                  onTap: onBack,
                ),
                const SizedBox(width: 12),
              ],
              // 没有返回按钮时页头也一样高，换步骤时内容不跳
              const SizedBox(height: kMinTapTarget),
              Expanded(
                child: Semantics(
                  header: true,
                  child: FitTitle(
                    title,
                    maxLines: 3,
                    style: context.appTitle(
                      26,
                      color: context.skin.textPrimary,
                    ),
                  ),
                ),
              ),
              if (action != null) ...[const SizedBox(width: 8), action!],
            ],
          ),
        ),
      );
}

/// 色块里的一把钥匙，画在行尾：[canvas] 是界面稿里色块的大小，[pose] 按它给。
class TileKey extends StatelessWidget {
  final DeviceLook look;
  final KeyPose pose;
  final Size canvas;
  final KeyPalette? palette;
  final double shadowOpacity;

  const TileKey({
    super.key,
    required this.look,
    required this.pose,
    required this.canvas,
    this.palette,
    this.shadowOpacity = .16,
  });

  @override
  Widget build(BuildContext context) => PositionedDirectional(
        end: 0,
        top: 0,
        child: KeyArt(
          shape: look.shape,
          palette: palette ?? look.palette,
          pose: pose,
          size: canvas,
          shadowOpacity: shadowOpacity,
        ),
      );
}

/// 圆角色块，里面的钥匙按圆角裁掉。
class SyncTile extends StatelessWidget {
  final Color color;
  final double minHeight;
  final VoidCallback? onTap;
  final List<Widget> art;
  final Widget? child;

  const SyncTile({
    super.key,
    required this.color,
    required this.minHeight,
    this.onTap,
    this.art = const [],
    this.child,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: kHPadding),
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(26),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: minHeight,
                minWidth: double.infinity,
              ),
              child: Stack(
                children: [...art, child ?? SizedBox(height: minHeight)],
              ),
            ),
          ),
        ),
      );
}

/// 流程页、说明页顶上的插画。Duo 展开时左页已经有封面，横放时太矮，都不画。
class SyncArt extends StatelessWidget {
  final Color color;
  final List<Widget> art;
  const SyncArt({super.key, required this.color, required this.art});

  @override
  Widget build(BuildContext context) {
    final duo = DuoLayout.of(context);
    if (duo.isBook || duo.form == DuoForm.closedWide) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: SyncTile(color: color, minHeight: 176, art: art),
    );
  }
}

/// 一行：色块（或别的开头）、标题、说明、行尾。文字放不下就折行。
class SyncRow extends StatelessWidget {
  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final double titleSize;
  final int? maxTitleLines;
  final double minHeight;
  final double inset;
  final bool divider;
  final VoidCallback? onTap;

  const SyncRow({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.titleSize = 17,
    this.maxTitleLines,
    this.minHeight = 68,
    this.inset = kHPadding,
    this.divider = false,
    this.onTap,
  });

  /// 点了进下一页的行尾箭头
  static Widget chevron(BuildContext context) => Icon(
        Icons.chevron_right_rounded,
        size: 22,
        color: context.skin.textTertiary,
      );

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Semantics(
      container: true,
      button: onTap == null ? null : true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: inset),
            constraints: BoxConstraints(minHeight: minHeight),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: divider
                ? BoxDecoration(
                    border: Border(top: BorderSide(color: skin.divider)),
                  )
                : null,
            child: Row(
              children: [
                leading,
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: maxTitleLines,
                        overflow: maxTitleLines == null
                            ? null
                            : TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: titleSize,
                          height: 1.35,
                          fontWeight: FontWeight.w700,
                          color: skin.textPrimary,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.35,
                            fontWeight: FontWeight.w500,
                            color: skin.textTertiary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 10),
                  ConstrainedBox(
                    // 行尾按钮的译文再长也给文字留出地方
                    constraints: const BoxConstraints(maxWidth: 130),
                    child: trailing!,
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

/// 说明步骤前面的圆圈数字。
class StepNumber extends StatelessWidget {
  final int number;
  const StepNumber(this.number, {super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.skin.fillSubtle,
          shape: BoxShape.circle,
        ),
        child: Text(
          '$number',
          // 圆圈大小固定，数字不跟着系统字号放大
          textScaler: TextScaler.noScaling,
          style: context.userTitle(15, color: context.skin.textPrimary),
        ),
      );
}

/// 正文说明。
class SyncBodyText extends StatelessWidget {
  final String text;
  final double top;
  const SyncBodyText(this.text, {super.key, this.top = 0});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(kHPadding, top, kHPadding, 0),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 14.5,
            height: 1.55,
            fontWeight: FontWeight.w500,
            color: context.skin.textTertiary,
          ),
        ),
      );
}

/// 插画下面的标题和一段说明。[userTitle]：标题里有用户起的设备名。
class SyncHeadline extends StatelessWidget {
  final String title;
  final String? body;
  final bool userTitle;
  const SyncHeadline({
    super.key,
    required this.title,
    this.body,
    this.userTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: kHPadding),
          child: Semantics(
            header: true,
            child: FitTitle(
              title,
              maxLines: 4,
              shrink: 1,
              style: userTitle
                  ? context.userTitle(22, color: skin.textPrimary, height: 1.3)
                  : context.appTitle(22, color: skin.textPrimary, height: 1.3),
            ),
          ),
        ),
        if (body != null) SyncBodyText(body!, top: 2),
      ],
    );
  }
}

/// 黄色提醒：图标、文字，可以整块点，也可以在下面放按钮。
class SyncNotice extends StatelessWidget {
  final IconData icon;
  final String? title;
  final String text;
  final VoidCallback? onTap;
  final List<Widget> actions;

  const SyncNotice({
    super.key,
    required this.icon,
    this.title,
    required this.text,
    this.onTap,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final ink = skin.onNoticeFill;
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding, 0, kHPadding, 12),
      child: Semantics(
        container: true,
        button: onTap == null ? null : true,
        child: Material(
          color: skin.noticeFill,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(icon, size: 22, color: ink),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (title != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 2),
                                child: Text(
                                  title!,
                                  style: context.appTitle(17, color: ink),
                                ),
                              ),
                            Text(
                              text,
                              style: TextStyle(
                                fontSize: 14.5,
                                height: 1.5,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (onTap != null) ...[
                        const SizedBox(width: 6),
                        Icon(Icons.chevron_right_rounded, size: 22, color: ink),
                      ],
                    ],
                  ),
                  for (final (i, a) in actions.indexed) ...[
                    SizedBox(height: i == 0 ? 14 : 8),
                    a,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 色块、行尾上的小按钮。
class SyncSmallButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final Color? fill;
  final Color? foreground;
  final bool busy;

  const SyncSmallButton({
    super.key,
    required this.label,
    this.icon,
    required this.onTap,
    this.fill,
    this.foreground,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final enabled = onTap != null && !busy;
    final fg =
        enabled || busy ? foreground ?? skin.textPrimary : skin.textTertiary;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      child: Material(
        color: enabled || busy ? fill ?? skin.fillSubtle : skin.fillSubtle,
        borderRadius: BorderRadius.circular(15),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kMinTapTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (busy)
                    SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: fg,
                      ),
                    )
                  else if (icon != null)
                    Icon(icon, size: 19, color: fg),
                  if (busy || icon != null) const SizedBox(width: 8),
                  Flexible(
                    child: FitLabel(
                      label,
                      maxLines: 4,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: fg,
                      ),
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

/// 大按钮下面不带底色的次要动作。
class SyncTextButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const SyncTextButton({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => KeyButton(
        label: label,
        onPressed: onTap,
        minHeight: kMinTapTarget,
        fill: Colors.transparent,
        foreground: context.skin.textPrimary,
      );
}
