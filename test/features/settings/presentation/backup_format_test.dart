import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/core/locale/locale_provider.dart';
import 'package:password_vault/features/settings/presentation/backup_format.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

void main() {
  test('日期数据名：繁中用台湾，葡语用巴西', () {
    expect(dateLocaleTag(const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')), 'zh_TW');
    expect(dateLocaleTag(const Locale('pt')), 'pt_BR');
    expect(dateLocaleTag(const Locale('zh')), 'zh');
    expect(dateLocaleTag(const Locale('de')), 'de');
  });

  // 每种界面语言都要拿到自己的日期格式，不能掉进 yyyy-MM-dd 兜底；数字一律是西文数字。
  for (final app in AppLocale.supported) {
    testWidgets('备份时间：${app.storageValue}', (tester) async {
      late String text;
      await tester.pumpWidget(MaterialApp(
        locale: app.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(builder: (context) {
          text = formatBackupTime(context, DateTime(2026, 11, 19, 14, 30));
          return const SizedBox();
        }),
      ));
      expect(text, isNot(startsWith('2026-11-19')), reason: text);
      expect(text, contains('2026'));
      expect(text, contains('14:30'));
      expect(text, contains('19'));
      expect(RegExp('[٠-٩۰-۹]').hasMatch(text), isFalse, reason: text);
    });
  }

  test('备份大小：小数点按语言，法语用 Ko，数字都是西文数字', () {
    const size = 8704; // 8.5 KB
    expect(formatBackupSize(size), '8.5 KB');
    expect(formatBackupSize(size, const Locale('en')), '8.5 KB');
    expect(formatBackupSize(size, const Locale('ja')), '8.5 KB');
    expect(formatBackupSize(size, const Locale('ar')), '8.5 KB');
    for (final code in ['de', 'es', 'it', 'pt', 'tr', 'vi']) {
      expect(formatBackupSize(size, Locale(code)), '8,5 KB', reason: code);
    }
    expect(formatBackupSize(size, const Locale('fr')), '8,5 Ko');
    expect(formatBackupSize(500, const Locale('fr')), '500 o');
    expect(formatBackupSize(size, const Locale('ru')), '8,5 КБ');
    expect(formatBackupSize(500, const Locale('ru')), '500 Б');
    expect(formatBackupSize(3 * 1024 * 1024 + 512 * 1024, const Locale('de')),
        '3,5 MB');
    expect(formatBackupSize(47 * 1024, const Locale('de')), '47 KB');
  });
}
