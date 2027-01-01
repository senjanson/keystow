import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/providers/auth_provider.dart';

bool _asking = false;

/// 锁着时退出 App 之前调用：自动锁定时暂存的草稿只在内存里，退出就没了，先问一句。
/// 可以退出时返回 true。
///
/// 关窗口、退出来自系统，没有页面的 context，所以传 [ProviderContainer]。
Future<bool> confirmDraftLoss(ProviderContainer container) async {
  if (_asking) return false;
  if (!await container.read(editDraftStoreProvider).hasDraft()) return true;
  final context =
      container.read(routerProvider).routerDelegate.navigatorKey.currentContext;
  if (context == null || !context.mounted) return true;
  final loc = AppLocalizations.of(context);
  _asking = true;
  try {
    return await showGlassConfirm(
      context: context,
      title: loc.vaultDraftLossTitle,
      content: loc.vaultDraftLossContent,
      cancelLabel: loc.vaultDraftLossStay,
      confirmLabel: loc.vaultDraftLossQuit,
    );
  } finally {
    _asking = false;
  }
}
