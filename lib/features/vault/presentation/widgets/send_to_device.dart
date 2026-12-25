import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../sync/presentation/mobile/send_sheet.dart';
import '../../domain/vault_item_model.dart';
import '../../providers/vault_providers.dart';
import '../../providers/vault_sync_provider.dart';

/// 条目能不能发到其他设备：有配对的设备，而且是登录条目（只发密码、验证码、用户名）。
bool canSendToDevice(WidgetRef ref, VaultItemModel item) =>
    item.type == VaultItemType.login &&
    (ref.watch(vaultSyncStateProvider)?.peers.isNotEmpty ?? false);

/// 打开“发到其他设备”。
Future<void> sendToDevice(
  BuildContext context,
  WidgetRef ref,
  VaultItemModel item,
) async {
  final VaultItemDetail? detail;
  try {
    detail = await ref.read(vaultItemDetailProvider(item.id).future);
  } catch (e) {
    debugPrint('Read item to send failed: ${e.runtimeType}');
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).vaultListQuickCopyNoData),
      ),
    );
    return;
  }
  // 密码库刚锁上时读到的是 null
  if (detail != null && context.mounted) {
    await showSendSheet(context, ref, item: detail);
  }
}
