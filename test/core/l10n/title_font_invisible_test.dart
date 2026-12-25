import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/theme/app_text.dart';
import 'package:password_vault/l10n/line_break.dart';

import '../../support/shot.dart';

/// 控制符（断行、方向）本身不占宽度。标题字体里没有英文标点和空格，处理不好时，
/// 挨着控制符的“.”会找不到字形、画成方框（阿语“‎.pvbak”出现过）。
/// 方框比标点宽得多，所以量“带控制符”和“去掉控制符”的宽度差就能发现。
void main() {
  setUpAll(loadAppFonts);

  final control =
      RegExp('[\u061c\u200b-\u200f\u202a-\u202e\u2060\u2066-\u2069]');

  double width(String s, TextStyle style, TextDirection direction) {
    final painter = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: direction,
      maxLines: 1,
    )..layout();
    final w = painter.width;
    painter.dispose();
    return w;
  }

  for (final (arb, locale) in const [
    ('app_ar.arb', Locale('ar')),
    ('app_ja.arb', Locale('ja')),
    ('app_ko.arb', Locale('ko')),
    ('app_zh.arb', Locale('zh')),
    (
      'app_zh_Hant.arb',
      Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')
    ),
  ]) {
    test('$arb 的标题里，控制符旁边的字都能正常显示', () {
      final texts = (jsonDecode(File('lib/l10n/$arb').readAsStringSync())
              as Map<String, dynamic>)
          .entries
          .where((e) => !e.key.startsWith('@') && e.value is String);
      final fix = lineBreakFixerFor(locale.languageCode) ?? (s) => s;
      final style = TextStyle(
        fontFamily: titleFamilyFor(locale),
        fontFamilyFallback: const [kUiFamily],
        fontWeight: FontWeight.w900,
        fontSize: 100,
      );
      final direction =
          locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr;
      final seen = <String>{};
      final bad = <String>[];
      for (final e in texts) {
        // 参数换成真实内容（条目名、数字、带括号的名称）一样挨着控制符
        for (final arg in const ['Ab', '7', 'A)']) {
          final s = fix(e.value as String).replaceAll('\n', ' ').replaceAll(
              RegExp(r'\{[\u2060\u200b]*\w+[\u2060\u200b]*\}'), arg);
          for (final m in control.allMatches(s)) {
            // 前后各取两个字，长文案里也只看控制符附近
            final part = s.substring((m.start - 2).clamp(0, s.length),
                (m.end + 2).clamp(0, s.length));
            if (!seen.add(part)) continue;
            final diff = width(part, style, direction) -
                width(part.replaceAll(control, ''), style, direction);
            // 字距微调会差几个单位，方框差几十
            if (diff.abs() > 15) {
              bad.add(
                  '${e.key}: ${jsonEncode(part)} 差 ${diff.toStringAsFixed(0)}');
            }
          }
        }
      }
      expect(bad, isEmpty, reason: bad.join('\n'));
    });
  }
}
