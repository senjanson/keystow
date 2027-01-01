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

  /// 只改名称、图标和颜色。[model] 是打开编辑窗口时读的，这期间其他设备可能同步来了
  /// 新的顺序，一起写回去会把它盖掉。
  Future<void> update(CategoryModel model) async {
    final updated = await (_db.update(_db.categories)
          ..where((t) => t.id.equals(model.id)))
        .write(
      CategoriesCompanion(
        name: Value(model.name),
        icon: Value(model.icon),
        colorValue: Value(model.colorValue),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
    // 编辑期间在别的设备上删掉了，不能当成保存成功
    if (updated == 0) throw StateError('category not found');
    onChanged?.call();
  }

  Future<void> delete(String id) async {
    await _db.transaction(() async {
      // 先删分类：触发器靠“分类已经不在了”认出下面的改动是跟着变的
      await _db.customStatement('PRAGMA defer_foreign_keys = ON;');
      await _db.deleteCategory(id);
      await (_db.update(_db.vaultItems)..where((t) => t.categoryId.equals(id)))
          .write(const VaultItemsCompanion(categoryId: Value(null)));
      await (_db.update(_db.categories)..where((t) => t.parentId.equals(id)))
          .write(const CategoriesCompanion(parentId: Value(null)));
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
