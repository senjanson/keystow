import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/theme/app_theme.dart';
import 'package:password_vault/core/theme/app_text.dart';
import 'package:password_vault/core/theme/keywall_skin.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import 'pseudo_localizations.dart';

/// 设计稿的画布大小（逻辑像素）
const kDesignSize = Size(402, 874);

/// 给测试加载真实字体，量出来的字宽和真机一致。
///
/// 测试环境没有系统中文字体：设了环境变量 `SHOT_CJK_FONT`（中日韩 ttf 路径，多个用 `:`
/// 分隔，例如简中、日、韩各一个）就用它们顶替，没设时中文显示成方块，字宽仍是 1em。
/// 西里尔、越南文回退到 Geologica，阿拉伯文回退到阿拉伯标题字体，字宽和真机接近。
Future<void> loadAppFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  Future<void> load(String family, Iterable<String> paths) async {
    final loader = FontLoader(family);
    for (final p in paths) {
      loader.addFont(
        File(p).readAsBytes().then((b) => ByteData.sublistView(b)),
      );
    }
    await loader.load();
  }

  final fonts = Directory('assets/fonts')
      .listSync()
      .map((e) => e.path)
      .where((p) => p.endsWith('.ttf'))
      .toList()
    ..sort();
  for (final (family, prefix) in [
    (kUiFamily, 'Figtree'),
    (kMonoFamily, 'JetBrainsMono'),
    (kTitleScFamily, 'KeystowTitleSC'),
    (kTitleTcFamily, 'KeystowTitleTC'),
    (kTitleJpFamily, 'KeystowTitleJP'),
    (kTitleKrFamily, 'KeystowTitleKR'),
    (kTitleArFamily, 'KeystowTitleAR'),
    (kCyrVietFamily, 'Geologica'),
  ]) {
    await load(
        family, fonts.where((p) => p.split('/').last.startsWith(prefix)));
  }
  final root = Platform.environment['FLUTTER_ROOT'];
  final icons =
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  if (File(icons).existsSync()) await load('MaterialIcons', [icons]);
  for (final (i, path) in _cjkFonts.indexed) {
    await load('$_cjkFamily$i', [path]);
  }
}

const _cjkFamily = 'ShotCjk';

final _cjkFonts = (Platform.environment['SHOT_CJK_FONT'] ?? '')
    .split(':')
    .where((p) => p.isNotEmpty)
    .toList();

/// 截图用的主题：和 App 相同，只多几个回退字体（见 [loadAppFonts]）。
ThemeData shotTheme({required bool dark}) {
  final t = AppTheme.fromSkin(dark ? keywallDark : keywallLight);
  return t.copyWith(
    textTheme: t.textTheme.apply(fontFamilyFallback: [
      kCyrVietFamily,
      kTitleArFamily,
      for (var i = 0; i < _cjkFonts.length; i++) '$_cjkFamily$i',
    ]),
  );
}

/// 把屏幕设成设计稿大小，安全区按有灵动岛的 iPhone 给。
void useDesignScreen(WidgetTester tester, {Size size = kDesignSize}) {
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = size * 2
    ..padding = const FakeViewPadding(top: 62 * 2, bottom: 34 * 2)
    ..viewPadding = const FakeViewPadding(top: 62 * 2, bottom: 34 * 2);
  addTearDown(tester.view.reset);
}

/// 截图测试用的语言包：平时和 App 一样，[saveShot] 检查长译文时临时切到假语言。
const shotLocalizations = <LocalizationsDelegate<dynamic>>[
  PseudoDelegate(),
  GlobalMaterialLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
];

TextDirection? _forcedDirection;

/// 截图测试的 `Directionality` 都经过这里，[saveShot] 检查时临时换成从右往左。
TextDirection shotDirection(TextDirection direction) =>
    _forcedDirection ?? direction;

/// 把当前画面过一遍两种假语言，确认没有溢出、文案没有被截断；
/// 设了环境变量 `SHOT_DIR` 时先存成 `<name>.png`。
///
/// 设了 `SHOT_LOCALES`（`all`，或用逗号分隔的语言，如 `de,ru,ar`）时，再用这些真实语言的
/// 译文各排一遍；`SHOT_PSEUDO` 同时设了就把每种语言存成 `<name>__<语言>.png`。
Future<void> saveShot(WidgetTester tester, String name) async {
  await _capture(tester, name);
  expect(await brokenBorderCorners(tester), isEmpty, reason: name);
  await _checkPseudo(tester, name, 'long', TextDirection.ltr);
  await _checkPseudo(tester, name, 'long_rtl', TextDirection.rtl);
  for (final locale in _realLocales) {
    await _checkPseudo(
      tester,
      name,
      locale.toLanguageTag(),
      locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      real: locale,
    );
  }
}

final List<Locale> _realLocales = () {
  final want = Platform.environment['SHOT_LOCALES'];
  if (want == null || want.isEmpty) return const <Locale>[];
  final all = AppLocalizations.supportedLocales;
  if (want == 'all') return all;
  final tags = want.split(',').map((t) => t.trim()).toSet();
  return all.where((l) => tags.contains(l.toLanguageTag())).toList();
}();

/// 找出圆角边框缺角的地方：四条边画出来了，拐角却被外层裁掉或盖住。
///
/// 比较每个角弧线中点和相邻两条边中点的颜色。边本身没露出来（滚出屏幕、被盖住）的
/// 角不算；半透明和细于 1.5 的描边看不准，也不算。
Future<List<String>> brokenBorderCorners(WidgetTester tester) async {
  final boxes = <(Rect, double, Border)>[];
  for (final e in find.byType(DecoratedBox).evaluate()) {
    final d = (e.widget as DecoratedBox).decoration;
    if (d is! BoxDecoration) continue;
    final (border, radius) = (d.border, d.borderRadius);
    if (border is! Border || !border.isUniform) continue;
    if (radius is! BorderRadius || border.top.width < 1.5) continue;
    if (border.top.color.a < .9) continue;
    final box = e.renderObject! as RenderBox;
    boxes.add((
      MatrixUtils.transformRect(
        box.getTransformTo(null),
        Offset.zero & box.size,
      ),
      radius.topLeft.x,
      border,
    ));
  }
  if (boxes.isEmpty) return const [];

  final size = tester.view.physicalSize;
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  final pixels = await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & size);
    return image.toByteData();
  });
  final ratio = tester.view.devicePixelRatio;
  List<int>? colorAt(Offset p) {
    final x = p.dx.floor(), y = p.dy.floor();
    if (x < 0 || y < 0 || x >= size.width || y >= size.height) return null;
    final i = (y * size.width.toInt() + x) * 4;
    return [for (var k = 0; k < 3; k++) pixels!.getUint8(i + k)];
  }

  bool same(List<int>? a, Color c) {
    if (a == null) return false;
    final b = [c.r, c.g, c.b];
    return [for (var k = 0; k < 3; k++) (a[k] - b[k] * 255).abs()]
        .every((d) => d < 40);
  }

  final broken = <String>[];
  for (final (logical, radius, border) in boxes) {
    // 图层输出的是物理像素
    final rect = Rect.fromLTRB(
      logical.left * ratio,
      logical.top * ratio,
      logical.right * ratio,
      logical.bottom * ratio,
    );
    final half = border.top.width * ratio / 2;
    final rr = radius * ratio;
    final color = border.top.color;
    final arc = (rr - half) * .70711;
    for (final (label, sx, sy) in [
      ('左上', -1, -1),
      ('右上', 1, -1),
      ('左下', -1, 1),
      ('右下', 1, 1),
    ]) {
      final x = sx < 0 ? rect.left : rect.right;
      final y = sy < 0 ? rect.top : rect.bottom;
      final horizontal = colorAt(Offset(rect.center.dx, y - sy * half));
      final vertical = colorAt(Offset(x - sx * half, rect.center.dy));
      if (!same(horizontal, color) || !same(vertical, color)) continue;
      final corner = colorAt(
        Offset(x - sx * rr + sx * arc, y - sy * rr + sy * arc),
      );
      if (!same(corner, color)) broken.add('$label角缺边：$logical');
    }
  }
  return broken;
}

Future<void> _checkPseudo(
  WidgetTester tester,
  String name,
  String suffix,
  TextDirection direction, {
  Locale? real,
}) async {
  expect(tester.takeException(), isNull, reason: name);
  void rebuildAll() {
    void visit(Element e) {
      e.markNeedsBuild();
      e.visitChildren(visit);
    }

    visit(tester.binding.rootElement!);
  }

  try {
    pseudoOn = real == null;
    realLocale = real;
    debugTextLocale = real;
    pseudoTexts.clear();
    _forcedDirection = direction;
    rebuildAll();
    await tester.pump();
    await tester.pump();
    final problems = <String>[
      if (tester.takeException() case final Object e)
        e.toString().split('\n').take(3).join(' '),
    ];
    // 输入框里的灰色提示，假语言放不下时截断是正常的；真实译文不许截断
    final hints = {
      for (final e in find.byType(InputDecorator).evaluate())
        (e.widget as InputDecorator).decoration.hintText,
    };
    // 只看露在外面的页面，被上层页面盖住的不参与排版
    for (final e in find.byType(RichText).evaluate()) {
      final o = e.renderObject;
      if (o is! RenderParagraph || o.debugNeedsLayout) continue;
      if (!o.didExceedMaxLines) continue;
      final text = o.text.toPlainText();
      // 用户自己的标题、用户名允许截断，界面文案不允许
      if ((real != null || !hints.contains(text)) && pseudoTexts.any(text.contains)) {
        problems.add('截断：$text');
      }
    }
    // 真实译文：西文单词不能从中间断开（“Handlungsbeda / rf”）
    if (real != null) {
      for (final e in find.byType(RichText).evaluate()) {
        final o = e.renderObject;
        if (o is! RenderParagraph || o.debugNeedsLayout) continue;
        final text = o.text.toPlainText();
        if (!pseudoTexts.any(text.contains)) continue;
        if (_brokenWord(o) case final w?) problems.add('单词被拆开：$w 〔${text.length > 40 ? text.substring(0, 40) : text}｜宽 ${o.constraints.maxWidth.toStringAsFixed(1)}｜字号 ${o.text.style?.fontSize}〕');
      }
    }
    if (Platform.environment['SHOT_PSEUDO'] != null) {
      await _capture(tester, '${name}__$suffix');
    }
    if (Platform.environment['PSEUDO_REPORT'] case final path?) {
      // 一次收齐全部问题，不在第一处停下
      for (final p in problems) {
        File(path)
            .writeAsStringSync('$name $suffix: $p\n', mode: FileMode.append);
      }
    } else {
      expect(problems, isEmpty, reason: '$name $suffix');
    }
  } finally {
    pseudoOn = false;
    realLocale = null;
    debugTextLocale = null;
    _forcedDirection = null;
    rebuildAll();
    await tester.pump();
    await tester.pump();
    tester.takeException();
  }
}

/// 找出被从中间拆到两行的单词，返回“前半 / 后半”；没有就返回 null。
/// 中日文、泰文可以在字之间换行，不算；韩文按词换行，算。
String? _brokenWord(RenderParagraph o) {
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
        r'[\u0E00-\u0E7F\u3040-\u30FF\u3400-\u9FFF\uF900-\uFAFF]');
    final lines = painter.computeLineMetrics();
    var start = 0;
    for (var i = 0; i < lines.length - 1; i++) {
      final range = painter.getLineBoundary(TextPosition(offset: start));
      final end = range.end;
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

Future<void> _capture(WidgetTester tester, String name) async {
  final dir = Platform.environment['SHOT_DIR'];
  if (dir == null) return;
  await tester.runAsync(() async {
    // 等图片资源解码完再画一帧
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e, onError: (_, __) {});
    }
  });
  await tester.pump();
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  await tester.runAsync(() async {
    final image = await layer.toImage(
      Offset.zero & tester.view.physicalSize,
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(data!.buffer.asUint8List());
  });
}
