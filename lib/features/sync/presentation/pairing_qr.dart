import 'package:flutter/material.dart';
import 'package:qr/qr.dart';

/// 配对二维码。深色模式下也是白底黑码：反过来的话，不少扫码组件认不出。
class PairingQr extends StatelessWidget {
  final String data;

  /// 整块白底的边长，留白算在里面
  final double size;

  /// 读屏念什么，例如“配对二维码”
  final String label;

  const PairingQr({
    super.key,
    required this.data,
    required this.size,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: label,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(size),
          painter: _QrPainter(data),
          foregroundPainter: const _QrBorder(),
        ),
      ),
    );
  }
}

const double _radius = 25;

class _QrPainter extends CustomPainter {
  final String data;
  final QrImage image;

  _QrPainter(this.data)
      : image = QrImage(QrCode(payload: QrPayload.fromString(data)));

  /// 四周留白，按标准是 4 格
  static const int _quiet = 4;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        const Radius.circular(_radius),
      ),
      Paint()..color = Colors.white,
    );
    final n = image.moduleCount;
    final cell = size.width / (n + _quiet * 2);
    final dark = Path();
    for (var row = 0; row < n; row++) {
      // 同一行连着的格子画成一条，格子之间不会露出细缝
      for (var col = 0; col < n; col++) {
        if (!image.isDark(row, col)) continue;
        final from = col;
        while (col + 1 < n && image.isDark(row, col + 1)) {
          col++;
        }
        dark.addRect(
          Rect.fromLTRB(
            (_quiet + from) * cell,
            (_quiet + row) * cell,
            (_quiet + col + 1) * cell,
            // 上下两行之间同样多压一点
            (_quiet + row + 1) * cell + .3,
          ),
        );
      }
    }
    canvas.drawPath(dark, Paint()..color = const Color(0xFF17151C));
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.data != data;
}

/// 浅色界面里白底和页面底色几乎一样，靠一圈细线分开
class _QrBorder extends CustomPainter {
  const _QrBorder();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(.5),
          const Radius.circular(_radius - .5),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = const Color(0x1A000000),
      );

  @override
  bool shouldRepaint(_QrBorder old) => false;
}
