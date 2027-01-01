// 在真机或模拟器上跑的核心流程测试：数据库加密、解锁、改密码、备份、旧明文库迁移。
//
// 会清空设备上的密码库，只能在测试用的安装上跑。已有密码库时默认拒绝运行，
// 确认可以清空再加 --dart-define=RESET_VAULT=true：
//
//   flutter test integration_test/vault_core_test.dart -d <设备>
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

import 'package:password_vault/core/crypto/key_derivation.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/core/storage/vault_data_directory.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/settings/data/backup_service.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

const _resetVault = bool.fromEnvironment('RESET_VAULT');
const _password = 'Integration-Test-1!';
const _newPassword = 'Integration-Test-2!';
const _plainHeader = 'SQLite format 3\u0000';

Future<String> _dbPath() async =>
    p.join((await vaultDataDirectory()).path, vaultDatabaseFileName);

Future<bool> _dbIsPlain() async {
  final bytes = await File(await _dbPath()).openRead(0, 16).first;
  return String.fromCharCodes(bytes) == _plainHeader;
}

VaultItemModel _login(String id, String title) => VaultItemModel(
      id: id,
      type: VaultItemType.login,
      title: title,
      subtitle: 'me@example.com',
      isFavorite: false,
      createdAt: 0,
      updatedAt: 0,
      useCount: 0,
    );

String _loginJson(String password) => jsonEncode(
      LoginData(username: 'me@example.com', password: password).toJson(),
    );

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late SessionManager manager;

  VaultRepository repo() =>
      VaultRepository(db: manager.database!, fieldKey: manager.fieldKey!);

  setUpAll(() async {
    await useSqlCipher();
    manager = SessionManager();
    if (await manager.isInitialized()) {
      if (!_resetVault) {
        fail('设备上已有密码库。确认可以清空后加 --dart-define=RESET_VAULT=true');
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      await deleteEncryptedDatabaseFile();
      await const FlutterSecureStorage().deleteAll();
    }
    await manager.initialize();
  });

  testWidgets(
    'SQLCipher.framework 能按路径加载',
    (tester) async {
      // useSqlCipher 加载失败会回退到进程内查找，那样拿到哪份 sqlite3 取决于链接顺序
      final lib = DynamicLibrary.open('SQLCipher.framework/SQLCipher');
      expect(lib.providesSymbol('sqlite3_key'), isTrue);
    },
    skip: !Platform.isIOS,
  );

  testWidgets('加载到的是 SQLCipher', (tester) async {
    final db = sqlite3.openInMemory();
    addTearDown(db.dispose);
    final version = db.select('PRAGMA cipher_version;');
    expect(version, isNotEmpty, reason: '当前加载的不是 SQLCipher');
    printOnFailure('SQLCipher ${version.first.values.first}');
  });

  testWidgets('全新安装能设置主密码，数据库文件是加密的', (tester) async {
    expect(manager.status, VaultStatus.uninitialized);

    await manager.setupMasterPassword(_password);

    expect(manager.status, VaultStatus.unlocked);
    await repo().create(_login('a', 'GitHub'), _loginJson('s3cret-a'));
    expect(await _dbIsPlain(), isFalse);
    // 标题不加字段级加密，只靠数据库加密保护：文件里不能搜到
    final raw = await File(await _dbPath()).readAsBytes();
    expect(latin1.decode(raw).contains('GitHub'), isFalse);
  });

  testWidgets('锁定后错误密码打不开，正确密码能读回条目', (tester) async {
    await manager.lock();
    expect(manager.status, VaultStatus.locked);

    expect(await manager.unlockWithPassword('wrong-password'), isFalse);
    expect(manager.status, VaultStatus.locked);

    expect(await manager.unlockWithPassword(_password), isTrue);
    final detail = await repo().getDetail('a');
    expect(detail!.loginData!.password, 's3cret-a');
  });

  testWidgets('不带密钥打不开数据库文件', (tester) async {
    await manager.lock();
    final db = sqlite3.open(await _dbPath());
    addTearDown(db.dispose);
    expect(
      () => db.select('SELECT count(*) FROM sqlite_master'),
      throwsA(anything),
    );
    expect(await manager.unlockWithPassword(_password), isTrue);
  });

  testWidgets('备份能导出，并能用主密码导回', (tester) async {
    final categories = CategoryRepository(db: manager.database!);
    final bytes = await BackupService.generateBackupBytes(
      repo(),
      categories,
      manager.fieldKey!,
    );
    await repo().delete('a');
    await repo().deletePermanently('a');
    expect(await repo().getDetail('a'), isNull);

    final result = await BackupService.import(
      bytes,
      _password,
      repo(),
      categories,
    );

    expect(result.errors, isEmpty);
    expect(result.imported, 1);
    expect((await repo().getDetail('a'))!.loginData!.password, 's3cret-a');
  });

  testWidgets('修改主密码后旧密码失效，新密码能读回条目', (tester) async {
    await manager.changeMasterPassword(_password, _newPassword);
    await manager.lock();

    expect(await manager.unlockWithPassword(_password), isFalse);
    expect(await manager.unlockWithPassword(_newPassword), isTrue);
    expect((await repo().getDetail('a'))!.loginData!.password, 's3cret-a');
    expect(await _dbIsPlain(), isFalse);
  });

  testWidgets('旧版本留下的明文数据库在解锁时转成加密库', (tester) async {
    await manager.lock();
    final path = await _dbPath();
    final prefs = await SharedPreferences.getInstance();
    final keys = await KeyDerivationService.deriveKeysInBackground(
      password: _newPassword,
      saltBase64: prefs.getString('vault_salt')!,
    );
    final keyHex = KeyDerivationService.dbKeyToHex(keys.dbKey);

    // 还原旧版本的状态：同样的内容，但文件是明文
    final plainPath = '$path.plain';
    final encrypted = sqlite3.open(path);
    try {
      encrypted.execute("PRAGMA key = \"x'$keyHex'\";");
      final version = encrypted.userVersion;
      encrypted.execute("ATTACH DATABASE '$plainPath' AS plaintext KEY '';");
      encrypted.execute("SELECT sqlcipher_export('plaintext');");
      encrypted.execute('PRAGMA plaintext.user_version = $version;');
      encrypted.execute('DETACH DATABASE plaintext;');
    } finally {
      encrypted.dispose();
    }
    await File(plainPath).rename(path);
    expect(await _dbIsPlain(), isTrue);

    expect(await manager.unlockWithPassword(_newPassword), isTrue);

    expect(await _dbIsPlain(), isFalse);
    expect((await repo().getDetail('a'))!.loginData!.password, 's3cret-a');
    await repo().create(_login('b', 'GitLab'), _loginJson('s3cret-b'));
    await manager.lock();
    expect(await manager.unlockWithPassword(_newPassword), isTrue);
    expect((await repo().getAll()).map((i) => i.id).toSet(), {'a', 'b'});
  });
}
