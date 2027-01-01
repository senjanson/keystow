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

  /// 是用方向键翻到的，还没点过、也没记过使用
  bool browsing = false;

  void set(String? id, {bool browsing = false}) {
    this.browsing = browsing;
    state = id;
  }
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
/// [browsing]：用上下键翻到的。光标留在搜索框；也不记使用，否则按最近使用排序时
/// 它马上排到第一，再按向下又回到原来那条。
Future<bool> openVaultItem(
  BuildContext context,
  WidgetRef ref,
  String id, {
  bool browsing = false,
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
  if (!browsing) FocusManager.instance.primaryFocus?.unfocus();
  final opened = ref.read(openedVaultItemProvider.notifier);
  if (ref.read(openedVaultItemProvider) == id &&
      (browsing || !opened.browsing)) {
    return true;
  }
  opened.set(id, browsing: browsing);
  if (browsing) return true;
  // 单独的详情页打开时自己记；右页没点也会显示第一条，只有点了才算用过
  ref.read(vaultRepositoryProvider)?.recordUsage(id).catchError((_) {});
  return true;
}
