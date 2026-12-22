import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import 'vault_data_directory.dart';

// 自动填充选项放在密码库目录下的 `vault.db.autofill`，不放数据库或 SharedPreferences：
// iOS 的扩展读不到主 App 的 UserDefaults，Android 的自动填充也不启动 Flutter，两边都能
// 直接读这个目录。内容不是机密。
//
// 格式是 JSON：`{"copyOneTimeCode": true}`。文件不存在、读不了或内容不对时按默认值（关闭）。
// Swift 的 AutofillOptions（ios/AutofillExtension/AutofillOptions.swift）和 Kotlin 的
// AutofillOptions.kt 按同样的规则读，改格式三边一起改。

Future<File> _optionsFile() async {
  final dir = await vaultDataDirectory();
  return File(
    p.join(dir.path, '$vaultDatabaseFileName$autofillOptionsFileSuffix'),
  );
}

/// 填密码时是否顺便把当前验证码复制到剪贴板。默认关闭，不抛异常。
Future<bool> readAutofillCopyOneTimeCode() async {
  try {
    final file = await _optionsFile();
    if (!await file.exists()) return false;
    final json = jsonDecode(await file.readAsString());
    return json is Map && json['copyOneTimeCode'] == true;
  } catch (e) {
    debugPrint('Read autofill options failed: ${e.runtimeType}');
    return false;
  }
}

/// 整文件原子替换：先写临时文件并落盘，再 rename。
Future<void> writeAutofillCopyOneTimeCode(bool value) async {
  final file = await _optionsFile();
  final tmp = File('${file.path}.tmp');
  await tmp.writeAsString(jsonEncode({'copyOneTimeCode': value}), flush: true);
  await tmp.rename(file.path);
}
