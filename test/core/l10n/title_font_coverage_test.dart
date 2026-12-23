import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// 标题字体只打包了文案用到的字，改文案后可能缺字。加语言时在这里加一行。
const _fonts = {
  'lib/l10n/app_zh.arb': 'assets/fonts/KeystowTitleSC-Black.ttf',
};

void main() {
  _fonts.forEach((arb, font) {
    test('$font 覆盖 $arb 的全部汉字和中文标点', () {
      final needed = _arbChars(File(arb)).where(_isCjk).toSet();
      expect(needed, isNotEmpty);
      final covered = _cmapChars(File(font).readAsBytesSync());

      final missing = needed.difference(covered).toList()..sort();
      expect(
        missing,
        isEmpty,
        reason: '缺字：${String.fromCharCodes(missing)}\n'
            '请重跑：python3 tool/subset_fonts.py <源字体目录>',
      );
      // 字体里没有 ASCII：英文和数字要由 Figtree 显示
      expect(covered.where((c) => c < 0x80), isEmpty);
    });
  });
}

Iterable<int> _arbChars(File file) {
  final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  return data.entries
      .where((e) => !e.key.startsWith('@'))
      .expand((e) => (e.value as String).runes);
}

bool _isCjk(int c) =>
    (c >= 0x2E80 && c <= 0x9FFF) || // 部首、中文标点、假名、汉字
    (c >= 0xAC00 && c <= 0xD7AF) || // 谚文
    (c >= 0xF900 && c <= 0xFAFF) || // 兼容汉字
    (c >= 0xFF00 && c <= 0xFFEF) || // 全角标点
    (c >= 0x20000 && c <= 0x3FFFF) || // 扩展区汉字
    // 中文里也用的通用标点：— ‘ ’ “ ” … ·
    const {0x2014, 0x2018, 0x2019, 0x201C, 0x201D, 0x2026, 0xB7}.contains(c);

/// 读 cmap 表（格式 4 和 12），返回有字形的码位
Set<int> _cmapChars(Uint8List bytes) {
  final d = ByteData.sublistView(bytes);
  final tableCount = d.getUint16(4);
  var cmap = -1;
  for (var i = 0; i < tableCount; i++) {
    final record = 12 + i * 16;
    if (ascii.decode(bytes.sublist(record, record + 4)) == 'cmap') {
      cmap = d.getUint32(record + 8);
    }
  }
  expect(cmap, isNonNegative, reason: '字体没有 cmap 表');

  final chars = <int>{};
  for (var i = 0; i < d.getUint16(cmap + 2); i++) {
    final sub = cmap + d.getUint32(cmap + 4 + i * 8 + 4);
    switch (d.getUint16(sub)) {
      case 4:
        final segX2 = d.getUint16(sub + 6);
        final ends = sub + 14;
        final starts = ends + segX2 + 2;
        final deltas = starts + segX2;
        final offsets = deltas + segX2;
        for (var s = 0; s < segX2; s += 2) {
          final start = d.getUint16(starts + s);
          final offset = d.getUint16(offsets + s);
          for (var c = start; c <= d.getUint16(ends + s); c++) {
            var glyph = c;
            if (offset != 0) {
              glyph = d.getUint16(offsets + s + offset + (c - start) * 2);
              if (glyph == 0) continue;
            }
            if ((glyph + d.getUint16(deltas + s)) & 0xFFFF != 0) chars.add(c);
          }
        }
      case 12:
        for (var g = 0; g < d.getUint32(sub + 12); g++) {
          final group = sub + 16 + g * 12;
          final start = d.getUint32(group);
          final glyph = d.getUint32(group + 8);
          for (var c = start; c <= d.getUint32(group + 4); c++) {
            if (glyph + c - start != 0) chars.add(c);
          }
        }
    }
  }
  return chars;
}
