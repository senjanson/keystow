import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 应用支持的语言档位
///
/// 选 [system] 时跟随系统语言，未匹配到时回退英文。
enum AppLocale { system, zh, en }

extension AppLocaleX on AppLocale {
  /// 用于 SharedPreferences 持久化的 key value
  String get storageValue => switch (this) {
        AppLocale.system => 'system',
        AppLocale.zh => 'zh',
        AppLocale.en => 'en',
      };

  /// 转成 Flutter 的 Locale。[system] 返回 null，让 MaterialApp 自动跟随系统。
  Locale? toFlutterLocale() => switch (this) {
        AppLocale.system => null,
        AppLocale.zh => const Locale('zh'),
        AppLocale.en => const Locale('en'),
      };

  static AppLocale fromStorage(String? value) => switch (value) {
        'zh' => AppLocale.zh,
        'en' => AppLocale.en,
        _ => AppLocale.system,
      };
}

class LocaleNotifier extends StateNotifier<AppLocale> {
  LocaleNotifier() : super(AppLocale.system) {
    _load();
  }

  static const _prefKey = 'app_locale';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = AppLocaleX.fromStorage(prefs.getString(_prefKey));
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
