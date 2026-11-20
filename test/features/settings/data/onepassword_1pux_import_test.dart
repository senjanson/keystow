import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/features/settings/data/bitwarden_importer.dart';
import 'package:password_vault/features/settings/data/import_entry.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

/// section 里的一个字段，形状照 1Password 的导出：value 对象只有一个键，键名是值类型。
Map<String, Object?> _field(
        String id, String title, Map<String, Object?> value) =>
    {
      'title': title,
      'id': id,
      'value': value,
      'guarded': false,
      'multiline': false,
      'dontGenerate': false,
      'inputTraits': {
        'keyboard': 'default',
        'correction': 'default',
        'capitalization': 'default',
      },
    };

Map<String, Object?> _item({
  required String category,
  required String title,
  String state = 'active',
  int favIndex = 0,
  List<Map<String, Object?>> loginFields = const [],
  List<Map<String, Object?>> sections = const [],
  String notes = '',
  Map<String, Object?> overview = const {},
  Map<String, Object?> details = const {},
}) =>
    {
      'uuid': 'u-$title',
      'favIndex': favIndex,
      'createdAt': 1671029303,
      'updatedAt': 1688987066,
      'state': state,
      'categoryUuid': category,
      'details': {
        'loginFields': loginFields,
        'notesPlain': notes,
        'sections': sections,
        'passwordHistory': [],
        ...details,
      },
      'overview': {
        'subtitle': '',
        'icons': null,
        'title': title,
        'url': '',
        'ps': 0,
        'watchtowerExclusions': null,
        ...overview,
      },
    };

final _exportData = {
  'accounts': [
    {
      'attrs': {
        'accountName': 'Test',
        'name': 'Test',
        'avatar': '',
        'email': 'test@example.com',
        'uuid': 'ACCOUNTUUID',
        'domain': 'https://my.1password.com/',
      },
      'vaults': [
        {
          'attrs': {
            'uuid': 'v1',
            'desc': '',
            'avatar': '',
            'name': 'Private',
            'type': 'P',
          },
          'items': [
            _item(
              category: '001',
              title: 'Login item with two TOTP',
              favIndex: 1,
              loginFields: [
                {
                  'value': 'john@wick.com',
                  'id': '',
                  'name': 'username',
                  'fieldType': 'T',
                  'designation': 'username',
                },
                {
                  'value': ' password ',
                  'id': '',
                  'name': 'password',
                  'fieldType': 'P',
                  'designation': 'password',
                },
                {
                  'value': '1234',
                  'id': '',
                  'name': 'pin',
                  'fieldType': 'P',
                },
              ],
              sections: [
                {
                  'title': '',
                  'name': 'Section_a',
                  'fields': [
                    _field('TOTP_1', 'one-time password',
                        {'totp': 'base32secret3232'}),
                  ],
                },
                {
                  'title': '',
                  'name': 'Section_b',
                  'fields': [
                    _field('TOTP_2', 'one-time password', {
                      'totp':
                          'otpauth://totp/generator?secret=base32secret3232',
                    }),
                  ],
                },
                {
                  'title': '',
                  'name': 'add more',
                  'fields': [
                    _field('x1', 'text extra field label',
                        {'string': 'text extra'}),
                    _field('x2', 'hidden extra', {'concealed': 'secret'}),
                    _field('x3', 'empty', {'string': ''}),
                  ],
                },
              ],
              notes: 'login notes',
              overview: {
                'url': 'http://localhost:7777/dashboard/',
                'urls': [
                  {
                    'label': 'website',
                    'url': 'http://localhost:7777/dashboard/',
                    'mode': 'default'
                  },
                  {
                    'label': '',
                    'url': 'https://second.example.com',
                    'mode': 'default'
                  },
                ],
                'tags': ['Work', 'Dev'],
              },
              details: {
                'passwordHistory': [
                  {'value': 'old', 'time': 1600000000},
                ],
              },
            ),
            _item(
              category: '002',
              title: 'Credit Card item',
              sections: [
                {
                  'title': '',
                  'name': '',
                  'fields': [
                    _field('cardholder', 'cardholder name',
                        {'string': 'John Wick'}),
                    _field('type', 'type', {'menu': 'mc'}),
                    _field('ccnum', 'number',
                        {'creditCardNumber': '5555 5555 5555 4444'}),
                    _field('cvv', 'verification number', {'concealed': '123'}),
                    _field('expiry', 'expiry date', {'monthYear': 203005}),
                    _field('validFrom', 'valid from', {'monthYear': 202001}),
                  ],
                },
                {
                  'title': 'Additional Details',
                  'name': 'details',
                  'fields': [
                    _field('pin', 'PIN', {'concealed': '9876'}),
                  ],
                },
              ],
            ),
            _item(
              category: '003',
              title: 'Secure Note',
              notes: '# heading\nbody',
            ),
            _item(
              category: '004',
              title: 'Identity',
              sections: [
                {
                  'title': 'Identification',
                  'name': 'name',
                  'fields': [
                    _field('firstname', 'first name', {'string': 'George'}),
                    _field('initial', 'initial', {'string': 'S'}),
                    _field('lastname', 'last name', {'string': 'Engels'}),
                    _field('birthdate', 'birth date', {'date': 252504060}),
                  ],
                },
                {
                  'title': 'Address',
                  'name': 'address',
                  'fields': [
                    _field('address', 'address', {
                      'address': {
                        'street': '1312 Main St.',
                        'city': 'Atlantis',
                        'country': 'us',
                        'zip': '90210',
                        'state': 'California',
                      },
                    }),
                    _field(
                        'defphone', 'default phone', {'phone': '4565555555'}),
                  ],
                },
                {
                  'title': 'Internet Details',
                  'name': 'internet',
                  'fields': [
                    _field(
                        'email', 'email', {'string': 'gengels@nullvalue.test'}),
                  ],
                },
              ],
            ),
            _item(
              category: '006',
              title: 'File Item',
              details: {
                'documentAttributes': {
                  'fileName': 'block.svg',
                  'documentId': 'h3p7',
                  'decryptedSize': 294,
                },
              },
            ),
          ],
        },
        {
          'attrs': {'uuid': 'v2', 'desc': '', 'name': 'Shared', 'type': 'U'},
          'items': [
            _item(
              category: '005',
              title: 'Password item',
              details: {'password': 'pw-only'},
            ),
            _item(
              category: '001',
              title: 'Archived login',
              state: 'archived',
              loginFields: [
                {
                  'value': 'old@example.com',
                  'id': '',
                  'name': 'username',
                  'fieldType': 'T',
                  'designation': 'username',
                },
              ],
            ),
            _item(
              category: '109',
              title: 'Home Wi-Fi',
              sections: [
                {
                  'title': '',
                  'name': '',
                  'fields': [
                    _field('network_name', 'network name', {'string': 'MyNet'}),
                    _field('wireless_password', 'wireless network password', {
                      'concealed': 'wifi-pass',
                    }),
                    _field('wireless_security', 'security', {'menu': 'wpa3e'}),
                  ],
                },
              ],
            ),
            _item(
              category: '101',
              title: 'Bank Account',
              sections: [
                {
                  'title': '',
                  'name': '',
                  'fields': [
                    _field('bankName', 'bank name', {'string': 'Big Bank'}),
                    _field(
                        'accountNo', 'account number', {'string': '12345678'}),
                    _field(
                        'telephonePin', 'telephone PIN', {'concealed': '0000'}),
                  ],
                },
              ],
            ),
          ],
        },
      ],
    },
  ],
};

Uint8List _zip(Map<String, Object?> exportData, {bool withData = true}) {
  final archive = Archive();
  if (withData) {
    archive.addFile(ArchiveFile.bytes(
      'export.data',
      utf8.encode(jsonEncode(exportData)),
    ));
  }
  archive.addFile(ArchiveFile.bytes(
    'export.attributes',
    utf8.encode(jsonEncode({
      'version': 3,
      'description': '1Password Unencrypted Export',
      'timestamp': 1750229700,
    })),
  ));
  archive.addFile(
      ArchiveFile.bytes('files/h3p7__block.svg', utf8.encode('<svg/>')));
  return Uint8List.fromList(ZipEncoder().encodeBytes(archive));
}

Map<String, ImportEntry> _open(Uint8List bytes) {
  final opened = BwImporter.openFile(bytes) as ReadyImportFile;
  return {
    for (int i = 0; i < opened.batch.length; i++)
      if (opened.batch.entryAt(i) case final e?) e.title: e,
  };
}

Map<String, CustomField> _custom(List<CustomField> fields) =>
    {for (final f in fields) f.name: f};

void main() {
  late Map<String, ImportEntry> entries;

  setUpAll(() => entries = _open(_zip(_exportData)));

  test('保险库名当分类，收藏、标签、备注都保留', () {
    final login = entries['Login item with two TOTP']!;
    expect(login.folder, 'Private');
    expect(login.favorite, isTrue);
    expect(login.login!.notes, 'login notes');
    expect(_custom(login.login!.customFields)['Tags']!.value, 'Work, Dev');
    expect(entries['Password item']!.folder, 'Shared');
  });

  test('登录：账号密码、多个网址、第一个 TOTP、其余字段放进自定义字段', () {
    final login = entries['Login item with two TOTP']!.login!;
    expect(login.username, 'john@wick.com');
    expect(login.password, ' password ');
    expect(login.urls, [
      'http://localhost:7777/dashboard/',
      'https://second.example.com',
    ]);
    expect(login.totp, 'base32secret3232');
    final custom = _custom(login.customFields);
    // 第二个 TOTP 不能丢，默认隐藏
    expect(custom['one-time password']!.value,
        'otpauth://totp/generator?secret=base32secret3232');
    expect(custom['one-time password']!.hidden, isTrue);
    expect(custom['text extra field label']!.value, 'text extra');
    expect(custom['text extra field label']!.hidden, isFalse);
    expect(custom['hidden extra']!.hidden, isTrue);
    // 表单上记下来的别的输入框
    expect(custom['pin']!.value, '1234');
    expect(custom['pin']!.hidden, isTrue);
    expect(custom.containsKey('empty'), isFalse);
    expect(login.passwordHistory.single.password, 'old');
    expect(login.passwordHistory.single.changedAt, 1600000000 * 1000);
  });

  test('银行卡：卡号去空格、有效期拆开，PIN 和别的日期留在自定义字段', () {
    final card = entries['Credit Card item']!.card!;
    expect(card.cardholderName, 'John Wick');
    expect(card.number, '5555555555554444');
    expect(card.brand, 'mc');
    expect(card.expMonth, '05');
    expect(card.expYear, '2030');
    expect(card.cvv, '123');
    final custom = _custom(card.customFields);
    expect(custom['valid from']!.value, '01/2020');
    expect(custom['PIN']!.value, '9876');
    expect(custom['PIN']!.hidden, isTrue);
  });

  test('身份：姓名、邮箱、电话、地址对上栏位，生日按 UTC 取日期', () {
    final identity = entries['Identity']!.identity!;
    expect(identity.firstName, 'George');
    expect(identity.lastName, 'Engels');
    expect(identity.email, 'gengels@nullvalue.test');
    expect(identity.phone, '4565555555');
    expect(identity.address, '1312 Main St.\nAtlantis\nCalifornia\n90210\nus');
    final custom = _custom(identity.customFields);
    expect(custom['initial']!.value, 'S');
    expect(custom['birth date']!.value, '1978-01-01');
  });

  test('安全备注原样保留正文', () {
    final note = entries['Secure Note']!;
    expect(note.type, VaultItemType.secureNote);
    expect(note.note!.notes, '# heading\nbody');
  });

  test('密码条目、归档的条目、Wi-Fi 都按登录导入', () {
    expect(entries['Password item']!.login!.password, 'pw-only');
    // 这里没有归档，丢掉就是丢数据
    expect(entries['Archived login']!.login!.username, 'old@example.com');
    final wifi = entries['Home Wi-Fi']!.login!;
    expect(wifi.username, 'MyNet');
    expect(wifi.password, 'wifi-pass');
    expect(_custom(wifi.customFields)['security']!.value, 'wpa3e');
  });

  test('文档和银行账户这类没有账号密码的存成安全备注，字段都留着', () {
    final file = entries['File Item']!;
    expect(file.type, VaultItemType.secureNote);
    expect(_custom(file.note!.customFields)['Attachment']!.value, 'block.svg');

    final bank = entries['Bank Account']!;
    expect(bank.type, VaultItemType.secureNote);
    final custom = _custom(bank.note!.customFields);
    expect(custom['account number']!.value, '12345678');
    expect(custom['telephone PIN']!.hidden, isTrue);
  });

  test('回收站状态的条目不导入', () {
    final data = jsonDecode(jsonEncode(_exportData)) as Map<String, Object?>;
    final vault = ((data['accounts'] as List).first['vaults'] as List).first;
    (vault['items'] as List).first['state'] = 'trashed';
    expect(_open(_zip(data)).containsKey('Login item with two TOTP'), isFalse);
  });

  test('没有 export.data 的 zip、也没有能认的 CSV，算认不出', () {
    expect(
      () => BwImporter.openFile(_zip(_exportData, withData: false)),
      throwsA(isA<CsvFormatNotRecognizedException>()),
    );
  });
}
