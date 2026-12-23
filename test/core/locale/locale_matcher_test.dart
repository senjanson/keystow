import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/core/locale/locale_matcher.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

/// 'zh-Hant-TW' 这类写法转成 Locale
Locale _parse(String tag) {
  String? script;
  String? country;
  final parts = tag.split('-');
  for (final part in parts.skip(1)) {
    part.length == 4 ? script = part : country = part;
  }
  return Locale.fromSubtags(
    languageCode: parts.first,
    scriptCode: script,
    countryCode: country,
  );
}

void main() {
  // 简体沿用 'zh'，和现有 app_zh.arb 一致
  final planned = [
    'zh', 'zh-Hant', 'en', 'ja', 'ko', 'de', 'fr', //
    'es', 'it', 'pt-BR', 'ru', 'tr', 'vi', 'ar',
  ].map(_parse).toList();

  void check(String name, List<Locale> supported, Map<String, String> cases) {
    group(name, () {
      cases.forEach((system, expected) {
        test('$system → $expected', () {
          final preferred = system.split(' ').map(_parse).toList();
          expect(matchLocale(preferred, supported), _parse(expected));
        });
      });

      test('系统没给语言时用英文', () {
        expect(matchLocale(null, supported), kFallbackLocale);
        expect(matchLocale(const [], supported), kFallbackLocale);
      });
    });
  }

  check('当前列表', AppLocalizations.supportedLocales, {
    'zh': 'zh',
    'zh-CN': 'zh',
    'zh-Hans-CN': 'zh',
    'zh-Hant-TW': 'zh',
    'zh-TW': 'zh',
    'zh-HK': 'zh',
    'zh-MO': 'zh',
    'en': 'en',
    'en-GB': 'en',
    'fr': 'en',
    'pt-PT': 'en',
    'ar-EG': 'en',
    'de-AT': 'en',
    // 第一语言不支持时看第二语言
    'fr-FR zh-Hans-CN en-US': 'zh',
    'fr-FR en-US zh-Hans-CN': 'en',
  });

  check('14 种语言', planned, {
    'zh': 'zh',
    'zh-CN': 'zh',
    'zh-SG': 'zh',
    'zh-Hans-CN': 'zh',
    'zh-Hans-HK': 'zh',
    'zh-Hant': 'zh-Hant',
    'zh-Hant-TW': 'zh-Hant',
    'zh-TW': 'zh-Hant',
    'zh-HK': 'zh-Hant',
    'zh-MO': 'zh-Hant',
    'en-GB': 'en',
    'fr': 'fr',
    'fr-CA': 'fr',
    'pt': 'pt-BR',
    'pt-BR': 'pt-BR',
    'pt-PT': 'pt-BR',
    'ar-EG': 'ar',
    'de-AT': 'de',
    'es-419': 'es',
    'ja-JP': 'ja',
    'nl-NL': 'en',
    'nl-NL ko-KR en-US': 'ko',
  });

  test('简体写成 zh-Hans 时结果一样', () {
    final supported = ['en', 'zh-Hant', 'zh-Hans'].map(_parse).toList();
    expect(matchLocale([_parse('zh-CN')], supported), _parse('zh-Hans'));
    expect(matchLocale([_parse('zh')], supported), _parse('zh-Hans'));
    expect(matchLocale([_parse('zh-HK')], supported), _parse('zh-Hant'));
  });
}
