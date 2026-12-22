import 'dart:ui';

import 'package:flutter/material.dart';

import 'glass.dart';

/// Glass-style modal shell.
///
/// Drop-in replacement for [AlertDialog] in this project. Provides the
/// frosted card (background, blur, shadow), a centered header (icon + title +
/// optional subtitle), an optional [body], and an iOS-style action row
/// divided by 0.5px hairlines.
///
/// 颜色都从 `context.skin` 取：底色用不透明的卡片色（玻璃皮肤留一点透明度并模糊
/// 背后内容），深色皮肤下正文也有足够对比度。
class GlassDialog extends StatelessWidget {
  final Widget headerIcon;
  final Color headerIconBg;
  final double headerIconRadius;
  final String title;
  final String? subtitle;
  final Widget? body;

  /// 固定在按钮上方、不随 [body] 滚动的内容。键盘弹起时 body 会被压缩成可滚动
  /// 区域，放在 body 末尾的错误提示就看不到了，这类内容要放在这里。
  final Widget? footer;
  final List<GlassDialogAction> actions;
  final double maxWidth;
  final double radius;

  const GlassDialog({
    super.key,
    required this.headerIcon,
    required this.headerIconBg,
    this.headerIconRadius = 12,
    required this.title,
    this.subtitle,
    this.body,
    this.footer,
    required this.actions,
    this.maxWidth = 320,
    this.radius = 22,
  });

  @override
  Widget build(BuildContext context) {
    // 键盘弹起后留给对话框的高度只剩一半左右，收起头部图标、缩小上下留白，
    // 把地方让给输入框。
    final keyboardUp = MediaQuery.viewInsetsOf(context).bottom > 0;
    final skin = context.skin;
    final glass = skin.surfaceMaterial == SkinSurfaceMaterial.glass;
    final divider = Container(height: 0.5, color: skin.divider);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(
        horizontal: 24,
        vertical: keyboardUp ? 10 : 24,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: BackdropFilter(
            // 实色皮肤不模糊：底色不透明，模糊看不出来还白费性能
            enabled: glass,
            filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
            child: Container(
              decoration: BoxDecoration(
                // 原来是 92% 的近白；surfaceOpaque 是卡片叠在背景上的实际颜色，
                // 深色皮肤下是深底，正文对比度和卡片一致
                color: glass
                    ? skin.surfaceOpaque.withValues(alpha: 0.92)
                    : skin.surfaceOpaque,
                borderRadius: BorderRadius.circular(radius),
                boxShadow: [
                  BoxShadow(
                    color: skin.surfaceShadow.withValues(alpha: 0.22),
                    blurRadius: 50,
                    offset: const Offset(0, 24),
                  ),
                  BoxShadow(
                    color: skin.surfaceShadow.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(color: skin.surfaceBorder, width: 0.5),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: keyboardUp
                        ? const EdgeInsets.fromLTRB(22, 14, 22, 12)
                        : const EdgeInsets.fromLTRB(22, 20, 22, 16),
                    child: Column(
                      children: [
                        if (!keyboardUp) ...[
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: headerIconBg,
                              borderRadius:
                                  BorderRadius.circular(headerIconRadius),
                            ),
                            alignment: Alignment.center,
                            child: headerIcon,
                          ),
                          const SizedBox(height: 10),
                        ],
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                            color: skin.textPrimary,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            subtitle!.toUpperCase(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              color: skin.textTertiary,
                              letterSpacing: 0.6,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (body != null)
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                        child: body!,
                      ),
                    ),
                  if (footer != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                      child: footer!,
                    ),
                  if (actions.isNotEmpty) ...[
                    divider,
                    if (actions.length <= 2)
                      SizedBox(
                        height: 48,
                        child: Row(
                          children: [
                            for (var i = 0; i < actions.length; i++) ...[
                              Expanded(child: actions[i]),
                              if (i != actions.length - 1)
                                Container(width: 0.5, color: skin.divider),
                            ],
                          ],
                        ),
                      )
                    else
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < actions.length; i++) ...[
                            SizedBox(height: 48, child: actions[i]),
                            if (i != actions.length - 1) divider,
                          ],
                        ],
                      ),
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

/// Header-icon recipe used by [showGlassConfirm].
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
      danger ? skin.danger.withValues(alpha: 0.1) : skin.fillSubtle;

  /// 图标颜色
  Color colorOf(AppSkin skin) => danger ? skin.danger : skin.textPrimary;

  /// 按当前皮肤画好的图标
  Widget iconOf(AppSkin skin) => Icon(icon, size: size, color: colorOf(skin));

  static const warn = GlassDialogIcon(
    icon: Icons.error_outline_rounded,
    danger: true,
    radius: 100,
    size: 22,
  );
  static const info = GlassDialogIcon(
    icon: Icons.info_outline_rounded,
    radius: 12,
    size: 20,
  );
  static const trash = GlassDialogIcon(
    icon: Icons.delete_outline_rounded,
    danger: true,
    radius: 100,
    size: 22,
  );
  static const lock = GlassDialogIcon(
    icon: Icons.lock_outline_rounded,
    radius: 12,
    size: 20,
  );
  static const cloud = GlassDialogIcon(
    icon: Icons.cloud_outlined,
    radius: 12,
    size: 20,
  );
}

/// Show a glass-style confirm/cancel dialog. Returns `true` if confirmed.
Future<bool> showGlassConfirm({
  required BuildContext context,
  required String title,
  required String content,
  String? subtitle,
  required String cancelLabel,
  required String confirmLabel,
  bool destructive = false,
  GlassDialogIcon? icon,
}) async {
  final spec = icon ?? (destructive ? GlassDialogIcon.warn : GlassDialogIcon.info);
  final skin = context.skin;
  final result = await showDialog<bool>(
    context: context,
    barrierColor: skin.scrim,
    builder: (ctx) => GlassDialog(
      maxWidth: 290,
      radius: 20,
      headerIconBg: spec.bgOf(skin),
      headerIconRadius: spec.radius,
      headerIcon: spec.iconOf(skin),
      title: title,
      subtitle: subtitle,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 14),
        child: Text(
          content,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            height: 1.5,
            color: skin.textSecondary,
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

/// Single action button used inside [GlassDialog].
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
    final disabled = onPressed == null;
    final skin = context.skin;
    final fg = disabled ? skin.textDisabled : (color ?? skin.textPrimary);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: 6),
                ],
                // 两个按钮并排时每个只有一百多宽，英文长文案放不下就折成两行
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.2,
                      fontWeight:
                          emphasized ? FontWeight.w600 : FontWeight.w400,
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
