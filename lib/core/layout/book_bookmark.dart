import 'package:flutter/material.dart';

/// 左页选中行的底色：行首圆角，行尾像书签一样连到分界线，和右页连成一片。
///
/// [color] 为空时只是普通的一行。上下的反圆角画在行外面，外层不能裁剪。
class BookBookmark extends StatelessWidget {
  final Color? color;

  /// 底色离行首多远
  final double inset;
  final double radius;
  final Widget child;

  const BookBookmark({
    super.key,
    required this.color,
    this.inset = 14,
    this.radius = 22,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final color = this.color;
    return CustomPaint(
      painter: color == null
          ? null
          : _BookmarkPainter(
              color,
              inset: inset,
              radius: radius,
              rtl: Directionality.of(context) == TextDirection.rtl,
            ),
      child: child,
    );
  }
}

class _BookmarkPainter extends CustomPainter {
  final Color color;
  final double inset;
  final double radius;
  final bool rtl;

  const _BookmarkPainter(
    this.color, {
    required this.inset,
    required this.radius,
    required this.rtl,
  });

  /// 连到分界线处上下的反圆角，画在行的外面
  static const double _flare = 18;

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final (w, h) = (size.width, size.height);
    canvas.drawPath(
      Path()
        ..moveTo(inset + radius, 0)
        ..lineTo(w - _flare, 0)
        ..quadraticBezierTo(w, 0, w, -_flare)
        // 多画 1，和右页之间不留缝
        ..lineTo(w + 1, -_flare)
        ..lineTo(w + 1, h + _flare)
        ..lineTo(w, h + _flare)
        ..quadraticBezierTo(w, h, w - _flare, h)
        ..lineTo(inset + radius, h)
        ..arcToPoint(
          Offset(inset, h - radius),
          radius: Radius.circular(radius),
        )
        ..lineTo(inset, radius)
        ..arcToPoint(
          Offset(inset + radius, 0),
          radius: Radius.circular(radius),
        )
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_BookmarkPainter old) =>
      old.color != color ||
      old.inset != inset ||
      old.radius != radius ||
      old.rtl != rtl;
}
