import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 设置里可选的一种界面语言。
///
/// 加新语言：在 [supported] 加一项，并添加对应的 ARB。
@immutable
class AppLocale {
  const AppLocale._(
      this.storageValue, Locale this.locale, String this.nativeName);

  const AppLocale._system()
      : storageValue = 'system',
        locale = null,
        nativeName = null;

  /// 跟随系统语言，都不匹配时用英文
  static const system = AppLocale._system();

  /// 有 ARB 的语言，顺序就是设置页里的顺序。
  ///
  /// 葡语的 ARB 是 `app_pt.arb`（内容是巴西葡语），繁中是 `app_zh_Hant.arb`。
  /// 语言名改了要重跑 `tool/subset_fonts.py`：标题字体里要有这些字。
  static const supported = [
    AppLocale._('en', Locale('en'), 'English'),
    AppLocale._('zh', Locale('zh'), '简体中文'),
    AppLocale._('zh-Hant', Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'), '繁體中文'),
    AppLocale._('ja', Locale('ja'), '日本語'),
    AppLocale._('ko', Locale('ko'), '한국어'),
    AppLocale._('de', Locale('de'), 'Deutsch'),
    AppLocale._('fr', Locale('fr'), 'Français'),
    AppLocale._('es', Locale('es'), 'Español'),
    AppLocale._('it', Locale('it'), 'Italiano'),
    AppLocale._('pt-BR', Locale('pt'), 'Português (Brasil)'),
    AppLocale._('tr', Locale('tr'), 'Türkçe'),
    AppLocale._('ru', Locale('ru'), 'Русский'),
    AppLocale._('vi', Locale('vi'), 'Tiếng Việt'),
    AppLocale._('ar', Locale('ar'), 'العربية'),
  ];

  /// 设置页的全部选项
  static const values = [system, ...supported];

  /// 存进 SharedPreferences 的值，发布后不能改
  final String storageValue;

  /// 交给 MaterialApp 的 locale；[system] 为 null，跟随系统
  final Locale? locale;

  /// 该语言自己的名字，不翻译；[system] 为 null
  final String? nativeName;

  /// 没存过或不认识的值按 [system] 处理
  static AppLocale fromStorage(String? value) => values.firstWhere(
        (l) => l.storageValue == value,
        orElse: () => system,
      );
}

class LocaleNotifier extends StateNotifier<AppLocale> {
  LocaleNotifier() : super(AppLocale.system) {
    _load();
  }

  static const _prefKey = 'app_locale';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = AppLocale.fromStorage(prefs.getString(_prefKey));
  }

  Future<void> set(AppLocale locale) async {
    if (state == locale) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, locale.storageValue);
    state = locale;
  }
}

final localeProvider = StateNotifierProvider<LocaleNotifier, AppLocale>(
  (_) => LocaleNotifier(),
);
