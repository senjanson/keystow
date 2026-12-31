import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/domain/category_model.dart';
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

  test('被锁定打断时停下，并报告只导入了一部分', () async {
    final rows = [
      for (var i = 0; i < 5; i++) ',0,login,Site$i,,,0,,user$i,pw$i,',
    ].join('\n');
    var processed = 0;

    final result = await BwImporter.importCsv(
      '$_header\n$rows',
      repo,
      onProgress: (cur, _) => processed = cur,
      shouldStop: () => processed >= 2,
    );

    expect(result.interrupted, isTrue);
    expect(result.imported, 2);
    expect(result.total, 5);
    expect(result.errors, isEmpty);
    expect((await repo.getAll()).length, 2);
  });

  test('几百条分批提交，列表不会每条都刷新一次', () async {
    var refreshed = 0;
    final watching = repo.watchAll().listen((_) => refreshed++);
    addTearDown(watching.cancel);
    final rows = [
      for (var i = 0; i < 250; i++) ',0,login,Site$i,,,0,,user$i,pw$i,',
    ].join('\n');

    final result = await BwImporter.importCsv('$_header\n$rows', repo);
    await pumpEventQueue();

    expect(result.imported, 250);
    expect((await repo.getAll()).length, 250);
    expect(refreshed, lessThan(10));
  });

  test('第二批导到一半数据库关了：只算已经提交的', () async {
    final rows = [
      for (var i = 0; i < 250; i++) ',0,login,Site$i,,,0,,user$i,pw$i,',
    ].join('\n');
    var closed = false;

    final result = await BwImporter.importCsv(
      '$_header\n$rows',
      repo,
      onProgress: (cur, _) {
        if (cur == 150) {
          closed = true;
          db.close();
        }
      },
      shouldStop: () => closed,
    );

    expect(result.interrupted, isTrue);
    expect(result.imported, anyOf(100, 150));
    expect(result.errors, isEmpty);
  });

  test('密钥被清零后不再继续，也不把后面的行都记成错误', () async {
    final key = Uint8List.fromList(List<int>.filled(32, 5));
    final lockedRepo = VaultRepository(db: db, fieldKey: key);
    final rows = [
      for (var i = 0; i < 4; i++) ',0,login,Site$i,,,0,,user$i,pw$i,',
    ].join('\n');

    final result = await BwImporter.importCsv(
      '$_header\n$rows',
      lockedRepo,
      // 导入第一行之后“锁定”：会话把 key 原地清零
      onProgress: (cur, _) {
        if (cur == 1) key.fillRange(0, key.length, 0);
      },
    );

    expect(result.interrupted, isTrue);
    expect(result.imported, 1);
    expect(result.errors, isEmpty);
  });

  test('folder 变成分类，同名分类不重复建', () async {
    final categoryRepo = CategoryRepository(db: db);
    await categoryRepo.create(
      const CategoryModel(id: 'work-id', name: 'Work', sortOrder: 0),
    );

    await BwImporter.importCsv(
      '$_header\n'
      'work,0,login,A,,,0,,a,pw,\n'
      'Personal,0,login,B,,,0,,b,pw,\n'
      'Personal,0,note,C,text,,0,,,,\n'
      ',0,login,D,,,0,,d,pw,',
      repo,
      categoryRepo: categoryRepo,
    );

    final categories = await categoryRepo.getAll();
    expect(categories.map((c) => c.name).toSet(), {'Work', 'Personal'});
    final personalId = categories.firstWhere((c) => c.name == 'Personal').id;

    final byTitle = {for (final i in await repo.getAll()) i.title: i};
    expect(byTitle['A']!.categoryId, 'work-id');
    expect(byTitle['B']!.categoryId, personalId);
    expect(byTitle['C']!.categoryId, personalId);
    expect(byTitle['D']!.categoryId, isNull);
  });

  test('整行被跳过时不会留下空分类', () async {
    final categoryRepo = CategoryRepository(db: db);

    await BwImporter.importCsv(
      '$_header\nCards,0,card,Visa,,,0,,,,',
      repo,
      categoryRepo: categoryRepo,
    );

    expect(await categoryRepo.getAll(), isEmpty);
  });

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

  test('网址里的逗号不拆开，只在新网址前面拆', () async {
    Future<List<String>> urlsOf(String uris) async {
      final batch = (BwImporter.openText(
        '$_header\n,0,login,A,,,0,"$uris",me,pw,',
      ) as ReadyImportFile)
          .batch;
      return batch.entryAt(0)!.login!.urls;
    }

    expect(await urlsOf('https://a.example/x,evil.example/y'),
        ['https://a.example/x,evil.example/y']);
    expect(await urlsOf('https://a.example/?q=1,2, https://b.example/p,3'),
        ['https://a.example/?q=1,2', 'https://b.example/p,3']);
    // 只填了域名的
    expect(await urlsOf('a.example,b.example:8443'),
        ['a.example', 'b.example:8443']);
    expect(await urlsOf('https://a.example,androidapp://com.a'),
        ['https://a.example', 'androidapp://com.a']);
  });

  test('没有标题但有内容的照样导入，用给定的标题；再导一次算重复', () async {
    const csv = '$_header\n'
        ',0,login,,,,0,,,only-pw,\n'
        ',0,note,,secret body,,0,,,,\n'
        ',0,login,,,,0,,,,\n'
        ',0,note,,,,0,,,,\n';
    final batch = (BwImporter.openText(csv) as ReadyImportFile).batch;

    final result =
        await BwImporter.importBatch(batch, repo, untitled: '未命名');
    expect(result.imported, 2);
    expect(result.skipped, 2);
    final details = await repo.getAllDetails();
    expect(details.map((d) => d.item.title).toSet(), {'未命名'});
    expect(
      details.map((d) => d.loginData?.password ?? d.secureNoteData?.notes),
      unorderedEquals(['only-pw', 'secret body']),
    );

    final again = await BwImporter.importBatch(batch, repo, untitled: '未命名');
    expect(again.imported, 0);
    expect(again.skipped, 4);
  });

  test('库里本来就有没标题的条目时，重新导入算重复', () async {
    const csv = '$_header\n,0,login,,,,0,,,only-pw,\n';
    final batch = (BwImporter.openText(csv) as ReadyImportFile).batch;
    await BwImporter.importBatch(batch, repo);
    expect((await repo.getAll()).single.title, '');

    final again = await BwImporter.importBatch(batch, repo, untitled: '未命名');
    expect(again.imported, 0);
    expect(again.skipped, 1);
  });

  test('列数和表头对不上的行算失败，不导入残缺的密码', () async {
    final result = await BwImporter.importCsv(
      'name,url,username,password,note\n'
      'Good,https://a.example,me,pw,\n'
      'Comma,https://b.example,me,pa,ss,\n'
      'Short,https://c.example,me,pw\n'
      'Cut,https://d.example,me',
      repo,
    );

    expect((await repo.getAll()).map((m) => m.title).toSet(),
        {'Good', 'Short'}, reason: 'Excel 会省掉行尾的空列');
    expect(result.errors, hasLength(2));
    // 提示里不能带出这一行的内容
    expect(result.errors.join(), isNot(contains('pa')));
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

  test('没有用户名的登录和同名安全备注都要导入', () async {
    final result = await BwImporter.importCsv(
      '$_header\n,0,login,Bank,,,0,,,pw,\n,0,note,Bank,recovery code,,0,,,,',
      repo,
    );

    expect(result.imported, 2);
    expect(result.skipped, 0);
    expect(await repo.getAll(), hasLength(2));
  });

  test('同名同用户名但内容不同的不算重复，都导入', () async {
    final result = await BwImporter.importCsv(
      '$_header\n,0,note,Memo,a,,0,,,,\n,0,note,Memo,b,,0,,,,\n'
      ',0,login,Site,,,0,,me,pw,\n,0,login,Site,,,0,,me,pw2,',
      repo,
    );

    expect(result.imported, 4);
    expect(result.skipped, 0);
  });

  test('内容完全相同的才算重复；重新导入同一个文件全部跳过', () async {
    const csv = '$_header\n,0,note,Memo,a,,0,,,,\n,0,note,Memo,a,,0,,,,\n'
        ',0,login,Site,,,0,https://a.com,me,pw,\n'
        ',0,login,Site,,,0,https://a.com,me,pw,';
    final first = await BwImporter.importCsv(csv, repo);
    expect(first.imported, 2);
    expect(first.skipped, 2);

    final again = await BwImporter.importCsv(csv, repo);
    expect(again.imported, 0);
    expect(again.skipped, 4);
    expect(await repo.getAll(), hasLength(2));
  });

  test('fields 列导入为隐藏的自定义字段，导出再导入不丢失', () async {
    await BwImporter.importCsv(
      '$_header\n,0,login,Site,,"Q: first pet\nanswer: a: b\nmore",0,,me,pw,',
      repo,
    );

    var fields = (await repo.getAllDetails()).single.loginData!.customFields;
    expect(fields.map((f) => f.name), ['Q', 'answer']);
    expect(fields.map((f) => f.value), ['first pet', 'a: b\nmore']);
    expect(fields.every((f) => f.hidden), isTrue);

    final csv = await CsvExporter.generate(repo);
    final otherDb = AppDatabase(NativeDatabase.memory());
    addTearDown(otherDb.close);
    final otherRepo = VaultRepository(
      db: otherDb,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 6)),
    );
    await BwImporter.importCsv(csv, otherRepo);

    fields = (await otherRepo.getAllDetails()).single.loginData!.customFields;
    expect(fields.map((f) => f.name), ['Q', 'answer']);
    expect(fields.map((f) => f.value), ['first pet', 'a: b\nmore']);
  });

  test('多行字段值里的空行原样保留，导出再导入也不变', () async {
    await BwImporter.importCsv(
      '$_header\n,0,login,Site,,"secret: first\n\nlast\nnext: x",0,,me,pw,',
      repo,
    );

    var fields = (await repo.getAllDetails()).single.loginData!.customFields;
    expect(fields.map((f) => f.value), ['first\n\nlast', 'x']);

    final csv = await CsvExporter.generate(repo);
    final otherDb = AppDatabase(NativeDatabase.memory());
    addTearDown(otherDb.close);
    final otherRepo = VaultRepository(
      db: otherDb,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 6)),
    );
    await BwImporter.importCsv(csv, otherRepo);

    fields = (await otherRepo.getAllDetails()).single.loginData!.customFields;
    expect(fields.map((f) => f.value), ['first\n\nlast', 'x']);
  });

  test('安全备注的 fields 并进正文', () async {
    await BwImporter.importCsv(
      '$_header\n,0,note,Memo,body,"k: v",0,,,,',
      repo,
    );

    final note = (await repo.getAllDetails()).single.secureNoteData!;
    expect(note.notes, 'body\n\nk: v');
  });

  test('字段中间的引号是普通字符，不会吞掉后面的行', () async {
    final result = await BwImporter.importCsv(
      '$_header\n,0,login,A,,,0,,u1,pa"ss,\n,0,login,B,,,0,,u2,p2,',
      repo,
    );

    expect(result.imported, 2);
    final details = await repo.getAllDetails();
    final a = details.firstWhere((d) => d.item.title == 'A');
    expect(a.loginData!.password, 'pa"ss');
  });

  test('引号字段的转义和换行照常解析', () async {
    await BwImporter.importCsv(
      '$_header\n,0,login,"A, ""B""",,,0,,me,"p,""w\nx",',
      repo,
    );

    final detail = (await repo.getAllDetails()).single;
    expect(detail.item.title, 'A, "B"');
    expect(detail.loginData!.password, 'p,"w\nx');
  });

  test('文件在引号字段中间被截断时报错，不导入半截数据', () async {
    await expectLater(
      BwImporter.importCsv(
        '$_header\n,0,login,A,,,0,,u1,p1,\n,0,login,B,"truncated no',
        repo,
      ),
      throwsFormatException,
    );

    expect(await repo.getAll(), isEmpty);
  });

  test('密码在最后一列且没加引号时，末尾空格也原样保留', () async {
    final result = await BwImporter.importCsv(
      'type,name,login_username,login_password\r\n'
      'login,A,u1,pw  \r\n'
      '   \r\n'
      'login,B,u2,p2\t',
      repo,
    );

    expect(result.imported, 2);
    expect(result.skipped, 0);
    final details = await repo.getAllDetails();
    String passwordOf(String title) =>
        details.firstWhere((d) => d.item.title == title).loginData!.password!;
    expect(passwordOf('A'), 'pw  ');
    expect(passwordOf('B'), 'p2\t');
  });

  test('type 和 favorite 在最后一列时，行尾空白不影响识别', () async {
    final result = await BwImporter.importCsv(
      'name,login_password,favorite,type\nA,pw,1,login \nB,pw,1 ,note\t',
      repo,
    );

    expect(result.imported, 2);
    final items = await repo.getAll();
    expect(items.every((i) => i.isFavorite), isTrue);
  });

  test('带 BOM 且表头都加了引号的文件能认出第一列', () async {
    final result = await BwImporter.importCsv(
      '\uFEFF"type","name","login_username","login_password"\n'
      '"login","Site","me","pw"',
      repo,
    );

    expect(result.imported, 1);
    expect(result.skipped, 0);
  });
  group('其他来源的 CSV（B10）', () {
    test('Chrome / Edge 导出：name,url,username,password,note', () async {
      final result = await BwImporter.importCsv(
        'name,url,username,password,note\n'
        'github.com,https://github.com/login,me,"p,w",first\n'
        ',https://example.com/a?x=1,u2,pw2,\n',
        repo,
      );

      expect(result.imported, 2);
      final details = await repo.getAllDetails();
      final gh = details.firstWhere((d) => d.item.title == 'github.com');
      expect(gh.loginData!.urls, ['https://github.com/login']);
      expect(gh.loginData!.username, 'me');
      expect(gh.loginData!.password, 'p,w');
      expect(gh.loginData!.notes, 'first');
      // 名字为空时用网址，不能当空行跳过
      final noName =
          details.firstWhere((d) => d.loginData!.username == 'u2');
      expect(noName.item.title, 'https://example.com/a?x=1');
    });

    test('旧版 Chrome 没有 note 列也能导入', () async {
      final result = await BwImporter.importCsv(
        'name,url,username,password\nsite,https://a.com,me,pw',
        repo,
      );
      expect(result.imported, 1);
    });

    test('Safari 导出：Title,URL,Username,Password,Notes,OTPAuth', () async {
      final result = await BwImporter.importCsv(
        'Title,URL,Username,Password,Notes,OTPAuth\n'
        'Apple,https://apple.com,me@x.com,pw,note,otpauth://totp/x?secret=ABC\n',
        repo,
      );

      expect(result.imported, 1);
      final d = (await repo.getAllDetails()).single;
      expect(d.item.title, 'Apple');
      expect(d.loginData!.urls, ['https://apple.com']);
      expect(d.loginData!.username, 'me@x.com');
      expect(d.loginData!.password, 'pw');
      expect(d.loginData!.notes, 'note');
      expect(d.loginData!.totp, 'otpauth://totp/x?secret=ABC');
    });

    test('认不出表头时抛 CsvFormatNotRecognizedException，什么也不写', () async {
      final categoryRepo = CategoryRepository(db: db);
      await expectLater(
        BwImporter.importCsv(
          'site,login,secret\nWork,me,pw',
          repo,
          categoryRepo: categoryRepo,
        ),
        throwsA(isA<CsvFormatNotRecognizedException>()),
      );
      expect(await repo.getAll(), isEmpty);
      expect(await categoryRepo.getAll(), isEmpty);
    });

    test('按表头识别格式', () {
      expect(BwImporter.detectFormat(_header.split(',')),
          CsvImportFormat.bitwarden);
      expect(
        BwImporter.detectFormat(
            ['name', 'url', 'username', 'password', 'note']),
        CsvImportFormat.chrome,
      );
      expect(
        BwImporter.detectFormat(
            ['Title', 'URL', 'Username', 'Password', 'Notes', 'OTPAuth']),
        CsvImportFormat.safari,
      );
      expect(BwImporter.detectFormat(['a', 'b']), isNull);
    });
  });
}
