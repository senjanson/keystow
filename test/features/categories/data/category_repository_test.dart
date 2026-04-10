import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/domain/category_model.dart';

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
  });
}
