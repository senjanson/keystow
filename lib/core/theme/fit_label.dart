import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// 输入框里的一行提示：放不下时整行缩小，不截成“Напр., Раб…”。
/// 给 [InputDecoration.hint] 用，代替 `hintText`。
class FitHint extends StatelessWidget {
  final String text;
  final TextStyle style;

  const FitHint(this.text, {super.key, required this.style});

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text(text, maxLines: 1, style: style),
      );
}

/// 按钮、分段按钮、导航页签这类格子里的短文字：放不下时先换行，再缩小，不从词中间拆开。
///
/// 以前整段用 `FittedBox` 缩成一行，长译文（“Inicio de sesión”“Личные данные”）
/// 会缩到 6、7 号字，比同排其他项小一大截；只用 `Text` 折行时长词又会被拆成
/// “Abbreche / n”。现在按这个顺序找第一个放得下的排法：
///
/// 1. 一行，缩放不小于 [oneLineScale]（只差一点时略缩一下，比折成两行好看）；
/// 2. 最多 [maxLines] 行，从原字号往下试，不小于 [minScale]，单词不拆开；
/// 3. 兜底（系统字号调得很大等）：一行，整体缩到放得下为止。
///
/// 宽高由外面的约束给，高度不限时只按宽度算。缩放用变换实现（像 `FittedBox`），
/// 所以放在 `IntrinsicHeight` 里也能用，`find.text` 也找得到。
class FitLabel extends StatelessWidget {
  final String text;
  final TextStyle style;
  final int maxLines;

  /// 换行后最多缩到原字号的多少
  final double minScale;

  /// 一行只要缩到这个比例以内就放得下，就不换行
  final double oneLineScale;
  final TextAlign textAlign;

  const FitLabel(
    this.text, {
    super.key,
    required this.style,
    this.maxLines = 2,
    this.minScale = .85,
    this.oneLineScale = .9,
    this.textAlign = TextAlign.center,
  }) : assert(minScale <= oneLineScale);

  @override
  Widget build(BuildContext context) {
    return _FitBox(
      text: text,
      style: DefaultTextStyle.of(context).style.merge(style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: maxLines,
      minScale: minScale,
      oneLineScale: oneLineScale,
      child: Text(
        text,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
  }

  /// 算出排法：几行、字号乘多少。测试也用它直接检查真实译文。
  static ({int lines, double scale}) layout({
    required String text,
    required TextStyle style,
    required TextDirection textDirection,
    TextScaler textScaler = TextScaler.noScaling,
    Locale? locale,
    required double maxWidth,
    double maxHeight = double.infinity,
    int maxLines = 2,
    double minScale = .85,
    double oneLineScale = .9,
  }) {
    if (!maxWidth.isFinite) return (lines: 1, scale: 1);
    final base = style.fontSize ?? 14;
    final painter = TextPainter(
      textDirection: textDirection,
      textScaler: textScaler,
      locale: locale,
      textAlign: TextAlign.center,
    );
    // 取整误差会让刚好放下的最后一个字母掉到下一行，留一点余量
    final width = maxWidth - .5;

    // 不能拆开的词：按空格和连字符分开。中日文字可以在任意字之间换行，不算。
    // （TextPainter.minIntrinsicWidth 在词放不下时给的是拆开后的宽度，不能用）
    final words = text
        .split(RegExp(r'\s+|(?<=-)'))
        .where((w) => w.isNotEmpty && !_breaksAnywhere.hasMatch(w))
        .toList();

    double widest(double scale) {
      var widest = 0.0;
      for (final w in words) {
        painter
          ..text = TextSpan(
            text: w,
            style: style.copyWith(fontSize: base * scale),
          )
          ..maxLines = null
          ..layout();
        widest = math.max(widest, painter.width);
      }
      return widest;
    }

    ({double width, double height, double word, int lines}) measure(
      double scale,
      int lines,
    ) {
      final word = lines == 1 ? 0.0 : widest(scale);
      painter
        ..text = TextSpan(
          text: text,
          style: style.copyWith(fontSize: base * scale),
        )
        ..maxLines = null
        ..layout(maxWidth: lines == 1 ? double.infinity : width);
      return (
        width: painter.width,
        height: painter.height,
        word: word,
        lines: painter.computeLineMetrics().length,
      );
    }

    try {
      final one = measure(1, 1);
      final oneScale = math.min(
        1.0,
        math.min(width / one.width, maxHeight / one.height),
      );
      if (oneScale >= oneLineScale || maxLines < 2) {
        return (lines: 1, scale: oneScale);
      }
      for (var i = 0;; i++) {
        final scale = math.max(minScale, 1 - i * .025);
        final m = measure(scale, maxLines);
        if (m.word <= width && m.lines <= maxLines && m.height <= maxHeight) {
          // 一行也只缩这么多时，一行更好看
          if (oneScale >= scale) return (lines: 1, scale: oneScale);
          return (lines: m.lines, scale: scale);
        }
        if (scale <= minScale) break;
      }
      // 兜底：最长的词刚好放得下的字号，按 [maxLines] 行排（还放不下就省略号）；
      // 一行反而更大时就排一行
      final word = widest(1);
      final wordScale = word <= 0 ? minScale : math.min(minScale, width / word);
      if (oneScale >= wordScale) return (lines: 1, scale: oneScale);
      return (lines: maxLines, scale: wordScale);
    } finally {
      painter.dispose();
    }
  }
}

/// 日文、中文、泰文可以在字之间换行。韩文按词换行（见 lib/l10n/line_break.dart），不算
final _breaksAnywhere =
    RegExp(r'[\u0E00-\u0E7F\u3040-\u30FF\u3400-\u9FFF\uF900-\uFAFF]');

class _FitBox extends SingleChildRenderObjectWidget {
  final String text;
  final TextStyle style;
  final TextDirection textDirection;
  final TextScaler textScaler;
  final Locale? locale;
  final int maxLines;
  final double minScale;
  final double oneLineScale;

  const _FitBox({
    required this.text,
    required this.style,
    required this.textDirection,
    required this.textScaler,
    required this.locale,
    required this.maxLines,
    required this.minScale,
    required this.oneLineScale,
    required Widget super.child,
  });

  @override
  _RenderFitBox createRenderObject(BuildContext context) => _RenderFitBox(this);

  @override
  void updateRenderObject(BuildContext context, _RenderFitBox renderObject) {
    renderObject.config = this;
  }
}

/// 按 [FitLabel.layout] 算出的比例缩放子节点：子节点按“宽 ÷ 比例”排版，
/// 画的时候整体缩小，效果和把字号乘上比例一样。
class _RenderFitBox extends RenderProxyBox {
  _RenderFitBox(this._config);

  _FitBox _config;
  set config(_FitBox value) {
    final old = _config;
    _config = value;
    if (old.text != value.text ||
        old.style != value.style ||
        old.textDirection != value.textDirection ||
        old.textScaler != value.textScaler ||
        old.locale != value.locale ||
        old.maxLines != value.maxLines ||
        old.minScale != value.minScale ||
        old.oneLineScale != value.oneLineScale) {
      markNeedsLayout();
    }
  }

  double _scale = 1;

  double _scaleFor(double maxWidth, [double maxHeight = double.infinity]) =>
      FitLabel.layout(
        text: _config.text,
        style: _config.style,
        textDirection: _config.textDirection,
        textScaler: _config.textScaler,
        locale: _config.locale,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        maxLines: _config.maxLines,
        minScale: _config.minScale,
        oneLineScale: _config.oneLineScale,
      ).scale;

  BoxConstraints _childConstraints(BoxConstraints c, double scale) =>
      BoxConstraints(
        maxWidth: c.maxWidth / scale,
        maxHeight: c.maxHeight / scale,
      );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final scale = _scaleFor(constraints.maxWidth, constraints.maxHeight);
    return constraints.constrain(
      child.getDryLayout(_childConstraints(constraints, scale)) * scale,
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    _scale = _scaleFor(constraints.maxWidth, constraints.maxHeight);
    child.layout(_childConstraints(constraints, _scale), parentUsesSize: true);
    size = constraints.constrain(child.size * _scale);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      (child?.getMinIntrinsicWidth(height) ?? 0) * _config.minScale;

  @override
  double computeMinIntrinsicHeight(double width) {
    final scale = _scaleFor(width);
    return (child?.getMinIntrinsicHeight(width / scale) ?? 0) * scale;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final scale = _scaleFor(width);
    return (child?.getMaxIntrinsicHeight(width / scale) ?? 0) * scale;
  }

  Matrix4 get _transform => Matrix4.diagonal3Values(_scale, _scale, 1);

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    if (_scale == 1) {
      layer = null;
      context.paintChild(child, offset);
      return;
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      (context, offset) => context.paintChild(child, offset),
      oldLayer: layer is TransformLayer ? layer! as TransformLayer : null,
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_transform);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return result.addWithPaintTransform(
      transform: _transform,
      position: position,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }
}
