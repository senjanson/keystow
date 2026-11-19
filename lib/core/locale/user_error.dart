import 'package:flutter/foundation.dart';

import '../../l10n/generated/app_localizations.dart';

/// 不把原始异常文本给用户看（B5）：原始信息只进日志，界面显示本地化的通用文案。
///
/// 用法：`showSnack(userErrorMessage(loc, e, st, where: 'save item'))`。
String userErrorMessage(
  AppLocalizations loc,
  Object error, [
  StackTrace? stackTrace,
  String where = '',
]) {
  logUserError(error, stackTrace, where);
  return loc.commonErrorGeneric;
}

void logUserError(Object error, [StackTrace? stackTrace, String where = '']) {
  final prefix = where.isEmpty ? '' : '[$where] ';
  debugPrint('$prefix$error${stackTrace == null ? '' : '\n$stackTrace'}');
}
