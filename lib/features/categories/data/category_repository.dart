import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../domain/category_model.dart';

const _uuid = Uuid();

class CategoryRepository {
  final AppDatabase _db;
  VoidCallback? onChanged;

  CategoryRepository({required AppDatabase db}) : _db = db;

  /// 暴露底层数据库（供备份服务等基础设施直接操作）
  AppDatabase get db => _db;

  // ── 转换 ─────────────────────────────────────────────────────────

  CategoryModel _toModel(Category row) => CategoryModel(
        id: row.id,
        name: row.name,
        icon: row.icon,
        colorValue: row.colorValue,
        parentId: row.parentId,
        sortOrder: row.sortOrder,
      );

  // ── 流 ───────────────────────────────────────────────────────────

  Stream<List<CategoryModel>> watchAll() =>
      _db.watchAllCategories().map((rows) => rows.map(_toModel).toList());

  // ── 单次读取 ─────────────────────────────────────────────────────

  Future<List<CategoryModel>> getAll() async {
    final rows = await _db.getAllCategories();
    return rows.map(_toModel).toList();
  }

  // ── 写入 ─────────────────────────────────────────────────────────

  Future<CategoryModel> create(CategoryModel model) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = model.id.isEmpty ? _uuid.v4() : model.id;

    await _db.insertCategory(
      CategoriesCompanion(
        id: Value(id),
        name: Value(model.name),
        icon: Value(model.icon),
        colorValue: Value(model.colorValue),
        parentId: Value(model.parentId),
        sortOrder: Value(model.sortOrder),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    );

    onChanged?.call();
    return model.copyWith(id: id);
  }

  Future<void> update(CategoryModel model) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final existing = await (_db.select(_db.categories)
          ..where((t) => t.id.equals(model.id)))
        .getSingle();
    await _db.updateCategory(
      CategoriesCompanion(
        id: Value(model.id),
        name: Value(model.name),
        icon: Value(model.icon),
        colorValue: Value(model.colorValue),
        parentId: Value(model.parentId),
        sortOrder: Value(model.sortOrder),
        createdAt: Value(existing.createdAt),
        updatedAt: Value(now),
      ),
    );
    onChanged?.call();
  }

  Future<void> delete(String id) async {
    await _db.transaction(() async {
      await (_db.update(_db.vaultItems)..where((t) => t.categoryId.equals(id)))
          .write(const VaultItemsCompanion(categoryId: Value(null)));
      await (_db.update(_db.categories)..where((t) => t.parentId.equals(id)))
          .write(const CategoriesCompanion(parentId: Value(null)));
      await _db.deleteCategory(id);
    });
    onChanged?.call();
  }

  Future<void> reorder(List<CategoryModel> ordered) async {
    await _db.transaction(() async {
      for (var i = 0; i < ordered.length; i++) {
        await (_db.update(_db.categories)
              ..where((t) => t.id.equals(ordered[i].id)))
            .write(CategoriesCompanion(sortOrder: Value(i)));
      }
    });
    onChanged?.call();
  }
}
