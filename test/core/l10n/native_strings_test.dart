import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// iOS 权限说明、自动填充扩展、Android 文案在每种语言里都齐全，占位符和英文一致。
/// 文件由 `python3 tool/apply_native_l10n.py <译文目录>` 生成。
void main() {
  final format = RegExp(r'%(?:\d+\$)?[@sd]');
  List<String> formats(String s) => format.allMatches(s).map((m) => m[0]!).toList()..sort();

  Map<String, String> strings(String path) => {
        for (final m in RegExp(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', multiLine: true)
            .allMatches(File(path).readAsStringSync()))
          m[1]!: m[2]!,
      };

  Map<String, String> androidStrings(String path) => {
        for (final m in RegExp(r'<string name="(\w+)">(.*?)</string>')
            .allMatches(File(path).readAsStringSync()))
          m[1]!: m[2]!,
      };

  List<String> lprojs(String dir) => Directory(dir)
      .listSync()
      .map((e) => e.path.split('/').last)
      .where((n) => n.endsWith('.lproj') && n != 'Base.lproj')
      .map((n) => n.substring(0, n.length - 6))
      .toList()
    ..sort();

  void same(Map<String, String> want, Map<String, String> got, String where) {
    expect(got.keys.toSet(), want.keys.toSet(), reason: where);
    want.forEach((k, v) {
      expect(formats(got[k]!), formats(v), reason: '$where $k');
      expect(got[k]!.trim(), isNotEmpty, reason: '$where $k');
    });
  }

  const languages = 14;

  test('主 App 权限说明', () {
    final all = lprojs('ios/Runner');
    expect(all, hasLength(languages));
    final en = strings('ios/Runner/en.lproj/InfoPlist.strings');
    for (final l in all) {
      final got = strings('ios/Runner/$l.lproj/InfoPlist.strings');
      same(en, got, 'Runner/$l');
      expect(got['CFBundleDisplayName'], 'Keystow', reason: l);
    }
  });

  test('自动填充扩展', () {
    final all = lprojs('ios/AutofillExtension');
    expect(all, hasLength(languages));
    final swift = File('ios/AutofillExtension/AutofillStrings.swift').readAsStringSync();
    final enText = {
      for (final m in RegExp(r'"(autofill\.[^"]+)",\s*value:\s*"((?:[^"\\]|\\.)*)"').allMatches(swift))
        m[1]!: m[2]!,
    };
    final enPlist = strings('ios/AutofillExtension/en.lproj/InfoPlist.strings');
    for (final l in all) {
      same(enPlist, strings('ios/AutofillExtension/$l.lproj/InfoPlist.strings'), 'Ext/$l');
      if (l == 'en') continue;
      same(enText, strings('ios/AutofillExtension/$l.lproj/Localizable.strings'), 'Ext/$l');
    }
  });

  test('Info.plist 和 Xcode 工程登记了全部语言', () {
    final all = lprojs('ios/Runner');
    final pbx = File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync();
    final regions = RegExp(r'knownRegions = \((.*?)\);', dotAll: true).firstMatch(pbx)![1]!;
    for (final plist in ['ios/Runner/Info.plist', 'ios/AutofillExtension/Info.plist']) {
      final text = File(plist).readAsStringSync();
      final declared = RegExp(r'<key>CFBundleLocalizations</key>\s*<array>(.*?)</array>', dotAll: true)
          .firstMatch(text)![1]!;
      for (final l in all) {
        expect(declared, contains('<string>$l</string>'), reason: '$plist $l');
      }
    }
    for (final l in all) {
      expect(regions, contains(l.contains('-') ? '"$l"' : l), reason: l);
      // 英文用 AutofillStrings.swift 里的默认值，没有 Localizable.strings
      if (l == 'en') continue;
      expect(pbx, contains('path = "$l.lproj/Localizable.strings"'), reason: '$l 没登记扩展文案');
    }
  });

  test('Android 文案', () {
    final en = androidStrings('android/app/src/main/res/values/strings.xml');
    final dirs = Directory('android/app/src/main/res')
        .listSync()
        .whereType<Directory>()
        .where((d) => File('${d.path}/strings.xml').existsSync())
        .map((d) => d.path.split('/').last)
        .where((n) => n != 'values')
        .toList();
    // 简中、繁中（4 个目录）、其他 11 种
    expect(dirs, hasLength(1 + 4 + 11));
    for (final d in dirs) {
      final path = 'android/app/src/main/res/$d/strings.xml';
      final got = androidStrings(path);
      same(en, got, d);
      for (final v in got.values) {
        expect(v, isNot(matches(RegExp(r"(?<!\\)'"))), reason: '$d 撇号要转义：$v');
        expect(v, isNot(matches(RegExp(r'&(?!amp;|lt;|gt;|quot;|apos;)|<'))), reason: '$d: $v');
      }
    }
    final xml = File('android/app/src/main/res/xml/locales_config.xml').readAsStringSync();
    expect(RegExp('<locale ').allMatches(xml), hasLength(languages));
  });
}
