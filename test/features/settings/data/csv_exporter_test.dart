import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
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
