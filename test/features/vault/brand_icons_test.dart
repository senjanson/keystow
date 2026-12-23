import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/features/vault/data/brand_icons.dart';

void main() {
  final keys = {for (final b in kBrandIcons) b.key};

  test('每个品牌都有图片，也没有用不到的图片', () {
    final files = Directory('assets/icons/brands')
        .listSync()
        .map((f) => f.uri.pathSegments.last)
        .where((n) => n.endsWith('.png'))
        .map((n) => n.substring(0, n.length - 4))
        .toSet();
    expect(keys.difference(files), isEmpty, reason: '缺图片');
    expect(files.difference(keys), isEmpty, reason: '图片没有列出来');
  });

  test('图片都是 288 像素的方图，不带透明', () {
    // 不透明才能不垫底板；288 够编辑页最大的 84 逻辑像素在 3 倍屏上不放大
    for (final k in keys) {
      final head = File('assets/icons/brands/$k.png').readAsBytesSync();
      final d = ByteData.sublistView(head);
      expect((d.getUint32(16), d.getUint32(20)), (288, 288), reason: k);
      expect(head[25], isIn([0, 2, 3]), reason: '$k 带透明通道');
      expect(String.fromCharCodes(head), isNot(contains('tRNS')), reason: k);
    }
  });

  test('同一个分类里不重复，每个分类都有内容', () {
    final seen = <String>{};
    for (final b in kBrandIcons) {
      expect(seen.add('${b.category.name}/${b.key}'), isTrue, reason: b.key);
    }
    expect(kBrandIconCategoryOrder.toSet(), BrandCategory.values.toSet());
    expect({for (final b in kBrandIcons) b.category}, BrandCategory.values.toSet());
  });

  test('App 和自动填充扩展都给每个品牌配了钥匙颜色', () {
    Set<String> mapped(String path, RegExp entry) =>
        {for (final m in entry.allMatches(File(path).readAsStringSync())) m[1]!};
    final dart = mapped('lib/core/theme/keys/key_palette.dart',
        RegExp(r"^  '([^']+)': KeyPalette\.\w+,$", multiLine: true));
    final swift = mapped('ios/AutofillExtension/KeyPalette.swift',
        RegExp(r'^    "([^"]+)": \.\w+,$', multiLine: true));
    expect(keys.difference(dart), isEmpty);
    expect(keys.difference(swift), isEmpty);
  });
}
