import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 英文和数字的字体。没有中日韩、西里尔、越南、阿拉伯字形。
const String kUiFamily = 'Figtree';

/// 俄语、越南语界面的正文和标题字体，覆盖拉丁、西里尔、越南文。
///
/// Figtree 没有这些字母，逐字回退到系统字体会在一个单词里混两种字体，所以整套换掉。
const String kCyrVietFamily = 'Geologica';

/// 密码、卡号这类要逐字辨认的内容。
const String kMonoFamily = 'JetBrainsMono';

/// 只含 App 自己文案用字的特粗标题字体，由 `tool/subset_fonts.py` 从各语言的 ARB 裁出来。
/// 同一个汉字简中、繁中、日文写法不同，各用各的字体。
const String kTitleScFamily = 'KeystowTitleSC';
const String kTitleTcFamily = 'KeystowTitleTC';
const String kTitleJpFamily = 'KeystowTitleJP';
const String kTitleKrFamily = 'KeystowTitleKR';
const String kTitleArFamily = 'KeystowTitleAR';

/// 界面语言的正文字体
String uiFamilyFor(Locale? locale) => switch (locale?.languageCode) {
      'ru' || 'vi' => kCyrVietFamily,
      _ => kUiFamily,
    };

/// 界面语言的特粗标题字体；null 表示和正文相同
String? titleFamilyFor(Locale? locale) => switch (locale) {
      Locale(languageCode: 'zh', scriptCode: 'Hant') => kTitleTcFamily,
      Locale(languageCode: 'zh') => kTitleScFamily,
      Locale(languageCode: 'ja') => kTitleJpFamily,
      Locale(languageCode: 'ko') => kTitleKrFamily,
      Locale(languageCode: 'ar') => kTitleArFamily,
      _ => null,
    };

/// 只给截图测试用：把文案临时换成另一种语言检查排版时，字体也跟着换。
@visibleForTesting
Locale? debugTextLocale;

extension AppTextContext on BuildContext {
  Locale? get _locale => debugTextLocale ?? Localizations.maybeLocaleOf(this);

  /// 当前界面语言的正文字体
  String get uiFamily => uiFamilyFor(_locale);

  /// 阿拉伯文字母要连写，加字距会断开
  double _spacing(double v) => _locale?.languageCode == 'ar' ? 0 : v;

  /// 特粗标题和按钮文字，**只给 App 自己的文案用**。
  ///
  /// 用户输入的内容（条目名、分类名）用 [userTitle]：特粗中文字体只裁了 App 用到的字，
  /// 用在用户输入上会同一个名字里有的字粗、有的字细。
  TextStyle appTitle(
    double size, {
    Color? color,
    double? height,
    double letterSpacing = 0,
  }) =>
      TextStyle(
        // 标题字体排前面，中文引号、破折号才是全角的；它不含英文数字，那些走正文字体
        fontFamily: titleFamilyFor(_locale) ?? uiFamily,
        fontFamilyFallback: titleFamilyFor(_locale) == null ? null : [uiFamily],
        fontSize: size,
        fontWeight: FontWeight.w900,
        height: height ?? 1.2,
        letterSpacing: _spacing(letterSpacing),
        color: color,
      );

  /// 特粗标题，给用户输入的内容用。中日韩文字走系统字体最粗的一档。
  TextStyle userTitle(
    double size, {
    Color? color,
    double? height,
    double letterSpacing = 0,
  }) =>
      TextStyle(
        fontFamily: uiFamily,
        fontSize: size,
        fontWeight: FontWeight.w900,
        height: height ?? 1.2,
        letterSpacing: _spacing(letterSpacing),
        color: color,
      );
}

/// 中日文字（含假名），可以在任意两个字之间换行。
/// 韩文按词换行（lib/l10n/line_break.dart 在音节间加了不断行符），长词要整词缩小
final _breaksAnywhere = RegExp(r'[\u3040-\u30ff\u3400-\u9fff\uf900-\ufaff]');

/// 一行放得下就按 [style] 显示；放不下就缩小到 [shrink] 倍并最多折 [maxLines] 行。
///
/// 德语、俄语的标题常比中文长一倍，直接截断会看不懂。
class FitTitle extends StatelessWidget {
  final String text;
  final TextStyle style;
  final double shrink;
  final TextAlign? textAlign;

  /// 页面和弹窗的标题高度不受限，给 3 行；固定大小的色块里用默认的 2 行
  final int maxLines;

  /// 长单词放不下时最多缩到的比例
  final double minScale;

  const FitTitle(
    this.text, {
    super.key,
    required this.style,
    this.shrink = 0.78,
    this.textAlign,
    this.maxLines = 2,
    this.minScale = .55,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout(maxWidth: c.maxWidth);
      final fits = !painter.didExceedMaxLines;
      var scale = fits ? 1.0 : shrink;
      // 德语、俄语、土耳其语的长单词一个词就放不下一行，会被从中间拆开：
      // 按最长的词再缩小，最多缩到原来的 55%。中日韩可以在任意字之间换行，不算。
      if (c.maxWidth.isFinite) {
        final words = text
            .split(RegExp(r'\s+'))
            .where((w) => w.isNotEmpty && !_breaksAnywhere.hasMatch(w));
        var widest = 0.0;
        for (final w in words) {
          painter
            ..text = TextSpan(
              text: w,
              style: DefaultTextStyle.of(context)
                  .style
                  .merge(style)
                  .copyWith(fontSize: style.fontSize! * scale),
            )
            ..layout();
          if (painter.width > widest) widest = painter.width;
        }
        if (widest > c.maxWidth) {
          // 留 2% 余量：按测出的宽度刚好放下时，取整误差会让最后一个字母掉到下一行
          scale = math.max(minScale, scale * c.maxWidth / widest * .98);
        }
      }
      painter.dispose();
      return Text(
        text,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: scale == 1
            ? style
            : style.copyWith(fontSize: style.fontSize! * scale, height: 1.16),
      );
    });
  }
}

/// 多行时把每行排得一样长，避免最后一行只剩一个字（“確認が必 / 要です”“1 sur / 2.”）。
///
/// 做法：先按全宽排出行数，再找不增加行数、又不窄过最长单词的最窄宽度来排。
/// 最长的单词一行都放不下时（窄栏里的德语长词），字号按它缩小，最多缩到 75%。
class BalancedText extends StatelessWidget {
  final String text;
  final TextStyle style;

  const BalancedText(this.text, {super.key, required this.style});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      if (!c.maxWidth.isFinite) return Text(text, style: style);
      final base = DefaultTextStyle.of(context).style.merge(style);
      final painter = TextPainter(
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      );
      double measure(String s, TextStyle st, [double? maxWidth]) {
        painter
          ..text = TextSpan(text: s, style: st)
          ..layout(maxWidth: maxWidth ?? double.infinity);
        return painter.width;
      }

      // 多留 2：刚好等于单词宽度时，取整误差会把最后一个字母挤到下一行
      var longest = 0.0;
      for (final w in text.split(RegExp(r'\s+'))) {
        if (w.isEmpty || _breaksAnywhere.hasMatch(w)) continue;
        longest = math.max(longest, measure(w, base) + 2);
      }
      var used = style;
      var run = base;
      if (longest > c.maxWidth && style.fontSize != null) {
        final k = math.max(.75, c.maxWidth / longest);
        used = style.copyWith(fontSize: style.fontSize! * k);
        run = base.copyWith(fontSize: style.fontSize! * k);
        longest *= k;
      }

      measure(text, run, c.maxWidth);
      final lines = painter.computeLineMetrics().length;
      var width = c.maxWidth;
      if (lines > 1) {
        var lo = math.min(c.maxWidth, math.max(c.maxWidth / lines, longest));
        var hi = c.maxWidth;
        while (hi - lo > 1) {
          final mid = (lo + hi) / 2;
          measure(text, run, mid);
          if (painter.computeLineMetrics().length > lines) {
            lo = mid;
          } else {
            hi = mid;
          }
        }
        width = hi;
      }
      painter.dispose();
      return Align(
        alignment: AlignmentDirectional.topStart,
        widthFactor: 1,
        child: SizedBox(width: width, child: Text(text, style: used)),
      );
    });
  }
}
