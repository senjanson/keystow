import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_provider.dart';
import '../data/category_repository.dart';
import '../domain/category_model.dart';

/// CategoryRepository 单例（解锁状态下有效）
final categoryRepositoryProvider = Provider<CategoryRepository?>((ref) {
  final manager = ref.watch(sessionManagerProvider);
  final db = manager.database;
  if (db == null) return null;
  return CategoryRepository(db: db);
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
