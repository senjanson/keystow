import 'package:flutter/material.dart';

import 'glass.dart';

/// 弹窗外壳：贴着屏幕底部的大圆角卡片，标题靠行首，按钮是整块的。
///
/// 从上到下：[art] 或头部图标、标题、副标题、[body]（放不下时滚动）、[footer]、按钮。
class GlassDialog extends StatelessWidget {
  final Widget headerIcon;
  final Color headerIconBg;
  final double headerIconRadius;

  /// 头图，例如即将删除的那把钥匙。有它就不显示头部图标。
  final Widget? art;
  final String title;
  final String? subtitle;
  final Widget? body;

  /// 固定在按钮上方、不随 [body] 滚动的内容。键盘弹起时 body 会被压缩成可滚动
  /// 区域，放在 body 末尾的错误提示就看不到了，这类内容要放在这里。
  final Widget? footer;
  final List<GlassDialogAction> actions;

  const GlassDialog({
    super.key,
    required this.headerIcon,
    required this.headerIconBg,
    this.headerIconRadius = 14,
    this.art,
    required this.title,
    this.subtitle,
    this.body,
    this.footer,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    // 键盘弹起后留给弹窗的高度只剩一半左右，收起头部图标，把地方让给输入框
    final keyboardUp = MediaQuery.viewInsetsOf(context).bottom > 0;
    final outer = context.skin;
    // 深色弹窗的底色比页面亮，次要按钮、输入框、图标底也要跟着亮一档才看得出来
    final skin =
        outer.isDark ? outer.copyWith(fillSubtle: _darkDialogFill) : outer;
    const side = 22.0;
    final theme = Theme.of(context);
    final dialog = Dialog(
      alignment: Alignment.bottomCenter,
      backgroundColor: skin.isDark ? skin.surface : skin.bg,
      elevation: 0,
      insetPadding: const EdgeInsets.all(10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(34)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!keyboardUp && art != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: art,
              ),
            Padding(
              padding:
                  EdgeInsets.fromLTRB(side, keyboardUp ? 16 : 22, side, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!keyboardUp && art == null) ...[
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: headerIconBg == outer.fillSubtle
                            ? skin.fillSubtle
                            : headerIconBg,
                        borderRadius: BorderRadius.circular(headerIconRadius),
                      ),
                      alignment: Alignment.center,
                      child: headerIcon,
                    ),
                    const SizedBox(height: 14),
                  ],
                  Semantics(
                    header: true,
                    child: FitTitle(
                      title,
                      maxLines: 3,
                      style: context.appTitle(
                        keyboardUp ? 22 : 26,
                        color: skin.textPrimary,
                      ),
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: skin.textTertiary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (body != null)
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: side),
                  child: body!,
                ),
              ),
            if (footer != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: side),
                child: footer!,
              ),
            if (actions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                child: _DialogActions(actions: actions),
              ),
          ],
        ),
      ),
    );
    if (!outer.isDark) return dialog;
    return Theme(
      data: theme.copyWith(
        extensions: [
          ...theme.extensions.values.where((e) => e is! AppSkin),
          skin,
        ],
      ),
      child: dialog,
    );
  }
}

const _darkDialogFill = Color(0xFF2E2B38);

/// 两个按钮的文字都放得下时并排，否则上下排、主操作在上。
class _DialogActions extends StatelessWidget {
  final List<GlassDialogAction> actions;
  const _DialogActions({required this.actions});

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final style =
          DefaultTextStyle.of(context).style.merge(context.appTitle(17));
      bool fits(GlassDialogAction a) {
        final painter = TextPainter(
          text: TextSpan(text: a.label, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final width = painter.width + 28 + (a.leading == null ? 0 : 31);
        painter.dispose();
        return width <= (c.maxWidth - _gap) / 2;
      }

      if (actions.length == 1) return actions.single;
      if (actions.length == 2 && actions.every(fits)) {
        return Row(
          children: [
            Expanded(child: actions[0]),
            const SizedBox(width: _gap),
            Expanded(child: actions[1]),
          ],
        );
      }
      final stacked = actions.length == 2 ? actions.reversed : actions;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final a in stacked) ...[
            if (a != stacked.first) const SizedBox(height: 8),
            a,
          ],
        ],
      );
    });
  }
}

/// 弹窗头部图标，[showGlassConfirm] 用。
///
/// 只记图标形状和语气（[danger]），颜色按皮肤取：[bgOf] / [colorOf]。
class GlassDialogIcon {
  final IconData icon;

  /// 警示（删除、出错）用 `skin.danger`，其余用主文字色
  final bool danger;
  final double radius;
  final double size;
  const GlassDialogIcon({
    required this.icon,
    this.danger = false,
    required this.radius,
    required this.size,
  });

  /// 图标底板颜色
  Color bgOf(AppSkin skin) =>
      danger ? skin.danger.withValues(alpha: 0.12) : skin.fillSubtle;

  /// 图标颜色
  Color colorOf(AppSkin skin) => danger ? skin.danger : skin.textPrimary;

  /// 按当前皮肤画好的图标
  Widget iconOf(AppSkin skin) => Icon(icon, size: size, color: colorOf(skin));

  static const warn = GlassDialogIcon(
    icon: Icons.error_outline_rounded,
    danger: true,
    radius: 14,
    size: 22,
  );
  static const info = GlassDialogIcon(
    icon: Icons.info_outline_rounded,
    radius: 14,
    size: 20,
  );
  static const trash = GlassDialogIcon(
    icon: Icons.delete_outline_rounded,
    danger: true,
    radius: 14,
    size: 22,
  );
  static const lock = GlassDialogIcon(
    icon: Icons.lock_outline_rounded,
    radius: 14,
    size: 20,
  );
  static const cloud = GlassDialogIcon(
    icon: Icons.cloud_outlined,
    radius: 14,
    size: 20,
  );
}

/// 确认框，点确认返回 `true`。
Future<bool> showGlassConfirm({
  required BuildContext context,
  required String title,
  required String content,
  String? subtitle,
  required String cancelLabel,
  required String confirmLabel,
  bool destructive = false,
  GlassDialogIcon? icon,
  Widget? art,
}) async {
  final spec = icon ?? (destructive ? GlassDialogIcon.warn : GlassDialogIcon.info);
  final skin = context.skin;
  final result = await showDialog<bool>(
    context: context,
    barrierColor: skin.scrim,
    builder: (ctx) => GlassDialog(
      headerIconBg: spec.bgOf(skin),
      headerIconRadius: spec.radius,
      headerIcon: spec.iconOf(skin),
      art: art,
      title: title,
      subtitle: subtitle,
      body: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          content,
          style: TextStyle(
            fontSize: 15,
            height: 1.5,
            fontWeight: FontWeight.w500,
            color: skin.textTertiary,
          ),
        ),
      ),
      actions: [
        GlassDialogAction(
          label: cancelLabel,
          onPressed: () => Navigator.of(ctx).pop(false),
        ),
        GlassDialogAction(
          label: confirmLabel,
          emphasized: true,
          color: destructive ? skin.danger : null,
          onPressed: () => Navigator.of(ctx).pop(true),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// [GlassDialog] 里的按钮。[emphasized] 是主操作；主操作给了 [color]
/// （一般是 `skin.danger`）时用朱红底。
class GlassDialogAction extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool emphasized;
  final Color? color;
  final Widget? leading;

  const GlassDialogAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.emphasized = false,
    this.color,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return KeyButton(
      label: label,
      onPressed: onPressed,
      leading: leading,
      style: !emphasized
          ? KeyButtonStyle.quiet
          : color != null
              ? KeyButtonStyle.accent
              : KeyButtonStyle.strong,
      foreground: emphasized || onPressed == null ? null : color,
    );
  }
}
