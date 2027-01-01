import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/settings/data/bitwarden_importer.dart';
import 'package:password_vault/features/settings/data/json_exporter.dart';
import 'package:password_vault/features/settings/data/onepassword_1pux_importer.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

/// 导入时不该悄悄丢掉或改掉的内容。
ImportBatch _open(String text) =>
    (BwImporter.openText(text) as ReadyImportFile).batch;

String _kv(String key, String value) =>
    '<String><Key>$key</Key><Value>$value</Value></String>';

/// 16 个相同字节的 UUID：XML 里是 base64，引用里是十六进制。
String _uuid(int byte) => base64Encode(List.filled(16, byte));
String _ref(String field, int byte) =>
    '{REF:$field@I:${byte.toRadixString(16).padLeft(2, '0').toUpperCase() * 16}}';

String _entry(int uuid, String strings, {String history = ''}) =>
    '<Entry><UUID>${_uuid(uuid)}</UUID>$strings'
    '${history.isEmpty ? '' : '<History>$history</History>'}</Entry>';

String _old(String strings, {String time = '2024-01-02T03:04:05Z'}) =>
    '<Entry><Times><LastModificationTime>$time</LastModificationTime></Times>'
    '$strings</Entry>';

ImportBatch _keePass(List<String> entries) =>
    _open('<?xml version="1.0"?><KeePassFile><Root><Group><Name>R</Name>'
        '${entries.join()}</Group></Root></KeePassFile>');

void main() {
  late AppDatabase db;
  late VaultRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = VaultRepository(
      db: db,
      fieldKey: Uint8List.fromList(List.filled(32, 3)),
    );
  });
  tearDown(() => db.close());

  group('KeePass 引用别的条目', () {
    test('换成被引用条目的真正内容，大小写、夹在文字里、连着引用都认', () {
      final batch = _keePass([
        _entry(
            1,
            _kv('Title', 'A') +
                _kv('UserName', 'u') +
                _kv('Password', 's3cret ')),
        _entry(
          2,
          _kv('Title', 'B') +
              _kv('UserName', _ref('U', 1).toLowerCase()) +
              _kv('Password', _ref('P', 1)) +
              _kv('URL', 'https://x.com/${_ref('U', 1)}') +
              _kv('Extra', _ref('P', 1)),
        ),
        _entry(3, _kv('Title', 'C') + _kv('Password', _ref('P', 2))),
      ]);
      final b = batch.entryAt(1)!.login!;
      expect(b.username, 'u');
      expect(b.password, 's3cret ');
      expect(b.urls, ['https://x.com/u']);
      // 引用的是密码，也要默认隐藏
      expect(b.customFields.single.value, 's3cret ');
      expect(b.customFields.single.hidden, isTrue);
      expect(batch.entryAt(2)!.login!.password, 's3cret ');
    });

    test('找不到、成环的算失败，不存一串引用；别的条目照常导入', () async {
      final result = await BwImporter.importBatch(
        _keePass([
          _entry(1, _kv('Title', 'missing') + _kv('Password', _ref('P', 9))),
          _entry(2, _kv('Title', 'loop') + _kv('Password', _ref('P', 2))),
          _entry(3, _kv('Title', 'ok') + _kv('Password', 'p')),
        ]),
        repo,
      );
      expect(result.imported, 1);
      expect(result.errors, hasLength(2));
      expect((await repo.getAll()).single.title, 'ok');
    });

    test('备注里换不了的引用原样留着，不连累整条', () {
      final note = 'see ${_ref('N', 9)}';
      final batch = _keePass([
        _entry(
            1, _kv('Title', 'a') + _kv('Password', 'p') + _kv('Notes', note)),
      ]);
      expect(batch.entryAt(0)!.login!.notes, note);
    });
  });

  group('没有标题的条目也导入', () {
    test('Enpass', () async {
      Map<String, Object?> item(String category, Map<String, Object?> field) =>
          {
            'category': category,
            'template_type': '$category.default',
            'title': '',
            'fields': [field],
          };
      final result = await BwImporter.importBatch(
        _open(jsonEncode({
          'items': [
            item('login', {'type': 'password', 'value': 'pw'}),
            item('creditcard', {'type': 'ccNumber', 'value': '4111'}),
            item('identity', {'type': 'phone', 'value': '123'}),
            item('note', {'type': 'text', 'label': 'a', 'value': 'b'}),
            // 什么都没有的照旧跳过
            item('login', {'type': 'password', 'value': ''}),
          ],
        })),
        repo,
        untitled: '无标题',
      );
      expect(result.imported, 4);
      expect(result.skipped, 1);
      expect((await repo.getAll()).map((i) => i.title).toSet(), {'无标题'});
    });

    test('KeePass、1Password 的备注', () {
      final keePass = _keePass([
        _entry(1, _kv('Title', '') + _kv('Notes', 'hello')),
        _entry(2, _kv('Title', '') + _kv('Notes', '')),
      ]);
      expect(keePass.entryAt(0)!.note!.notes, 'hello');
      expect(keePass.entryAt(1), isNull);

      final onePux = OnePuxExport.fromJson({
        'accounts': [
          {
            'vaults': [
              {
                'items': [
                  {
                    'categoryUuid': '003',
                    'overview': {'title': ''},
                    'details': {'notesPlain': 'hello'},
                  },
                ],
              },
            ],
          },
        ],
      })!;
      expect(onePux.entryAt(0)!.note!.notes, 'hello');
    });

    test('CSV：Dashlane 备注和银行卡、Proton Pass、NordPass、LastPass、RoboForm',
        () async {
      for (final csv in [
        'title,note\n,hello\n',
        'type,account_name,cc_number\ncredit_card,,4111\n',
        'type,name,url,email,username,password,note,totp,createTime,modifyTime,vault\n'
            'note,,,,,,hello,,,,\n',
        'name,url,username,password,note,cardholdername,cardnumber,type\n'
            ',,,,hello,,,note\n',
        'url,username,password,extra,name,grouping,fav\n'
            'http://sn,,,hello,,,0\n',
        'Name,Url,Login,Pwd,Note,Folder,Rf_fields\n,,,,hello,,\n',
      ]) {
        final entry = _open(csv).entryAt(0);
        expect(entry, isNotNull, reason: csv);
        expect(entry!.isEmpty, isFalse, reason: csv);
      }
    });
  });

  test('Dashlane 的门禁密码默认隐藏', () {
    final entry = _open(
      'type,title,first_name,last_name,item_name,address,address_door_code\n'
      'address,,,,Home,1 street,1234\n',
    ).entryAt(0)!;
    final code = entry.identity!.customFields.single;
    expect(code.value, '1234');
    expect(code.hidden, isTrue);
  });

  group('当前密码是空的，旧密码也保留', () {
    test('KeePass', () {
      final entry = _keePass([
        _entry(
          1,
          _kv('Title', 'a') + _kv('Password', '') + _kv('Notes', 'n'),
          history: _old(_kv('Password', 'old')),
        ),
      ]).entryAt(0)!;
      expect(entry.login!.password, isNull);
      expect(entry.login!.notes, 'n');
      expect(entry.login!.passwordHistory.single.password, 'old');
    });

    test('1Password', () {
      final entry = OnePuxExport.fromJson({
        'accounts': [
          {
            'vaults': [
              {
                'items': [
                  {
                    'categoryUuid': '005',
                    'overview': {'title': 'a'},
                    'details': {
                      'notesPlain': 'n',
                      'passwordHistory': [
                        {'value': 'old', 'time': 1700000000},
                      ],
                    },
                  },
                ],
              },
            ],
          },
        ],
      })!
          .entryAt(0)!;
      expect(entry.login!.passwordHistory.single.password, 'old');
    });
  });

  test('数出没带过来的通行密钥和附件', () async {
    final bitwarden = await BwImporter.importBitwardenJson(
      jsonEncode({
        'encrypted': false,
        'items': [
          {
            'type': 1,
            'name': 'a',
            'login': {
              'username': 'u',
              'fido2Credentials': [
                {'credentialId': 'x'},
              ],
            },
          },
          {
            'type': 1,
            'name': 'b',
            'login': {'password': 'p', 'fido2Credentials': <Object>[]},
          },
        ],
      }),
      repo,
    );
    expect(bitwarden.imported, 2);
    expect(bitwarden.lostPasskeys, 1);
    expect(bitwarden.lostAttachments, 0);

    final onePassword = OnePuxExport.fromJson({
      'accounts': [
        {
          'vaults': [
            {
              'items': [
                {
                  'categoryUuid': '006',
                  'overview': {'title': 'codes'},
                  'details': {
                    'documentAttributes': {
                      'fileName': 'codes.txt',
                      'documentId': 'd',
                    },
                  },
                },
                {
                  'categoryUuid': '005',
                  'overview': {'title': 'b'},
                  'details': {'notesPlain': 'n'},
                },
              ],
            },
          ],
        },
      ],
    })!;
    final result = await BwImporter.importBatch(onePassword, repo);
    expect(result.imported, 2);
    expect(result.lostAttachments, 1);
    expect(result.lostPasskeys, 0);
  });

  test('SSH 私钥保留最后的换行', () {
    const key = '-----BEGIN OPENSSH PRIVATE KEY-----\nabc\n'
        '-----END OPENSSH PRIVATE KEY-----\n';
    final entry = _open(jsonEncode({
      'encrypted': false,
      'items': [
        {
          'type': 5,
          'name': 'server',
          'sshKey': {'privateKey': key, 'publicKey': '  '},
        },
      ],
    })).entryAt(0)!;
    expect(entry.note!.customFields.single.value, key);
  });

  group('JSON 里的创建和修改时间', () {
    Future<VaultItemModel> importWith(Object? created, Object? revised) async {
      await BwImporter.importBitwardenJson(
        jsonEncode({
          'encrypted': false,
          'items': [
            {
              'type': 1,
              'name': 'a',
              'login': {'password': 'p'},
              'creationDate': created,
              'revisionDate': revised,
            },
          ],
        }),
        repo,
      );
      return (await repo.getAll()).single;
    }

    test('导出再导回，时间不变', () async {
      final created = DateTime.utc(2017, 3, 4, 5, 6, 7).millisecondsSinceEpoch;
      final updated = DateTime.utc(2019, 1, 2).millisecondsSinceEpoch;
      await repo.create(
        VaultItemModel(
          id: '',
          title: 'a',
          type: VaultItemType.login,
          isFavorite: false,
          createdAt: created,
          updatedAt: updated,
          useCount: 0,
        ),
        jsonEncode(const LoginData(password: 'p').toJson()),
        preserveMetadata: true,
      );
      final json = await JsonExporter.generate(repo);
      await db.delete(db.vaultItems).go();
      await BwImporter.importBitwardenJson(json, repo);
      final item = (await repo.getAll()).single;
      expect(item.createdAt, created);
      expect(item.updatedAt, updated);
    });

    test('没写、写错、在将来的都用导入的时间', () async {
      final before = DateTime.now().millisecondsSinceEpoch;
      final item = await importWith('not a date', '2999-01-01T00:00:00Z');
      final after = DateTime.now().millisecondsSinceEpoch;
      expect(item.createdAt, inInclusiveRange(before, after));
      expect(item.updatedAt, inInclusiveRange(before, after));
    });

    test('只有创建时间、修改时间比创建还早时，修改时间不早于创建时间', () async {
      final item = await importWith(
        '2020-01-01T00:00:00Z',
        '2019-01-01T00:00:00Z',
      );
      expect(item.createdAt, DateTime.utc(2020).millisecondsSinceEpoch);
      expect(item.updatedAt, item.createdAt);
    });
  });
}
