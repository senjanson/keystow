import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/domain/category_model.dart';
import 'package:password_vault/features/settings/data/bitwarden_importer.dart';
import 'package:password_vault/features/settings/data/csv_exporter.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

void main() {
  group('CsvExporter.generate', () {
    test('不会导出废纸篓中的条目', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = VaultRepository(
        db: db,
        fieldKey: Uint8List.fromList(List<int>.filled(32, 3)),
      );

      final active = await repo.create(
        VaultItemModel(
          id: '',
          type: VaultItemType.login,
          title: 'Active',
          subtitle: 'active-user',
          isFavorite: false,
          createdAt: 1,
          updatedAt: 1,
          useCount: 0,
        ),
        jsonEncode({
          'urls': ['https://active.example.com'],
          'username': 'active-user',
          'password': 'active-pass',
        }),
      );

      final trashed = await repo.create(
        VaultItemModel(
          id: '',
          type: VaultItemType.login,
          title: 'Trashed',
          subtitle: 'trashed-user',
          isFavorite: false,
          createdAt: 2,
          updatedAt: 2,
          useCount: 0,
        ),
        jsonEncode({
          'urls': ['https://trashed.example.com'],
          'username': 'trashed-user',
          'password': 'trashed-pass',
        }),
      );

      await repo.delete(trashed.id);

      final csv = await CsvExporter.generate(repo);

      expect(csv, contains(active.title));
      expect(csv, isNot(contains('Trashed')));
      expect(csv, isNot(contains('trashed-pass')));

      await db.close();
    });
  });

  group('CsvExporter.generate 的 folder 列（B13）', () {
    test('写分类名，导入时变回分类', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final key = Uint8List.fromList(List<int>.filled(32, 3));
      final repo = VaultRepository(db: db, fieldKey: key);
      final categoryRepo = CategoryRepository(db: db);
      final work = await categoryRepo.create(const CategoryModel(
        id: '',
        name: 'Work, team',
        sortOrder: 0,
      ));
      Future<void> add(String title, String? categoryId) => repo.create(
            VaultItemModel(
              id: '',
              categoryId: categoryId,
              type: VaultItemType.login,
              title: title,
              isFavorite: false,
              createdAt: 1,
              updatedAt: 1,
              useCount: 0,
            ),
            jsonEncode({'username': 'u', 'password': 'p'}),
          );
      await add('InWork', work.id);
      await add('NoCategory', null);

      final csv =
          await CsvExporter.generate(repo, categoryRepo: categoryRepo);
      final lines = csv.trim().split('\n');
      expect(lines.firstWhere((l) => l.contains('InWork')),
          startsWith('"Work, team",'));
      expect(lines.firstWhere((l) => l.contains('NoCategory')),
          startsWith(','));

      final otherDb = AppDatabase(NativeDatabase.memory());
      addTearDown(otherDb.close);
      final otherRepo = VaultRepository(db: otherDb, fieldKey: key);
      final otherCategories = CategoryRepository(db: otherDb);
      await BwImporter.importCsv(csv, otherRepo,
          categoryRepo: otherCategories);
      final imported = await otherRepo.getAll();
      final category = (await otherCategories.getAll()).single;
      expect(category.name, 'Work, team');
      expect(imported.firstWhere((m) => m.title == 'InWork').categoryId,
          category.id);
      expect(imported.firstWhere((m) => m.title == 'NoCategory').categoryId,
          isNull);
    });
  });

  test('安全备注的自定义字段写进 fields 列，再导入不丢失', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final key = Uint8List.fromList(List<int>.filled(32, 3));
    final repo = VaultRepository(db: db, fieldKey: key);
    await repo.create(
      VaultItemModel(
        id: '',
        type: VaultItemType.secureNote,
        title: 'Bank',
        isFavorite: false,
        createdAt: 1,
        updatedAt: 1,
        useCount: 0,
      ),
      jsonEncode(
        const SecureNoteData(
          notes: 'body',
          customFields: [
            CustomField(name: 'PIN', value: '1234', hidden: true),
            CustomField(name: 'Branch', value: 'East'),
          ],
        ).toJson(),
      ),
    );

    final csv = await CsvExporter.generate(repo);

    final otherDb = AppDatabase(NativeDatabase.memory());
    addTearDown(otherDb.close);
    final otherRepo = VaultRepository(db: otherDb, fieldKey: key);
    await BwImporter.importCsv(csv, otherRepo);
    expect(
      (await otherRepo.getAllDetails()).single.secureNoteData!.notes,
      'body\n\nPIN: 1234\nBranch: East',
    );
  });

  group('CsvExporter.scheduleShareCopyCleanup', () {
    test('到期后只删这次导出在 share_plus 里的副本', () async {
      final dir = await Directory.systemTemp.createTemp('csv_share_test');
      addTearDown(() => dir.delete(recursive: true));
      final shareCache = await Directory('${dir.path}/share_plus').create();
      final thisCopy = File('${shareCache.path}/passwords_export_1.csv');
      final laterCopy = File('${shareCache.path}/passwords_export_2.csv');
      await thisCopy.writeAsString('x');
      await laterCopy.writeAsString('x');

      CsvExporter.scheduleShareCopyCleanup(
        '${dir.path}/passwords_export_1.csv',
        delay: const Duration(milliseconds: 1),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(await thisCopy.exists(), isFalse);
      expect(await laterCopy.exists(), isTrue);
    });

    test('副本不存在时不报错', () async {
      final dir = await Directory.systemTemp.createTemp('csv_share_test');
      addTearDown(() => dir.delete(recursive: true));

      CsvExporter.scheduleShareCopyCleanup(
        '${dir.path}/passwords_export_1.csv',
        delay: const Duration(milliseconds: 1),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
  });
}
