import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/keys/key_art.dart';

/// 钥匙墙的排法。高度都是缩放前的。
class KeyWallSpec {
  /// 固定几行；为 null 时按屏幕高度算
  final int? rows;

  /// 固定几列；为 null 时按宽度算
  final int? columns;
  final double rowStep;
  final double keyScale;

  /// 第一行以上多留的高度
  final double topInset;

  /// 最后一行柄心到墙底的距离
  final double bottomInset;

  /// 第一行的柄顶到墙顶
  final double bowTop;

  /// 最后一行的钥匙尖到墙底
  final double tipGap;

  /// 露出不到这么高的行不画
  final double sliver;

  /// 按宽度算列数时，一列大约多宽
  final double columnWidth;

  /// 从墙顶往下排，放不下的在底边切掉；否则从墙底往上排
  final bool fromTop;

  const KeyWallSpec({
    this.rows,
    this.columns,
    required this.rowStep,
    required this.keyScale,
    required this.topInset,
    required this.bottomInset,
    required this.bowTop,
    required this.tipGap,
    required this.sliver,
    this.columnWidth = 95.3,
    this.fromTop = false,
  });

  /// 设计稿的墙高 592 = 3 行 × 166 + 94
  static const phone = KeyWallSpec(
    rowStep: 166,
    keyScale: .655,
    topInset: 94,
    bottomInset: 160,
    bowTop: 65,
    tipGap: 27,
    sliver: 50,
  );

  static const closed = KeyWallSpec(
    rows: 2,
    columns: 4,
    rowStep: 206,
    keyScale: .78,
    topInset: 10,
    bottomInset: 152,
    bowTop: 23,
    tipGap: 4,
    sliver: 62,
  );

  static const laptop = KeyWallSpec(
    rows: 2,
    columns: 6,
    rowStep: 196,
    keyScale: .74,
    topInset: 14,
    bottomInset: 160,
    bowTop: 10,
    tipGap: 20,
    sliver: 62,
  );

  static const tall = KeyWallSpec(
    rows: 3,
    columns: 6,
    rowStep: 186,
    keyScale: .72,
    topInset: 14,
    bottomInset: 146,
    bowTop: 16,
    tipGap: 9,
    sliver: 56,
  );

  static const book = KeyWallSpec(
    rows: 4,
    columns: 4,
    rowStep: 172,
    keyScale: .66,
    topInset: 0,
    bottomInset: 108,
    bowTop: 29,
    tipGap: 0,
    sliver: 0,
    fromTop: true,
  );

  /// 电脑窗口左边的墙（界面稿 D8、D9）。行数多画几行，窗口拉高时铺得满
  static const desktop = KeyWallSpec(
    rows: 7,
    rowStep: 193,
    keyScale: .75,
    topInset: 0,
    bottomInset: 95,
    bowTop: 29,
    tipGap: 0,
    sliver: 0,
    columnWidth: 114,
    fromTop: true,
  );

  static const side = KeyWallSpec(
    rows: 3,
    columns: 3,
    rowStep: 172,
    keyScale: .62,
    topInset: 0,
    bottomInset: 110,
    bowTop: 29,
    tipGap: 0,
    sliver: 0,
    fromTop: true,
  );
}

/// 挂满钥匙的墙。底边固定，地方不够时先缩小到八成，再不够就往上滑出屏幕。
class KeyWall extends StatelessWidget {
  final Brightness brightness;
  final KeyWallSpec spec;
  const KeyWall(
      {super.key, required this.brightness, this.spec = KeyWallSpec.phone});

  /// 面板加底部安全区的常规高度，用来估算墙能露出多高
  static const _panelHeight = 282.0;

  static const _minScale = .8;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final top = MediaQuery.viewPaddingOf(context).top;
    // 行数按整块屏幕算，不随键盘变
    final rows = spec.rows ??
        math.max(
          3,
          ((screenHeight - _panelHeight - top - 29) / spec.rowStep).floor(),
        );
    final fullHeight = rows * spec.rowStep + spec.topInset;
    Widget paint(int visibleRows, double scale) => RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _KeyWallPainter(
              dark: brightness == Brightness.dark,
              spec: spec,
              rows: visibleRows,
              scale: scale,
              mirrored: Directionality.of(context) == TextDirection.rtl,
            ),
          ),
        );
    return ExcludeSemantics(
      child: IgnorePointer(
        child: ClipRect(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (spec.fromTop) {
                // 顶上除了留给柄的一点，还要让开安全区
                final height = fullHeight + math.max(0, top - 20);
                return OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: height,
                  maxHeight: height,
                  child: paint(rows, 1),
                );
              }
              // 最上面一行的柄顶要露在状态栏下面
              final scale =
                  ((constraints.maxHeight - top) / (fullHeight - spec.bowTop))
                      .clamp(_minScale, 1.0);
              // 露出不到三成的行不画，只剩几截钥匙尖像没擦干净
              final visibleRows = (((constraints.maxHeight - top) / scale -
                              spec.tipGap -
                              spec.sliver) /
                          spec.rowStep)
                      .floor() +
                  1;
              return OverflowBox(
                alignment: Alignment.bottomCenter,
                minHeight: fullHeight * scale,
                maxHeight: fullHeight * scale,
                child: paint(visibleRows.clamp(0, rows), scale),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// 钥匙固定不变，和密码库里的内容无关：锁屏谁都能看到。
class _KeyWallPainter extends CustomPainter {
  final bool dark;
  final KeyWallSpec spec;

  /// 从墙底往上画几行
  final int rows;

  /// 钥匙和行距的缩放，列距不变
  final double scale;

  /// 从右往左的语言整幅镜像
  final bool mirrored;

  const _KeyWallPainter({
    required this.dark,
    required this.spec,
    required this.rows,
    required this.scale,
    required this.mirrored,
  });

  static const _holeIndex = 6;

  static const _angles = <double>[
    -3, 2, -1.5, 3, //
    1.5, -2, 0, 2.5,
    -2.5, 1, -1, 2,
  ];

  static const _bows = <KeyBow>[
    KeyBow.ring, KeyBow.clover, KeyBow.heart, KeyBow.hex, //
    KeyBow.flower, KeyBow.arch, KeyBow.ring, KeyBow.square,
    KeyBow.doubleRing, KeyBow.quad, KeyBow.drop, KeyBow.ring,
  ];

  /// 亮面、暗面。锁孔那一格的颜色只在宽屏重复图案时用到
  static const _lightColors = <(Color, Color)>[
    (Color(0xFF2A2448), Color(0xFF130F26)),
    (Color(0xFFFFD9A0), Color(0xFFF0B159)),
    (Color(0xFFFFC1D6), Color(0xFFF48BB0)),
    (Color(0xFF1F4FD8), Color(0xFF12329A)),
    (Color(0xFFFFE45C), Color(0xFFE9BC1F)),
    (Color(0xFFFFFFFF), Color(0xFFE3DCE8)),
    (Color(0xFFBFD8FF), Color(0xFF86AFF0)),
    (Color(0xFF0F6B45), Color(0xFF07472C)),
    (Color(0xFFBFD8FF), Color(0xFF86AFF0)),
    (Color(0xFF2A2448), Color(0xFF130F26)),
    (Color(0xFFFFC1D6), Color(0xFFF48BB0)),
    (Color(0xFFFFD9A0), Color(0xFFF0B159)),
  ];

  static const _darkColors = <(Color, Color)>[
    (Color(0xFFCDB9F5), Color(0xFF9F84DC)),
    (Color(0xFFFF6B57), Color(0xFFD53F31)),
    (Color(0xFFFF8FB6), Color(0xFFDB5A88)),
    (Color(0xFF5C8DFF), Color(0xFF2F60DA)),
    (Color(0xFFFFE45C), Color(0xFFE0B21C)),
    (Color(0xFFFFFFFF), Color(0xFFC9C3D6)),
    (Color(0xFFFFB36B), Color(0xFFE5863A)),
    (Color(0xFF46E383), Color(0xFF1FB55B)),
    (Color(0xFFBFD8FF), Color(0xFF86AFF0)),
    (Color(0xFFFFB36B), Color(0xFFE5863A)),
    (Color(0xFFFF6B57), Color(0xFFD53F31)),
    (Color(0xFF46E383), Color(0xFF1FB55B)),
  ];

  static final _shapes = [
    for (final (i, bow) in _bows.indexed)
      KeyShape.build(bow, 'lock$i', length: 190),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (mirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    // 402 宽正好 4 列、列距 95.3；宽度不同时增减列，把整面墙铺满
    final columns = spec.columns ??
        math.max(1, (size.width / spec.columnWidth - .218).round());
    final step = size.width / (columns + .218);
    // 固定行数时图案从最上面一行开始排，不足四列时从第一列开始
    final fixedRows = spec.rows;
    final firstColumn =
        fixedRows == null || columns > 4 ? ((columns - 4) / 2).floor() : 0;
    final lastPattern = fixedRows == null ? 2 : fixedRows - 1;
    for (var row = 0; row < rows; row++) {
      final fromBottom = rows - 1 - row;
      final y =
          size.height - (spec.bottomInset + fromBottom * spec.rowStep) * scale;
      for (var col = 0; col < columns; col++) {
        final block = ((col - firstColumn) / 4).floor();
        // 每组往下错一行，重复的图案不会并排出现
        final patternRow = (lastPattern - fromBottom + block) % 3;
        final index = patternRow * 4 + (col - firstColumn) % 4;
        final x = step * (.609 + col);
        // 锁孔只在正中那一组出现一次
        if (index == _holeIndex &&
            block == 0 &&
            (fixedRows == null ? fromBottom < 3 : row < 3)) {
          _paintKeyhole(canvas, x, y);
        } else {
          _paintKey(canvas, index, x, y);
        }
      }
    }
  }

  void _paintKeyhole(Canvas canvas, double x, double y) {
    // 深色底上锁孔整体淡一点
    Color tone(int light, int darkValue) =>
        dark ? Color(darkValue).withValues(alpha: .9) : Color(light);
    canvas
      ..drawPath(
        keyholePath(x, y + 16 * scale, 24 * scale),
        Paint()..color = tone(0xFF8E1D0C, 0xFF000000),
      )
      ..drawPath(
        keyholePath(x + 2.5 * scale, y + 19.5 * scale, 22.5 * scale),
        Paint()..color = tone(0xFF1E0A06, 0xFF2B2738),
      );
  }

  void _paintKey(Canvas canvas, int index, double x, double y) {
    final shape = _shapes[index];
    final (light, shade) = (dark ? _darkColors : _lightColors)[index];
    canvas
      ..save()
      ..translate(x, y)
      ..rotate(_angles[index] * math.pi / 180)
      ..scale(spec.keyScale * scale)
      ..drawPath(
        shape.body.shift(const Offset(9, 11)),
        Paint()..color = Color.fromRGBO(0, 0, 0, dark ? .45 : .2),
      )
      ..drawPath(shape.body, Paint()..color = light)
      ..drawPath(shape.shade, Paint()..color = shade)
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
          ..color = shade.withValues(alpha: .55),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_KeyWallPainter old) =>
      old.dark != dark ||
      old.spec != spec ||
      old.rows != rows ||
      old.scale != scale ||
      old.mirrored != mirrored;
}
