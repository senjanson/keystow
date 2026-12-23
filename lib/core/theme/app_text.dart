import 'package:flutter/material.dart';

/// 英文和数字的字体。没有中日韩字形，这些字自动回退到系统字体。
const String kUiFamily = 'Figtree';

/// 密码、卡号这类要逐字辨认的内容。
const String kMonoFamily = 'JetBrainsMono';

/// 只含 App 自己文案用字的特粗中文字体，由 `tool/subset_fonts.py` 从 ARB 裁出来。
const String kTitleScFamily = 'KeystowTitleSC';

extension AppTextContext on BuildContext {
  String? get _language => Localizations.maybeLocaleOf(this)?.languageCode;

  /// 阿拉伯文字母要连写，加字距会断开
  double _spacing(double v) => _language == 'ar' ? 0 : v;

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
        // 中文字体排前面，引号、破折号才是全角的；它不含英文数字，那些走 Figtree
        fontFamily: _language == 'zh' ? kTitleScFamily : kUiFamily,
        fontFamilyFallback: _language == 'zh' ? const [kUiFamily] : null,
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
        fontFamily: kUiFamily,
        fontSize: size,
        fontWeight: FontWeight.w900,
        height: height ?? 1.2,
        letterSpacing: _spacing(letterSpacing),
        color: color,
      );
}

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

  const FitTitle(
    this.text, {
    super.key,
    required this.style,
    this.shrink = 0.78,
    this.textAlign,
    this.maxLines = 2,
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
      painter.dispose();
      return Text(
        text,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: fits
            ? style
            : style.copyWith(fontSize: style.fontSize! * shrink, height: 1.16),
      );
    });
  }
}
