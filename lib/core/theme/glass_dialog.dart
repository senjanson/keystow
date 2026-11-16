import 'dart:ui';

import 'package:flutter/material.dart';

import 'glass.dart';

/// Glass-style modal shell.
///
/// Drop-in replacement for [AlertDialog] in this project. Provides the
/// frosted card (background, blur, shadow), a centered header (icon + title +
/// optional subtitle), an optional [body], and an iOS-style action row
/// divided by 0.5px hairlines.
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
            filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xEBFCFCFD),
                borderRadius: BorderRadius.circular(radius),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x38000000),
                    blurRadius: 50,
                    offset: Offset(0, 24),
                  ),
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: const Color(0xE6FFFFFF),
                  width: 0.5,
                ),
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
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                            color: GlassColors.ink,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            subtitle!.toUpperCase(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11,
                              color: GlassColors.ink45,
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
                    Container(
                      height: 0.5,
                      color: GlassColors.ink08,
                    ),
                    if (actions.length <= 2)
                      SizedBox(
                        height: 48,
                        child: Row(
                          children: [
                            for (var i = 0; i < actions.length; i++) ...[
                              Expanded(child: actions[i]),
                              if (i != actions.length - 1)
                                Container(
                                  width: 0.5,
                                  color: GlassColors.ink08,
                                ),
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
                            if (i != actions.length - 1)
                              Container(
                                height: 0.5,
                                color: GlassColors.ink08,
                              ),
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
class GlassDialogIcon {
  final IconData icon;
  final Color bg;
  final Color color;
  final double radius;
  final double size;
  const GlassDialogIcon({
    required this.icon,
    required this.bg,
    required this.color,
    required this.radius,
    required this.size,
  });

  static const warn = GlassDialogIcon(
    icon: Icons.error_outline_rounded,
    bg: Color(0x1ADC5A3C),
    color: GlassColors.warn,
    radius: 100,
    size: 22,
  );
  static const info = GlassDialogIcon(
    icon: Icons.info_outline_rounded,
    bg: GlassColors.ink05,
    color: GlassColors.ink,
    radius: 12,
    size: 20,
  );
  static const trash = GlassDialogIcon(
    icon: Icons.delete_outline_rounded,
    bg: Color(0x1ADC5A3C),
    color: GlassColors.warn,
    radius: 100,
    size: 22,
  );
  static const lock = GlassDialogIcon(
    icon: Icons.lock_outline_rounded,
    bg: GlassColors.ink05,
    color: GlassColors.ink,
    radius: 12,
    size: 20,
  );
  static const cloud = GlassDialogIcon(
    icon: Icons.cloud_outlined,
    bg: GlassColors.ink05,
    color: GlassColors.ink,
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
  final result = await showDialog<bool>(
    context: context,
    barrierColor: const Color(0x52141416),
    builder: (ctx) => GlassDialog(
      maxWidth: 290,
      radius: 20,
      headerIconBg: spec.bg,
      headerIconRadius: spec.radius,
      headerIcon: Icon(spec.icon, size: spec.size, color: spec.color),
      title: title,
      subtitle: subtitle,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 14),
        child: Text(
          content,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            height: 1.5,
            color: GlassColors.ink55,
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
          color: destructive ? GlassColors.warn : null,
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
    final fg = disabled
        ? GlassColors.ink30
        : (color ?? GlassColors.ink);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight:
                      emphasized ? FontWeight.w600 : FontWeight.w400,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
