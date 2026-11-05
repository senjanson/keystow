import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/settings/data/bitwarden_importer.dart';
import 'package:password_vault/features/settings/data/csv_exporter.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';

const _header =
    'folder,favorite,type,name,notes,fields,reprompt,login_uri,login_username,login_password,login_totp';

void main() {
  late AppDatabase db;
  late VaultRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = VaultRepository(
      db: db,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 5)),
    );
  });

  tearDown(() => db.close());

  test('密码首尾的空格原样保留', () async {
    await BwImporter.importCsv(
      '$_header\n,0,login,GitHub,,,0,https://github.com,me," pass word ",',
      repo,
    );

    final details = await repo.getAllDetails();
    expect(details.single.loginData!.password, ' pass word ');
  });

  test('多个网址分开保存，导出再导入不丢失', () async {
    await BwImporter.importCsv(
      '$_header\n,0,login,GitHub,,,0,"https://a.com,https://b.com",me,pw,',
      repo,
    );

    var details = await repo.getAllDetails();
    expect(details.single.loginData!.urls, ['https://a.com', 'https://b.com']);

    final csv = await CsvExporter.generate(repo);
    final otherDb = AppDatabase(NativeDatabase.memory());
    addTearDown(otherDb.close);
    final otherRepo = VaultRepository(
      db: otherDb,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 6)),
    );
    await BwImporter.importCsv(csv, otherRepo);

    details = await otherRepo.getAllDetails();
    expect(details.single.loginData!.urls, ['https://a.com', 'https://b.com']);
  });

  test('跳过的行也更新进度', () async {
    final progress = <int>[];

    await BwImporter.importCsv(
      '$_header\n,0,login,,,,0,,,,\n,0,login,GitHub,,,0,,me,pw,\n,0,card,Visa,,,0,,,,',
      repo,
      onProgress: (current, _) => progress.add(current),
    );

    expect(progress, [1, 2, 3]);
  });
}
