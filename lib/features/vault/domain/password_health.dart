import '../../../core/crypto/password_generator.dart';
import 'vault_item_model.dart';

/// 密码健康检查的结果（不含解密失败的条目，那些由调用方另算）。
class PasswordHealth {
  /// 强度为“弱”的条目。“一般”不算问题，和详情页的强度标签保持一致。
  final List<VaultItemModel> weak;

  /// 重复使用的密码，按密码分组：每组是用同一个密码的条目（至少两个）。
  /// 组和组内条目都保持传入顺序。
  final List<List<VaultItemModel>> reusedGroups;

  const PasswordHealth({required this.weak, required this.reusedGroups});

  List<VaultItemModel> get reused => [for (final g in reusedGroups) ...g];
}

/// [entries] 是登录条目和它的密码；密码为空的不参与检查。
PasswordHealth analyzePasswords(
  List<(VaultItemModel, String?)> entries, {
  PasswordStrength Function(String) evaluate = PasswordGenerator.evaluate,
}) {
  final weak = <VaultItemModel>[];
  final byPassword = <String, List<VaultItemModel>>{};
  for (final (item, password) in entries) {
    if (password == null || password.isEmpty) continue;
    if (evaluate(password) == PasswordStrength.weak) weak.add(item);
    byPassword.putIfAbsent(password, () => []).add(item);
  }
  return PasswordHealth(
    weak: weak,
    reusedGroups: byPassword.values.where((g) => g.length > 1).toList(),
  );
}
