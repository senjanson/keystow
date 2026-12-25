import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/layout/book_tile.dart';
import '../../../../core/layout/duo_layout.dart';
import '../../../../core/theme/glass.dart';
import '../../../../core/theme/keys/key_art.dart';

/// 展开时单独打开的详情（例如从健康报告进来）的左页：一整页色块当封面。
class VaultItemCover extends StatelessWidget {
  final String title;
  final String subtitle;
  final KeyShape shape;
  final KeyPalette palette;
  final Widget leading;
  final List<Widget> actions;

  const VaultItemCover({
    super.key,
    required this.title,
    required this.subtitle,
    required this.shape,
    required this.palette,
    required this.leading,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.viewPaddingOf(context);
    return Padding(
      padding: EdgeInsets.only(left: padding.left, right: padding.right),
      child: LayoutBuilder(
        builder: (context, c) => Stack(
          fit: StackFit.expand,
          children: [
            KeyArt(
              shape: shape,
              palette: palette,
              // 齿朝行尾，行首下面的角落留给标题
              pose: KeyPose(152, 206, -44, fitKeyBow(shape, 1.7)),
              size: c.biggest,
              shadowOpacity: palette.isDark ? .3 : .17,
            ),
            PositionedDirectional(
              top: 26,
              start: 28,
              end: 20,
              child: BookTileBar(leading: leading, actions: actions),
            ),
            PositionedDirectional(
              start: 28,
              end: 20,
              bottom: math.max(28, padding.bottom + 8),
              child: VaultDuoTitle(
                title: title,
                subtitle: subtitle,
                ink: palette.ink,
                size: 60,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 特粗大标题加一行小字。
class VaultDuoTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color ink;
  final double size;
  const VaultDuoTitle({
    super.key,
    required this.title,
    required this.subtitle,
    required this.ink,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: FitTitle(
              title,
              style: context.userTitle(
                size,
                color: ink,
                height: 1.2,
                letterSpacing: -2,
              ),
            ),
          ),
          if (subtitle.isNotEmpty)
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontSize: 17,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: ink,
              ),
            ),
        ],
      ),
    );
  }
}

/// 半开立着时上半屏的色块：钥匙横放，下面标题，行尾放密码。
class VaultItemLaptopTop extends StatelessWidget {
  final String title;
  final String subtitle;
  final KeyShape shape;
  final KeyPalette palette;
  final Widget leading;
  final List<Widget> actions;
  final Widget? secret;

  const VaultItemLaptopTop({
    super.key,
    required this.title,
    required this.subtitle,
    required this.shape,
    required this.palette,
    required this.leading,
    required this.actions,
    required this.secret,
  });

  static const double _keyY = 176;

  @override
  Widget build(BuildContext context) {
    final status = duoStatusInsets(DuoLayout.of(context));
    return LayoutBuilder(
      builder: (context, c) => Stack(
        fit: StackFit.expand,
        children: [
          // 上下翻过来，齿朝下
          Transform.flip(
            flipY: true,
            child: KeyArt(
              shape: shape,
              palette: palette,
              pose: KeyPose(
                170,
                c.maxHeight - _keyY,
                -90,
                fitKeyBow(shape, 1.95),
              ),
              size: c.biggest,
              shadowOpacity: palette.isDark ? .3 : .17,
            ),
          ),
          Positioned(
            top: 24,
            left: status.left,
            right: status.right,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 28, end: 12),
              child: BookTileBar(leading: leading, actions: actions),
            ),
          ),
          Positioned(
            left: 32,
            right: 32,
            bottom: 16,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: VaultDuoTitle(
                    title: title,
                    subtitle: subtitle,
                    ink: palette.ink,
                    size: 60,
                  ),
                ),
                if (secret != null) ...[const SizedBox(width: 16), secret!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
