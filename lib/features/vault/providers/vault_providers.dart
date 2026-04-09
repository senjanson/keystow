import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_provider.dart';
import '../../settings/data/auto_backup_service.dart';
import '../data/vault_repository.dart';
import '../domain/vault_item_model.dart';

/// 列表排序方式
enum VaultSortOrder {
  grouped,      // 分组（收藏 → 分类 → 其他，默认）
  alphabetical, // 字母 A→Z
  recentlyUsed, // 最近使用（lastUsedAt 降序）
  addedTime,    // 添加时间（createdAt 降序）
}

final vaultSortOrderProvider = StateProvider<VaultSortOrder>(
  (ref) => VaultSortOrder.grouped,
);

/// VaultRepository 单例（解锁状态下有效）
final vaultRepositoryProvider = Provider<VaultRepository?>((ref) {
  final manager = ref.watch(sessionManagerProvider);
  final db = manager.database;
  final fieldKey = manager.fieldKey;
  if (db == null || fieldKey == null) return null;
  final repo = VaultRepository(db: db, fieldKey: fieldKey);
  repo.onChanged = () => AutoBackupService.scheduleBackup(repo, fieldKey);
  return repo;
});

/// 全量密码列表流
final vaultListProvider = StreamProvider<List<VaultItemModel>>((ref) {
  final repo = ref.watch(vaultRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchAll();
});

/// 收藏列表流
final vaultFavoritesProvider = StreamProvider<List<VaultItemModel>>((ref) {
  final repo = ref.watch(vaultRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchFavorites();
});

/// 按分类过滤的列表流
final vaultByCategoryProvider = StreamProvider.family<List<VaultItemModel>, String>((ref, categoryId) {
  final repo = ref.watch(vaultRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchByCategory(categoryId);
});

/// 单条密码详情（解密）
final vaultItemDetailProvider = FutureProvider.family<VaultItemDetail?, String>((ref, id) async {
  final repo = ref.watch(vaultRepositoryProvider);
  if (repo == null) return null;
  return repo.getDetail(id);
});

/// 废纸篓列表流
final trashListProvider = StreamProvider<List<VaultItemModel>>((ref) {
  final repo = ref.watch(vaultRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchTrash();
});

/// Cmd+F 搜索激活信号（每次递增，VaultListScreen 监听后激活搜索栏）
final searchActivateProvider = StateProvider<int>((ref) => 0);

/// 搜索结果（一次性查询，由 SearchNotifier 触发）
class SearchNotifier extends StateNotifier<AsyncValue<List<VaultItemModel>>> {
  final VaultRepository? _repo;

  SearchNotifier(this._repo) : super(const AsyncValue.data([]));

  Future<void> search(String query) async {
    final repo = _repo;
    if (repo == null || query.trim().isEmpty) {
      state = const AsyncValue.data([]);
      return;
    }
    state = const AsyncValue.loading();
    try {
      final results = await repo.search(query);
      state = AsyncValue.data(results);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void clear() => state = const AsyncValue.data([]);
}

final searchNotifierProvider =
    StateNotifierProvider<SearchNotifier, AsyncValue<List<VaultItemModel>>>((ref) {
  final repo = ref.watch(vaultRepositoryProvider);
  return SearchNotifier(repo);
});
