import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/settings/data/bitwarden_encrypted_json.dart';
import 'package:password_vault/features/settings/data/bitwarden_importer.dart';
import 'package:password_vault/features/settings/data/import_entry.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

/// 样本由 tool/gen_bitwarden_test_vectors.py 用 Python 的 cryptography 按 Bitwarden 的
/// 算法独立生成，和这边的 Dart 实现互相印证。
const _password = 'correct horse 电池';

String _fixture(String kdf) =>
    File('test/fixtures/bitwarden/password_protected_$kdf.json')
        .readAsStringSync();

LockedImportFile _open(String content) {
  final opened = BwImporter.openFile(Uint8List.fromList(utf8.encode(content)));
  expect(opened, isA<LockedImportFile>());
  final locked = opened as LockedImportFile;
  expect(locked.kind, LockedImportKind.bitwarden);
  expect(locked.acceptsKeyFile, isFalse);
  return locked;
}

List<ImportEntry> _entries(ImportBatch batch) => [
      for (int i = 0; i < batch.length; i++)
        if (batch.entryAt(i) case final e?) e,
    ];

void main() {
  for (final kdf in ['pbkdf2', 'argon2id']) {
    group('$kdf 派生的文件密码', () {
      test('密码正确能解开，内容和未加密的 JSON 导出一样读', () async {
        final batch = await _open(_fixture(kdf)).unlock(_password);
        final entries = _entries(batch);
        expect(entries, hasLength(2));

        final login = entries.firstWhere((e) => e.title == 'GitHub');
        expect(login.folder, '工作');
        expect(login.favorite, isTrue);
        expect(login.login!.username, 'alice');
        // 密码首尾的空格是值的一部分
        expect(login.login!.password, ' s3cret ');
        expect(login.login!.totp, 'JBSWY3DPEHPK3PXP');
        expect(login.login!.urls, ['https://github.com']);

        final card = entries.firstWhere((e) => e.title == 'Visa');
        expect(card.card!.number, '4111111111111111');
        expect(card.card!.expMonth, '06');
        expect(card.card!.cvv, '123');
      });

      test('密码错误报 ImportWrongPasswordException，可以再试', () async {
        final locked = _open(_fixture(kdf));
        await expectLater(
          locked.unlock('correct horse'),
          throwsA(isA<ImportWrongPasswordException>()),
        );
        // 同一个对象换对的密码还能解开
        expect((await locked.unlock(_password)).length, 2);
      });
    });
  }

  test('空密码直接算错，不去派生', () async {
    await expectLater(
      _open(_fixture('pbkdf2')).unlock(''),
      throwsA(isA<ImportWrongPasswordException>()),
    );
  });

  test('校验串没被改、数据被改过时报格式错误，不说是密码错', () async {
    final json = jsonDecode(_fixture('pbkdf2')) as Map<String, Object?>;
    final parts = (json['data'] as String).split('|');
    final cipherText = base64Decode(parts[1]);
    cipherText[0] ^= 1;
    json['data'] = '${parts[0]}|${base64Encode(cipherText)}|${parts[2]}';
    await expectLater(
      _open(jsonEncode(json)).unlock(_password),
      throwsFormatException,
    );
  });

  test('只用账号加密的导出（没有 passwordProtected）仍然报读不了', () {
    final json = jsonDecode(_fixture('pbkdf2')) as Map<String, Object?>
      ..remove('passwordProtected');
    expect(
      () => BwImporter.openFile(
          Uint8List.fromList(utf8.encode(jsonEncode(json)))),
      throwsA(isA<EncryptedImportFileException>()),
    );
  });

  test('不认识的 KDF 编号报不支持', () {
    final json = jsonDecode(_fixture('pbkdf2')) as Map<String, Object?>
      ..['kdfType'] = 7;
    expect(
      () => BitwardenPasswordProtectedExport.tryParse(json),
      throwsA(isA<UnsupportedImportFileException>()),
    );
  });

  test('解开后写进密码库，文件夹变成分类', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = VaultRepository(
      db: db,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 5)),
    );
    final categoryRepo = CategoryRepository(db: db);

    final batch = await _open(_fixture('pbkdf2')).unlock(_password);
    final result = await BwImporter.importBatch(
      batch,
      repo,
      categoryRepo: categoryRepo,
    );
    expect(result.imported, 2);
    final details = await repo.getAllDetails();
    final github = details.firstWhere((d) => d.item.title == 'GitHub');
    expect(github.item.type, VaultItemType.login);
    expect(github.item.isFavorite, isTrue);
    expect(
      (await categoryRepo.getAll()).single.id,
      github.item.categoryId,
    );
  });
}
