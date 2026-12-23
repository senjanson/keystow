import 'dart:math' as math;
import 'dart:ui';

/// 钥匙柄的 10 种形状。顺序参与“编号 → 形状”的计算，不能改，只能在末尾追加。
enum KeyBow {
  ring,
  clover,
  flower,
  square,
  heart,
  arch,
  quad,
  drop,
  doubleRing,
  hex
}

/// 一把钥匙的几何：柄心在 (0,0)，竖直朝下，整体约 x -48..48、y -52..196。
///
/// 形状只能由条目编号这类**不含秘密**的值决定。绝不能传入密码、用户名、
/// 备注等内容，否则等于把它们的特征画在屏幕上。
class KeyShape {
  final KeyBow bow;

  /// 实心部分，柄上的洞已经挖掉
  final Path body;

  /// 柄上的洞，用来描一圈细边
  final Path holes;

  /// 只有右半边：阴影面
  final Path shade;

  const KeyShape._(this.bow, this.body, this.holes, this.shade);

  static final _cache = <String, KeyShape>{};

  /// 编号对应的钥匙。同一个编号永远是同一把，iOS 自动填充扩展用同一套算法。
  factory KeyShape.forId(String id) {
    final hit = _cache[id];
    if (hit != null) return hit;
    // 列表再长也只是几百把；防止长期运行时一直涨
    if (_cache.length > 2000) _cache.clear();
    return _cache[id] = KeyShape.build(bowForId(id), id);
  }

  static KeyBow bowForId(String id) {
    final r = KeyRandom('bow$id');
    return KeyBow.values[(r.next() * 10).floor()];
  }

  /// 按指定的柄和种子生成。[chunky] 是应用图标用的粗壮版，齿固定。
  factory KeyShape.build(
    KeyBow bow,
    String seed, {
    double length = 196,
    bool chunky = false,
  }) {
    final (solids, holes) = _bows[bow]!();
    var body = Path();
    void add(Path p) => body = Path.combine(PathOperation.union, body, p);
    solids.forEach(add);

    // 花瓣拼成的柄底部中间是凹的，杆要往上伸一截才接得住
    final top = switch (bow) {
      KeyBow.clover || KeyBow.quad => 18.0,
      KeyBow.doubleRing => 6.0,
      _ => 40.0,
    };
    if (chunky) {
      add(_rr(-13, top, 26, length - top, 7));
      add(_rr(-22, 50, 44, 13, 4));
      add(_rr(0, length - 50, 44, 19, 4));
      add(_rr(0, length - 24, 34, 18, 4));
    } else {
      final r = KeyRandom(seed);
      add(_rr(-8, top, 16, length - top, 5));
      add(_rr(-15, 48, 30, 9, 3));
      if (r.next() > .4) add(_rr(-12, 62, 24, 6, 2.5));
      if (r.next() > .5) add(_rr(-11, length - 66, 22, 6, 2.5));
      var y = length - 52;
      final y0 = y;
      final teeth = [
        24 + r.next() * 14,
        12 + r.next() * 20,
        20 + r.next() * 18
      ];
      const heights = [13.0, 10.0, 15.0];
      for (var i = 0; i < 3; i++) {
        add(_rr(0, y, 8 + teeth[i], heights[i], 2.5));
        y += heights[i] + (i < 2 ? 4 : 0);
      }
      if (r.next() > .55) add(_rr(-18 - r.next() * 8, y0 + 4, 22, 12, 2.5));
    }

    final holePath = Path();
    for (final h in holes) {
      holePath.addPath(h, Offset.zero);
    }
    body = Path.combine(PathOperation.difference, body, holePath);
    final shade = Path.combine(
      PathOperation.intersect,
      body,
      Path()..addRect(const Rect.fromLTRB(0, -90, 110, 260)),
    );
    return KeyShape._(bow, body, holePath, shade);
  }
}

/// 32 位种子随机数，与 Swift 版、设计稿同一算法，三边结果必须一致。
class KeyRandom {
  int _h;

  KeyRandom(String seed) : _h = 1779033703 ^ seed.length {
    for (final c in seed.runes) {
      final h = _imul(_h ^ c, 3432918353);
      _h = ((h << 13) | (h >> 19)) & _mask;
    }
  }

  static const _mask = 0xFFFFFFFF;
  static int _imul(int a, int b) => (a * b) & _mask;

  /// [0, 1)
  double next() {
    _h = _imul(_h ^ (_h >> 16), 2246822507);
    _h = _imul(_h ^ (_h >> 13), 3266489909);
    _h ^= _h >> 16;
    return _h / 4294967296;
  }
}

Path _circle(double x, double y, double r) =>
    Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r));

Path _rr(double x, double y, double w, double h, double r) => Path()
  ..addRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)));

List<Path> _petals(int n, double distance, double r,
        [double from = -math.pi / 2]) =>
    [
      for (var i = 0; i < n; i++)
        _circle(
          math.cos(from + i * 2 * math.pi / n) * distance,
          math.sin(from + i * 2 * math.pi / n) * distance,
          r,
        ),
    ];

final Map<KeyBow, (List<Path>, List<Path>) Function()> _bows = {
  KeyBow.ring: () => ([_circle(0, 0, 46)], [_circle(0, 0, 24)]),
  KeyBow.clover: () => (
        [..._petals(3, 27, 25), _circle(0, 0, 20)],
        _petals(3, 28, 11),
      ),
  KeyBow.flower: () => (
        [..._petals(6, 29, 18), _circle(0, 0, 30)],
        [_circle(0, 0, 15)],
      ),
  KeyBow.square: () => (
        [_rr(-41, -41, 82, 86, 20)],
        [_rr(-20, -22, 40, 40, 9)],
      ),
  KeyBow.heart: () => (
        [
          Path()
            ..moveTo(0, 48)
            ..cubicTo(-14, 34, -48, 18, -48, -12)
            ..cubicTo(-48, -32, -34, -44, -20, -44)
            ..cubicTo(-10, -44, -3, -38, 0, -31)
            ..cubicTo(3, -38, 10, -44, 20, -44)
            ..cubicTo(34, -44, 48, -32, 48, -12)
            ..cubicTo(48, 18, 14, 34, 0, 48)
            ..close(),
        ],
        [_circle(-19, -14, 10), _circle(19, -14, 10)],
      ),
  KeyBow.arch: () => (
        [
          Path()
            ..moveTo(-42, 44)
            ..lineTo(-42, -4)
            ..arcToPoint(const Offset(42, -4),
                radius: const Radius.circular(42))
            ..lineTo(42, 44)
            ..arcToPoint(const Offset(34, 48), radius: const Radius.circular(8))
            ..lineTo(-34, 48)
            ..arcToPoint(const Offset(-42, 44),
                radius: const Radius.circular(8))
            ..close(),
        ],
        [
          Path()
            ..moveTo(-20, 24)
            ..lineTo(-20, -3)
            ..arcToPoint(const Offset(20, -3),
                radius: const Radius.circular(20))
            ..lineTo(20, 24)
            ..close(),
        ],
      ),
  KeyBow.quad: () => (
        [..._petals(4, 25, 23, -math.pi / 4), _circle(0, 0, 20)],
        [
          Path()
            ..moveTo(0, -17)
            ..lineTo(17, 0)
            ..lineTo(0, 17)
            ..lineTo(-17, 0)
            ..close(),
        ],
      ),
  KeyBow.drop: () => (
        [
          Path()
            ..moveTo(0, -52)
            ..cubicTo(10, -36, 44, -22, 44, 8)
            ..arcToPoint(const Offset(-44, 8),
                radius: const Radius.elliptical(44, 40))
            ..cubicTo(-44, -22, -10, -36, 0, -52)
            ..close(),
        ],
        [_circle(0, 8, 19)],
      ),
  KeyBow.doubleRing: () => (
        [_circle(-22, 0, 29), _circle(22, 0, 29)],
        [_circle(-24, 0, 13), _circle(24, 0, 13)],
      ),
  KeyBow.hex: () => (
        [
          Path()
            ..moveTo(0, -50)
            ..lineTo(44, -25)
            ..lineTo(44, 25)
            ..lineTo(0, 50)
            ..lineTo(-44, 25)
            ..lineTo(-44, -25)
            ..close(),
        ],
        [_circle(0, 0, 20)],
      ),
};

/// 锁孔。[r] 是圆的半径，圆心在 ([cx], [cy])，整体高约 `r * 4`。
Path keyholePath(double cx, double cy, double r) => Path()
  ..moveTo(cx - r * .5, cy + r * .84)
  ..arcToPoint(
    Offset(cx + r * .5, cy + r * .84),
    radius: Radius.circular(r),
    largeArc: true,
  )
  ..lineTo(cx + r * .86, cy + r * 2.72)
  ..quadraticBezierTo(cx + r * .9, cy + r * 2.98, cx + r * .64, cy + r * 2.98)
  ..lineTo(cx - r * .64, cy + r * 2.98)
  ..quadraticBezierTo(cx - r * .9, cy + r * 2.98, cx - r * .86, cy + r * 2.72)
  ..close();
