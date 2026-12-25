import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/l10n/app_localizations_line_break.g.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';
import 'package:password_vault/l10n/line_break.dart';

/// 韩文只在空格处换行、日文行首禁则（见 lib/l10n/line_break.dart）。
///
/// 排版检查直接用 ARB 里的真实文案，在一串窄宽度下排版，逐行看断点。
/// 每组都先确认“不处理时确实会断错”，证明检查本身有效。
void main() {
  const style = TextStyle(fontSize: 14);
  final widths = [for (var w = 56.0; w <= 240; w += 8) w];

  group('韩文', () {
    final strings = _plainMessages('app_ko.arb');

    test('不处理时会在词中间断开（检查有效）', () {
      final bad = _koViolations(strings.take(200), widths, style, (s) => s);
      expect(bad, isNotEmpty);
    });

    test('处理后只在空格处换行', () {
      final bad = _koViolations(strings, widths, style, koreanKeepAll);
      expect(bad, isEmpty, reason: bad.take(20).join('\n'));
    });

    test('报告里的例子', () {
      for (final s in [
        '백업 및 동기화',
        '해당 로그인의 현재 코드를 복사해요',
        '폴더가 앱 샌드박스 안에 있어요'
      ]) {
        expect(_koViolations([s], widths, style, koreanKeepAll), isEmpty);
        expect(stripLineBreakHints(koreanKeepAll(s)), s);
      }
    });

    test('整词比一行还长时照样强行断开，不溢出', () {
      final s = koreanKeepAll('비밀번호관리자설정백업동기화');
      final p = _layout(s, 40, style);
      expect(p.computeLineMetrics().length, greaterThan(1));
      expect(p.width, lessThanOrEqualTo(40));
      p.dispose();
    });

    test('括号、数字和韩文黏在一起', () {
      expect(koreanKeepAll('3개'), '3$wordJoiner개');
      expect(koreanKeepAll('기능(선택)을'),
          '기$wordJoiner능$wordJoiner(선$wordJoiner택)$wordJoiner을');
      expect(koreanKeepAll('a b'), 'a b');
      expect(koreanKeepAll('Keystow 앱'), 'Keystow 앱');
    });
  });

  group('日文', () {
    final strings = _plainMessages('app_ja.arb');

    test('不处理时会有小假名、长音落在行首（检查有效）', () {
      final bad = _jaViolations(strings, widths, style, (s) => s);
      expect(bad, isNotEmpty);
    });

    test('处理后行首没有禁则字符', () {
      final bad = _jaViolations(strings, widths, style, japaneseKinsoku);
      expect(bad, isEmpty, reason: bad.take(20).join('\n'));
    });

    test('报告里的例子', () {
      for (final s in [
        'セキュリティ',
        'スクリーンショットを許可',
        'パスワードが違います。もう一度お試しください',
      ]) {
        expect(_jaViolations([s], widths, style, japaneseKinsoku), isEmpty);
        expect(stripLineBreakHints(japaneseKinsoku(s)), s);
      }
    });

    test('句末最后两个字绑在一起，不留单字成行', () {
      expect(japaneseKinsoku('お試しください'), 'お試しくださ$wordJoinerい');
      expect(japaneseKinsoku('保存します。'), '保存しま$wordJoinerす$wordJoiner。');
      expect(japaneseKinsoku('「設定」'), '「設$wordJoiner定$wordJoiner」');
      for (final w in widths) {
        final lines =
            _lines(japaneseKinsoku('パスワードが違います。もう一度お試しください'), w, style);
        for (final l in lines) {
          expect(stripLineBreakHints(l).trim().runes.length, greaterThan(1),
              reason: '宽 $w：$lines');
        }
      }
    });
  });

  group('本地化加载层', () {
    Future<AppLocalizations> load(String lang) =>
        const LineBreakLocalizationsDelegate().load(Locale(lang));

    test('韩文、日文包一层，其他语言原样', () async {
      expect(await load('ko'), isA<LineBreakAppLocalizations>());
      expect(await load('ja'), isA<LineBreakAppLocalizations>());
      for (final l in ['en', 'zh', 'de', 'ar']) {
        expect(await load(l), isNot(isA<LineBreakAppLocalizations>()));
      }
    });

    test('文案插了字符，去掉后和原文一致', () async {
      final ko = await load('ko');
      final raw = (ko as LineBreakAppLocalizations).base;
      expect(ko.settingsAutofillCopyCodeDetail, contains(wordJoiner));
      expect(stripLineBreakHints(ko.settingsAutofillCopyCodeDetail),
          raw.settingsAutofillCopyCodeDetail);
      expect(ko.localeName, raw.localeName);
    });

    test('字符串参数原样放回，不插字符', () async {
      final ko = await load('ko');
      const arg = '가나다 라마';
      final out = ko.snackCopyFailed(arg);
      expect(out, contains(arg));
      expect(stripLineBreakHints(out),
          (ko as LineBreakAppLocalizations).base.snackCopyFailed(arg));

      final ja = await load('ja');
      const wait = '30秒ァ';
      expect(ja.authLockThrottled(wait), contains(wait));
    });

    test('复数文案照常选分支', () async {
      final ja = await load('ja') as LineBreakAppLocalizations;
      final ko = await load('ko') as LineBreakAppLocalizations;
      for (final l in [ja, ko]) {
        for (final n in [0, 1, 2, 12]) {
          expect(stripLineBreakHints(l.settingsImportSuccess(n, 'a', 'b', 'c')),
              l.base.settingsImportSuccess(n, 'a', 'b', 'c'));
        }
      }
    });

    test('分享主题保持原文', () async {
      final ko = await load('ko') as LineBreakAppLocalizations;
      expect(ko.settingsExportShareSubject, ko.base.settingsExportShareSubject);
      expect(ko.settingsExportSubject, ko.base.settingsExportSubject);
    });

    testWidgets('App 里通过 AppLocalizations.of 拿到的是处理过的文案', (tester) async {
      late AppLocalizations loc;
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('ko'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          LineBreakLocalizationsDelegate(),
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(builder: (context) {
          loc = AppLocalizations.of(context);
          return const SizedBox();
        }),
      ));
      expect(loc, isA<LineBreakAppLocalizations>());
    });
  });
}

/// ARB 里不带占位符、复数的文案。
List<String> _plainMessages(String file) {
  final map = jsonDecode(File('lib/l10n/$file').readAsStringSync())
      as Map<String, dynamic>;
  return [
    for (final e in map.entries)
      if (!e.key.startsWith('@') && e.value is String && !e.value.contains('{'))
        e.value as String,
  ];
}

TextPainter _layout(String text, double width, TextStyle style) => TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: width);

/// 排版后每一行的文字（含行尾空格、换行符、零宽空格）。
List<String> _lines(String text, double width, TextStyle style) {
  final p = _layout(text, width, style);
  final starts = <int>[];
  var offset = 0;
  while (offset < text.length) {
    starts.add(offset);
    var next = p.getLineBoundary(TextPosition(offset: offset)).end;
    if (next <= offset) next = offset + 1;
    // 行尾的空白（含换行符）算在上一行
    while (next < text.length &&
        (text[next].trim().isEmpty || text[next] == zeroWidthSpace)) {
      next++;
    }
    offset = next;
  }
  p.dispose();
  return [
    for (var i = 0; i < starts.length; i++)
      text.substring(starts[i], i + 1 < starts.length ? starts[i + 1] : null),
  ];
}

double _width(String s, TextStyle style) {
  final p = _layout(s, double.infinity, style);
  final w = p.width;
  p.dispose();
  return w;
}

/// 韩文：断点紧挨着韩文字、前一个字不是空白、所在的词又放得下一行的，算断错。
///
/// 纯拉丁部分（如 “~/Documents” 在 “/” 后断）按 Unicode 默认规则，不算。
List<String> _koViolations(Iterable<String> strings, List<double> widths,
    TextStyle style, String Function(String) fix) {
  final bad = <String>[];
  for (final raw in strings) {
    final text = fix(raw);
    for (final w in widths) {
      final lines = _lines(text, w, style);
      for (var i = 1; i < lines.length; i++) {
        final prev = stripLineBreakHints(lines[i - 1]);
        final next = stripLineBreakHints(lines[i]);
        if (prev.isEmpty || next.isEmpty) continue;
        if (prev.trim().length < prev.length) continue; // 在空白处断的
        if (!_hangul.hasMatch(prev[prev.length - 1]) &&
            !_hangul.hasMatch(next[0])) {
          continue;
        }
        // 词中间断开：整词比一行还长时允许
        final word =
            prev.split(RegExp(r'\s')).last + next.split(RegExp(r'\s')).first;
        if (_width(word, style) > w) continue;
        bad.add('宽 ${w.toInt()}：${_around(lines, i)}');
        break;
      }
    }
  }
  return bad;
}

final _hangul = RegExp('[\uac00-\ud7a3]');

const _forbiddenStart = 'ぁぃぅぇぉっゃゅょゎァィゥェォッャュョヮヵヶー、。，．」』）！？…';

/// 日文：某一行（第一行以外）以禁则字符开头，算断错。
///
/// 例外：拉丁单词连着标点（“LastPass、”）本来就不能断，整段比一行还宽时
/// 只能强行拆开。测试字体每个字母都和汉字一样宽，窄宽度下会碰到。
List<String> _jaViolations(Iterable<String> strings, List<double> widths,
    TextStyle style, String Function(String) fix) {
  final bad = <String>[];
  for (final raw in strings) {
    final text = fix(raw);
    for (final w in widths) {
      final lines = _lines(text, w, style);
      for (var i = 1; i < lines.length; i++) {
        // 上一行以换行符结束的是原文自带的段落，不算
        if (lines[i - 1].endsWith('\n')) continue;
        final first = stripLineBreakHints(lines[i]);
        if (first.isNotEmpty && _forbiddenStart.contains(first[0])) {
          final prev = stripLineBreakHints(lines[i - 1]);
          final tail = RegExp(r'[^\s\u3040-\u30ff\u3400-\u9fff]*$')
              .firstMatch(prev)![0]!;
          if (tail.isNotEmpty && _width(tail + first[0], style) > w) continue;
          bad.add('宽 ${w.toInt()}：${_around(lines, i)}');
          break;
        }
      }
    }
  }
  return bad;
}

/// 第 [i] 行开头那个断点前后的几个字，方便看哪里断错。
String _around(List<String> lines, int i) {
  final prev = stripLineBreakHints(lines[i - 1]);
  final next = stripLineBreakHints(lines[i]);
  final a = prev.length > 8 ? prev.substring(prev.length - 8) : prev;
  final b = next.length > 8 ? next.substring(0, 8) : next;
  return '…$a ／ $b…'.replaceAll('\n', '⏎');
}
