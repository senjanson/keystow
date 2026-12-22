import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../data/cloud_backup_service.dart';

/// 备份时间按当前语言显示，例如“2026年11月19日 14:30”/“Nov 19, 2026 14:30”。
String formatBackupTime(BuildContext context, DateTime time) {
  final local = time.toLocal();
  try {
    final tag = Localizations.localeOf(context).toLanguageTag();
    return DateFormat.yMMMd(tag).add_Hm().format(local);
  } catch (_) {
    // 没有这个语言的日期数据时退回固定格式
    String two(int v) => v.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }
}

/// 文件大小，例如“12.3 KB”。
String formatBackupSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(kb < 10 ? 1 : 0)} KB';
  final mb = kb / 1024;
  return '${mb.toStringAsFixed(mb < 10 ? 1 : 0)} MB';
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
