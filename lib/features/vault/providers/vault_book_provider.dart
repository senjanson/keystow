import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/duo_layout.dart';
import '../../../core/security/session_manager.dart';
import '../../auth/providers/auth_provider.dart';
import 'vault_editor_provider.dart';
import 'vault_providers.dart';

/// 展开时右页显示的条目，`null` 是用户还没点过。锁定后清空。
///
/// 合上时用户在看的条目是单独的详情页，不记在这里；两边的转换见 `vault_fold_sync.dart`。
final openedVaultItemProvider =
    NotifierProvider<OpenedVaultItem, String?>(OpenedVaultItem.new);

class OpenedVaultItem extends Notifier<String?> {
  @override
  String? build() {
    ref.listen(vaultStatusProvider, (_, status) {
      if (status != VaultStatus.unlocked) state = null;
    });
    return null;
  }

  void set(String? id) => state = id;
}

/// Duo 上详情内容的滚动位置。折叠前后是两个不同的页面，位置记在这里才能接上。
class VaultDetailScrollMemory {
  String? id;
  double offset = 0;

  double offsetOf(String itemId) => id == itemId ? offset : 0;
}

final vaultDetailScrollMemoryProvider =
    Provider<VaultDetailScrollMemory>((ref) {
  ref.watch(vaultRepositoryProvider);
  return VaultDetailScrollMemory();
});

/// 从密码库首页打开一条：展开时翻到右页，其余形态打开单独的详情页。
///
/// 电脑上右页正在编辑时先问要不要放弃，返回 false 是用户选了继续编辑。
/// [keepFocus]：用上下键从搜索框里选条目时，光标留在搜索框。
Future<bool> openVaultItem(
  BuildContext context,
  WidgetRef ref,
  String id, {
  bool keepFocus = false,
}) async {
  if (!DuoLayout.of(context).isBook) {
    context.push('/vault/$id');
    return true;
  }
  if (ref.read(vaultEditingProvider) != null) {
    if (!await ref.read(unsavedEditsProvider).confirmLeave()) return false;
    ref.read(vaultEditingProvider.notifier).close();
  }
  // 键盘会盖住右页的下半截
  if (!keepFocus) FocusManager.instance.primaryFocus?.unfocus();
  if (ref.read(openedVaultItemProvider) == id) return true;
  ref.read(openedVaultItemProvider.notifier).set(id);
  // 单独的详情页打开时自己记；右页没点也会显示第一条，只有点了才算用过
  ref.read(vaultRepositoryProvider)?.recordUsage(id).catchError((_) {});
  return true;
}
