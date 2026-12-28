import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import 'vault_data_directory.dart';

/// Windows、Linux 上 shared_preferences 存设置的文件。
const settingsFileName = 'shared_preferences.json';

/// 设置文件坏了就改名放到一边，让应用当成没有设置。
///
/// shared_preferences 直接覆盖写这个文件，写到一半断电会留下半截内容。之后每次读取
/// 都抛异常，密码库明明还在，应用却停在“新建密码库”。挪开以后 salt 和验证块从密钥
/// 记录（`vault.db.change`）补回来，只丢语言、皮肤这些设置。
///
/// 要在第一次读设置之前调用。
Future<void> setAsideBrokenSettings() async {
  if (kIsWeb || !(Platform.isWindows || Platform.isLinux)) return;
  try {
    await setAsideIfBroken(
      File(p.join((await vaultDataDirectory()).path, settingsFileName)),
    );
  } catch (e) {
    debugPrint('[Storage] 检查设置文件失败：${e.runtimeType}');
  }
}

@visibleForTesting
Future<void> setAsideIfBroken(File file) async {
  if (!await file.exists()) return;
  final bytes = await file.readAsBytes();
  // 空文件 shared_preferences 自己会当成没有设置
  if (bytes.isEmpty) return;
  try {
    if (jsonDecode(utf8.decode(bytes)) is Map) return;
  } on FormatException {
    // 往下挪开
  }
  await file.rename('${file.path}.broken');
  debugPrint('[Storage] 设置文件读不出来，已改名为 $settingsFileName.broken');
}
