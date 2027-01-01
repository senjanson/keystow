import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/vault_providers.dart';

/// 包在带导航的外壳外面：密码库正在搜索时，Android 返回键先退出搜索，不退出 App。
///
/// 不能放在列表页里：内层导航器只有一页时，go_router 把返回键直接交给最外层，
/// 列表页里的 `PopScope` 收不到。
class VaultSearchBack extends ConsumerWidget {
  final Widget child;
  const VaultSearchBack({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searching = ref.watch(vaultSearchQueryProvider) != null &&
        GoRouterState.of(context).uri.path == '/vault';
    return PopScope(
      canPop: !searching,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || !searching) return;
        // 列表页看到它变成 null，自己清空输入框
        ref.read(vaultSearchQueryProvider.notifier).state = null;
        ref.read(searchNotifierProvider.notifier).clear();
      },
      // 切回密码库时，里面的导航器会说自己没有要退的，盖掉上面那句。Android 16
      // 信了就不再把返回键交给 App，直接退到后台
      child: NotificationListener<NavigationNotification>(
        onNotification: (n) {
          if (!searching || n.canHandlePop) return false;
          const NavigationNotification(canHandlePop: true).dispatch(context);
          return true;
        },
        child: child,
      ),
    );
  }
}
