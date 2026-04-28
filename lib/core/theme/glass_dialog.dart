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
    required this.actions,
    this.maxWidth = 320,
    this.radius = 22,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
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
                    padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
                    child: Column(
                      children: [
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
                  Container(
                    height: 0.5,
                    color: GlassColors.ink08,
                  ),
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
