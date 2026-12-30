import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_provider.dart';
import '../../settings/data/auto_backup_service.dart';
import '../../vault/data/vault_repository.dart';
import '../data/category_repository.dart';
import '../domain/category_model.dart';

/// CategoryRepository 单例（解锁状态下有效）
///
/// 必须同时 watch [vaultStatusProvider]：SessionManager 是单例，
/// 只 watch sessionManagerProvider 的话，lock→unlock 循环后本 provider
/// 不会重建，会持有已关闭的旧 AppDatabase 引用。
final categoryRepositoryProvider = Provider<CategoryRepository?>((ref) {
  ref.watch(vaultStatusProvider);
  ref.watch(sessionRevisionProvider);
  final manager = ref.watch(sessionManagerProvider);
  final db = manager.database;
  final fieldKey = manager.fieldKey;
  if (db == null) return null;
  final repo = CategoryRepository(db: db);
  // 不能在事务的 zone 里排备份，原因见 vaultRepositoryProvider
  repo.onChanged = Zone.current.bindCallback(() {
    if (fieldKey == null) return;
    final vaultRepo = VaultRepository(db: db, fieldKey: fieldKey);
    AutoBackupService.scheduleBackup(vaultRepo, repo, fieldKey);
  });
  return repo;
});

/// 全量分类列表流
final categoryListProvider = StreamProvider<List<CategoryModel>>((ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchAll();
});

/// 分类 CRUD 操作
class CategoryNotifier extends StateNotifier<void> {
  final CategoryRepository? _repo;

  CategoryNotifier(this._repo) : super(null);

  Future<CategoryModel?> create(CategoryModel model) async {
    final repo = _repo;
    if (repo == null) return null;
    return repo.create(model);
  }

  Future<void> update(CategoryModel model) async => _repo?.update(model);

  Future<void> delete(String id) async => _repo?.delete(id);

  Future<void> reorder(List<CategoryModel> ordered) async =>
      _repo?.reorder(ordered);
}

final categoryNotifierProvider =
    StateNotifierProvider<CategoryNotifier, void>((ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return CategoryNotifier(repo);
});
