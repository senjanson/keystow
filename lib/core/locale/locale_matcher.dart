import 'dart:ui';

/// 都不匹配时用的语言
const kFallbackLocale = Locale('en');

/// 从 [supported] 里挑出最合适的界面语言。
///
/// 按用户的偏好顺序逐个试系统语言，每个依次比：完全相同、语言加文字相同、语言相同。
/// 都不匹配时用 [kFallbackLocale]。参数形式和 MaterialApp 的
/// localeListResolutionCallback 一致。
Locale matchLocale(List<Locale>? preferred, Iterable<Locale> supported) {
  for (final want in preferred ?? const <Locale>[]) {
    final sameLanguage =
        supported.where((l) => l.languageCode == want.languageCode).toList();
    if (sameLanguage.isEmpty) continue;
    for (final l in sameLanguage) {
      if (l == want) return l;
    }
    final script = _scriptOf(want);
    for (final l in sameLanguage) {
      if (_scriptOf(l) == script) return l;
    }
    return sameLanguage.first;
  }
  return kFallbackLocale;
}

/// 中文没写文字时按地区推断：台、港、澳用繁体，其余用简体。
String? _scriptOf(Locale locale) {
  if (locale.scriptCode != null || locale.languageCode != 'zh') {
    return locale.scriptCode;
  }
  return const {'TW', 'HK', 'MO'}.contains(locale.countryCode)
      ? 'Hant'
      : 'Hans';
}
