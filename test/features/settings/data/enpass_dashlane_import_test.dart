import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/features/settings/data/bitwarden_importer.dart';
import 'package:password_vault/features/settings/data/import_entry.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

/// Enpass 字段的形状照 Bitwarden 和 Proton Pass 的 Enpass 样本。
Map<String, Object?> _f(
  int uid,
  String type,
  String label,
  String value, {
  int sensitive = 0,
  int deleted = 0,
  List<Map<String, Object?>>? history,
}) =>
    {
      'deleted': deleted,
      'label': label,
      'order': uid,
      'sensitive': sensitive,
      'type': type,
      'uid': uid,
      'updated_at': 1666449561,
      'value': value,
      'value_updated_at': 1666449561,
      if (history != null) 'history': history,
    };

Map<String, Object?> _item(
  String title,
  String category,
  String template,
  List<Map<String, Object?>> fields, {
  String note = '',
  int favorite = 0,
  int trashed = 0,
  int archived = 0,
  List<String>? folders,
}) =>
    {
      'archived': archived,
      'auto_submit': 1,
      'category': category,
      'createdAt': 1666449561,
      'favorite': favorite,
      'fields': fields,
      'icon': {
        'fav': '',
        'image': {'file': 'misc/login'},
        'type': 1,
        'uuid': '',
      },
      'note': note,
      'subtitle': '',
      'template_type': template,
      'title': title,
      'trashed': trashed,
      'updated_at': 1666449561,
      'uuid': 'uuid-$title',
      if (folders != null) 'folders': folders,
    };

final _enpass = {
  'folders': [
    {
      'icon': '1008',
      'parent_uuid': '',
      'title': 'Social',
      'updated_at': 1697802871,
      'uuid': 'f-social',
    },
    {
      'icon': '1008',
      'parent_uuid': 'f-social',
      'title': 'Twitter',
      'updated_at': 1697802871,
      'uuid': 'f-twitter',
    },
    {
      'icon': '1008',
      'parent_uuid': '',
      'title': 'tag1',
      'updated_at': 1697802871,
      'uuid': 'f-tag1',
    },
  ],
  'items': [
    _item(
      'Amazon',
      'login',
      'login.default',
      [
        _f(10, 'username', 'Username', ''),
        _f(12, 'email', 'E-mail', 'emily@enpass.io'),
        _f(11, 'password', 'Password', r'$&W:v@}4\iRpUX ',
            sensitive: 1,
            history: [
              {'encrypted': false, 'updated_at': 1600000000, 'value': 'older'},
            ]),
        _f(13, 'url', 'Website', 'https://www.amazon.com'),
        _f(101, 'section', 'ADDITIONAL DETAILS', ''),
        _f(14, 'phone', 'Phone number', '12345678'),
        _f(102, 'totp', 'TOTP', 'TOTP_SEED_VALUE'),
        _f(15, 'text', 'Security question', 'SECURITY_QUESTION'),
        _f(16, 'text', 'Security answer', 'SECURITY_ANSWER', sensitive: 1),
        _f(17, 'text', 'Removed', 'gone', deleted: 1),
        _f(18, '.Android#', 'Autofill Info', 'com.amazon.mShop'),
      ],
      note: 'some notes',
      favorite: 1,
      folders: ['f-twitter', 'f-tag1'],
    ),
    _item(
      'Visa',
      'creditcard',
      'creditcard.default',
      [
        _f(1, 'ccName', 'Cardholder', 'Emily Sample'),
        _f(2, 'ccType', 'Type', 'Visa'),
        _f(3, 'ccNumber', 'Number', '4111 1111 1111 1111'),
        _f(4, 'ccCvc', 'CVC', '123', sensitive: 1),
        _f(5, 'ccPin', 'PIN', '1234'),
        _f(6, 'ccExpiry', 'Expiry date', '03/27'),
        _f(7, 'username', 'Username', 'netbank-user'),
        _f(8, 'password', 'Login password', 'netbank-pass', sensitive: 1),
      ],
    ),
    _item(
      'Card with odd expiry',
      'creditcard',
      'creditcard.default',
      [
        _f(3, 'ccNumber', 'Number', '5555555555554444'),
        _f(6, 'ccExpiry', 'Expiry date', '202920'),
      ],
    ),
    _item(
      'Identity',
      'identity',
      'identity.default',
      [
        _f(129, 'text', 'Initial', 'JD'),
        _f(130, 'text', 'First name', 'John'),
        _f(132, 'text', 'Last name', 'Doe'),
        _f(212, 'text', 'Social Security Number', '078-05-1120'),
        _f(141, 'section', 'HOME ADDRESS', ''),
        _f(143, 'text', 'Street', '1 Main St'),
        _f(144, 'text', 'City', 'Springfield'),
        _f(147, 'text', 'ZIP', '12345'),
        _f(149, 'phone', 'Phone number', '+1 555 0100'),
        _f(165, 'email', 'E-mail', 'john@example.com'),
        _f(169, 'password', 'Password', 'id-pass', sensitive: 1),
      ],
    ),
    _item('Note', 'note', 'note.default', [], note: 'just a note'),
    _item(
      'Wi-Fi',
      'computer',
      'computer.wifi',
      [
        _f(1, 'text', 'SSID', 'HomeNet'),
        _f(2, 'password', 'Password', 'wifi-pass', sensitive: 1),
      ],
    ),
    _item(
      'Passport',
      'travel',
      'travel.passport',
      [
        _f(1, 'text', 'Number', 'X1234567'),
        _f(2, 'date', 'Expiry', '1 January 2023'),
      ],
    ),
    _item(
        'Trashed',
        'login',
        'login.default',
        [
          _f(11, 'password', 'Password', 'x', sensitive: 1),
        ],
        trashed: 1),
    _item(
        'Archived',
        'login',
        'login.default',
        [
          _f(11, 'password', 'Password', 'kept', sensitive: 1),
        ],
        archived: 1),
  ],
};

Map<String, ImportEntry> _entries(OpenedImportFile opened) {
  final batch = (opened as ReadyImportFile).batch;
  return {
    for (int i = 0; i < batch.length; i++)
      if (batch.entryAt(i) case final e?) e.title: e,
  };
}

Map<String, CustomField> _custom(List<CustomField> fields) =>
    {for (final f in fields) f.name: f};

void main() {
  group('Enpass JSON', () {
    late Map<String, ImportEntry> entries;

    setUpAll(
        () => entries = _entries(BwImporter.openText(jsonEncode(_enpass))));

    test('登录：用户名为空时用邮箱，密码历史、TOTP、文件夹路径都保留', () {
      final amazon = entries['Amazon']!;
      expect(amazon.favorite, isTrue);
      // 父文件夹拼进路径，多出来的文件夹记下来
      expect(amazon.folder, 'Social/Twitter');
      final login = amazon.login!;
      expect(login.username, 'emily@enpass.io');
      expect(login.password, r'$&W:v@}4\iRpUX ');
      expect(login.urls, ['https://www.amazon.com']);
      expect(login.totp, 'TOTP_SEED_VALUE');
      expect(login.notes, 'some notes');
      expect(login.passwordHistory.single.password, 'older');
      final custom = _custom(login.customFields);
      expect(custom['Folders']!.value, 'tag1');
      expect(custom['Phone number']!.value, '12345678');
      expect(custom['Security answer']!.hidden, isTrue);
      expect(custom['Security question']!.hidden, isFalse);
      expect(custom['Autofill Info']!.value, 'com.amazon.mShop');
      // 删掉的字段不复活；邮箱已经当了用户名，不重复存
      expect(custom.containsKey('Removed'), isFalse);
      expect(custom.containsKey('E-mail'), isFalse);
    });

    test('银行卡：有效期拆开，网银账号密码和 PIN 留在自定义字段', () {
      final card = entries['Visa']!.card!;
      expect(card.cardholderName, 'Emily Sample');
      expect(card.number, '4111111111111111');
      expect(card.brand, 'Visa');
      expect(card.expMonth, '03');
      expect(card.expYear, '2027');
      expect(card.cvv, '123');
      final custom = _custom(card.customFields);
      expect(custom['PIN']!.hidden, isTrue);
      expect(custom['Username']!.value, 'netbank-user');
      expect(custom['Login password']!.hidden, isTrue);

      // 认不出的有效期原样留着
      final odd = entries['Card with odd expiry']!.card!;
      expect(odd.expMonth, isNull);
      expect(_custom(odd.customFields)['Expiry date']!.value, '202920');
    });

    test('身份：按模板的 uid 对上栏位，社保号默认隐藏', () {
      final identity = entries['Identity']!.identity!;
      expect(identity.firstName, 'John');
      expect(identity.lastName, 'Doe');
      expect(identity.email, 'john@example.com');
      expect(identity.phone, '+1 555 0100');
      expect(identity.address, '1 Main St\nSpringfield\n12345');
      final custom = _custom(identity.customFields);
      expect(custom['Initial']!.value, 'JD');
      expect(custom['Social Security Number']!.hidden, isTrue);
      expect(custom['Password']!.hidden, isTrue);
    });

    test('附加密码首尾的空格原样保留，其他字段照旧去掉', () {
      final login = _entries(BwImporter.openText(jsonEncode({
        'folders': <Object>[],
        'items': [
          _item('Spaces', 'login', 'login.default', [
            _f(1, 'password', 'Password', ' main ', sensitive: 1),
            _f(2, 'password', 'Second', ' second ', sensitive: 1),
            _f(3, 'pin', 'Blank PIN', '  '),
            _f(4, 'text', 'Plain', ' text '),
            _f(5, 'text', 'Blank', '  '),
          ]),
        ],
      })))['Spaces']!
          .login!;

      expect(login.password, ' main ');
      final custom = _custom(login.customFields);
      expect(custom['Second']!.value, ' second ');
      expect(custom['Blank PIN']!.value, '  ');
      expect(custom['Plain']!.value, 'text');
      expect(custom.containsKey('Blank'), isFalse);
    });

    test('备注、带密码的其他类别、没有密码的其他类别', () {
      expect(entries['Note']!.note!.notes, 'just a note');
      // 有密码的 Wi-Fi 按登录导入
      final wifi = entries['Wi-Fi']!;
      expect(wifi.type, VaultItemType.login);
      expect(wifi.login!.password, 'wifi-pass');
      expect(_custom(wifi.login!.customFields)['SSID']!.value, 'HomeNet');
      // 护照没有对应类型，存成安全备注，日期是自由文本，原样保留
      final passport = entries['Passport']!;
      expect(passport.type, VaultItemType.secureNote);
      expect(_custom(passport.note!.customFields)['Expiry']!.value,
          '1 January 2023');
    });

    test('回收站里的不导入，归档的照常导入', () {
      expect(entries.containsKey('Trashed'), isFalse);
      expect(entries['Archived']!.login!.password, 'kept');
    });

    test('Bitwarden 的 JSON 不会被当成 Enpass', () {
      final bitwarden = {
        'encrypted': false,
        'items': [
          {'type': 2, 'name': 'N', 'notes': 'n'},
        ],
      };
      final e = _entries(BwImporter.openText(jsonEncode(bitwarden)))['N']!;
      expect(e.note!.notes, 'n');
    });
  });

  group('Dashlane', () {
    // 样本照 Bitwarden 的 spec-data/dashlane-csv/id.csv.ts 和 personal-info.csv.ts
    const ids =
        'type,number,name,issue_date,expiration_date,place_of_issue,state\n'
        'card,123123123,John Doe,2022-1-30,2032-1-30,,\n'
        'passport,123123123,John Doe,2022-1-30,2032-1-30,somewhere in Germany,\n'
        'license,1234556,John Doe,2022-8-10,2022-10-10,,DC\n'
        'social_security,123123123,John Doe,,,,\n'
        'tax_number,123123123,,,,,\n';
    const personalInfo =
        'type,title,first_name,middle_name,last_name,login,date_of_birth,'
        'place_of_birth,email,email_type,item_name,phone_number,address,country,'
        'state,city,zip,address_recipient,address_building,address_apartment,'
        'address_floor,address_door_code,job_title,url\n'
        'name,MR,John,,Doe,jdoe,2022-01-30,world,,,,,,,,,,,,,,,,\n'
        'email,,,,,,,,jdoe@example.com,personal,Johns email,,,,,,,,,,,,,\n'
        "number,,,,,,,,,,John's number,+49123123123,,,,,,,,,,,,\n"
        "address,,,,,,,,,,John's home address,,1 some street,de,DE-0-NW,"
        'some city,123123,John,1,1,1,123,,\n'
        'website,,,,,,,,,,Website,,,,,,,,,,,,,website.com\n';

    test('ids.csv：证件导入成身份，号码隐藏，日期补零', () {
      final entries = _entries(BwImporter.openText(ids));
      expect(entries.keys, [
        'ID card (John Doe)',
        'Passport (John Doe)',
        "Driver's license (John Doe)",
        'Social security number (John Doe)',
        'Tax number',
      ]);
      final passport = entries['Passport (John Doe)']!.identity!;
      expect(passport.firstName, 'John Doe');
      final custom = _custom(passport.customFields);
      expect(custom['Passport']!.value, '123123123');
      expect(custom['Passport']!.hidden, isTrue);
      expect(custom['Issue date']!.value, '2022-01-30');
      expect(custom['Expiration date']!.value, '2032-01-30');
      expect(custom['Place of issue']!.value, 'somewhere in Germany');
      expect(
        _custom(entries["Driver's license (John Doe)"]!.identity!.customFields)[
                'State']!
            .value,
        'DC',
      );
    });

    test('personalInfo.csv：每行一个身份，用到的列都对上', () {
      final entries = _entries(BwImporter.openText(personalInfo));
      final name = entries['John Doe']!.identity!;
      expect(name.firstName, 'John');
      expect(name.lastName, 'Doe');
      final nameCustom = _custom(name.customFields);
      expect(nameCustom['Title']!.value, 'MR');
      expect(nameCustom['Username']!.value, 'jdoe');
      expect(nameCustom['Date of birth']!.value, '2022-01-30');
      expect(nameCustom['Place of birth']!.value, 'world');

      expect(entries['Johns email']!.identity!.email, 'jdoe@example.com');
      expect(entries["John's number"]!.identity!.phone, '+49123123123');
      final address = entries["John's home address"]!.identity!;
      expect(address.address, '1 some street\nsome city\nDE-0-NW\n123123\nde');
      expect(_custom(address.customFields)['Door code']!.value, '123');
      expect(
          _custom(entries['Website']!.identity!.customFields)['Website']!.value,
          'website.com');
    });

    test('Dashlane 导出的 zip：几个 CSV 一起导入，认不出的那个跳过', () {
      final archive = Archive()
        ..addFile(ArchiveFile.bytes('ids.csv', utf8.encode(ids)))
        ..addFile(ArchiveFile.bytes(
          'credentials.csv',
          utf8.encode('username,username2,username3,title,password,note,url,'
              'category,otpUrl\njdoe,,,example.com,pw,,https://example.com,,\n'),
        ))
        ..addFile(ArchiveFile.bytes(
            'securenotes.csv', utf8.encode('title,note\nN,body\n')))
        ..addFile(ArchiveFile.bytes('readme.csv', utf8.encode('a,b\n1,2\n')));
      final bytes = Uint8List.fromList(ZipEncoder().encodeBytes(archive));
      final entries = _entries(BwImporter.openFile(bytes));
      expect(entries['example.com']!.login!.password, 'pw');
      expect(entries['N']!.note!.notes, 'body');
      expect(entries, contains('Passport (John Doe)'));
    });
  });
}
