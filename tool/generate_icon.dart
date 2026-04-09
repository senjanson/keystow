// ignore_for_file: avoid_print
import 'dart:io';

import 'package:image/image.dart' as img;

void main() {
  Directory('assets/icon').createSync(recursive: true);

  _generateFullIcon();
  _generateAdaptiveFg();

  print('✅ 图标已生成:');
  print('   assets/icon/app_icon.png');
  print('   assets/icon/app_icon_fg.png');
  print('');
  print('下一步：');
  print('   dart run flutter_launcher_icons');
}

// ── 颜色常量 ─────────────────────────────────────────────────────────

final _bg = img.ColorRgba8(27, 32, 100, 255);    // #1B2064 深海蓝
final _white = img.ColorRgba8(255, 255, 255, 255);
final _transparent = img.ColorRgba8(0, 0, 0, 0);

// ── 完整图标（1024×1024，深蓝背景 + 白色锁） ──────────────────────────

void _generateFullIcon() {
  const size = 1024;
  final image = img.Image(width: size, height: size);

  // 背景填充
  img.fill(image, color: _bg);

  // 绘制锁图形（中心偏上）
  _drawLock(image, size ~/ 2, 490, _white, _bg);

  final png = img.encodePng(image);
  File('assets/icon/app_icon.png').writeAsBytesSync(png);
}

// ── Android 自适应前景（768×768，白色锁，透明背景） ────────────────────

void _generateAdaptiveFg() {
  const size = 768;
  final image = img.Image(width: size, height: size);

  // 透明背景
  img.fill(image, color: _transparent);

  // 绘制白色锁（cutout 色用透明）
  _drawLock(image, size ~/ 2, 370, _white, _transparent);

  final png = img.encodePng(image);
  File('assets/icon/app_icon_fg.png').writeAsBytesSync(png);
}

// ── 锁图形绘制（可复用于不同尺寸） ──────────────────────────────────────
//
// [cx]       水平中心
// [bodyTop]  锁体顶部 Y
// [fill]     前景色（锁的颜色）
// [cut]      镂空色（背景色或透明）

void _drawLock(
  img.Image image,
  int cx,
  int bodyTop,
  img.Color fill,
  img.Color cut,
) {
  final size = image.width;
  final scale = size / 1024.0; // 相对 1024 基准缩放

  int s(int v) => (v * scale).round();

  // ── 锁柄（U 形弧）──────────────────────────────────────────────
  final shackleCy = bodyTop - s(110);   // 弧心 Y
  final outerR    = s(148);             // 外半径
  final innerR    = s(96);              // 内半径（镂空）

  // 外圆（全圆，下半部分后面用锁体覆盖）
  img.fillCircle(image, x: cx, y: shackleCy, radius: outerR, color: fill);
  // 内圆镂空
  img.fillCircle(image, x: cx, y: shackleCy, radius: innerR, color: cut);
  // 遮住锁柄下半段（让 U 形只保留上半圆）
  img.fillRect(
    image,
    x1: cx - outerR,
    y1: shackleCy,
    x2: cx + outerR,
    y2: shackleCy + outerR + s(10),
    color: cut,
  );

  // ── 锁体（圆角矩形） ──────────────────────────────────────────
  final bx1 = cx - s(168);
  final by1 = bodyTop;
  final bx2 = cx + s(168);
  final by2 = bodyTop + s(220);
  const r   = 24; // 圆角半径（固定值，不缩放，视觉更舒适）
  final br  = s(r);

  // 三个矩形拼出圆角矩形
  img.fillRect(image, x1: bx1 + br, y1: by1,      x2: bx2 - br, y2: by2,      color: fill);
  img.fillRect(image, x1: bx1,      y1: by1 + br,  x2: bx2,      y2: by2 - br, color: fill);
  // 四角圆弧
  img.fillCircle(image, x: bx1 + br, y: by1 + br,  radius: br, color: fill);
  img.fillCircle(image, x: bx2 - br, y: by1 + br,  radius: br, color: fill);
  img.fillCircle(image, x: bx1 + br, y: by2 - br,  radius: br, color: fill);
  img.fillCircle(image, x: bx2 - br, y: by2 - br,  radius: br, color: fill);

  // ── 锁孔 ──────────────────────────────────────────────────────
  final kx  = cx;
  final ky  = by1 + s(88);   // 锁孔圆心 Y
  final kr  = s(38);          // 锁孔圆半径

  img.fillCircle(image, x: kx, y: ky, radius: kr, color: cut);
  // 锁孔下方槽口
  img.fillRect(
    image,
    x1: kx - s(18),
    y1: ky,
    x2: kx + s(18),
    y2: ky + s(65),
    color: cut,
  );
}
