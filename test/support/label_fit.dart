import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/theme/app_text.dart';
import 'package:password_vault/core/theme/app_theme.dart';
import 'package:password_vault/core/theme/keywall_skin.dart';

/// 和 App 一样按语言换正文字体（俄语、越南语用 Geologica），再加上测试用的回退字体。
/// 要先 `loadAppFonts()`。
ThemeData labelTheme(Locale locale) {
  final t = AppTheme.fromSkin(keywallLight, family: uiFamilyFor(locale));
  return t.copyWith(
    textTheme: t.textTheme
        .apply(fontFamilyFallback: const [kCyrVietFamily, kTitleArFamily]),
  );
}

TextDirection directionOf(Locale locale) =>
    locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr;

/// [finder] 找到的那段文字：实际显示的字号是 [base] 的多少（算上 `FittedBox`
/// 这类整体缩放），以及有没有被截断、单词有没有被拆开。
({double scale, bool clipped}) shownLabel(
  WidgetTester tester,
  Finder finder,
  double base,
) {
  final p = tester.renderObject<RenderParagraph>(finder);
  final style = (p.text as TextSpan).style!;
  // 到根节点的变换不含设备像素比，只剩 `FittedBox` 这类缩放
  final m = p.getTransformTo(null);
  final transform = (MatrixUtils.transformPoint(m, const Offset(100, 0)) -
              MatrixUtils.transformPoint(m, Offset.zero))
          .distance /
      100;
  final shown = p.textScaler.scale(style.fontSize!) * transform;
  final width = p.size.width + .5;
  final clipped = p.didExceedMaxLines ||
      brokenWord(p) != null ||
      // 不换行时整行要放得下
      (!p.softWrap || p.maxLines == 1) &&
          p.getMaxIntrinsicWidth(double.infinity) > width;
  return (scale: shown / base, clipped: clipped);
}

/// 找出被从中间拆到两行的单词，返回“前半 / 后半”；没有就返回 null。
/// 中日韩、泰文可以在字之间换行，不算。（和 shot.dart 里的检查相同）
String? brokenWord(RenderParagraph o) {
  final painter = TextPainter(
    text: o.text,
    textDirection: o.textDirection,
    textAlign: o.textAlign,
    textScaler: o.textScaler,
    maxLines: o.maxLines,
    locale: o.locale,
    strutStyle: o.strutStyle,
    textWidthBasis: o.textWidthBasis,
    textHeightBehavior: o.textHeightBehavior,
  )..layout(minWidth: o.constraints.minWidth, maxWidth: o.constraints.maxWidth);
  try {
    final plain = o.text.toPlainText(includeSemanticsLabels: false);
    final letter = RegExp(r'\p{L}', unicode: true);
    final anywhere = RegExp(
        r'[\u0E00-\u0E7F\u3040-\u30FF\u3400-\u9FFF\uAC00-\uD7AF\uF900-\uFAFF]');
    final lines = painter.computeLineMetrics();
    var start = 0;
    for (var i = 0; i < lines.length - 1; i++) {
      final end = painter.getLineBoundary(TextPosition(offset: start)).end;
      if (end <= start || end >= plain.length) break;
      final before = plain[end - 1], after = plain[end];
      if (letter.hasMatch(before) &&
          letter.hasMatch(after) &&
          !anywhere.hasMatch(before) &&
          !anywhere.hasMatch(after)) {
        final from = plain.lastIndexOf(RegExp(r'\s'), end - 1) + 1;
        final to = plain.indexOf(RegExp(r'\s'), end);
        return '${plain.substring(from, end)} / '
            '${plain.substring(end, to < 0 ? plain.length : to)}';
      }
      start = end;
    }
    return null;
  } finally {
    painter.dispose();
  }
}
