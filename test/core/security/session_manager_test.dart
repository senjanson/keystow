import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/crypto/field_encryptor.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/settings/data/auto_backup_service.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

/// 读取数据时卡住，模拟长时间在途的备份。
class _StuckRepository extends VaultRepository {
  _StuckRepository({required super.db, required super.fieldKey});

  final release = Completer<void>();

  @override
  Future<List<VaultItemDetail>> getAllDetails({
    bool includeTrash = false,
  }) async {
    await release.future;
    return [];
  }
}

/// 被备份读取时发出信号。
class _SignalRepository extends VaultRepository {
  _SignalRepository({required super.db, required super.fieldKey});

  final called = Completer<void>();

  @override
  Future<List<VaultItemDetail>> getAllDetails({
    bool includeTrash = false,
  }) async {
    if (!called.isCompleted) called.complete();
    return [];
  }
}

const _oldPassword = 'old-password';
const _newPassword = 'new-password';
const _itemId = 'item-1';
const _plainJson = '{"password":"secret"}';

const _slow = Timeout(Duration(minutes: 3));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
  const authChannel = MethodChannel('plugins.flutter.io/local_auth');

  late Directory dir;

  File snapshotFile() => File(p.join(dir.path, 'vault.db.bak'));

  Future<void> addItem(SessionManager manager) async {
    final encrypted = await FieldEncryptor.encrypt(
      _plainJson,
      manager.fieldKey!,
    );
    await manager.database!.insertVaultItem(
      VaultItemsCompanion.insert(
        id: _itemId,
        title: 'GitHub',
        encryptedData: encrypted,
        createdAt: 1,
        updatedAt: 1,
      ),
    );
  }

  Future<String> readItem(SessionManager manager) async {
    final rows = await manager.database!.getAllVaultItems();
    return FieldEncryptor.decrypt(
      rows.single.encryptedData,
      manager.fieldKey!,
    );
  }

  Future<SessionManager> newVaultWithItem() async {
    final manager = SessionManager();
    await manager.initialize();
    await manager.setupMasterPassword(_oldPassword);
    await addItem(manager);
    return manager;
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('pv_session_test');
    messenger.setMockMethodCallHandler(pathChannel, (_) async => dir.path);
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    debugAllowPlainSqlite = true;
    SessionManager.debugChangePasswordFaultHook = null;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  tearDown(() async {
    messenger.setMockMethodCallHandler(pathChannel, null);
    messenger.setMockMethodCallHandler(authChannel, null);
    SessionManager.debugChangePasswordFaultHook = null;
    debugAllowPlainSqlite = false;
    await dir.delete(recursive: true);
  });

  group('解锁', () {
    test('错误密码返回 false，正确密码能读回数据', () async {
      final manager = await newVaultWithItem();
      await manager.lock();

      expect(await manager.unlockWithPassword('wrong-password'), isFalse);
      expect(manager.status, VaultStatus.locked);

      expect(await manager.unlockWithPassword(_oldPassword), isTrue);
      expect(await readItem(manager), _plainJson);

      await manager.lock();
    }, timeout: _slow);

    test('已有密码库时拒绝重新设置，不删数据库', () async {
      final manager = await newVaultWithItem();

      await expectLater(
        manager.setupMasterPassword(_newPassword),
        throwsA(
          isA<VaultOperationException>()
              .having((e) => e.kind, 'kind', VaultErrorKind.setupFailed),
        ),
      );
      expect(await readItem(manager), _plainJson);

      await manager.lock();
    }, timeout: _slow);
  });

  group('锁定', () {
    test('同步置为已锁定，且不影响等待期间重新解锁的会话', () async {
      final manager = await newVaultWithItem();

      final locking = manager.lock();
      expect(manager.status, VaultStatus.locked);
      expect(manager.database, isNull);
      expect(manager.fieldKey, isNull);

      expect(await manager.unlockWithPassword(_oldPassword), isTrue);
      await locking;

      expect(manager.status, VaultStatus.unlocked);
      expect(await readItem(manager), _plainJson);

      await manager.lock();
    }, timeout: _slow);

    test('等备份超时后，不取消重新解锁后排队的备份', () async {
      messenger.setMockMethodCallHandler(authChannel, (_) async => true);
      final manager = await newVaultWithItem();
      await manager.saveMasterKeyForBiometrics();

      final db = AppDatabase(NativeDatabase.memory());
      final key = Uint8List.fromList(List<int>.filled(32, 7));
      final categories = CategoryRepository(db: db);
      final stuck = _StuckRepository(db: db, fieldKey: key);
      final next = _SignalRepository(db: db, fieldKey: key);

      unawaited(AutoBackupService.backupNow(stuck, categories, key));
      await Future<void>.delayed(const Duration(milliseconds: 200));

      final locking = manager.lock();
      expect(await manager.unlockWithBiometrics(reason: 'test'), isTrue);
      AutoBackupService.scheduleBackup(next, categories, key);
      await locking;

      stuck.release.complete();
      await next.called.future.timeout(const Duration(seconds: 8));

      await AutoBackupService.waitForIdle();
      await manager.lock();
      await db.close();
    }, timeout: _slow);
  });

  group('修改主密码', () {
    test('成功后只能用新密码解锁，数据可读，不留恢复文件', () async {
      final manager = await newVaultWithItem();
      final databaseBefore = manager.database;

      await manager.changeMasterPassword(_oldPassword, _newPassword);

      // 不能另开连接替换 _database，否则旧连接会泄漏
      expect(identical(manager.database, databaseBefore), isTrue);
      expect(await readItem(manager), _plainJson);
      expect(await snapshotFile().exists(), isFalse);

      await manager.lock();
      expect(await manager.unlockWithPassword(_oldPassword), isFalse);
      expect(await manager.unlockWithPassword(_newPassword), isTrue);
      expect(await readItem(manager), _plainJson);

      await manager.lock();
    }, timeout: _slow);

    test('旧密码错误时不改动任何东西，连接保持可用', () async {
      final manager = await newVaultWithItem();
      final databaseBefore = manager.database;

      await expectLater(
        manager.changeMasterPassword('wrong-password', _newPassword),
        throwsA(
          isA<VaultOperationException>()
              .having((e) => e.kind, 'kind', VaultErrorKind.oldPasswordWrong),
        ),
      );

      expect(identical(manager.database, databaseBefore), isTrue);
      expect(await readItem(manager), _plainJson);

      await manager.lock();
    }, timeout: _slow);

    test('写入途中锁定再解锁，要等修改结束，不能用快照覆盖正在写的数据库', () async {
      final manager = await newVaultWithItem();
      final reached = Completer<void>();
      final release = Completer<void>();
      SessionManager.debugChangePasswordFaultHook = (current) async {
        if (current == 'rekey') {
          reached.complete();
          await release.future;
        }
      };
      final change = manager.changeMasterPassword(_oldPassword, _newPassword);
      await reached.future;

      await manager.lock();
      var unlockFinished = false;
      final unlock = manager
          .unlockWithPassword(_newPassword)
          .whenComplete(() => unlockFinished = true);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(unlockFinished, isFalse);

      release.complete();
      await change;
      SessionManager.debugChangePasswordFaultHook = null;

      expect(await unlock, isTrue);
      expect(await readItem(manager), _plainJson);
      expect(await snapshotFile().exists(), isFalse);

      await manager.lock();
      expect(await manager.unlockWithPassword(_oldPassword), isFalse);
      expect(await manager.unlockWithPassword(_newPassword), isTrue);
      expect(await readItem(manager), _plainJson);

      await manager.lock();
    }, timeout: _slow);

    test('写入前已被锁定时放弃修改，旧密码仍可用', () async {
      final manager = await newVaultWithItem();
      final reached = Completer<void>();
      final release = Completer<void>();
      SessionManager.debugChangePasswordFaultHook = (current) async {
        if (current == 'prepared') {
          reached.complete();
          await release.future;
        }
      };
      final change = manager.changeMasterPassword(_oldPassword, _newPassword);
      await reached.future;

      await manager.lock();
      release.complete();
      await expectLater(
        change,
        throwsA(
          isA<VaultOperationException>().having(
            (e) => e.kind,
            'kind',
            VaultErrorKind.changeMasterRolledBack,
          ),
        ),
      );
      SessionManager.debugChangePasswordFaultHook = null;

      expect(await snapshotFile().exists(), isFalse);
      expect(await manager.unlockWithPassword(_newPassword), isFalse);
      expect(await manager.unlockWithPassword(_oldPassword), isTrue);
      expect(await readItem(manager), _plainJson);

      await manager.lock();
    }, timeout: _slow);

    // journal：删除恢复日志失败。SharedPreferences 会先清缓存，回滚读不到日志
    for (final stage in ['rows', 'rekey', 'prefs', 'journal']) {
      test('在 $stage 阶段失败时回滚到旧密码', () async {
        final manager = await newVaultWithItem();
        SessionManager.debugChangePasswordFaultHook = (current) async {
          if (current == stage) throw StateError('injected failure');
        };

        await expectLater(
          manager.changeMasterPassword(_oldPassword, _newPassword),
          throwsA(
            isA<VaultOperationException>().having(
              (e) => e.kind,
              'kind',
              VaultErrorKind.changeMasterRolledBack,
            ),
          ),
        );
        SessionManager.debugChangePasswordFaultHook = null;

        // 回滚后当前会话还能用
        expect(manager.status, VaultStatus.unlocked);
        expect(await readItem(manager), _plainJson);
        expect(await snapshotFile().exists(), isFalse);

        await manager.lock();
        expect(await manager.unlockWithPassword(_newPassword), isFalse);
        expect(await manager.unlockWithPassword(_oldPassword), isTrue);
        expect(await readItem(manager), _plainJson);

        await manager.lock();
      }, timeout: _slow);
    }

    for (final stage in ['rows', 'prefs']) {
      test('进程在 $stage 阶段被杀后，下次启动恢复到旧密码', () async {
        final manager = await newVaultWithItem();
        final zombieDatabase = manager.database!;

        // 挂在这一步永不返回，等同于进程在此处被杀，不会走任何回滚代码
        final reached = Completer<void>();
        SessionManager.debugChangePasswordFaultHook = (current) async {
          if (current == stage) {
            reached.complete();
            await Completer<void>().future;
          }
        };
        unawaited(manager.changeMasterPassword(_oldPassword, _newPassword));
        await reached.future;
        SessionManager.debugChangePasswordFaultHook = null;
        await zombieDatabase.close();

        final restarted = SessionManager();
        await restarted.initialize();

        expect(restarted.status, VaultStatus.locked);
        expect(await snapshotFile().exists(), isFalse);
        expect(await restarted.unlockWithPassword(_newPassword), isFalse);
        expect(await restarted.unlockWithPassword(_oldPassword), isTrue);
        expect(await readItem(restarted), _plainJson);

        await restarted.lock();
      }, timeout: _slow);
    }

    test('已启用生物识别时更新为新密钥，仍能解锁', () async {
      messenger.setMockMethodCallHandler(authChannel, (_) async => true);
      final manager = await newVaultWithItem();
      await manager.saveMasterKeyForBiometrics();

      await manager.changeMasterPassword(_oldPassword, _newPassword);
      await manager.lock();

      expect(await manager.unlockWithBiometrics(reason: 'test'), isTrue);
      expect(await readItem(manager), _plainJson);

      await manager.lock();
    }, timeout: _slow);
  });

  group('残留的生物识别密钥', () {
    Map<String, String> staleKeys() => {
          'vault_master_key.field': 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
          'vault_master_key.db': '00' * 32,
        };

    test('密钥对不上当前密码库时不解锁，并清除', () async {
      messenger.setMockMethodCallHandler(authChannel, (_) async => true);
      final manager = await newVaultWithItem();
      await manager.lock();
      FlutterSecureStorage.setMockInitialValues(staleKeys());

      expect(await manager.hasBiometricKey(), isTrue);
      expect(await manager.unlockWithBiometrics(reason: 'test'), isFalse);

      expect(manager.status, VaultStatus.locked);
      expect(await manager.hasBiometricKey(), isFalse);
    }, timeout: _slow);

    test('重装后（未初始化）启动时清除 Keychain 残留', () async {
      FlutterSecureStorage.setMockInitialValues(staleKeys());
      final manager = SessionManager();

      await manager.initialize();

      expect(manager.status, VaultStatus.uninitialized);
      expect(await manager.hasBiometricKey(), isFalse);
    });
  });

  group('SQLCipher 检查', () {
    test('新建密码库时没有 SQLCipher 就失败，不写入 salt', () async {
      debugAllowPlainSqlite = false;
      final manager = SessionManager();
      await manager.initialize();

      await expectLater(
        manager.setupMasterPassword(_oldPassword),
        throwsA(
          isA<VaultOperationException>()
              .having((e) => e.kind, 'kind', VaultErrorKind.setupFailed),
        ),
      );

      expect(manager.status, VaultStatus.uninitialized);
      expect(await manager.isInitialized(), isFalse);
    }, timeout: _slow);
  });
}
