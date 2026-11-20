import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/settings/data/bitwarden_importer.dart';
import 'package:password_vault/features/settings/data/import_entry.dart';
import 'package:password_vault/features/settings/data/kdbx_reader.dart';
import 'package:password_vault/features/settings/data/keepass_xml_importer.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

/// 样本来自 kdbxweb（MIT），都是 KeePass / KeePassXC 实际写出的文件，见
/// test/fixtures/kdbx/README.md。
Uint8List _fixture(String name) =>
    File('test/fixtures/kdbx/$name').readAsBytesSync();

List<ImportEntry> _entries(ImportBatch batch) => [
      for (int i = 0; i < batch.length; i++)
        if (batch.entryAt(i) case final e?) e,
    ];

ImportEntry _byTitle(ImportBatch batch, String title) =>
    _entries(batch).firstWhere((e) => e.title == title);

Future<ImportBatch> _unlock(
  String file,
  String password, {
  String? keyFile,
}) async {
  final opened = BwImporter.openFile(_fixture(file));
  expect(opened, isA<LockedImportFile>());
  final locked = opened as LockedImportFile;
  expect(locked.kind, LockedImportKind.keePass);
  return locked.unlock(
    password,
    keyFile: keyFile == null ? null : _fixture(keyFile),
  );
}

void main() {
  group('.kdbx', () {
    test('KDBX 3.1 + 密钥文件：受保护的密码、分组、历史密码都还原', () async {
      final batch = await _unlock('demo.kdbx', 'demo', keyFile: 'demo.key');
      final sample = _byTitle(batch, 'Sample Entry');
      expect(sample.login!.username, 'User Name');
      expect(sample.login!.password, 'Password');
      expect(sample.login!.urls, ['http://keepass.info/']);
      expect(sample.login!.notes, 'Notes');
      // 根分组不算分类
      expect(sample.folder, isNull);

      final mine = _byTitle(batch, 'my entry');
      expect(mine.folder, 'General');
      expect(mine.login!.password, 'mypass');
      expect(mine.login!.passwordHistory.map((h) => h.password), ['pass']);
      final custom = {for (final f in mine.login!.customFields) f.name: f};
      expect(custom['my field']!.value, 'my val');
      expect(custom['my field']!.hidden, isFalse);
      expect(custom['my field protected']!.value, 'protected val');
      expect(custom['my field protected']!.hidden, isTrue);
      expect(custom['Tags']!.value, 'my;tag');
      // 附件存不下，留下名字
      expect(custom['Attachments']!.value, 'attachment');

      // 回收站里的不导入
      expect(_entries(batch).map((e) => e.title),
          isNot(contains('deleted entry')));
    });

    for (final (file, password, keyFile) in [
      ('AesChaCha.kdbx', 'demo', 'demo.key'), // 3.1，ChaCha20 加密
      ('Argon2.kdbx', 'demo', 'demo.key'), // 4.0，Argon2d
      ('Argon2ChaCha.kdbx', 'demo', 'demo.key'), // 4.0，Argon2d + ChaCha20
      ('Argon2id.kdbx', 'demo', 'demo.key'), // 4.0，Argon2id
      ('KDBX4.1.kdbx', 'test', null), // 4.1，AES-KDF
      ('EmptyPass.kdbx', '', null), // 设的就是空密码
      ('NoPassWithKeyFile.kdbx', '', 'NoPassWithKeyFile.key'), // 不设密码只用密钥文件
      ('Key32.kdbx', 'test', 'Key32.key'), // 32 字节原始密钥
      ('Key64.kdbx', 'test', 'Key64.key'), // 64 个十六进制字符
      ('KeyV2.kdbx', '', 'KeyV2.keyx'), // XML 2.0 密钥文件
      ('KeyWithBom.kdbx', 'test', 'KeyWithBom.key'), // 带 BOM 的 XML 密钥文件
      ('binkey.kdbx', 'test', 'binkey.key'), // 任意文件当密钥（取 SHA-256）
    ]) {
      test('$file 能解开，密码错了报 ImportWrongPasswordException', () async {
        final batch = await _unlock(file, password, keyFile: keyFile);
        expect(batch.length, greaterThan(0));
        if (file != 'binkey.kdbx') {
          expect(_byTitle(batch, 'Sample Entry').login!.password, 'Password');
        }
        await expectLater(
          _unlock(file, '${password}x', keyFile: keyFile),
          throwsA(isA<ImportWrongPasswordException>()),
        );
      });
    }

    test('非 ASCII 的主密码、不压缩的 KDBX 3.1', () async {
      final batch = await _unlock('cyrillic.kdbx', 'пароль');
      final entry = _byTitle(batch, 'моя запись');
      expect(entry.login!.username, 'пользователь');
      expect(entry.login!.password, 'пароль');
    });

    test('少了密钥文件也算密码不对', () async {
      await expectLater(
        _unlock('demo.kdbx', 'demo'),
        throwsA(isA<ImportWrongPasswordException>()),
      );
    });

    test('XML 2.0 密钥文件的校验值不对时报错，不当成普通文件去哈希', () async {
      final keyFile = utf8.decode(_fixture('KeyV2.keyx'));
      final hash =
          RegExp(r'Hash="([0-9A-Fa-f]+)"').firstMatch(keyFile)!.group(1)!;
      final broken = keyFile.replaceFirst(
          hash, hash == '00000000' ? '11111111' : '00000000');
      await expectLater(
        KdbxFile.keyFileKey(utf8.encode(broken)),
        throwsFormatException,
      );
    });

    test('Twofish 加密在要密码之前就报不支持', () {
      final bytes = Uint8List.fromList(_fixture('demo.kdbx'));
      // KDBX 3.1 的头：签名 8 字节、版本 4 字节，第一个字段是加密算法（id 2，长度 2 字节）
      expect(bytes[12], 2);
      const twofish = [
        0xad, 0x68, 0xf2, 0x9f, 0x57, 0x6f, 0x4b, 0xb9, //
        0xa3, 0x6a, 0xd4, 0x7a, 0xf9, 0x65, 0x34, 0x6c,
      ];
      bytes.setRange(15, 31, twofish);
      expect(
        () => BwImporter.openFile(bytes),
        throwsA(isA<UnsupportedImportFileException>()
            .having((e) => e.detail, 'detail', 'Twofish')),
      );
    });

    test('KeePass 1.x 的 .kdb 报不支持', () {
      final bytes = Uint8List.fromList(_fixture('demo.kdbx'));
      bytes[4] = 0x65; // 第二个签名 0xB54BFB65
      expect(
        () => BwImporter.openFile(bytes),
        throwsA(isA<UnsupportedImportFileException>()),
      );
    });

    test('文件被截断时报格式错误，不是密码错误', () async {
      final bytes = _fixture('demo.kdbx');
      final truncated = Uint8List.sublistView(bytes, 0, bytes.length - 100);
      final locked = BwImporter.openFile(truncated) as LockedImportFile;
      await expectLater(
        locked.unlock('demo', keyFile: _fixture('demo.key')),
        throwsFormatException,
      );
    });
  });

  group('KeePass XML 导出', () {
    test('KeePass 的「KeePass XML (2.x)」导出和 .kdbx 解出来的一样', () async {
      final fromXml = BwImporter.openText(
        utf8.decode(_fixture('demo.xml')),
      ) as ReadyImportFile;
      final fromKdbx = await _unlock('demo.kdbx', 'demo', keyFile: 'demo.key');
      expect(
        _entries(fromXml.batch).map((e) => e.plainJson).toList(),
        _entries(fromKdbx).map((e) => e.plainJson).toList(),
      );
    });

    String xml(String entries, {String meta = ''}) => '''
<?xml version="1.0" encoding="utf-8" standalone="yes"?>
<KeePassFile>
  <Meta>$meta</Meta>
  <Root>
    <Group>
      <UUID>AAAAAAAAAAAAAAAAAAAAAQ==</UUID>
      <Name>Root</Name>
      <Group>
        <UUID>AAAAAAAAAAAAAAAAAAAAAg==</UUID>
        <Name>Work</Name>
        <Group>
          <UUID>AAAAAAAAAAAAAAAAAAAAAw==</UUID>
          <Name>Mail</Name>
          $entries
        </Group>
      </Group>
    </Group>
  </Root>
</KeePassFile>''';

    String entry(Map<String, String> strings, {String extra = ''}) =>
        '<Entry>${[
          for (final e in strings.entries)
            '<String><Key>${e.key}</Key><Value>${e.value}</Value></String>',
        ].join()}$extra</Entry>';

    ImportEntry only(String content) {
      final batch = KeePassXmlExport.tryParse(content)!;
      return _entries(batch).single;
    }

    test('嵌套分组拼成分类路径，KeePassXC 的附加网址都保留', () {
      final e = only(xml(entry({
        'Title': 'Mail',
        'UserName': 'me',
        'Password': ' p w ',
        'URL': 'https://mail.example.com',
        'KP2A_URL': 'https://a.example.com',
        'KP2A_URL_1': 'https://b.example.com',
      })));
      expect(e.folder, 'Work/Mail');
      expect(e.login!.password, ' p w ');
      expect(e.login!.urls, [
        'https://mail.example.com',
        'https://a.example.com',
        'https://b.example.com',
      ]);
      expect(e.login!.customFields, isEmpty);
    });

    test('KeePassXC 的 otp 字段是验证码', () {
      const uri = 'otpauth://totp/x?secret=JBSWY3DPEHPK3PXP&period=30&digits=6';
      final e = only(xml(entry({'Title': 'A', 'Password': 'p', 'otp': uri})));
      expect(e.login!.totp, uri);
      expect(e.login!.customFields, isEmpty);
    });

    test('旧版 KeePassXC 的 TOTP Seed / TOTP Settings', () {
      final e = only(xml(entry({
        'Title': 'A',
        'Password': 'p',
        'TOTP Seed': 'JBSWY3DPEHPK3PXP',
        'TOTP Settings': '60;8',
      })));
      expect(
        e.login!.totp,
        'otpauth://totp/?secret=JBSWY3DPEHPK3PXP&digits=8&period=60&algorithm=SHA1',
      );
      expect(e.login!.customFields, isEmpty);
    });

    test('Steam 验证码生成不了，原样留在自定义字段里', () {
      final e = only(xml(entry({
        'Title': 'A',
        'Password': 'p',
        'TOTP Seed': 'JBSWY3DPEHPK3PXP',
        'TOTP Settings': '30;S',
      })));
      expect(e.login!.totp, isNull);
      expect(e.login!.customFields.map((f) => f.name),
          ['TOTP Seed', 'TOTP Settings']);
    });

    test('KeePass 2.47 起内置的 TimeOtp-* 字段', () {
      final base32 = only(xml(entry({
        'Title': 'A',
        'Password': 'p',
        'TimeOtp-Secret-Base32': 'JBSWY3DPEHPK3PXP',
      })));
      expect(base32.login!.totp, 'JBSWY3DPEHPK3PXP');

      // UTF-8 文本密钥 "12345678901234567890" 就是 RFC 6238 的测试密钥
      final text = only(xml(entry({
        'Title': 'A',
        'Password': 'p',
        'TimeOtp-Secret': '12345678901234567890',
        'TimeOtp-Algorithm': 'HMAC-SHA-256',
        'TimeOtp-Length': '8',
      })));
      expect(
        text.login!.totp,
        'otpauth://totp/?secret=GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ'
        '&digits=8&period=30&algorithm=SHA256',
      );
      expect(text.login!.customFields, isEmpty);
    });

    test('只有备注的条目是安全备注', () {
      final e = only(xml(entry({'Title': 'Memo', 'Notes': 'line1\nline2'})));
      expect(e.type, VaultItemType.secureNote);
      expect(e.note!.notes, 'line1\nline2');
      expect(e.folder, 'Work/Mail');
    });

    test('回收站关掉时，叫 Recycle Bin 的分组也照常导入', () {
      final content = xml(
        entry({'Title': 'A', 'Password': 'p'}),
        meta: '<RecycleBinEnabled>False</RecycleBinEnabled>'
            '<RecycleBinUUID>AAAAAAAAAAAAAAAAAAAAAw==</RecycleBinUUID>',
      );
      expect(_entries(KeePassXmlExport.tryParse(content)!), hasLength(1));
      final enabled = content.replaceFirst('False', 'True');
      expect(_entries(KeePassXmlExport.tryParse(enabled)!), isEmpty);
    });

    test('KDBX 4 的 base64 时间也能读（KeePassXC 导出 KDBX 4 库的 XML）', () {
      // 2020-01-01T00:00:00Z 距 0001-01-01 的秒数，64 位小端
      final seconds = DateTime.utc(2020).difference(DateTime.utc(1)).inSeconds;
      final bytes = ByteData(8)..setInt64(0, seconds, Endian.little);
      final time = base64Encode(bytes.buffer.asUint8List());
      final e = only(xml(entry(
        {'Title': 'A', 'Password': 'new'},
        extra: '<History><Entry>'
            '<Times><LastModificationTime>$time</LastModificationTime></Times>'
            '<String><Key>Password</Key><Value>old</Value></String>'
            '</Entry></History>',
      )));
      expect(e.login!.passwordHistory.single.password, 'old');
      expect(
        e.login!.passwordHistory.single.changedAt,
        DateTime.utc(2020).millisecondsSinceEpoch,
      );
    });

    test('不是 KeePass 的 XML 算认不出', () {
      expect(
        () => BwImporter.openText('<?xml version="1.0"?><foo/>'),
        throwsA(isA<CsvFormatNotRecognizedException>()),
      );
      expect(
        () => BwImporter.openText('<not xml'),
        throwsA(isA<CsvFormatNotRecognizedException>()),
      );
    });
  });

  group('写进密码库', () {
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

    test('.kdbx 导入后分组变成分类，重导同一个文件全部跳过', () async {
      final batch = await _unlock('demo.kdbx', 'demo', keyFile: 'demo.key');
      final first = await BwImporter.importBatch(
        batch,
        repo,
        categoryRepo: categoryRepo,
      );
      expect(first.imported, 3);
      expect(first.errors, isEmpty);
      final categories = await categoryRepo.getAll();
      expect(categories.map((c) => c.name), ['General']);

      final again = await BwImporter.importBatch(
        batch,
        repo,
        categoryRepo: categoryRepo,
      );
      expect(again.imported, 0);
      expect(again.skipped, 3);
    });
  });
}
