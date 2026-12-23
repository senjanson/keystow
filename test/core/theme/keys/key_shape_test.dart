import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/theme/keys/key_art.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
}

void main() {
  const id = '3f2b8c1e-7a44-4d0e-9b6a-0c5d1e2f3a4b';

  test('随机数和 Swift 版、设计稿的算法一致', () {
    // 期望值由设计稿 lib.mjs 的 rng() 算出
    final r = KeyRandom('GitHubring');
    expect([for (var i = 0; i < 4; i++) r.next().toStringAsFixed(9)],
        ['0.904238809', '0.717538590', '0.602572586', '0.351760298']);
  });

  test('同一个编号永远是同一把钥匙、同一组颜色', () {
    expect(KeyShape.forId(id).bow, KeyShape.bowForId(id));
    final a = KeyShape.build(KeyBow.ring, id).body;
    final b = KeyShape.build(KeyBow.ring, id).body;
    expect(Path.combine(PathOperation.xor, a, b).getBounds().isEmpty, isTrue);
    expect(KeyPalette.forId(id), same(KeyPalette.forId(id)));
  });

  test('10 种柄、12 组颜色都会出现', () {
    final ids = [for (var i = 0; i < 400; i++) 'item-$i'];
    expect(ids.map(KeyShape.bowForId).toSet(), KeyBow.values.toSet());
    expect(ids.map(KeyPalette.forId).toSet(), KeyPalette.values.toSet());
  });

  test('每组颜色的文字和底色对比度不低于 4.5', () {
    for (final p in [
      ...KeyPalette.values,
      KeyPalette.faded(Brightness.light),
      KeyPalette.faded(Brightness.dark),
    ]) {
      expect(_contrast(p.ink, p.ground), greaterThanOrEqualTo(4.5));
    }
  });

  testWidgets('10 种柄都能画出来', (tester) async {
    tester.view
      ..physicalSize = const Size(1000, 420)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: key,
          child: ColoredBox(
            color: const Color(0xFFFAFAF8),
            child: Wrap(
              children: [
                for (final (i, bow) in KeyBow.values.indexed)
                  Container(
                    width: 200,
                    height: 210,
                    color: KeyPalette.values[i].ground,
                    child: KeyArt(
                      shape: KeyShape.build(bow, 'seed$i'),
                      palette: KeyPalette.values[i],
                      pose: const KeyPose(68, 62, -35, .72),
                      size: const Size(200, 210),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final out = Platform.environment['KEY_SHEET'];
    if (out == null) return;
    await tester.runAsync(() async {
      final image = await (key.currentContext!.findRenderObject()!
              as RenderRepaintBoundary)
          .toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File(out).writeAsBytesSync(data!.buffer.asUint8List());
    });
  });
}
