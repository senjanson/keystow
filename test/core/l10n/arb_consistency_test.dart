import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

/// 每种语言的 ARB 和英文对得上：键一样、占位符一样、select 分支一样、复数类别够用。
///
/// 更细的检查（长度、标点、商店文案）在 `python3 tool/check_l10n.py`。
void main() {
  final en = _load('app_en.arb');
  final files = Directory('lib/l10n')
      .listSync()
      .map((e) => e.path.split('/').last)
      .where((n) => n.startsWith('app_') && n.endsWith('.arb') && n != 'app_en.arb')
      .toList()
    ..sort();

  test('ARB 和 supportedLocales 一一对应', () {
    expect(files.length + 1, AppLocalizations.supportedLocales.length);
  });

  for (final file in files) {
    group(file, () {
      final tr = _load(file);
      final lang = file.substring(4, file.length - 4).replaceAll('_', '-');

      test('键和英文完全一致', () {
        expect(_keys(tr), _keys(en));
      });

      test('占位符、select、复数', () {
        final problems = <String>[];
        for (final key in _keys(en)) {
          final e = _Msg.parse(en[key] as String);
          final t = _Msg.parse(tr[key] as String? ?? '');
          if (t.error != null) {
            problems.add('$key: ${t.error}');
            continue;
          }
          if (!_setEq(e.names, t.names)) {
            problems.add('$key: 占位符 ${t.names} 应为 ${e.names}');
          }
          for (final b in t.blocks) {
            final eb = e.blocks.where((x) => x.name == b.name).firstOrNull;
            if (eb == null || eb.kind != b.kind) {
              problems.add('$key: ${b.name} 在英文里不是 ${b.kind}');
              continue;
            }
            if (!b.cases.containsKey('other')) {
              problems.add('$key: ${b.name} 缺少 other');
            }
            if (b.kind == 'select') {
              if (!_setEq(b.cases.keys.toSet(), eb.cases.keys.toSet())) {
                problems.add('$key: select 分支 ${b.cases.keys} 应为 ${eb.cases.keys}');
              }
              continue;
            }
            for (final need in _requiredPlural[lang] ?? const <Set<String>>[]) {
              if (need.intersection(b.cases.keys.toSet()).isEmpty) {
                problems.add('$key: 缺少复数分支 ${need.join('/')}');
              }
            }
            b.cases.forEach((c, names) {
              final mustShow = const {'few', 'many', 'other'}.contains(c) ||
                  (const {'one', '=1'}.contains(c) && _oneNeedsNumber.contains(lang));
              if (mustShow && !names.contains(b.name)) {
                problems.add('$key: ${b.name} 的 $c 分支要写出 {${b.name}}');
              }
            });
          }
        }
        expect(problems, isEmpty);
      });

      test('每条复数文案在各种数量下都能生成', () async {
        final parts = lang.split('-');
        final loc = await AppLocalizations.delegate.load(Locale.fromSubtags(
          languageCode: parts.first,
          scriptCode: parts.length > 1 ? parts[1] : null,
        ));
        for (final n in const [0, 1, 2, 3, 5, 11, 21, 101]) {
          // 阿拉伯语 0、1、2 习惯用词说（“没有条目”“一个条目”“两个条目”），不写数字
          if (!(lang == 'ar' && n <= 2)) {
            expect(loc.vaultListItemCount(n), contains('$n'));
          }
          expect(loc.authLockWaitSeconds(n), isNotEmpty);
          expect(loc.catCountLabel(n), isNotEmpty);
          expect(loc.vaultDetailPasswordHistoryShow(n), isNotEmpty);
          expect(loc.vaultListHealthReused(n), isNotEmpty);
          expect(loc.settingsImportBitwardenSuccess(n, '', ''), isNotEmpty);
        }
      });
    });
  }
}

/// 这些语言的 one 类别不只对应 1（法、葡含 0，俄含 21、31…），one 分支必须写出数字
const _oneNeedsNumber = {'fr', 'pt', 'ru'};

const _requiredPlural = {
  'ru': [
    {'one', '=1'},
    {'few'},
    {'many'},
    {'other'},
  ],
  'ar': [
    {'zero', '=0'},
    {'one', '=1'},
    {'two', '=2'},
    {'few'},
    {'many'},
    {'other'},
  ],
};

Map<String, dynamic> _load(String name) =>
    jsonDecode(File('lib/l10n/$name').readAsStringSync()) as Map<String, dynamic>;

List<String> _keys(Map<String, dynamic> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toList()..sort();

bool _setEq(Set<String> a, Set<String> b) =>
    a.length == b.length && a.containsAll(b);

class _Block {
  final String kind;
  final String name;

  /// 分支名 → 分支里出现的占位符
  final Map<String, Set<String>> cases;
  _Block(this.kind, this.name, this.cases);
}

/// 最小的 ICU 解析：只认占位符、plural、select，和 gen-l10n 关闭转义时的写法一致
class _Msg {
  final Set<String> names = {};
  final List<_Block> blocks = [];
  String? error;

  static _Msg parse(String s) {
    final m = _Msg();
    try {
      final end = m._parse(s, 0, m.names, top: true);
      if (end != s.length) m.error = '多了一个 }';
    } on FormatException catch (e) {
      m.error = e.message;
    }
    return m;
  }

  int _parse(String s, int i, Set<String> out, {required bool top}) {
    while (i < s.length) {
      final c = s[i];
      if (c == '}') {
        if (top) return i;
        return i + 1;
      }
      if (c != '{') {
        i++;
        continue;
      }
      final close = s.indexOf('}', i);
      final comma = s.indexOf(',', i);
      if (close < 0) throw const FormatException('{ 没有闭合');
      if (comma < 0 || comma > close) {
        final name = s.substring(i + 1, close).trim();
        if (!RegExp(r'^\w+$').hasMatch(name)) {
          throw FormatException('占位符名不对：{$name}');
        }
        out.add(name);
        i = close + 1;
        continue;
      }
      final name = s.substring(i + 1, comma).trim();
      final head = RegExp(r'^\s*(plural|select)\s*,').firstMatch(s.substring(comma + 1));
      if (head == null) throw FormatException('{$name, …} 不是 plural 或 select');
      out.add(name);
      i = comma + 1 + head.end;
      final cases = <String, Set<String>>{};
      while (true) {
        final m = RegExp(r'^\s*([=\w]+)\s*\{').firstMatch(s.substring(i));
        if (m == null) break;
        final sub = <String>{};
        i = _parse(s, i + m.end, sub, top: false);
        cases[m.group(1)!] = sub;
        out.addAll(sub);
      }
      final end = RegExp(r'^\s*\}').firstMatch(s.substring(i));
      if (end == null) throw FormatException('$name 没有正确结束');
      i += end.end;
      blocks.add(_Block(head.group(1)!, name, cases));
    }
    if (!top) throw const FormatException('分支没有闭合');
    return i;
  }
}
