import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../data/cloud_backup_service.dart';

/// 备份时间按当前语言显示，例如“2026年11月19日 14:30”/“Nov 19, 2026 14:30”。
String formatBackupTime(BuildContext context, DateTime time) {
  final local = time.toLocal();
  try {
    return (DateFormat.yMMMd(dateLocaleTag(Localizations.localeOf(context)))
          ..useNativeDigits = false)
        .add_Hm()
        .format(local);
  } catch (_) {
    // 没有这个语言的日期数据时退回固定格式
    String two(int v) => v.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }
}

/// 界面语言对应的日期数据名。intl 没有 `zh_Hant`，繁中用台湾的格式；葡语界面是巴西葡语。
/// 阿拉伯语和 App 其他地方一样用西文数字（调用方关掉 useNativeDigits）。
String dateLocaleTag(Locale locale) => switch (locale) {
      Locale(languageCode: 'zh', scriptCode: 'Hant') => 'zh_TW',
      Locale(languageCode: 'pt') => 'pt_BR',
      _ => locale.toLanguageTag(),
    };

/// 文件大小，例如“12.3 KB”“12,3 KB”“12,3 Ko”：小数点按界面语言，数字一律西文数字。
String formatBackupSize(int bytes, [Locale? locale]) {
  final (b, kb, mb) = switch (locale?.languageCode) {
    'fr' => ('o', 'Ko', 'Mo'), // 法语的字节单位是 octet
    'ru' => ('Б', 'КБ', 'МБ'),
    _ => ('B', 'KB', 'MB'),
  };
  if (bytes < 1024) return '$bytes $b';
  final sep = _decimalSeparator(locale);
  String num(double v) => v.toStringAsFixed(v < 10 ? 1 : 0).replaceFirst('.', sep);
  final k = bytes / 1024;
  if (k < 1024) return '${num(k)} $kb';
  return '${num(k / 1024)} $mb';
}

String _decimalSeparator(Locale? locale) {
  // 阿拉伯语界面用西文数字，小数点也跟着用“.”
  if (locale == null || locale.languageCode == 'ar') return '.';
  try {
    return NumberFormat.decimalPattern(dateLocaleTag(locale)).symbols.DECIMAL_SEP;
  } catch (_) {
    return '.';
  }
}

/// 登录 Google 之后提示用户的话。
String googleSignInMessage(AppLocalizations loc, GoogleSignInOutcome outcome) =>
    switch (outcome) {
      GoogleSignInOutcome.success => loc.settingsGDriveEnabled,
      GoogleSignInOutcome.canceled => loc.settingsGDriveSignInCanceled,
      GoogleSignInOutcome.permissionDenied =>
        loc.settingsGDrivePermissionNeeded,
      GoogleSignInOutcome.offline => loc.settingsGDriveOffline,
      GoogleSignInOutcome.failed => loc.settingsGDriveSignInFailed,
    };
