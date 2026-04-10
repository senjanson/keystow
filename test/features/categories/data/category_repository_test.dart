import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/domain/category_model.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

void main() {
  group('CategoryRepository.onChanged', () {
    test('分类增删改排都会触发回调', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = CategoryRepository(db: db);
      var changeCount = 0;
      repo.onChanged = () => changeCount++;

      final work = await repo.create(
        const CategoryModel(
          id: '',
          name: '工作',
          icon: 'work',
          colorValue: 0xFF007AFF,
          parentId: null,
          sortOrder: 0,
        ),
      );
      final life = await repo.create(
        const CategoryModel(
          id: '',
          name: '生活',
          icon: 'home',
          colorValue: 0xFF34C759,
          parentId: null,
          sortOrder: 1,
        ),
      );

      await repo.update(work.copyWith(name: '工作账号'));
      await repo.reorder([life, work]);
      await repo.delete(life.id);

      expect(changeCount, 5);
      await db.close();
    });

    test('删除分类时会解除条目和子分类引用', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = CategoryRepository(db: db);
      final vaultRepo = VaultRepository(
        db: db,
        fieldKey: Uint8List.fromList(List<int>.filled(32, 1)),
      );

      final parent = await repo.create(
        const CategoryModel(
          id: '',
          name: '父分类',
          icon: 'folder',
          colorValue: 0xFF007AFF,
          parentId: null,
          sortOrder: 0,
        ),
      );
      final child = await repo.create(
        CategoryModel(
          id: '',
          name: '子分类',
          icon: 'folder',
          colorValue: 0xFF34C759,
          parentId: parent.id,
          sortOrder: 1,
        ),
      );

      await vaultRepo.create(
        VaultItemModel(
          id: '',
          categoryId: parent.id,
          type: VaultItemType.login,
          title: 'GitHub',
          subtitle: 'octocat',
          isFavorite: false,
          createdAt: 1,
          updatedAt: 1,
          useCount: 0,
        ),
        '{"username":"octocat","password":"secret"}',
      );

      await repo.delete(parent.id);

      final remainingCategories = await db.getAllCategories();
      final items = await db.getAllVaultItems();

      expect(
        remainingCategories.map((category) => category.id),
        isNot(contains(parent.id)),
      );
      expect(remainingCategories.single.id, child.id);
      expect(remainingCategories.single.parentId, isNull);
      expect(items.single.categoryId, isNull);

      await db.close();
    });
  });
}
