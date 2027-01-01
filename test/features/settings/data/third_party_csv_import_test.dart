import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/settings/data/bitwarden_importer.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

const _totpUri = 'otpauth://totp/GitHub:me?secret=JBSWY3DPEHPK3PXP';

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

  Future<ImportResult> import(String csv) =>
      BwImporter.importCsv(csv, repo, categoryRepo: categoryRepo);

  Future<VaultItemDetail> byTitle(String title) async =>
      (await repo.getAllDetails()).firstWhere((d) => d.item.title == title);

  /// 条目所在分类的名字，没有分类时是 null。
  Future<String?> categoryOf(VaultItemDetail d) async {
    for (final c in await categoryRepo.getAll()) {
      if (c.id == d.item.categoryId) return c.name;
    }
    return null;
  }

  List<(String, String, bool)> fieldsOf(List<CustomField> fields) =>
      [for (final f in fields) (f.name, f.value, f.hidden)];

  test('1Password：验证码、备注、收藏、标签都保留', () async {
    final result = await import(
      'Title,Url,Username,Password,OTPAuth,Favorite,Archived,Tags,Notes\n'
      '"GitHub","https://github.com","me","pw","$_totpUri","true","false","work;dev","memo"\n'
      '"Plain","https://a.com","u","p","","false","false","",""\n',
    );

    expect(result.imported, 2);
    final gh = await byTitle('GitHub');
    expect(gh.item.isFavorite, isTrue);
    // 一个条目只有一个分类，多个标签取第一个
    expect(await categoryOf(gh), 'work');
    expect(gh.loginData!.totp, _totpUri);
    expect(gh.loginData!.notes, 'memo');
    final plain = await byTitle('Plain');
    expect(plain.item.isFavorite, isFalse);
    expect(plain.item.categoryId, isNull);
  });

  test('Chrome：手机应用的密码换成 androidapp:// 网址，网站的不动', () async {
    final result = await import(
      'name,url,username,password,note\n'
      'Chat,android://ab-_cd==@com.example.Chat/,me,pw,\n'
      ',android://ab/cd+e==@com.example.mail/,me,pw,\n'
      'Web,https://example.com/?u=android://x@com.example.app/,me,pw,\n'
      'Odd,android://com.example.app/,me,pw,\n'
      'Query,android://example.org/?account=user@com.example.app/,me,pw,\n',
    );

    expect(result.imported, 5);
    Future<List<String>> urls(String title) async =>
        (await byTitle(title)).loginData!.urls;
    expect(await urls('Chat'), ['androidapp://com.example.Chat']);
    // 没有名字时用网址当标题
    expect(
      await urls('androidapp://com.example.mail'),
      ['androidapp://com.example.mail'],
    );
    expect(
      await urls('Web'),
      ['https://example.com/?u=android://x@com.example.app/'],
    );
    // 不是 Chrome 的写法，原样留着
    expect(await urls('Odd'), ['android://com.example.app/']);
    expect(
      await urls('Query'),
      ['android://example.org/?account=user@com.example.app/'],
    );
  });

  group('LastPass', () {
    const header = 'url,username,password,totp,extra,name,grouping,fav';

    test('登录：备注在 extra 列，验证码、分组、收藏都保留', () async {
      final result = await import(
        '$header\n'
        'https://github.com,me,pw,JBSWY3DPEHPK3PXP,"line1\nline2",GitHub,Work,1\n',
      );

      expect(result.imported, 1);
      final gh = await byTitle('GitHub');
      expect(gh.item.type, VaultItemType.login);
      expect(gh.item.isFavorite, isTrue);
      expect(await categoryOf(gh), 'Work');
      expect(gh.loginData!.urls, ['https://github.com']);
      expect(gh.loginData!.username, 'me');
      expect(gh.loginData!.password, 'pw');
      expect(gh.loginData!.totp, 'JBSWY3DPEHPK3PXP');
      expect(gh.loginData!.notes, 'line1\nline2');
    });

    test('旧版没有 totp 列；没填网址导出来的 http:// 不算网址', () async {
      final result = await import(
        'url,username,password,extra,name,grouping,fav\n'
        'http://,me,pw,,NoUrl,(none),0\n',
      );

      expect(result.imported, 1);
      final item = await byTitle('NoUrl');
      expect(item.loginData!.urls, isEmpty);
      expect(item.loginData!.username, 'me');
      expect(item.item.categoryId, isNull);
    });

    test('网址是 http://sn 的是安全备注，不是空的登录', () async {
      await import('$header\nhttp://sn,,,,"secret\nbody",MyNote,Notes,0\n');

      final note = await byTitle('MyNote');
      expect(note.item.type, VaultItemType.secureNote);
      expect(note.secureNoteData!.notes, 'secret\nbody');
      expect(await categoryOf(note), 'Notes');
    });

    test('银行卡类型的备注导入成银行卡', () async {
      await import(
        '$header\n'
        'http://sn,,,,"NoteType:Credit Card\n'
        'Language:en-US\n'
        'Name on Card:Zhang San\n'
        'Type:Visa\n'
        'Number:4111 1111 1111 1111\n'
        'Security Code:123\n'
        'Start Date:,\n'
        'Expiration Date:June,2030\n'
        'Notes:first\nsecond: line",MyCard,,0\n',
      );

      final card = await byTitle('MyCard');
      expect(card.item.type, VaultItemType.card);
      expect(card.item.subtitle, 'Zhang San');
      final d = card.cardData!;
      expect(d.number, '4111111111111111');
      expect(d.brand, 'Visa');
      expect(d.cvv, '123');
      expect(d.expMonth, '06');
      expect(d.expYear, '2030');
      // Notes 后面的行都是备注，里面的冒号不算新的键
      expect(d.notes, 'first\nsecond: line');
      // 没填的日期导出来是一个逗号，不留成字段
      expect(d.customFields, isEmpty);
    });

    test('地址类型的备注导入成身份', () async {
      await import(
        '$header\n'
        'http://sn,,,,"NoteType:Address\n'
        'Language:en-US\n'
        'Title:mr\n'
        'First Name:San\n'
        'Last Name:Zhang\n'
        'Company:ACME\n'
        'Address 1:1 Main St\n'
        'City / Town:Springfield\n'
        'Zip / Postal Code:62701\n'
        'Email Address:me@example.com\n'
        'Phone:555-0100\n'
        'Notes:",Home,,0\n',
      );

      final home = await byTitle('Home');
      expect(home.item.type, VaultItemType.identity);
      final d = home.identityData!;
      expect(d.firstName, 'San');
      expect(d.lastName, 'Zhang');
      expect(d.email, 'me@example.com');
      expect(d.phone, '555-0100');
      expect(d.address, '1 Main St\nSpringfield\n62701');
      expect({for (final f in d.customFields) f.name: f.value}, {
        'Title': 'mr',
        'Company': 'ACME',
      });
    });

    test('别的类型的备注正文原样保留', () async {
      const body = 'NoteType:Wi-Fi Password\nSSID:home\nPassword:pw';
      await import('$header\nhttp://sn,,,,"$body",WiFi,,0\n');

      final wifi = await byTitle('WiFi');
      expect(wifi.item.type, VaultItemType.secureNote);
      expect(wifi.secureNoteData!.notes, body);
    });
  });

  test('Firefox：没有名字，用域名当标题；同步账号那一行跳过', () async {
    final result = await import(
      '"url","username","password","httpRealm","formActionOrigin","guid",'
      '"timeCreated","timeLastUsed","timePasswordChanged"\r\n'
      '"https://www.github.com","me","pw",,"https://github.com","{g}","1","2","3"\r\n'
      '"chrome://FirefoxAccounts","id","{""version"":1}",'
      '"Firefox Accounts credentials",,"{h}","1","2","3"\r\n',
    );

    expect(result.imported, 1);
    expect(result.skipped, 1);
    final gh = await byTitle('github.com');
    expect(gh.loginData!.urls, ['https://www.github.com']);
    expect(gh.loginData!.username, 'me');
    expect(gh.loginData!.password, 'pw');
  });

  test('KeePassXC：验证码和分组保留，根分组不算分类', () async {
    await import(
      '"Group","Title","Username","Password","URL","Notes","TOTP","Icon",'
      '"Last Modified","Created"\n'
      '"Root/Work/Dev","GitHub","me","pw","https://github.com","memo",'
      '"$_totpUri","0","a","b"\n'
      '"Root","Top","u","p","","","","0","a","b"\n',
    );

    final gh = await byTitle('GitHub');
    expect(await categoryOf(gh), 'Work/Dev');
    expect(gh.loginData!.totp, _totpUri);
    expect(gh.loginData!.notes, 'memo');
    expect((await byTitle('Top')).item.categoryId, isNull);
  });

  group('KeePass 2 的 CSV (1.x) 导出', () {
    const header = '"Account","Login Name","Password","Web Site","Comments"';

    test('普通内容', () async {
      final result = await import(
        '$header\r\n"GitHub","me","pw","https://github.com","memo"\r\n',
      );

      expect(result.imported, 1);
      final gh = await byTitle('GitHub');
      expect(gh.loginData!.username, 'me');
      expect(gh.loginData!.password, 'pw');
      expect(gh.loginData!.urls, ['https://github.com']);
      expect(gh.loginData!.notes, 'memo');
    });

    test('引号和反斜杠用反斜杠转义，带引号的多行备注不会拆成两行', () async {
      final result = await import(
        '$header\n'
        r'"GitHub","me","p\"w\\x","https://github.com","say \"hi\",'
        '\nline2"\n'
        '"Second","u","p","",""\n',
      );

      expect(result.imported, 2);
      final gh = await byTitle('GitHub');
      expect(gh.loginData!.password, r'p"w\x');
      expect(gh.loginData!.notes, 'say "hi",\nline2');
      expect((await byTitle('Second')).loginData!.username, 'u');
    });
  });

  group('Dashlane', () {
    test('credentials.csv：备注在 note 列，验证码、分类、备用用户名都保留', () async {
      await import(
        'username,username2,username3,title,password,note,url,category,otpSecret\n'
        'me,me2,,GitHub,pw,memo,https://github.com,Work,JBSWY3DPEHPK3PXP\n',
      );
      // 新版最后一列是 otpUrl
      await import(
        'username,username2,username3,title,password,note,url,category,otpUrl\n'
        'u,,,New,pw,,https://a.com,,$_totpUri\n',
      );

      final gh = await byTitle('GitHub');
      expect(await categoryOf(gh), 'Work');
      expect(gh.loginData!.notes, 'memo');
      expect(gh.loginData!.totp, 'JBSWY3DPEHPK3PXP');
      expect(fieldsOf(gh.loginData!.customFields), [('username2', 'me2', false)]);
      expect((await byTitle('New')).loginData!.totp, _totpUri);
    });

    test('securenotes.csv 导入成安全备注', () async {
      await import('title,note\nMyNote,"line1\nline2"\n');

      final note = await byTitle('MyNote');
      expect(note.item.type, VaultItemType.secureNote);
      expect(note.secureNoteData!.notes, 'line1\nline2');
    });

    test('payments.csv：银行卡导入成银行卡，银行账户存成安全备注', () async {
      final result = await import(
        'type,account_name,account_holder,cc_number,code,expiration_month,'
        'expiration_year,routing_number,account_number,country,issuing_bank,'
        'note,name\n'
        'payment_card,Zhang San,,4111111111111111,123,6,2030,,,US,ICBC,memo,MyCard\n'
        'bank,Savings,Zhang San,,,,,021000021,12345678,US,Chase,,\n',
      );

      expect(result.imported, 2);
      final card = await byTitle('MyCard');
      expect(card.item.type, VaultItemType.card);
      expect(card.cardData!.cardholderName, 'Zhang San');
      expect(card.cardData!.number, '4111111111111111');
      expect(card.cardData!.cvv, '123');
      expect(card.cardData!.expMonth, '06');
      expect(card.cardData!.expYear, '2030');
      expect(card.cardData!.notes, 'memo');

      final bank = await byTitle('Savings');
      expect(bank.item.type, VaultItemType.secureNote);
      expect(fieldsOf(bank.secureNoteData!.customFields), [
        ('Account holder', 'Zhang San', false),
        ('Account number', '12345678', true),
        ('Routing number', '021000021', false),
        ('Bank', 'Chase', false),
        ('Country', 'US', false),
      ]);
    });
  });

  group('Proton Pass', () {
    const header =
        'type,name,url,email,username,password,note,totp,createTime,modifyTime,vault';

    test('用户名为空时用邮箱，备注条目是安全备注，多个网址分开', () async {
      final result = await import(
        '$header\n'
        'login,GitHub,https://github.com,me@x.com,,pw,memo,$_totpUri,1,2,Personal\n'
        'login,Both,"https://a.com, https://b.com",me@x.com,nick,pw,,,1,2,Personal\n'
        'note,MyNote,,,,,secret body,,1,2,Personal\n',
      );

      expect(result.imported, 3);
      final gh = await byTitle('GitHub');
      expect(gh.loginData!.username, 'me@x.com');
      expect(gh.loginData!.totp, _totpUri);
      expect(gh.loginData!.notes, 'memo');
      expect(gh.loginData!.customFields, isEmpty);
      expect(await categoryOf(gh), 'Personal');
      final both = await byTitle('Both');
      expect(both.loginData!.urls, ['https://a.com', 'https://b.com']);
      expect(both.loginData!.username, 'nick');
      expect(fieldsOf(both.loginData!.customFields),
          [('email', 'me@x.com', false)]);
      final note = await byTitle('MyNote');
      expect(note.item.type, VaultItemType.secureNote);
      expect(note.secureNoteData!.notes, 'secret body');
    });

    test('银行卡和身份的内容是 note 列里的 JSON', () async {
      final result = await import(
        '$header\n'
        'creditCard,MyCard,,,,,"{""cardholderName"":""Zhang San"",""cardType"":1,'
        '""number"":""4111111111111111"",""verificationNumber"":""123"",'
        '""expirationDate"":""2030-06"",""pin"":""9999"",""note"":""memo""}"'
        ',,1,2,Personal\n'
        'identity,Me,,,,,"{""fullName"":""San Zhang"",""email"":""me@example.com"",'
        '""phoneNumber"":""555-0100"",""firstName"":"""",""organization"":""ACME"",'
        '""city"":""Springfield"",""extraSections"":[],""note"":""id memo""}"'
        ',,1,2,Personal\n',
      );

      expect(result.imported, 2);
      final card = await byTitle('MyCard');
      expect(card.item.type, VaultItemType.card);
      expect(card.cardData!.cardholderName, 'Zhang San');
      expect(card.cardData!.number, '4111111111111111');
      expect(card.cardData!.cvv, '123');
      expect(card.cardData!.expMonth, '06');
      expect(card.cardData!.expYear, '2030');
      expect(card.cardData!.notes, 'memo');
      expect(fieldsOf(card.cardData!.customFields), [('pin', '9999', true)]);

      final me = await byTitle('Me');
      expect(me.item.type, VaultItemType.identity);
      expect(me.identityData!.firstName, 'San Zhang');
      expect(me.identityData!.email, 'me@example.com');
      expect(me.identityData!.phone, '555-0100');
      expect(me.identityData!.address, 'Springfield');
      expect(me.identityData!.notes, 'id memo');
      // 没有对应栏位的内容放进自定义字段，空的不要
      expect(fieldsOf(me.identityData!.customFields),
          [('organization', 'ACME', false)]);
    });
  });

  group('NordPass', () {
    const header =
        'name,url,additional_urls,username,password,note,cardholdername,'
        'cardnumber,cvc,pin,expirydate,zipcode,folder,full_name,phone_number,'
        'email,address1,address2,city,country,state,type,custom_fields';

    test('登录、备注、银行卡、身份按 type 列分开，文件夹行跳过', () async {
      final result = await import(
        '$header\n'
        'GitHub,https://github.com,"[""https://gist.github.com""]",me,pw,memo,'
        ',,,,,,Work,,,,,,,,,password,'
        '"[{""label"":""pin"",""type"":""hidden"",""value"":""1234""}]"\n'
        'MyNote,,,,,secret body,,,,,,,,,,,,,,,,note,\n'
        'MyCard,,,,,card memo,Zhang San,4111111111111111,123,9999,12 / 30,62701,'
        ',,,,,,,,,credit_card,\n'
        'Me,,,,,,,,,,,62701,,San Zhang,555-0100,me@example.com,'
        '1 Main St,,Springfield,US,IL,identity,\n'
        'Work,,,,,,,,,,,,,,,,,,,,,folder,\n',
      );

      expect(result.imported, 4);
      expect(result.skipped, 1);

      final gh = await byTitle('GitHub');
      expect(gh.item.type, VaultItemType.login);
      expect(gh.loginData!.urls,
          ['https://github.com', 'https://gist.github.com']);
      expect(gh.loginData!.notes, 'memo');
      expect(fieldsOf(gh.loginData!.customFields), [('pin', '1234', true)]);
      expect(await categoryOf(gh), 'Work');

      final note = await byTitle('MyNote');
      expect(note.item.type, VaultItemType.secureNote);
      expect(note.secureNoteData!.notes, 'secret body');

      final card = await byTitle('MyCard');
      expect(card.item.type, VaultItemType.card);
      expect(card.cardData!.cardholderName, 'Zhang San');
      expect(card.cardData!.number, '4111111111111111');
      expect(card.cardData!.cvv, '123');
      expect(card.cardData!.expMonth, '12');
      expect(card.cardData!.expYear, '2030');
      expect(card.cardData!.notes, 'card memo');
      expect(fieldsOf(card.cardData!.customFields), [
        ('PIN', '9999', true),
        ('Zip code', '62701', false),
      ]);

      final me = await byTitle('Me');
      expect(me.item.type, VaultItemType.identity);
      expect(me.identityData!.firstName, 'San Zhang');
      expect(me.identityData!.phone, '555-0100');
      expect(me.identityData!.email, 'me@example.com');
      expect(me.identityData!.address, '1 Main St\nSpringfield\nIL\n62701\nUS');
    });

    test('老版本没有 type 列，按填了哪些列判断类型', () async {
      final result = await import(
        'name,url,username,password,note,cardholdername,cardnumber,cvc,'
        'expirydate,zipcode,folder,full_name,phone_number,email,address1,'
        'address2,city,country,state\n'
        'GitHub,https://github.com,me,pw,,,,,,,Work,,,,,,,,\n'
        'MyCard,,,,,Zhang San,4111111111111111,123,01/25,,,,,,,,,,\n'
        'MyNote,,,,secret body,,,,,,,,,,,,,,\n'
        'Work,,,,,,,,,,,,,,,,,,\n',
      );

      expect(result.imported, 3);
      expect(result.skipped, 1);
      expect((await byTitle('GitHub')).item.type, VaultItemType.login);
      final card = await byTitle('MyCard');
      expect(card.item.type, VaultItemType.card);
      expect(card.cardData!.expMonth, '01');
      expect(card.cardData!.expYear, '2025');
      expect((await byTitle('MyNote')).item.type, VaultItemType.secureNote);
    });
  });

  group('RoboForm', () {
    test('数据行比表头长，RfFieldsV2 之后每个单元格是一个字段', () async {
      final result = await import(
        '﻿Name,Url,MatchUrl,Login,Pwd,Note,Folder,RfFieldsV2\n'
        'GitHub,https://github.com/login,https://github.com,me,pw,memo,/Work,'
        r'"User ID$,,,txt,me","Password$,,,pwd,pw",'
        r'"TOTP KEY$,,,txt,JBSWY3DPEHPK3PXP","pin,,,pwd,12,34","hint,,,txt,a:b"'
        '\n'
        'MyNote,,,,,secret body,/Notes\n'
        'Bookmark,https://example.com,,,,,\n',
      );

      expect(result.imported, 3);
      final gh = await byTitle('GitHub');
      expect(gh.loginData!.urls, ['https://github.com/login']);
      expect(gh.loginData!.username, 'me');
      expect(gh.loginData!.password, 'pw');
      expect(gh.loginData!.notes, 'memo');
      expect(gh.loginData!.totp, 'JBSWY3DPEHPK3PXP');
      expect(await categoryOf(gh), 'Work');
      // 用户名、密码已经在 Login、Pwd 两列里，不重复存；值里的逗号不截断
      expect(fieldsOf(gh.loginData!.customFields), [
        ('pin', '12,34', true),
        ('hint', 'a:b', false),
      ]);

      final note = await byTitle('MyNote');
      expect(note.item.type, VaultItemType.secureNote);
      expect(note.secureNoteData!.notes, 'secret body');
      expect(await categoryOf(note), 'Notes');

      final bookmark = await byTitle('Bookmark');
      expect(bookmark.item.type, VaultItemType.login);
      expect(bookmark.loginData!.urls, ['https://example.com']);
    });

    test('旧版 Rf_fields 的字段是「名字:类型:值」', () async {
      await import(
        'Name,Url,Login,Pwd,Note,Folder,Rf_fields\n'
        'GitHub,https://github.com,me,pw,,,'
        r'"User ID$:txt:me","pin:pwd:12:34"'
        '\n',
      );

      final gh = await byTitle('GitHub');
      expect(gh.loginData!.username, 'me');
      expect(fieldsOf(gh.loginData!.customFields), [('pin', '12:34', true)]);
    });
  });

  test('各家的表头都认成自己的格式，不会被当成 Chrome 或 Safari', () {
    CsvImportFormat? detect(String header) => BwImporter.detectFormat(
        header.split(',').map((h) => h.replaceAll('"', '')).toList());

    const expected = {
      'Title,Url,Username,Password,OTPAuth,Favorite,Archived,Tags,Notes':
          CsvImportFormat.onePassword,
      'url,username,password,totp,extra,name,grouping,fav':
          CsvImportFormat.lastPass,
      '"url","username","password","httpRealm","formActionOrigin","guid"':
          CsvImportFormat.firefox,
      '"Group","Title","Username","Password","URL","Notes","TOTP"':
          CsvImportFormat.keePassXc,
      '"Account","Login Name","Password","Web Site","Comments"':
          CsvImportFormat.keePass,
      'username,username2,username3,title,password,note,url,category,otpSecret':
          CsvImportFormat.dashlane,
      'title,note': CsvImportFormat.dashlaneNotes,
      'type,account_name,account_holder,cc_number,code':
          CsvImportFormat.dashlanePayments,
      'type,name,url,email,username,password,note,totp,createTime,modifyTime,vault':
          CsvImportFormat.protonPass,
      'name,url,additional_urls,username,password,note,cardholdername,cardnumber,type':
          CsvImportFormat.nordPass,
      'Name,Url,MatchUrl,Login,Pwd,Note,Folder,RfFieldsV2':
          CsvImportFormat.roboForm,
      // 旧版本列更少，也要认得
      'url,username,password,extra,name,grouping,fav': CsvImportFormat.lastPass,
      '"Group","Title","Username","Password","URL","Notes"':
          CsvImportFormat.keePassXc,
      'type,name,url,username,password,note,totp,createTime,modifyTime':
          CsvImportFormat.protonPass,
      'name,url,username,password,note,cardholdername,cardnumber,cvc':
          CsvImportFormat.nordPass,
      'Name,Url,Login,Pwd,Note,Folder,Rf_fields': CsvImportFormat.roboForm,
      // 原来就支持的三种不受影响
      'name,url,username,password,note': CsvImportFormat.chrome,
      'Title,URL,Username,Password,Notes,OTPAuth': CsvImportFormat.safari,
    };
    for (final e in expected.entries) {
      expect(detect(e.key), e.value, reason: e.key);
    }
  });
}
