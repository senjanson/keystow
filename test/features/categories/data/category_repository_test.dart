import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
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

    test('改名时不带回打开窗口时的旧顺序和上级', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = CategoryRepository(db: db);
      final opened = await repo.create(
        const CategoryModel(id: 'a', name: '工作', sortOrder: 0),
      );
      await repo.create(const CategoryModel(id: 'b', name: '上级', sortOrder: 1));
      // 编辑窗口开着时，其他设备的新顺序同步过来了
      await (db.update(db.categories)..where((t) => t.id.equals('a'))).write(
        const CategoriesCompanion(sortOrder: Value(5), parentId: Value('b')),
      );
      await db.update(db.syncRecords).write(
            const SyncRecordsCompanion(dirty: Value(0)),
          );

      await repo.update(
        opened.copyWith(name: '工作账号', icon: 'work', colorValue: 1),
      );
      final row = (await db.getAllCategories()).firstWhere((c) => c.id == 'a');
      expect((row.name, row.icon, row.colorValue), ('工作账号', 'work', 1));
      expect((row.sortOrder, row.parentId), (5, 'b'));
      // 只算内容改过，顺序不会又同步出去
      final record = (await db.select(db.syncRecords).get())
          .firstWhere((r) => r.id == 'a');
      expect(record.dirty, 1);

      // 编辑期间在别的设备上删掉了，不能当成保存成功
      await repo.delete('a');
      await expectLater(repo.update(opened), throwsStateError);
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
