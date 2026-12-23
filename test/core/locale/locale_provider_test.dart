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
