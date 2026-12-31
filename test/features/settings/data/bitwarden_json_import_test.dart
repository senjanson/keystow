import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/settings/data/bitwarden_importer.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

/// Bitwarden「.json」导出的样子：个人密码库，五种类型各一条。
final _export = jsonEncode({
  'encrypted': false,
  'folders': [
    {'id': 'f1', 'name': 'Work'},
  ],
  'items': [
    {
      'id': 'i1',
      'folderId': 'f1',
      'type': 1,
      'name': 'GitHub',
      'notes': 'memo',
      'favorite': true,
      'deletedDate': null,
      'fields': [
        {'name': 'pin', 'value': '1234', 'type': 1, 'linkedId': null},
        {'name': 'plain', 'value': 'shown', 'type': 0, 'linkedId': null},
        {'name': 'linked', 'value': null, 'type': 3, 'linkedId': 100},
      ],
      'login': {
        'uris': [
          {'match': null, 'uri': 'https://github.com'},
          {'match': null, 'uri': 'https://gist.github.com/a,b'},
        ],
        'username': 'me',
        'password': ' pw ',
        'totp': 'JBSWY3DPEHPK3PXP',
      },
      'passwordHistory': [
        {'lastUsedDate': '2024-01-02T03:04:05.000Z', 'password': 'old1'},
        {'lastUsedDate': '2025-01-02T03:04:05.000Z', 'password': 'old2'},
      ],
    },
    {
      'id': 'i2',
      'folderId': null,
      'type': 2,
      'name': 'MyNote',
      'notes': 'note body',
      'favorite': false,
      'secureNote': {'type': 0},
      'fields': [
        {'name': 'k', 'value': 'v', 'type': 0},
      ],
    },
    {
      'id': 'i3',
      'folderId': 'f1',
      'type': 3,
      'name': 'MyCard',
      'notes': 'card memo',
      'favorite': false,
      'card': {
        'cardholderName': 'Zhang San',
        'brand': 'Visa',
        'number': '4111 1111 1111 1111',
        'expMonth': '6',
        'expYear': '2030',
        'code': '123',
      },
    },
    {
      'id': 'i4',
      'folderId': null,
      'type': 4,
      'name': 'Me',
      'notes': null,
      'favorite': false,
      'identity': {
        'title': 'Mr',
        'firstName': 'San',
        'middleName': null,
        'lastName': 'Zhang',
        'address1': '1 Main St',
        'address2': null,
        'address3': null,
        'city': 'Springfield',
        'state': 'IL',
        'postalCode': '62701',
        'country': 'US',
        'company': 'ACME',
        'email': 'me@example.com',
        'phone': '555-0100',
        'ssn': '000-00-0000',
        'username': 'zs',
        'passportNumber': 'P1',
        'licenseNumber': null,
      },
    },
    {
      'id': 'i5',
      'folderId': null,
      'type': 5,
      'name': 'Server key',
      'notes': null,
      'favorite': false,
      'sshKey': {
        'privateKey': 'PRIVATE',
        'publicKey': 'ssh-ed25519 AAAA',
        'keyFingerprint': 'SHA256:abc',
      },
    },
    // 还不认识的类型：能读到的内容存成安全备注
    {
      'type': 6,
      'name': 'My bank',
      'notes': 'bank memo',
      'bankAccount': {'bankName': 'ICBC', 'accountNumber': '6222', 'pin': null},
    },
    // 回收站里的、没有名字的、没有内容的都跳过
    {'type': 1, 'name': 'Trashed', 'deletedDate': '2025-01-01T00:00:00Z'},
    {'type': 1, 'name': '', 'login': {}},
    {'type': 99, 'name': 'Unknown'},
  ],
});

void main() {
  late AppDatabase db;
  late VaultRepository repo;
  late CategoryRepository categoryRepo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = VaultRepository(
      db: db,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 5)),
    );
    categoryRepo = CategoryRepository(db: db);
  });

  tearDown(() => db.close());

  Future<VaultItemDetail> byTitle(String title) async =>
      (await repo.getAllDetails()).firstWhere((d) => d.item.title == title);

  test('各种类型都导入，回收站里的、没名字的、没内容的跳过', () async {
    final result = await BwImporter.importFile(
      _export,
      repo,
      categoryRepo: categoryRepo,
    );

    expect(result.imported, 6);
    expect(result.skipped, 3);
    expect(result.errors, isEmpty);
    expect(result.total, 9);
  });

  test('登录：多个网址、验证码、字段类型、密码历史都保留', () async {
    await BwImporter.importFile(_export, repo, categoryRepo: categoryRepo);

    final gh = await byTitle('GitHub');
    final work = (await categoryRepo.getAll()).single;
    expect(work.name, 'Work');
    expect(gh.item.categoryId, work.id);
    expect(gh.item.isFavorite, isTrue);
    expect(gh.item.subtitle, 'me');
    final d = gh.loginData!;
    // JSON 里网址是数组，带逗号的网址不会被拆开
    expect(d.urls, ['https://github.com', 'https://gist.github.com/a,b']);
    expect(d.password, ' pw ');
    expect(d.totp, 'JBSWY3DPEHPK3PXP');
    expect(d.notes, 'memo');
    // 关联字段没有自己的值，不导入；隐藏字段保持隐藏
    expect(d.customFields.map((f) => (f.name, f.value, f.hidden)), [
      ('pin', '1234', true),
      ('plain', 'shown', false),
    ]);
    // 最新的在前
    expect(d.passwordHistory.map((e) => e.password), ['old2', 'old1']);
  });

  test('安全备注：正文和自定义字段分开保存', () async {
    await BwImporter.importFile(_export, repo);

    final note = await byTitle('MyNote');
    expect(note.item.type, VaultItemType.secureNote);
    expect(note.secureNoteData!.notes, 'note body');
    expect(note.secureNoteData!.customFields.single.value, 'v');
  });

  test('银行卡：卡号去掉空格，月份补成两位', () async {
    await BwImporter.importFile(_export, repo, categoryRepo: categoryRepo);

    final card = await byTitle('MyCard');
    expect(card.item.type, VaultItemType.card);
    expect(card.item.subtitle, 'Zhang San');
    expect(card.item.categoryId, isNotNull);
    final d = card.cardData!;
    expect(d.number, '4111111111111111');
    expect(d.brand, 'Visa');
    expect(d.expMonth, '06');
    expect(d.expYear, '2030');
    expect(d.cvv, '123');
    expect(d.notes, 'card memo');
  });

  test('身份：地址拼成多行，没有对应栏位的内容放进自定义字段', () async {
    await BwImporter.importFile(_export, repo);

    final me = await byTitle('Me');
    expect(me.item.type, VaultItemType.identity);
    expect(me.item.subtitle, 'San Zhang');
    final d = me.identityData!;
    expect(d.firstName, 'San');
    expect(d.lastName, 'Zhang');
    expect(d.email, 'me@example.com');
    expect(d.phone, '555-0100');
    expect(d.address, '1 Main St\nSpringfield\nIL\n62701\nUS');
    expect({for (final f in d.customFields) f.name: (f.value, f.hidden)}, {
      'Title': ('Mr', false),
      'Company': ('ACME', false),
      'Username': ('zs', false),
      'SSN': ('000-00-0000', true),
      'Passport number': ('P1', true),
    });
  });

  test('没有名字但有密码的登录也导入', () async {
    final batch = (BwImporter.openText(jsonEncode({
      'encrypted': false,
      'items': [
        {
          'type': 1,
          'name': null,
          'login': {'password': 'only-pw'},
        },
      ],
    })) as ReadyImportFile)
        .batch;

    final result = await BwImporter.importBatch(batch, repo, untitled: '未命名');

    expect(result.imported, 1);
    expect((await byTitle('未命名')).loginData!.password, 'only-pw');
  });

  test('SSH 密钥存成安全备注，私钥隐藏', () async {
    await BwImporter.importFile(_export, repo);

    final key = await byTitle('Server key');
    expect(key.item.type, VaultItemType.secureNote);
    expect(
      {
        for (final f in key.secureNoteData!.customFields)
          f.name: (f.value, f.hidden),
      },
      {
        'Private key': ('PRIVATE', true),
        'Public key': ('ssh-ed25519 AAAA', false),
        'Fingerprint': ('SHA256:abc', false),
      },
    );
  });

  test('还不认识的类型存成安全备注，内容默认隐藏', () async {
    await BwImporter.importFile(_export, repo);

    final bank = await byTitle('My bank');
    expect(bank.item.type, VaultItemType.secureNote);
    expect(bank.secureNoteData!.notes, 'bank memo');
    expect(
      bank.secureNoteData!.customFields.map((f) => (f.name, f.value, f.hidden)),
      [('bankName', 'ICBC', true), ('accountNumber', '6222', true)],
    );
  });

  test('重新导入同一个文件全部跳过，银行卡和身份也不重复', () async {
    await BwImporter.importFile(_export, repo, categoryRepo: categoryRepo);
    final again =
        await BwImporter.importFile(_export, repo, categoryRepo: categoryRepo);

    expect(again.imported, 0);
    expect(again.skipped, 9);
    expect((await repo.getAll()).length, 6);
    expect((await categoryRepo.getAll()).length, 1);
  });

  test('组织导出没有文件夹，用第一个集合当分类', () async {
    final result = await BwImporter.importFile(
      jsonEncode({
        'encrypted': false,
        'collections': [
          {'id': 'c1', 'organizationId': 'o1', 'name': 'Team'},
        ],
        'items': [
          {
            'type': 1,
            'name': 'Shared',
            'collectionIds': ['c1'],
            'login': {'username': 'u', 'password': 'p'},
          },
        ],
      }),
      repo,
      categoryRepo: categoryRepo,
    );

    expect(result.imported, 1);
    final team = (await categoryRepo.getAll()).single;
    expect(team.name, 'Team');
    expect((await byTitle('Shared')).item.categoryId, team.id);
  });

  test('加密的导出报 EncryptedImportFileException，什么也不写', () async {
    for (final file in [
      // 账号加密
      {'encrypted': true, 'encKeyValidation_DO_NOT_EDIT': 'x', 'items': []},
      // 设了文件密码
      {'encrypted': true, 'passwordProtected': true, 'salt': 's', 'data': 'd'},
    ]) {
      await expectLater(
        BwImporter.importFile(jsonEncode(file), repo),
        throwsA(isA<EncryptedImportFileException>()),
      );
    }
    expect(await repo.getAll(), isEmpty);
  });

  test('不是 Bitwarden 导出的 JSON、坏掉的 JSON 都算认不出', () async {
    for (final content in ['{"foo": 1}', '[1, 2]', '{"items": ']) {
      await expectLater(
        BwImporter.importFile(content, repo),
        throwsA(isA<CsvFormatNotRecognizedException>()),
      );
    }
    expect(await repo.getAll(), isEmpty);
  });

  test('内容不对的条目跳过或按空内容导入，不影响别的条目', () async {
    final result = await BwImporter.importFile(
      jsonEncode({
        'items': [
          'not an item',
          {'type': 1, 'name': 'Ok', 'login': 'not a map'},
        ],
      }),
      repo,
    );

    expect(result.imported, 1);
    expect(result.skipped, 1);
    expect((await byTitle('Ok')).loginData!.username, isNull);
  });

  group('文件编码', () {
    const csv = 'name,url,username,password\n网站,https://a.com,me,pw';

    List<int> utf16(String s, {required bool littleEndian}) => [
          ...littleEndian ? [0xFF, 0xFE] : [0xFE, 0xFF],
          for (final u in s.codeUnits)
            ...littleEndian ? [u & 0xFF, u >> 8] : [u >> 8, u & 0xFF],
        ];

    test('UTF-8 和带 BOM 的 UTF-16 都能读', () {
      expect(BwImporter.decodeText(utf8.encode(csv)), csv);
      expect(BwImporter.decodeText(utf16(csv, littleEndian: true)), csv);
      expect(BwImporter.decodeText(utf16(csv, littleEndian: false)), csv);
    });

    test('不是合法 UTF-8 时按 GBK 读', () {
      // GBK 编码的「网站」
      expect(BwImporter.decodeText([0xCD, 0xF8, 0xD5, 0xBE]), '网站');
    });

    test('UTF-8 和 GBK 都不合法时报错，不替换成别的字符', () {
      // 0xFF 在两种编码里都不能出现；0xCD 后面跟换行不是完整的 GBK 字符
      expect(
        () => BwImporter.decodeText([0x61, 0xFF, 0x62]),
        throwsFormatException,
      );
      expect(
        () => BwImporter.decodeText([0xCD, 0x0A]),
        throwsFormatException,
      );
    });

    test('带 UTF-8 BOM 却不是合法 UTF-8 时报错，不再猜成 GBK', () {
      expect(
        () => BwImporter.decodeText([0xEF, 0xBB, 0xBF, 0xCD, 0xF8, 0xD5, 0xBE]),
        throwsFormatException,
      );
    });
  });
}
