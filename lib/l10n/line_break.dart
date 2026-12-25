import 'package:flutter/widgets.dart';

import 'app_localizations_line_break.g.dart';
import 'generated/app_localizations.dart';

/// 韩文、日文 App 文案的换行规则。
///
/// Flutter 的排版按 Unicode 默认规则换行：韩文每个音节之间都能断（“동기／화”），
/// 日文小假名、长音也能落在行首（“セキュリテ／ィ”），也没有 CSS 的
/// `word-break: keep-all` 或禁则设置可用。这里在显示前往文案里插入
/// U+2060 WORD JOINER（零宽、不可见，意思是“这里不许断行”）：
///
/// - 韩文：同一个词里的字之间都插，只留空格处可断（空格后紧跟“.”时另插
///   U+200B 把断点补回来）。整词比一行还长时，
///   排版引擎会退回按字强行断开，不会溢出。
/// - 日文：行首禁则字符（小假名、长音、句读点、闭括号等）前面插；句末最后
///   两个字绑在一起，避免最后一行只剩一个字。
///
/// ARB 源文件不动。替换在本地化加载层做（见 [LineBreakLocalizationsDelegate]），
/// 只影响 `AppLocalizations` 给出的 App 自己的文案；带参数的文案里，参数
/// （用户输入的名称、错误信息等）原样放回，不插字符。
const wordJoiner = '\u2060';

/// U+200B ZERO WIDTH SPACE：零宽，这里允许断行。
const zeroWidthSpace = '\u200B';

/// 按语言取换行处理函数。不需要处理的语言返回 null。
String Function(String)? lineBreakFixerFor(String localeName) {
  final lang = localeName.split(RegExp('[_-]')).first;
  return switch (lang) {
    'ko' => koreanKeepAll,
    'ja' => japaneseKinsoku,
    _ => null,
  };
}

/// 去掉插入的 U+2060、U+200B，取回原文（需要拿文案当数据用时）。
String stripLineBreakHints(String s) =>
    s.replaceAll(wordJoiner, '').replaceAll(zeroWidthSpace, '');

// ---------------------------------------------------------------------------
// 韩文

bool _isHangul(int c) =>
    (c >= 0xAC00 && c <= 0xD7A3) || // 音节
    (c >= 0x1100 && c <= 0x11FF) || // 字母
    (c >= 0x3130 && c <= 0x318F) || // 兼容字母
    (c >= 0xA960 && c <= 0xA97F) ||
    (c >= 0xD7B0 && c <= 0xD7FF);

final _wordChar = RegExp(r'[\p{L}\p{N}\p{M}\p{Co}]', unicode: true);

bool _isWordChar(String ch) => _wordChar.hasMatch(ch);

/// 韩文在 keep-all 规则下（把韩文当成拉丁字母看）额外禁止的断点：
/// 韩文紧跟的开括号前、闭括号、百分号和斜杠等紧跟韩文时的后面。
const _koNoBreakBefore = '([{<“‘「『';
const _koNoBreakAfter = ')]}>%”’」』.,/';

/// 韩文：只在空格处换行，近似 CSS `word-break: keep-all`。
String koreanKeepAll(String s) {
  if (s.isEmpty) return s;
  final chars = s.runes.map(String.fromCharCode).toList();
  final out = StringBuffer(chars.first);
  for (var i = 1; i < chars.length; i++) {
    final a = chars[i - 1];
    final b = chars[i];
    if (_koJoin(a, b)) {
      out.write(wordJoiner);
    } else if (a == ' ' &&
        b == '.' &&
        i + 1 < chars.length &&
        _isWordChar(chars[i + 1])) {
      // Unicode 规则里空格后面紧跟“.”时不许断（“암호화된 .json으로”）。
      // 以前靠韩文字之间的断点兜底，现在词内不能断了，整段会被从中间强行拆开。
      // 插 U+200B 零宽空格把空格处的断点补回来。
      out.write(zeroWidthSpace);
    }
    out.write(b);
  }
  return out.toString();
}

bool _koJoin(String a, String b) {
  if (a == wordJoiner || b == wordJoiner) return false;
  final ha = _isHangul(a.runes.first);
  final hb = _isHangul(b.runes.first);
  if (!ha && !hb) return false;
  if (_isWordChar(a) && _isWordChar(b)) return true;
  if (ha && _koNoBreakBefore.contains(b)) return true;
  if (hb && _koNoBreakAfter.contains(a)) return true;
  return false;
}

// ---------------------------------------------------------------------------
// 日文

/// 不能出现在行首的字符（JIS X 4051 行头禁则的常用部分）。
const _jaNoLineStart = 'ぁぃぅぇぉっゃゅょゎゕゖァィゥェォッャュョヮヵヶ'
    'ㇰㇱㇲㇳㇴㇵㇶㇷㇸㇹㇺㇻㇼㇽㇾㇿ'
    'ーゝゞヽヾ々〻'
    '、。，．,.・：；:;'
    '」』）］｝〕〉》】〙〗)]}'
    '！？!?‼⁇⁈⁉…‥'
    '゛゜';

/// 句子结束的位置：最后两个字要绑在一起。
const _jaSentenceEnd = '。！？!?\n';

/// 句末向前跳过的字符（闭括号、句读点）。
const _jaTrailing = '」』）］｝〕〉》】)]}、。，．！？!?…‥';

bool _isJaBody(int c) =>
    (c >= 0x3040 && c <= 0x30FF) || // 平假名、片假名
    (c >= 0x31F0 && c <= 0x31FF) ||
    (c >= 0x3400 && c <= 0x4DBF) ||
    (c >= 0x4E00 && c <= 0x9FFF) ||
    (c >= 0xF900 && c <= 0xFAFF) ||
    c == 0x3005; // 々

/// 日文：行首禁则 + 句末不留单字。
String japaneseKinsoku(String s) {
  if (s.isEmpty) return s;
  final chars = s.runes.map(String.fromCharCode).toList();
  final n = chars.length;
  // joinBefore[i] = true：在 chars[i] 前插 U+2060
  final joinBefore = List<bool>.filled(n, false);

  bool canJoin(int i) {
    if (i <= 0 || i >= n) return false;
    final prev = chars[i - 1];
    final cur = chars[i];
    if (prev == wordJoiner || cur == wordJoiner) return false;
    if (prev.trim().isEmpty || cur.trim().isEmpty) return false;
    return true;
  }

  for (var i = 1; i < n; i++) {
    if (_jaNoLineStart.contains(chars[i]) && canJoin(i)) joinBefore[i] = true;
  }

  // 句末：从每个句子结束处（含字符串末尾）往前跳过闭括号和标点，
  // 把最后两个正文字符绑在一起。
  for (var end = 0; end <= n; end++) {
    if (end < n && !_jaSentenceEnd.contains(chars[end])) continue;
    var j = end - 1;
    while (j >= 0 && _jaTrailing.contains(chars[j])) {
      j--;
    }
    // j 是最后一个正文字符，j-1 是它前一个
    if (j >= 1 &&
        _isJaBody(chars[j].runes.first) &&
        _isJaBody(chars[j - 1].runes.first) &&
        canJoin(j)) {
      joinBefore[j] = true;
    }
  }

  final out = StringBuffer();
  for (var i = 0; i < n; i++) {
    if (joinBefore[i]) out.write(wordJoiner);
    out.write(chars[i]);
  }
  return out.toString();
}

// ---------------------------------------------------------------------------
// 本地化加载层

/// 带参数文案里字符串参数的占位符：私用区字符，处理完再换回参数原文。
const lineBreakArgBase = 0xE000;

final _argPattern = RegExp('[\uE000-\uE0FF]');

/// 带缓存的处理器。getter 和带参数文案的模板都是固定的几种，缓存命中率很高。
class LineBreakFixer {
  LineBreakFixer(this._fix);

  final String Function(String) _fix;
  final _cache = <String, String>{};

  String call(String s) => _cache.putIfAbsent(s, () => _fix(s));

  /// [template] 是用占位符代替字符串参数排出的文案，处理后把参数原文放回。
  String withArgs(String template, List<String> args) =>
      call(template).replaceAllMapped(_argPattern, (m) {
        final i = m[0]!.codeUnitAt(0) - lineBreakArgBase;
        return i < args.length ? args[i] : m[0]!;
      });
}

/// 代替 `AppLocalizations.delegate`：韩文、日文时在文案里插入断行控制字符。
class LineBreakLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const LineBreakLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.delegate.isSupported(locale);

  // 原委托返回 SynchronousFuture，then 之后仍是同步的，首帧就有文案，不会闪一下
  @override
  Future<AppLocalizations> load(Locale locale) =>
      AppLocalizations.delegate.load(locale).then(wrapLineBreak);

  @override
  bool shouldReload(LineBreakLocalizationsDelegate old) => false;
}

/// 按 [base] 的语言包一层换行处理；不需要处理的语言原样返回。
AppLocalizations wrapLineBreak(AppLocalizations base) {
  if (base is LineBreakAppLocalizations) return base;
  final fix = lineBreakFixerFor(base.localeName);
  if (fix == null) return base;
  return LineBreakAppLocalizations(base, LineBreakFixer(fix));
}
