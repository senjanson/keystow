import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sync/domain/sync_models.dart';
import '../../sync/providers/sync_providers.dart';

/// 密码库里要显示的同步状态。没有接上同步服务时（只看密码库的测试）是 null，
/// 相关的按钮、提示都不出现。
final vaultSyncStateProvider = Provider.autoDispose<SyncState?>((ref) {
  try {
    return ref.watch(syncStateProvider);
  } on UnimplementedError {
    return null;
  }
});

final vaultClipboardSyncProvider =
    Provider.autoDispose<ClipboardSyncState?>((ref) {
  try {
    return ref.watch(clipboardSyncProvider);
  } on UnimplementedError {
    return null;
  }
});
