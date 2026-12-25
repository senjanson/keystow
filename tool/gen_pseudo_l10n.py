#!/usr/bin/env python3
"""生成测试用的假语言：每条英文文案拉长 40%，用来检查布局装不装得下长译文。

新增或改了文案后，在项目根目录运行：python3 tool/gen_pseudo_l10n.py
"""
import re

SRC = 'lib/l10n/generated/app_localizations.dart'
OUT = 'test/support/pseudo_localizations.dart'

src = open(SRC).read()
body = src[src.index('abstract class AppLocalizations'):src.index('class _AppLocalizationsDelegate')]
getters = re.findall(r'^  String get (\w+);', body, re.M)
methods = re.findall(r'^  String (\w+)\(([^;]*?)\);', body, re.M | re.S)

lines = [
    '// 由 tool/gen_pseudo_l10n.py 生成，不要手改。',
    '// ignore_for_file: type=lint',
    "import 'package:flutter/widgets.dart';",
    "import 'package:intl/intl.dart' as intl;" if any('intl.' in p for _, p in methods) else None,
    "import 'package:password_vault/l10n/generated/app_localizations.dart';",
    "import 'package:password_vault/l10n/generated/app_localizations_en.dart';",
    "import 'package:password_vault/l10n/line_break.dart';",
    '',
    '/// 拉长 40%：重复原文里的词，保留空格，能正常折行。',
    '///',
    '/// [pseudoOn] 关着时原样返回，测试在同一个界面上来回切换。',
    'bool pseudoOn = false;',
    '',
    '/// 拉长过的文案，用来区分界面文案和用户自己的内容。',
    'final Set<String> pseudoTexts = {};',
    '',
    '/// 设了就改用这种真实语言的文案（[pseudoOn] 关着时才生效），检查真实译文排不排得下。',
    'Locale? realLocale;',
    '',
    '/// 和 App 一样给韩文、日文加上断行处理',
    'final Map<Locale, AppLocalizations> _realCache = {};',
    '',
    'String _real(String original, String Function(AppLocalizations) pick) {',
    '  final locale = realLocale;',
    '  if (locale == null) return original;',
    '  final r = pick(_realCache.putIfAbsent(',
    '      locale, () => wrapLineBreak(lookupAppLocalizations(locale))));',
    '  if (r.isNotEmpty) pseudoTexts.add(r);',
    '  return r;',
    '}',
    '',
    'String _long(String s, String original) {',
    '  if (!pseudoOn) return original;',
    '  final r = _stretch(s);',
    '  if (r.isNotEmpty) pseudoTexts.add(r);',
    '  return r;',
    '}',
    '',
    'String _stretch(String s) {',
    "  final words = s.split(' ').where((w) => w.isNotEmpty).toList();",
    '  if (words.isEmpty) return s;',
    '  final target = (s.length * 1.4).ceil();',
    '  final b = StringBuffer(s);',
    '  // 单个词也变长：德语这类语言的长词中间不能折行',
    "  if (words.length == 1) return s + 'e' * (target - s.length);",
    '  for (var i = 0; b.length < target; i++) {',
    "    b.write(' ${words[i % words.length]}');",
    '  }',
    '  return b.toString();',
    '}',
    '',
    'class PseudoLocalizations extends AppLocalizationsEn {',
    '  final AppLocalizations original;',
    '  PseudoLocalizations(this.original);',
]
for g in getters:
    if g == 'localeName':
        continue
    lines += ['  @override', f'  String get {g} =>',
              f'      _real(_long(super.{g}, original.{g}), (l) => l.{g});']
for name, params in methods:
    params = re.sub(r'\s+', ' ', params).strip()
    args = ', '.join(p.split()[-1] for p in params.rstrip(',').split(',') if p.strip())
    lines += ['  @override', f'  String {name}({params}) =>',
              f'      _real(_long(super.{name}({args}), original.{name}({args})),',
              f'          (l) => l.{name}({args}));']
lines += [
    '}',
    '',
    'class PseudoDelegate extends LocalizationsDelegate<AppLocalizations> {',
    '  const PseudoDelegate();',
    '  @override',
    '  bool isSupported(Locale locale) =>',
    '      AppLocalizations.delegate.isSupported(locale);',
    '  @override',
    '  Future<AppLocalizations> load(Locale locale) => AppLocalizations.delegate',
    '      .load(locale)',
    # 和 App 一样给韩文、日文加上断行处理，截图检查才看得到真实的换行
    '      .then((l) => PseudoLocalizations(wrapLineBreak(l)));',
    '  @override',
    '  bool shouldReload(PseudoDelegate old) => false;',
    '}',
    '',
]
open(OUT, 'w').write('\n'.join(l for l in lines if l is not None))
print(f'{len(getters) + len(methods)} 条文案')
