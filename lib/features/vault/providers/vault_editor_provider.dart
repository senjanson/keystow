import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/security/session_manager.dart';
import '../../../core/theme/screen_adapter.dart';
import '../../auth/providers/auth_provider.dart';
import '../domain/vault_item_model.dart';

/// 电脑上在右页里编辑的条目。
@immutable
class VaultEditing {
  /// 要改的条目；`null` 是新建
  final VaultItemDetail? existing;

  /// 新建时先填上的密码（从生成器过来）
  final String? password;

  const VaultEditing({this.existing, this.password});
}

/// 电脑上右页正在编辑什么，`null` 是没在编辑。手机、Duo 上编辑是单独的页面，不用它。
final vaultEditingProvider =
    NotifierProvider<VaultEditingNotifier, VaultEditing?>(
  VaultEditingNotifier.new,
);

class VaultEditingNotifier extends Notifier<VaultEditing?> {
  @override
  VaultEditing? build() {
    // 锁定后编辑页随之销毁，没保存的内容由 EditDraftStore 接着
    ref.listen(vaultStatusProvider, (_, status) {
      if (status != VaultStatus.unlocked) state = null;
    });
    return null;
  }

  void open(VaultEditing editing) => state = editing;
  void close() => state = null;
}

/// 打开着的编辑页。有没保存的内容时，离开前先问“放弃更改？”。
///
/// 切换条目、切换导航、关窗口、退出 App 都用它。
class UnsavedEdits extends ChangeNotifier {
  final _pages = <Object, Future<bool> Function()>{};

  /// 现在有没有未保存的内容
  bool get hasUnsaved => _pages.isNotEmpty;

  /// 编辑页在内容变化时登记：[confirm] 弹出询问，用户选了放弃返回 true。
  void mark(Object page, Future<bool> Function() confirm) {
    _pages[page] = confirm;
    notifyListeners();
  }

  void clear(Object page) {
    if (_pages.remove(page) != null) notifyListeners();
  }

  /// 可以离开时返回 true：没有未保存的内容，或者用户选了放弃。
  Future<bool> confirmLeave() async {
    if (_asking) return false;
    _asking = true;
    try {
      for (final confirm in _pages.values.toList().reversed) {
        if (!await confirm()) return false;
      }
      return true;
    } finally {
      _asking = false;
    }
  }

  /// 正在问，连着按几次快捷键不叠出几个弹窗
  bool _asking = false;
}

final unsavedEditsProvider = Provider<UnsavedEdits>((ref) {
  final edits = UnsavedEdits();
  ref.onDispose(edits.dispose);
  return edits;
});

/// 电脑上离开右页的编辑：没保存的先问，选了放弃就关掉编辑页。返回 false 是用户选了
/// 继续编辑。应用菜单、小窗没有 WidgetRef，所以传 [ProviderContainer]。
Future<bool> leaveDesktopEditor(ProviderContainer container) async {
  if (!await container.read(unsavedEditsProvider).confirmLeave()) return false;
  container.read(vaultEditingProvider.notifier).close();
  return true;
}

/// 电脑上在密码库的右页里编辑，正在编辑别的先问。
Future<void> openDesktopEditor(
  ProviderContainer container,
  GoRouter router, {
  VaultItemDetail? existing,
  String? password,
}) async {
  if (!await leaveDesktopEditor(container)) return;
  if (container.read(vaultStatusProvider) != VaultStatus.unlocked) return;
  // 光标还在搜索框里时，新建页的标题拿不到光标
  FocusManager.instance.primaryFocus?.unfocus();
  container
      .read(vaultEditingProvider.notifier)
      .open(VaultEditing(existing: existing, password: password));
  router.go('/vault');
}

/// 打开编辑页：[existing] 为空是新建。电脑上在密码库的右页里改，正在编辑别的先问；
/// 其余形态打开单独的页面。
Future<void> startVaultEdit(
  BuildContext context,
  WidgetRef ref, {
  VaultItemDetail? existing,
  String? password,
}) async {
  if (!ScreenAdapter.isDesktop) {
    await (existing == null
        ? context.push('/vault/edit')
        : context.push('/vault/${existing.item.id}/edit', extra: existing));
    return;
  }
  await openDesktopEditor(
    ProviderScope.containerOf(context, listen: false),
    GoRouter.of(context),
    existing: existing,
    password: password,
  );
}
