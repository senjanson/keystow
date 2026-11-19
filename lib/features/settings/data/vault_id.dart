import 'dart:math';

import '../../../core/database/app_database.dart';

/// 每个密码库的随机 ID，存在 app_settings 的 [vaultIdSettingKey]。
///
/// 用来区分同一个备份目录里不同密码库写的备份（A3）。不能用 salt 推导：
/// 修改主密码会换 salt。
const String vaultIdSettingKey = 'vaultId';

final RegExp vaultIdPattern = RegExp(r'^[0-9a-f]{12}$');

String generateVaultId([Random? random]) {
  final r = random ?? Random.secure();
  return List.generate(12, (_) => r.nextInt(16).toRadixString(16)).join();
}

/// 读取当前库的 ID，没有就生成一个并保存。建库后和每次解锁后调用。
Future<String> ensureVaultId(AppDatabase db) async {
  final existing = await db.getSetting(vaultIdSettingKey);
  if (existing != null && vaultIdPattern.hasMatch(existing)) return existing;
  final id = generateVaultId();
  await db.setSetting(vaultIdSettingKey, id);
  return id;
}
