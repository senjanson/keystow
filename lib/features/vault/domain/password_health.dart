import '../../../core/crypto/password_generator.dart';
import 'vault_item_model.dart';

/// 密码健康检查的结果（不含解密失败的条目，那些由调用方另算）。
class PasswordHealth {
  /// 强度为“弱”的条目。“一般”不算问题，和详情页的强度标签保持一致。
  final List<VaultItemModel> weak;

  /// 重复使用的密码，按密码分组：每组是用同一个密码的条目（至少两个）。
  /// 人数多的组在前（同样多的保持传入顺序），组内条目保持传入顺序。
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
  final groups = byPassword.values.where((g) => g.length > 1).toList();
  // List.sort 不保证稳定，带上原位置做次序
  final indexed = [for (var i = 0; i < groups.length; i++) (i, groups[i])]
    ..sort((a, b) {
      final bySize = b.$2.length.compareTo(a.$2.length);
      return bySize != 0 ? bySize : a.$1.compareTo(b.$1);
    });
  return PasswordHealth(
    weak: weak,
    reusedGroups: [for (final (_, g) in indexed) g],
  );
}
