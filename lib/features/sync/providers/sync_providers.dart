import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/sync_models.dart';

/// 同步服务。测试和界面预览里换成假的实现。
final syncServiceProvider = Provider<SyncService>(
  (ref) => throw UnimplementedError('在 main.dart 里覆盖'),
);

final syncStateProvider = Provider.autoDispose<SyncState>(
  (ref) => _watch(ref, ref.watch(syncServiceProvider).state),
);

final pairingStateProvider = Provider.autoDispose<PairingState>(
  (ref) => _watch(ref, ref.watch(syncServiceProvider).pairing),
);

final clipboardSyncProvider = Provider.autoDispose<ClipboardSyncState>(
  (ref) => _watch(ref, ref.watch(syncServiceProvider).clipboard),
);

final conflictsProvider = FutureProvider.autoDispose<List<ItemConflict>>((ref) {
  // 数量或内容变了就重新读
  ref.watch(
    syncStateProvider.select((s) => (s.conflicts, s.conflictsRevision)),
  );
  return ref.watch(syncServiceProvider).conflicts();
});

T _watch<T>(Ref ref, ValueListenable<T> source) {
  void changed() => ref.invalidateSelf();
  source.addListener(changed);
  ref.onDispose(() => source.removeListener(changed));
  return source.value;
}
