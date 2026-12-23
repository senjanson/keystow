import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'key_palette.dart';
import 'key_shape.dart';

export 'key_palette.dart';
export 'key_shape.dart';

/// 一把钥匙在画面里的摆法：柄心位置、旋转角度（度）、缩放。
class KeyPose {
  final double x;
  final double y;
  final double angle;
  final double scale;
  const KeyPose(this.x, this.y, this.angle, this.scale);
}

/// 纸片一样的钥匙：左半亮面、右半暗面、中间一道细高光，外加错开的投影。
class KeyArtPainter extends CustomPainter {
  final KeyShape shape;
  final KeyPalette palette;
  final KeyPose pose;

  /// 投影不透明度，0 不画
  final double shadowOpacity;

  /// 投影错开的距离，在钥匙自己的坐标系里（跟着旋转和缩放）
  final Offset shadowOffset;

  /// 从右往左的语言整幅镜像
  final bool mirrored;

  const KeyArtPainter({
    required this.shape,
    required this.palette,
    required this.pose,
    this.shadowOpacity = .16,
    this.shadowOffset = const Offset(9, 11),
    this.mirrored = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (mirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    canvas
      ..translate(pose.x, pose.y)
      ..rotate(pose.angle * math.pi / 180)
      ..scale(pose.scale);
    final paint = Paint()..isAntiAlias = true;
    if (shadowOpacity > 0) {
      canvas
        ..save()
        ..translate(shadowOffset.dx, shadowOffset.dy)
        ..drawPath(
          shape.body,
          paint..color = Color.fromRGBO(0, 0, 0, shadowOpacity),
        )
        ..restore();
    }
    canvas
      ..drawPath(shape.body, paint..color = palette.key)
      ..drawPath(shape.shade, paint..color = palette.keyShade);
    // 高光只有 1.4 宽，太小的钥匙上看不出来，省掉一次裁剪
    if (pose.scale > .3) {
      canvas
        ..save()
        ..clipPath(shape.body)
        ..drawRect(
          const Rect.fromLTRB(-1.4, -90, 0, 260),
          Paint()..color = const Color(0x59FFFFFF),
        )
        ..restore()
        ..drawPath(
          shape.holes,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = palette.keyShade.withValues(alpha: .55),
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(KeyArtPainter old) =>
      old.shape != shape ||
      old.palette != palette ||
      old.pose.x != pose.x ||
      old.pose.y != pose.y ||
      old.pose.angle != pose.angle ||
      old.pose.scale != pose.scale ||
      old.shadowOpacity != shadowOpacity ||
      old.shadowOffset != shadowOffset ||
      old.mirrored != mirrored;
}

/// 画一把钥匙。纯装饰，读屏跳过、不接收点按。
///
/// [pose] 按从左往右的语言给，从右往左时自动镜像。超出尺寸的部分不裁，
/// 需要裁的话由外层的圆角容器裁。
class KeyArt extends StatelessWidget {
  final KeyShape shape;
  final KeyPalette palette;
  final KeyPose pose;
  final Size size;
  final double shadowOpacity;
  final Offset shadowOffset;

  const KeyArt({
    super.key,
    required this.shape,
    required this.palette,
    required this.pose,
    this.size = Size.zero,
    this.shadowOpacity = .16,
    this.shadowOffset = const Offset(9, 11),
  });

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            size: size,
            painter: KeyArtPainter(
              shape: shape,
              palette: palette,
              pose: pose,
              shadowOpacity: shadowOpacity,
              shadowOffset: shadowOffset,
              mirrored: Directionality.of(context) == TextDirection.rtl,
            ),
          ),
        ),
      ),
    );
  }
}

/// 列表行、小面板里的钥匙小方块：底色块里斜放一把钥匙。
class KeyChip extends StatelessWidget {
  final String itemId;
  final KeyPalette palette;
  final double size;

  const KeyChip({
    super.key,
    required this.itemId,
    required this.palette,
    this.size = 46,
  });

  @override
  Widget build(BuildContext context) {
    final k = size / 46;
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.ground,
        borderRadius: BorderRadius.circular(size * .326),
      ),
      child: KeyArt(
        shape: KeyShape.forId(itemId),
        palette: palette,
        pose: KeyPose(16.5 * k, 15 * k, -42, .165 * k),
        size: Size.square(size),
        shadowOpacity: 0,
      ),
    );
  }
}
