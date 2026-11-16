import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_provider.dart';
import '../../categories/providers/category_provider.dart';
import '../../settings/data/auto_backup_service.dart';
import '../data/vault_repository.dart';
import '../domain/title_sort.dart';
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
///
/// 必须同时 watch [vaultStatusProvider]：SessionManager 是单例，
/// 只 watch sessionManagerProvider 的话，lock→unlock 循环后本 provider
/// 不会重建，会持有已关闭的旧 AppDatabase 引用，导致后续 DB 操作报
/// "isolate channel closed"。
final vaultRepositoryProvider = Provider<VaultRepository?>((ref) {
  ref.watch(vaultStatusProvider);
  ref.watch(sessionRevisionProvider);
  final manager = ref.watch(sessionManagerProvider);
  final db = manager.database;
  final fieldKey = manager.fieldKey;
  if (db == null || fieldKey == null) return null;
  final repo = VaultRepository(db: db, fieldKey: fieldKey);
  repo.onChanged = () {
    // 延迟 read：避免在构造 vaultRepositoryProvider 期间读取另一个 provider
    final categoryRepo = ref.read(categoryRepositoryProvider);
    if (categoryRepo == null) return;
    AutoBackupService.scheduleBackup(repo, categoryRepo, fieldKey);
  };
  // 上次的改动没来得及备份（App 被杀或备份失败），解锁后补做一次
  var disposed = false;
  ref.onDispose(() => disposed = true);
  AutoBackupService.hasUnbackedChanges().then((unbacked) {
    if (unbacked && !disposed) repo.onChanged?.call();
  });
  return repo;
});

/// 全量密码列表流
///
/// 唯一的 DB 列表监听入口。若需要"收藏"或"按分类"的派生视图，
/// 在消费端基于此 provider 本地过滤即可（参见 vault_list_screen 中
/// 的分组和分类过滤逻辑），避免为每种过滤维度都开一条 DB stream。
final vaultListProvider = StreamProvider<List<VaultItemModel>>((ref) {
  final repo = ref.watch(vaultRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchAll();
});

/// 每个条目按字母排序用的键（见 [titleSortKey]）。
///
/// 转拼音不便宜，几千条时不能每次重建列表都算一遍；跟着列表走，锁定后随列表一起清空。
final vaultTitleSortKeysProvider = Provider<Map<String, String>>((ref) {
  final items = ref.watch(vaultListProvider).valueOrNull ?? const [];
  return {for (final item in items) item.id: titleSortKey(item.title)};
});

/// 单条密码详情（解密）
///
/// 必须 autoDispose：否则解密后的明文会缓存到进程结束，锁定后也还在内存里，
/// 恢复备份后还会读到旧内容。
final vaultItemDetailProvider =
    FutureProvider.autoDispose.family<VaultItemDetail?, String>((ref, id) async {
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
      // iOS 键盘选联想词后会自动补空格，带着它去 LIKE 就匹配不到了
      final results = await repo.search(query.trim());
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
