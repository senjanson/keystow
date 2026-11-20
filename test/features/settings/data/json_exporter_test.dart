import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/domain/category_model.dart';
import 'package:password_vault/features/settings/data/bitwarden_importer.dart';
import 'package:password_vault/features/settings/data/json_exporter.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

void main() {
  late AppDatabase db;
  late VaultRepository repo;
  late CategoryRepository categoryRepo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = VaultRepository(
      db: db,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 3)),
    );
    categoryRepo = CategoryRepository(db: db);
  });

  tearDown(() => db.close());

  Future<VaultItemModel> add(
    VaultItemType type,
    String title,
    Map<String, dynamic> data, {
    String? categoryId,
    bool favorite = false,
  }) =>
      repo.create(
        VaultItemModel(
          id: '',
          categoryId: categoryId,
          type: type,
          title: title,
          isFavorite: favorite,
          createdAt: 1710000000000,
          updatedAt: 1710000001000,
          useCount: 0,
        ),
        jsonEncode(data),
        preserveMetadata: true,
      );

  final login = const LoginData(
    urls: ['https://github.com', 'https://gist.github.com'],
    username: 'octocat',
    password: ' p@ss word ',
    totp: 'JBSWY3DPEHPK3PXP',
    notes: 'work account',
    customFields: [
      CustomField(name: 'PIN', value: '1234', hidden: true),
      CustomField(name: 'Hint', value: 'first pet'),
    ],
    passwordHistory: [
      PasswordHistoryEntry(password: 'older', changedAt: 1700000000000),
    ],
  ).toJson();
  final card = const CardData(
    cardholderName: 'Zhang San',
    number: '4111111111111111',
    brand: 'Visa',
    expMonth: '06',
    expYear: '2030',
    cvv: '123',
    notes: 'travel card',
    customFields: [CustomField(name: 'Bank', value: 'ICBC')],
  ).toJson();
  final identity = const IdentityData(
    firstName: 'San',
    lastName: 'Zhang',
    email: 'san@example.com',
    phone: '13800000000',
    address: '1 Main St\nSpringfield',
    notes: 'home',
    customFields: [CustomField(name: 'ID', value: 'X123', hidden: true)],
  ).toJson();
  final note = const SecureNoteData(
    notes: 'line one\nline two',
    customFields: [CustomField(name: 'Key', value: 'abc', hidden: true)],
  ).toJson();

  Future<void> seed() async {
    final work = await categoryRepo.create(
      const CategoryModel(id: '', name: 'Work', sortOrder: 0),
    );
    await add(VaultItemType.login, 'GitHub', login,
        categoryId: work.id, favorite: true);
    await add(VaultItemType.card, 'Visa', card);
    await add(VaultItemType.identity, 'Me', identity);
    await add(VaultItemType.secureNote, 'Wifi', note);
  }

  test('四种类型都按 Bitwarden 未加密 JSON 的结构写出', () async {
    await seed();

    final decoded =
        jsonDecode(await JsonExporter.generate(repo, categoryRepo: categoryRepo))
            as Map<String, dynamic>;

    expect(decoded['encrypted'], isFalse);
    expect((decoded['folders'] as List).single['name'], 'Work');
    final items = {
      for (final i in decoded['items'] as List) i['name'] as String: i as Map,
    };
    expect(items['GitHub']!['type'], 1);
    expect(items['Wifi']!['type'], 2);
    expect(items['Visa']!['type'], 3);
    expect(items['Me']!['type'], 4);

    final github = items['GitHub']!;
    expect(github['favorite'], isTrue);
    expect(github['folderId'], (decoded['folders'] as List).single['id']);
    expect(github['login']['password'], ' p@ss word ');
    expect(github['login']['uris'][1]['uri'], 'https://gist.github.com');
    // 隐藏字段是类型 1，普通文本是 0
    expect([for (final f in github['fields'] as List) f['type']], [1, 0]);
    expect(github['passwordHistory'].single['password'], 'older');
    expect(github['creationDate'], '2024-03-09T16:00:00.000Z');

    // Bitwarden 的月份不补零
    expect(items['Visa']!['card']['expMonth'], '6');
    expect(items['Visa']!['card']['code'], '123');
    expect(items['Me']!['identity']['address1'], '1 Main St\nSpringfield');
  });

  test('不导出废纸篓里的条目', () async {
    await add(VaultItemType.login, 'Active', login);
    final trashed = await add(VaultItemType.card, 'Trashed', card);
    await repo.delete(trashed.id);

    final decoded = jsonDecode(await JsonExporter.generate(repo)) as Map;

    expect([for (final i in decoded['items'] as List) i['name']], ['Active']);
  });

  test('导出的文件能原样导回来：四种类型、分类、收藏、自定义字段、密码历史都不丢', () async {
    await seed();
    final exported =
        await JsonExporter.generate(repo, categoryRepo: categoryRepo);

    final restoreDb = AppDatabase(NativeDatabase.memory());
    addTearDown(restoreDb.close);
    final restoreRepo = VaultRepository(
      db: restoreDb,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 9)),
    );
    final restoreCategories = CategoryRepository(db: restoreDb);
    final result = await BwImporter.importFile(
      exported,
      restoreRepo,
      categoryRepo: restoreCategories,
    );

    expect(result.errors, isEmpty);
    expect(result.imported, 4);
    final restored = {
      for (final d in await restoreRepo.getAllDetails()) d.item.title: d,
    };
    Map<String, dynamic> content(String title) =>
        jsonDecode(restored[title]!.toEncryptedJson()) as Map<String, dynamic>;

    expect(restored['GitHub']!.item.type, VaultItemType.login);
    expect(content('GitHub'), login);
    expect(restored['GitHub']!.item.isFavorite, isTrue);
    final categories = await restoreCategories.getAll();
    expect(categories.single.name, 'Work');
    expect(restored['GitHub']!.item.categoryId, categories.single.id);

    expect(restored['Visa']!.item.type, VaultItemType.card);
    expect(content('Visa'), card);
    expect(restored['Visa']!.item.categoryId, isNull);

    expect(restored['Me']!.item.type, VaultItemType.identity);
    expect(content('Me'), identity);

    expect(restored['Wifi']!.item.type, VaultItemType.secureNote);
    expect(content('Wifi'), note);
  });
}
