import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/core/locale/locale_provider.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('旧版本存的值继续有效', () {
    expect(AppLocale.fromStorage('zh').locale, const Locale('zh'));
    expect(AppLocale.fromStorage('en').locale, const Locale('en'));
    expect(AppLocale.fromStorage('system'), AppLocale.system);
    expect(AppLocale.system.locale, isNull);
  });

  test('14 种语言的存储值和名字', () {
    const expected = {
      'en': ('en', null, 'English'),
      'zh': ('zh', null, '简体中文'),
      'zh-Hant': ('zh', 'Hant', '繁體中文'),
      'ja': ('ja', null, '日本語'),
      'ko': ('ko', null, '한국어'),
      'de': ('de', null, 'Deutsch'),
      'fr': ('fr', null, 'Français'),
      'es': ('es', null, 'Español'),
      'it': ('it', null, 'Italiano'),
      'pt-BR': ('pt', null, 'Português (Brasil)'),
      'tr': ('tr', null, 'Türkçe'),
      'ru': ('ru', null, 'Русский'),
      'vi': ('vi', null, 'Tiếng Việt'),
      'ar': ('ar', null, 'العربية'),
    };
    expect(AppLocale.supported.map((l) => l.storageValue), expected.keys);
    expected.forEach((stored, value) {
      final (language, script, name) = value;
      final l = AppLocale.fromStorage(stored);
      expect(l.locale!.languageCode, language, reason: stored);
      expect(l.locale!.scriptCode, script, reason: stored);
      expect(l.nativeName, name, reason: stored);
    });
  });

  test('没存过或不认识的值跟随系统', () {
    expect(AppLocale.fromStorage(null), AppLocale.system);
    expect(AppLocale.fromStorage('xx'), AppLocale.system);
  });

  test('语言列表和 ARB 一一对应，存储值不重复', () {
    expect(
      AppLocale.supported.map((l) => l.locale).toSet(),
      AppLocalizations.supportedLocales.toSet(),
    );
    final stored = AppLocale.values.map((l) => l.storageValue).toList();
    expect(stored.toSet(), hasLength(stored.length));
  });

  test('启动时读出旧值，切换后写回 app_locale', () async {
    SharedPreferences.setMockInitialValues({'app_locale': 'zh'});
    final notifier = LocaleNotifier();
    addTearDown(notifier.dispose);
    await pumpEventQueue();
    expect(notifier.state.storageValue, 'zh');

    await notifier.set(AppLocale.fromStorage('en'));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('app_locale'), 'en');
    expect(notifier.state.nativeName, 'English');
  });
}
