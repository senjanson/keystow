import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// 标题字体只打包了文案用到的字，改文案后可能缺字。加语言时在这里加一行，
/// 并和 `lib/core/theme/app_text.dart` 的 titleFamilyFor / uiFamilyFor 对应。
const _titleFonts = {
  'app_zh.arb': 'KeystowTitleSC-Black.ttf',
  'app_zh_Hant.arb': 'KeystowTitleTC-Black.ttf',
  'app_ja.arb': 'KeystowTitleJP-Black.ttf',
  'app_ko.arb': 'KeystowTitleKR-Black.ttf',
  'app_ar.arb': 'KeystowTitleAR-Black.ttf',
};

/// 正文字体，没列出的语言用 Figtree
const _bodyFonts = {
  'app_ru.arb': 'Geologica-Black.ttf',
  'app_vi.arb': 'Geologica-Black.ttf',
};

/// 允许交给系统字体的符号：警告标志（系统用表情字体画）、变体选择符、
/// Mac 的修饰键符号 ⌃ ⌘ ⌥（只在 Mac 版的快捷键说明里出现）
const _systemOk = {0x26A0, 0xFE0F, 0x2303, 0x2318, 0x2325};

/// 方向控制符和零宽字符：字体里没有的话，iOS 会落到画方框的兜底字体上
/// （阿语“.pvbak”前的 LRM 显示成过方框），每个打包字体都要有零宽字形
const _invisible = [0x061C, 0x200B, 0x200C, 0x200D, 0x200E, 0x200F, 0x2066, 0x2069];

void main() {
  final arbs = Directory('lib/l10n')
      .listSync()
      .map((e) => e.path.split('/').last)
      .where((n) => n.startsWith('app_') && n.endsWith('.arb'))
      .toList()
    ..sort();

  test('14 种语言的 ARB 都在', () {
    expect(arbs, hasLength(14));
  });

  test('每个打包字体都有方向控制符的零宽字形', () {
    final fonts = Directory('assets/fonts')
        .listSync()
        .map((e) => e.path.split('/').last)
        .where((n) => n.endsWith('.ttf'))
        .toList();
    expect(fonts, isNotEmpty);
    for (final name in fonts) {
      final missing = _invisible.toSet().difference(_fontChars(name));
      expect(missing, isEmpty,
          reason: '$name 缺 ${missing.map((c) => 'U+${c.toRadixString(16)}')}，'
              '请重跑 tool/subset_fonts.py');
    }
  });

  for (final arb in arbs) {
    test('$arb 的每个字都有打包字体能显示', () {
      final body = _bodyFonts[arb] ?? 'Figtree-Black.ttf';
      final title = _titleFonts[arb];
      final bodyChars = _fontChars(body);
      final titleChars = title == null ? <int>{} : _fontChars(title);
      final needed = _arbChars(File('lib/l10n/$arb'))
          .where((c) => c > 0x7F && !_systemOk.contains(c))
          .toSet();

      final missing = needed
          .difference(bodyChars)
          .difference(titleChars)
          .toList()
        ..sort();
      expect(
        missing,
        isEmpty,
        reason: '缺字：${missing.map((c) => '${String.fromCharCode(c)}(U+${c.toRadixString(16)})').join(' ')}\n'
            '请重跑：python3 tool/subset_fonts.py <源字体目录>',
      );
      if (title != null) {
        // 标题字体里没有 ASCII：英文和数字要由正文字体显示。
        // 只有空格例外，没有它控制符旁边的标点会变方框（见 title_font_invisible_test）
        expect(titleChars.where((c) => c < 0x80), [0x20]);
        // 中日韩和阿拉伯文字一定要在标题字体里，不能回退到正文字体
        final script = needed.where((c) => _isCjk(c) || _isArabic(c)).toSet();
        expect(script.difference(titleChars), isEmpty);
      }
    });
  }
}

Set<int> _fontChars(String name) =>
    _cmapChars(File('assets/fonts/$name').readAsBytesSync());

bool _isArabic(int c) =>
    (c >= 0x600 && c <= 0x6FF) || (c >= 0xFB50 && c <= 0xFEFF);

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
