import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import 'package:password_vault/core/crypto/field_encryptor.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/core/security/unlock_throttle_store.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/settings/data/auto_backup_service.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

import '../../support/biometrics.dart';

/// 写 salt 时平台报错。SharedPreferences 在调用平台前已经改了缓存。
class _FailingSaltStore extends InMemorySharedPreferencesStore {
  _FailingSaltStore() : super.empty();

  bool failSalt = false;

  @override
  Future<bool> setValue(String valueType, String key, Object value) {
    if (failSalt && key == 'flutter.vault_salt') {
      throw PlatformException(code: 'write_failed');
    }
    return super.setValue(valueType, key, value);
  }
}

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

/// 存第二把密钥时停住。
class _SlowSecureStorage extends TestFlutterSecureStoragePlatform {
  _SlowSecureStorage() : super({});

  final reached = Completer<void>();
  final release = Completer<void>();

  @override
  Future<void> write({
    required String key,
    required String value,
    required Map<String, String> options,
  }) async {
    if (key == 'vault_master_key.db') {
      reached.complete();
      await release.future;
    }
    await super.write(key: key, value: value, options: options);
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

  late Directory dir;

  File snapshotFile() => File(p.join(dir.path, 'vault.db.bak'));
  File recordFile() => File(p.join(dir.path, 'vault.db.change'));
  File throttleFile() => File(p.join(dir.path, 'vault.db.throttle'));

  Matcher isKind(VaultErrorKind kind) =>
      isA<VaultOperationException>().having((e) => e.kind, 'kind', kind);

  Future<Map<String, dynamic>> readJson(File file) async =>
      jsonDecode(await file.readAsString()) as Map<String, dynamic>;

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
    mockAndroidBiometrics();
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

    test('数据库文件没了或变成空的：能解锁，但要报一次丢失', () async {
      final manager = await newVaultWithItem();
      expect(manager.takeDatabaseLost(), isFalse);
      await manager.lock();
      final file = File(p.join(dir.path, 'vault.db'));
      final good = await file.readAsBytes();

      await file.writeAsBytes(const []);
      expect(await manager.unlockWithPassword(_oldPassword), isTrue);
      expect(manager.takeDatabaseLost(), isTrue);
      expect(manager.takeDatabaseLost(), isFalse);
      await manager.lock();

      await file.delete();
      expect(await manager.unlockWithPassword(_oldPassword), isTrue);
      expect(manager.takeDatabaseLost(), isTrue);
      await manager.lock();

      await file.writeAsBytes(good);
      expect(await manager.unlockWithPassword(_oldPassword), isTrue);
      expect(manager.takeDatabaseLost(), isFalse);
      expect(await readItem(manager), _plainJson);
      await manager.lock();
    }, timeout: _slow);

    test('数据库文件没了、加载到的又不是 SQLCipher：报错，不能建出没加密的库', () async {
      final manager = await newVaultWithItem();
      await manager.lock();
      final file = File(p.join(dir.path, 'vault.db'));
      await file.delete();
      debugAllowPlainSqlite = false;

      await expectLater(
        manager.unlockWithPassword(_oldPassword),
        throwsA(isA<VaultOperationException>()),
      );
      expect(manager.status, VaultStatus.locked);
      expect(await file.exists() ? await file.length() : 0, 0);

      // 换回能用的版本后照常解锁，丢失的提示还在
      debugAllowPlainSqlite = true;
      expect(await manager.unlockWithPassword(_oldPassword), isTrue);
      expect(manager.takeDatabaseLost(), isTrue);
      await manager.lock();
    }, timeout: _slow);

    test('已有密码库时拒绝重新设置，不删数据库', () async {
      final manager = await newVaultWithItem();

      await expectLater(
        manager.setupMasterPassword(_newPassword),
        throwsA(isKind(VaultErrorKind.vaultAlreadyExists)),
      );
      expect(manager.status, VaultStatus.unlocked);
      expect(await readItem(manager), _plainJson);

      await manager.lock();
    }, timeout: _slow);
  });

  group('给同步用的接口', () {
    test('只核对主密码，不改变会话；和解锁共用次数限制', () async {
      final manager = await newVaultWithItem();
      expect(await manager.verifyMasterPassword(_oldPassword), isTrue);
      expect(await manager.verifyMasterPassword('wrong'), isFalse);
      expect(manager.status, VaultStatus.unlocked);
      expect(await readItem(manager), _plainJson);
      for (var i = 0; i < 4; i++) {
        await manager.verifyMasterPassword('wrong');
      }
      await expectLater(
        manager.verifyMasterPassword(_oldPassword),
        throwsA(isA<UnlockThrottledException>()),
      );
      await manager.lock();
      await expectLater(
        manager.unlockWithPassword(_oldPassword),
        throwsA(isA<UnlockThrottledException>()),
      );
    }, timeout: _slow);

    test('修改主密码时输错旧密码也算次数，等待期间不能再试', () async {
      final manager = await newVaultWithItem();
      for (var i = 0; i < 5; i++) {
        await expectLater(
          manager.changeMasterPassword('wrong', _newPassword),
          throwsA(isKind(VaultErrorKind.oldPasswordWrong)),
        );
      }
      await expectLater(
        manager.changeMasterPassword(_oldPassword, _newPassword),
        throwsA(isA<UnlockThrottledException>()),
      );
      await expectLater(
        manager.verifyMasterPassword(_oldPassword),
        throwsA(isA<UnlockThrottledException>()),
      );

      // 等够了再改，次数清零
      await throttleFile().delete();
      await manager.changeMasterPassword(_oldPassword, _newPassword);
      expect(await manager.unlockWaitRemaining(), isNull);
      expect(await readItem(manager), _plainJson);
      await manager.lock();
    }, timeout: _slow);

    test('锁着时核对一律不过', () async {
      final manager = await newVaultWithItem();
      await manager.lock();
      expect(await manager.verifyMasterPassword(_oldPassword), isFalse);
    }, timeout: _slow);

    test('锁定、解锁时通知；改主密码先通知停下，等停好了才开始', () async {
      final manager = await newVaultWithItem();
      final seen = <(VaultStatus, bool)>[];
      void listen() => seen.add((manager.status, manager.changingKey));
      manager.changes.addListener(listen);
      await manager.lock();
      expect(seen, [(VaultStatus.locked, false)]);
      seen.clear();
      await manager.unlockWithPassword(_oldPassword);
      expect(seen, [(VaultStatus.unlocked, false)]);
      seen.clear();

      final oldKey = Uint8List.fromList(manager.fieldKey!);
      Uint8List? keyWhenAsked;
      manager.beforeKeyChange = () async {
        expect(manager.changingKey, isTrue);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        keyWhenAsked = Uint8List.fromList(manager.fieldKey!);
      };
      await manager.changeMasterPassword(_oldPassword, _newPassword);
      expect(keyWhenAsked, oldKey);
      expect(manager.fieldKey, isNot(oldKey));
      expect(seen.first, (VaultStatus.unlocked, true));
      expect(seen.last, (VaultStatus.unlocked, false));

      // 改失败也要通知可以继续了
      seen.clear();
      await expectLater(
        manager.changeMasterPassword('wrong', 'x-password'),
        throwsA(anything),
      );
      expect(manager.changingKey, isFalse);
      expect(seen.last, (VaultStatus.unlocked, false));
      manager.changes.removeListener(listen);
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

    test('锁定时还在进行的写入不会用清零的 key 落库', () async {
      final manager = await newVaultWithItem();
      final repo = VaultRepository(
        db: manager.database!,
        fieldKey: manager.fieldKey!,
      );
      VaultItemModel model(int i) => VaultItemModel(
            id: 'w$i',
            type: VaultItemType.login,
            title: 'w$i',
            isFavorite: false,
            createdAt: 1,
            updatedAt: 1,
            useCount: 0,
          );

      // 模拟导入到一半时被锁定：一直写到数据库关闭为止
      final locking = manager.lock();
      var written = 0;
      var failed = false;
      while (!failed && written < 2000) {
        try {
          await repo.create(model(written), '{"n":$written}');
          written++;
        } catch (_) {
          failed = true;
        }
      }
      await locking;
      expect(failed, isTrue);

      expect(await manager.unlockWithPassword(_oldPassword), isTrue);
      final rows = await manager.database!.getAllVaultItems();
      expect(rows.length, written + 1);
      for (final row in rows) {
        // 用全零 key 加密的行在这里会解密失败
        await FieldEncryptor.decrypt(row.encryptedData, manager.fieldKey!);
      }

      await manager.lock();
    }, timeout: _slow);

    test('等备份超时后，不取消重新解锁后排队的备份', () async {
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

    test('等备份期间解锁又锁定，先前那次锁定超时后不取消新会话排队的备份', () async {
      final manager = await newVaultWithItem();
      await manager.saveMasterKeyForBiometrics();

      final db = AppDatabase(NativeDatabase.memory());
      final key = Uint8List.fromList(List<int>.filled(32, 7));
      final categories = CategoryRepository(db: db);
      final stuck = _StuckRepository(db: db, fieldKey: key);
      final next = _SignalRepository(db: db, fieldKey: key);

      unawaited(AutoBackupService.backupNow(stuck, categories, key));
      await Future<void>.delayed(const Duration(milliseconds: 200));

      final firstLock = manager.lock();
      expect(await manager.unlockWithBiometrics(reason: 'test'), isTrue);
      AutoBackupService.scheduleBackup(next, categories, key);
      // 错开两次锁定的超时：第一次超时时，第二次锁定还在等
      await Future<void>.delayed(const Duration(seconds: 2));
      final secondLock = manager.lock();

      await firstLock;
      stuck.release.complete();
      await next.called.future.timeout(const Duration(seconds: 5));

      await secondLock;
      await AutoBackupService.waitForIdle();
      await db.close();
    }, timeout: _slow);
  });

  group('修改主密码', () {
    test('提交后写 salt 失败，不重新解锁也能认出当前密码', () async {
      final store = _FailingSaltStore();
      SharedPreferencesStorePlatform.instance = store;
      SharedPreferences.resetStatic();
      final manager = await newVaultWithItem();

      SessionManager.debugChangePasswordFaultHook = (current) async {
        if (current == 'committed') store.failSalt = true;
      };
      await manager.changeMasterPassword(_oldPassword, _newPassword);
      SessionManager.debugChangePasswordFaultHook = null;
      store.failSalt = false;

      // 不锁定，紧接着再改一次：缓存里的 salt 和验证块必须配套
      await manager.changeMasterPassword(_newPassword, 'third-password');

      await manager.lock();
      expect(await manager.unlockWithPassword('third-password'), isTrue);
      expect(await readItem(manager), _plainJson);

      await manager.lock();
    }, timeout: _slow);

    test('途中被自动锁定：记下要重新备份，下次解锁后补做', () async {
      final manager = await newVaultWithItem();
      expect(await AutoBackupService.hasUnbackedChanges(), isFalse);
      SessionManager.debugChangePasswordFaultHook = (current) async {
        if (current == 'rekey') await manager.lock();
      };

      await manager.changeMasterPassword(_oldPassword, _newPassword);

      expect(manager.status, VaultStatus.locked);
      expect(await AutoBackupService.hasUnbackedChanges(), isTrue);
    }, timeout: _slow);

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

    test('冲突副本和合并前的快照改完还能读，而且不算同步改动', () async {
      final manager = await newVaultWithItem();
      final db = manager.database!;
      final key = manager.fieldKey!;
      await db.into(db.syncConflicts).insert(SyncConflictsCompanion.insert(
            id: 'c1',
            itemId: _itemId,
            encryptedData: await FieldEncryptor.encrypt('conflict', key),
            updatedAt: 1,
          ));
      await db.into(db.syncSnapshots).insert(SyncSnapshotsCompanion.insert(
            createdAt: 1,
            peerId: 'p1',
            encryptedData: await FieldEncryptor.encrypt('snapshot', key),
          ));
      await db.customStatement('UPDATE sync_records SET dirty = 0');

      await manager.changeMasterPassword(_oldPassword, _newPassword);
      await manager.lock();
      expect(await manager.unlockWithPassword(_newPassword), isTrue);

      final after = manager.database!;
      final conflict = await after.select(after.syncConflicts).getSingle();
      final snapshot = await after.select(after.syncSnapshots).getSingle();
      Future<String> read(String data) =>
          FieldEncryptor.decrypt(data, manager.fieldKey!);
      expect(await read(conflict.encryptedData), 'conflict');
      expect(await read(snapshot.encryptedData), 'snapshot');
      final records = await after.select(after.syncRecords).get();
      expect(records.map((r) => r.dirty), everyElement(0));

      await manager.lock();
    }, timeout: _slow);

    test('生成器历史跟着换成新 key 加密，改完还能读', () async {
      final manager = await newVaultWithItem();
      await manager.database!.setSetting(
        generatorHistorySettingKey,
        await FieldEncryptor.encrypt('["generated-1"]', manager.fieldKey!),
      );

      await manager.changeMasterPassword(_oldPassword, _newPassword);
      await manager.lock();
      expect(await manager.unlockWithPassword(_newPassword), isTrue);

      final raw =
          await manager.database!.getSetting(generatorHistorySettingKey);
      expect(
        await FieldEncryptor.decrypt(raw!, manager.fieldKey!),
        '["generated-1"]',
      );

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

    for (final stage in ['rows', 'rekey']) {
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

    // 提交点是恢复记录原子替换。'rekey' 在它之前，'committed' 在它之后。
    for (final (stage, good, bad) in [
      ('rows', _oldPassword, _newPassword),
      ('rekey', _oldPassword, _newPassword),
      ('committed', _newPassword, _oldPassword),
      ('prefs', _newPassword, _oldPassword),
    ]) {
      test('进程在 $stage 阶段被杀后，重启只能用 $good 解锁', () async {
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
        expect(await restarted.unlockWithPassword(bad), isFalse);
        expect(await restarted.unlockWithPassword(good), isTrue);
        expect(await readItem(restarted), _plainJson);

        await restarted.lock();
      }, timeout: _slow);
    }

    test('升级前留下的旧版恢复日志（在 SharedPreferences 里）也能恢复到旧密码', () async {
      final manager = await newVaultWithItem();
      final zombieDatabase = manager.database!;
      final prefs = await SharedPreferences.getInstance();
      final oldSalt = prefs.getString('vault_salt')!;
      final oldVerify = prefs.getString('vault_verify')!;

      // 停在 rekey 之后：数据已用新密钥重写，快照还在，和旧版本被杀时的现场一样
      final reached = Completer<void>();
      SessionManager.debugChangePasswordFaultHook = (current) async {
        if (current == 'rekey') {
          reached.complete();
          await Completer<void>().future;
        }
      };
      unawaited(manager.changeMasterPassword(_oldPassword, _newPassword));
      await reached.future;
      SessionManager.debugChangePasswordFaultHook = null;
      await zombieDatabase.close();

      // 旧版本没有恢复记录文件，日志在 SharedPreferences 里，而且提交前就写了新 salt
      await File(p.join(dir.path, 'vault.db.change')).delete();
      await prefs.setString(
        'vault_change_journal',
        jsonEncode({'salt': oldSalt, 'verify': oldVerify}),
      );
      await prefs.setString('vault_salt', 'bmV3LXNhbHQtbmV3LXNhbHQ=');
      await prefs.setString('vault_verify', 'not-the-old-verify');

      final restarted = SessionManager();
      await restarted.initialize();

      expect(await snapshotFile().exists(), isFalse);
      expect(prefs.getString('vault_change_journal'), isNull);
      expect(await restarted.unlockWithPassword(_newPassword), isFalse);
      expect(await restarted.unlockWithPassword(_oldPassword), isTrue);
      expect(await readItem(restarted), _plainJson);

      await restarted.lock();
    }, timeout: _slow);

    test('恢复快照后、更新记录前再次崩溃，重启后还能接着恢复', () async {
      final manager = await newVaultWithItem();
      final zombieDatabase = manager.database!;
      final reached = Completer<void>();
      SessionManager.debugChangePasswordFaultHook = (current) async {
        if (current == 'rows') {
          reached.complete();
          await Completer<void>().future;
        }
      };
      unawaited(manager.changeMasterPassword(_oldPassword, _newPassword));
      await reached.future;
      SessionManager.debugChangePasswordFaultHook = null;
      await zombieDatabase.close();
      await restoreEncryptedDatabaseSnapshot();

      final restarted = SessionManager();
      await restarted.initialize();

      expect(await restarted.unlockWithPassword(_newPassword), isFalse);
      expect(await restarted.unlockWithPassword(_oldPassword), isTrue);
      expect(await readItem(restarted), _plainJson);

      await restarted.lock();
    }, timeout: _slow);

    test('提交后写 SharedPreferences 失败不算修改失败，下次解锁补上', () async {
      final manager = await newVaultWithItem();
      SessionManager.debugChangePasswordFaultHook = (current) async {
        if (current == 'committed') throw StateError('injected failure');
      };

      await manager.changeMasterPassword(_oldPassword, _newPassword);
      SessionManager.debugChangePasswordFaultHook = null;

      expect(manager.status, VaultStatus.unlocked);
      expect(await readItem(manager), _plainJson);
      expect(await snapshotFile().exists(), isFalse);

      await manager.lock();
      expect(await manager.unlockWithPassword(_oldPassword), isFalse);
      expect(await manager.unlockWithPassword(_newPassword), isTrue);
      expect(await readItem(manager), _plainJson);

      await manager.lock();
    }, timeout: _slow);

    test('连续改两次，都能生效', () async {
      const third = 'third-password';
      final manager = await newVaultWithItem();

      await manager.changeMasterPassword(_oldPassword, _newPassword);
      await manager.changeMasterPassword(_newPassword, third);
      await manager.lock();

      final restarted = SessionManager();
      await restarted.initialize();
      expect(await restarted.unlockWithPassword(_newPassword), isFalse);
      expect(await restarted.unlockWithPassword(third), isTrue);
      expect(await readItem(restarted), _plainJson);

      await restarted.lock();
    }, timeout: _slow);

    // UserDefaults 不保证写入在 Future 完成前落盘，系统崩溃后磁盘上可能只留下其中一部分。
    // 这里把 SharedPreferences 换成各种“磁盘上的样子”再重启。
    group('系统崩溃后 SharedPreferences 只落盘了一部分', () {
      Map<String, Object> keyInfo(SharedPreferences prefs) => {
            'vault_salt': prefs.getString('vault_salt')!,
            'vault_verify': prefs.getString('vault_verify')!,
          };

      Future<SessionManager> restartWithPrefs(Map<String, Object> onDisk) async {
        SharedPreferences.setMockInitialValues(onDisk);
        final restarted = SessionManager();
        await restarted.initialize();
        return restarted;
      }

      Future<void> expectOnlyUnlocksWith(
        SessionManager manager,
        String good,
        String bad,
      ) async {
        expect(manager.status, VaultStatus.locked);
        expect(await snapshotFile().exists(), isFalse);
        expect(await manager.unlockWithPassword(bad), isFalse);
        expect(await manager.unlockWithPassword(good), isTrue);
        expect(await readItem(manager), _plainJson);
        await manager.lock();
      }

      /// 改完密码并锁定后，返回修改前和修改后的 salt、验证块。
      Future<(Map<String, Object>, Map<String, Object>)> changeAndLock() async {
        final manager = await newVaultWithItem();
        final prefs = await SharedPreferences.getInstance();
        final before = keyInfo(prefs);
        await manager.changeMasterPassword(_oldPassword, _newPassword);
        final after = keyInfo(prefs);
        await manager.lock();
        return (before, after);
      }

      /// 挂在 [stage] 永不返回，等同于在此处崩溃。
      Future<void> crashChangeAt(
        SessionManager manager,
        String stage,
        String oldPassword,
        String newPassword,
      ) async {
        final database = manager.database!;
        final reached = Completer<void>();
        SessionManager.debugChangePasswordFaultHook = (current) async {
          if (current == stage) {
            reached.complete();
            await Completer<void>().future;
          }
        };
        unawaited(manager.changeMasterPassword(oldPassword, newPassword));
        await reached.future;
        SessionManager.debugChangePasswordFaultHook = null;
        await database.close();
      }

      test('提交后什么都没落盘：用新密码', () async {
        final (before, _) = await changeAndLock();

        final restarted = await restartWithPrefs(before);

        await expectOnlyUnlocksWith(restarted, _newPassword, _oldPassword);
      }, timeout: _slow);

      test('提交后只落盘了新 salt：用新密码', () async {
        final (before, after) = await changeAndLock();

        final restarted = await restartWithPrefs({
          'vault_salt': after['vault_salt']!,
          'vault_verify': before['vault_verify']!,
        });

        await expectOnlyUnlocksWith(restarted, _newPassword, _oldPassword);
      }, timeout: _slow);

      test('提交后只落盘了新验证块：用新密码', () async {
        final (before, after) = await changeAndLock();

        final restarted = await restartWithPrefs({
          'vault_salt': before['vault_salt']!,
          'vault_verify': after['vault_verify']!,
        });

        await expectOnlyUnlocksWith(restarted, _newPassword, _oldPassword);
      }, timeout: _slow);

      test('提交后 SharedPreferences 全丢：salt 也能找回，不会被当成新用户删库', () async {
        await changeAndLock();

        final restarted = await restartWithPrefs({});

        await expectOnlyUnlocksWith(restarted, _newPassword, _oldPassword);
      }, timeout: _slow);

      for (final stage in ['rows', 'rekey']) {
        test('$stage 阶段崩溃且写入都没落盘：快照还在，回到旧密码', () async {
          final manager = await newVaultWithItem();
          final onDisk = keyInfo(await SharedPreferences.getInstance());
          await crashChangeAt(manager, stage, _oldPassword, _newPassword);

          final restarted = await restartWithPrefs(onDisk);

          await expectOnlyUnlocksWith(restarted, _oldPassword, _newPassword);
        }, timeout: _slow);
      }

      test('第二次修改崩溃，上一次修改的 prefs 也没落盘：回到上一次的新密码', () async {
        const third = 'third-password';
        final (before, _) = await changeAndLock();
        final manager = SessionManager();
        await manager.initialize();
        expect(await manager.unlockWithPassword(_newPassword), isTrue);
        await crashChangeAt(manager, 'rows', _newPassword, third);

        final restarted = await restartWithPrefs(before);
        // 恢复完再崩溃一次，这次恢复写的 prefs 同样没落盘
        final again = await restartWithPrefs(before);

        await expectOnlyUnlocksWith(restarted, _newPassword, third);
        await expectOnlyUnlocksWith(again, _newPassword, third);
      }, timeout: _slow);
    });

    test('已启用生物识别时更新为新密钥，仍能解锁', () async {
      final manager = await newVaultWithItem();
      await manager.saveMasterKeyForBiometrics();

      await manager.changeMasterPassword(_oldPassword, _newPassword);
      await manager.lock();

      expect(await manager.unlockWithBiometrics(reason: 'test'), isTrue);
      expect(await readItem(manager), _plainJson);

      await manager.lock();
    }, timeout: _slow);

    test('开启生物识别时正好自动锁定，存下的密钥仍能解锁', () async {
      final manager = await newVaultWithItem();
      var locked = false;
      mockAndroidBiometrics(
        enrollment: () async {
          if (!locked) {
            locked = true;
            await manager.lock();
          }
          return 'now';
        },
      );

      await manager.saveMasterKeyForBiometrics();

      expect(manager.status, VaultStatus.locked);
      expect(await manager.unlockWithBiometrics(reason: 'test'), isTrue);
      expect(await readItem(manager), _plainJson);

      await manager.lock();
    }, timeout: _slow);

    test('修改途中被自动锁定，已启用的生物识别也换成新密钥', () async {
      final manager = await newVaultWithItem();
      await manager.saveMasterKeyForBiometrics();
      SessionManager.debugChangePasswordFaultHook = (current) async {
        if (current == 'rekey') await manager.lock();
      };

      await manager.changeMasterPassword(_oldPassword, _newPassword);
      SessionManager.debugChangePasswordFaultHook = null;

      expect(manager.status, VaultStatus.locked);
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
      final manager = await newVaultWithItem();
      await manager.lock();
      FlutterSecureStorage.setMockInitialValues(staleKeys());

      expect(await manager.hasBiometricKey(), isTrue);
      expect(await manager.unlockWithBiometrics(reason: 'test'), isFalse);

      expect(manager.status, VaultStatus.locked);
      expect(await manager.hasBiometricKey(), isFalse);
    }, timeout: _slow);

    for (final missing in ['field', 'db']) {
      test('只剩一把密钥（缺 $missing）：不算开启，清掉剩下的', () async {
        final manager = await newVaultWithItem();
        await manager.saveMasterKeyForBiometrics();
        await manager.lock();
        const storage = FlutterSecureStorage();
        await storage.delete(key: 'vault_master_key.$missing');

        expect(await manager.hasBiometricKey(), isFalse);
        expect(await storage.readAll(), isEmpty);
        expect(manager.takeBiometricsChanged(), isFalse);
      }, timeout: _slow);
    }

    test('正在保存时去看有没有开启，不会把写了一半的当残留清掉', () async {
      final manager = await newVaultWithItem();
      final storage = _SlowSecureStorage();
      FlutterSecureStoragePlatform.instance = storage;

      final saving = manager.saveMasterKeyForBiometrics();
      await storage.reached.future;
      final seen = manager.hasBiometricKey();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      storage.release.complete();
      await saving;

      expect(await seen, isTrue);
      expect(await manager.hasBiometricKey(), isTrue);
      await manager.lock();
    }, timeout: _slow);

    test('重装后（未初始化）启动时清除 Keychain 残留', () async {
      FlutterSecureStorage.setMockInitialValues(staleKeys());
      final manager = SessionManager();

      await manager.initialize();

      expect(manager.status, VaultStatus.uninitialized);
      expect(await manager.hasBiometricKey(), isFalse);
    });

    test('Linux 上不碰钥匙环，否则锁着时系统会弹窗要密码', () async {
      FlutterSecureStorage.setMockInitialValues(staleKeys());
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final manager = SessionManager();

      await manager.initialize();

      expect(await manager.hasBiometricKey(), isFalse);
      expect(
        await const FlutterSecureStorage().readAll(),
        staleKeys(),
      );
    });

    test('启动时的恢复没成功：生物识别解锁前也要恢复，不能打开半写状态的数据库', () async {
      final manager = await newVaultWithItem();
      await manager.saveMasterKeyForBiometrics();
      final database = manager.database!;
      final reached = Completer<void>();
      SessionManager.debugChangePasswordFaultHook = (current) async {
        if (current == 'rows') {
          reached.complete();
          await Completer<void>().future;
        }
      };
      unawaited(manager.changeMasterPassword(_oldPassword, _newPassword));
      await reached.future;
      SessionManager.debugChangePasswordFaultHook = null;
      await database.close();

      // 不调 initialize，相当于启动时那次恢复失败了
      final restarted = SessionManager();
      expect(await restarted.unlockWithBiometrics(reason: 'test'), isTrue);

      expect(await readItem(restarted), _plainJson);
      expect(await snapshotFile().exists(), isFalse);

      await restarted.lock();
    }, timeout: _slow);
  });

  group('录入的指纹、面容变了', () {
    const enrollmentKey = 'vault_master_key.enrollment';
    const storage = FlutterSecureStorage();
    String? enrollment;

    setUp(() {
      enrollment = 'mine';
      mockAndroidBiometrics(enrollment: () => enrollment);
    });

    test('没变时照常解锁', () async {
      final manager = await newVaultWithItem();
      // iOS 自动填充扩展以前记的，重新开启时要跟着重新记
      final autofill = File(p.join(dir.path, 'vault.db.biometry'));
      await autofill.writeAsString('old');
      await manager.saveMasterKeyForBiometrics();
      expect(await autofill.exists(), isFalse);
      await manager.lock();

      expect(await storage.read(key: enrollmentKey), 'mine');
      expect(await manager.hasBiometricKey(), isTrue);
      expect(await manager.unlockWithBiometrics(reason: 'test'), isTrue);
      await manager.lock();
    }, timeout: _slow);

    test('变了：删掉保存的密钥，只报一次，用主密码解锁后能重新开启', () async {
      final manager = await newVaultWithItem();
      await manager.saveMasterKeyForBiometrics();
      await manager.lock();

      enrollment = 'mine and theirs';
      expect(await manager.hasBiometricKey(), isFalse);
      expect(await storage.readAll(), isEmpty);
      expect(manager.takeBiometricsChanged(), isTrue);
      expect(manager.takeBiometricsChanged(), isFalse);
      expect(await manager.unlockWithBiometrics(reason: 'test'), isFalse);

      expect(await manager.unlockWithPassword(_oldPassword), isTrue);
      await manager.saveMasterKeyForBiometrics();
      await manager.lock();
      expect(await manager.unlockWithBiometrics(reason: 'test'), isTrue);
      await manager.lock();
    }, timeout: _slow);

    test('锁屏开着时去新录了一个：识别通过也不解锁', () async {
      final manager = await newVaultWithItem();
      await manager.saveMasterKeyForBiometrics();
      await manager.lock();
      expect(await manager.hasBiometricKey(), isTrue);

      enrollment = 'mine and theirs';
      await expectLater(
        manager.unlockWithBiometrics(reason: 'test'),
        throwsA(isKind(VaultErrorKind.biometricsChanged)),
      );
      expect(manager.status, VaultStatus.locked);
      expect(await storage.readAll(), isEmpty);
    }, timeout: _slow);

    test('旧版本开启的没有记录：第一次记下现在的，不关掉，之后变了才关', () async {
      final manager = await newVaultWithItem();
      await manager.saveMasterKeyForBiometrics();
      await manager.lock();
      await storage.delete(key: enrollmentKey);

      expect(await manager.unlockWithBiometrics(reason: 'test'), isTrue);
      expect(await storage.read(key: enrollmentKey), 'mine');
      await manager.lock();

      enrollment = 'mine and theirs';
      expect(await manager.hasBiometricKey(), isFalse);
    }, timeout: _slow);

    test('取不到录入状态时这一次用主密码，不删，也不改记录', () async {
      final manager = await newVaultWithItem();
      await manager.saveMasterKeyForBiometrics();
      await manager.lock();

      enrollment = null;
      expect(await manager.unlockWithBiometrics(reason: 'test'), isFalse);
      expect(manager.status, VaultStatus.locked);
      expect(await storage.read(key: enrollmentKey), 'mine');

      mockAndroidBiometrics(
        enrollment: () => throw PlatformException(code: 'failed'),
      );
      expect(await manager.hasBiometricKey(), isTrue);

      enrollment = 'mine';
      mockAndroidBiometrics(enrollment: () => enrollment);
      expect(await manager.unlockWithBiometrics(reason: 'test'), isTrue);
      await manager.lock();
    }, timeout: _slow);

    test('以前用低等级的人脸开启的：自动关掉，回到主密码', () async {
      final manager = await newVaultWithItem();
      enrollment = null;
      await manager.saveMasterKeyForBiometrics();
      await manager.lock();

      mockAndroidBiometrics(level: 'WEAK_ONLY', enrollment: () => null);
      expect(await manager.unlockWithBiometrics(reason: 'test'), isFalse);
      expect(await storage.readAll(), isEmpty);
      expect(manager.takeBiometricsChanged(), isFalse);
      expect(await manager.unlockWithPassword(_oldPassword), isTrue);
      await manager.lock();
    }, timeout: _slow);

    test('修改主密码后仍按开启时的录入判断', () async {
      final manager = await newVaultWithItem();
      await manager.saveMasterKeyForBiometrics();

      enrollment = 'mine and theirs';
      await manager.changeMasterPassword(_oldPassword, _newPassword);
      await manager.lock();

      expect(await manager.hasBiometricKey(), isFalse);
      expect(await storage.readAll(), isEmpty);
    }, timeout: _slow);
  });

  group('连续输错主密码', () {
    test('前 5 次不限制，之后要等；等待期间连正确密码也不派生密钥', () async {
      final manager = await newVaultWithItem();
      await manager.lock();

      for (var i = 0; i < 5; i++) {
        expect(await manager.unlockWithPassword('wrong-$i'), isFalse);
      }
      final wait = await manager.unlockWaitRemaining();
      expect(wait, isNotNull);
      expect(wait!.inSeconds, inInclusiveRange(25, 30));

      await expectLater(
        manager.unlockWithPassword(_oldPassword),
        throwsA(isA<UnlockThrottledException>()),
      );
      expect(manager.status, VaultStatus.locked);

      // 次数和截止时间记在密码库目录下的文件里，不再写 SharedPreferences
      final saved = await readJson(throttleFile());
      expect(saved['failures'], 5);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('vault_unlock_failures'), isFalse);
      expect(prefs.containsKey('vault_unlock_blocked_until'), isFalse);

      // 等待时间到了（这里直接把时间改到过去）
      await throttleFile()
          .writeAsString(jsonEncode({...saved, 'blockedUntil': 0}));
      expect(await manager.unlockWithPassword(_oldPassword), isTrue);
      expect(await throttleFile().exists(), isFalse);

      // 成功后清零：再输错一次不用等
      await manager.lock();
      expect(await manager.unlockWithPassword('wrong'), isFalse);
      expect(await manager.unlockWaitRemaining(), isNull);
      await manager.unlockWithPassword(_oldPassword);
      await manager.lock();
    }, timeout: _slow);

    test('等待时间逐级加长，系统时间调回去也最多等 15 分钟', () async {
      final manager = await newVaultWithItem();
      await manager.lock();
      await writeUnlockThrottle(const UnlockThrottleState(failures: 6));

      expect(await manager.unlockWithPassword('wrong'), isFalse);
      final wait = await manager.unlockWaitRemaining();
      expect(wait!.inSeconds, inInclusiveRange(4 * 60 + 55, 5 * 60));

      await writeUnlockThrottle(
        UnlockThrottleState(
          failures: 7,
          blockedUntilMs: DateTime.now()
              .add(const Duration(days: 365))
              .millisecondsSinceEpoch,
        ),
      );
      expect(await manager.unlockWaitRemaining(), const Duration(minutes: 15));
      // 截止时间也跟着改了：真等完这 15 分钟就能解锁，不用等到一年后
      final saved = await readJson(throttleFile());
      expect(saved['failures'], 7);
      final fromNow =
          (saved['blockedUntil'] as int) - DateTime.now().millisecondsSinceEpoch;
      expect(fromNow, inInclusiveRange(14 * 60 * 1000, 15 * 60 * 1000));
    }, timeout: _slow);

    test('升级前记在 SharedPreferences 里的次数和等待时间搬到文件后接着算', () async {
      final manager = await newVaultWithItem();
      await manager.lock();
      final until =
          DateTime.now().add(const Duration(minutes: 4)).millisecondsSinceEpoch;
      SharedPreferences.setMockInitialValues({
        'vault_salt': (await SharedPreferences.getInstance())
            .getString('vault_salt')!,
        'vault_verify': (await SharedPreferences.getInstance())
            .getString('vault_verify')!,
        'vault_unlock_failures': 6,
        'vault_unlock_blocked_until': until,
      });

      await expectLater(
        manager.unlockWithPassword(_oldPassword),
        throwsA(isA<UnlockThrottledException>()),
      );

      expect(await readJson(throttleFile()), {
        'failures': 6,
        'blockedUntil': until,
      });
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('vault_unlock_failures'), isFalse);
      expect(prefs.containsKey('vault_unlock_blocked_until'), isFalse);
    }, timeout: _slow);

    test('自动填充扩展记下的失败次数主 App 也要认，刷脸成功后清零', () async {
      final manager = await newVaultWithItem();
      await manager.saveMasterKeyForBiometrics();
      await manager.lock();
      // 扩展按同样的格式直接写文件
      await throttleFile().writeAsString(
        jsonEncode({
          'failures': 5,
          'blockedUntil': DateTime.now()
              .add(const Duration(seconds: 30))
              .millisecondsSinceEpoch,
        }),
      );

      await expectLater(
        manager.unlockWithPassword(_oldPassword),
        throwsA(isA<UnlockThrottledException>()),
      );

      expect(await manager.unlockWithBiometrics(reason: 'test'), isTrue);
      expect(await throttleFile().exists(), isFalse);
      await manager.lock();
    }, timeout: _slow);
  });

  group('旧版明文库和生物识别', () {
    test('数据库还是明文时不用生物识别迁移，刷脸前就要求主密码', () async {
      var prompted = false;
      mockAndroidBiometrics(authenticate: () => prompted = true);
      // 测试环境没有 SQLCipher，建出来的库就是明文的
      final manager = await newVaultWithItem();
      await manager.saveMasterKeyForBiometrics();
      await manager.lock();
      debugAllowPlainSqlite = false;

      expect(await manager.needsPasswordUnlock(), isTrue);
      await expectLater(
        manager.unlockWithBiometrics(reason: 'test'),
        throwsA(
          isA<VaultOperationException>().having(
            (e) => e.kind,
            'kind',
            VaultErrorKind.biometricNeedsPassword,
          ),
        ),
      );

      expect(prompted, isFalse);
      expect(manager.status, VaultStatus.locked);
      // 密钥不能删：迁移完还要用
      expect(await manager.hasBiometricKey(), isTrue);
      final header = await File(p.join(dir.path, 'vault.db'))
          .openRead(0, 15)
          .expand((b) => b)
          .toList();
      expect(String.fromCharCodes(header), 'SQLite format 3');
    }, timeout: _slow);

    test('保存的数据库密钥打不开数据库时不解锁，并清除生物识别密钥', () async {
      final manager = await newVaultWithItem();
      await manager.saveMasterKeyForBiometrics();
      await manager.lock();
      // 用错的密钥打开 SQLCipher 库，报的就是“不是数据库文件”
      await File(p.join(dir.path, 'vault.db'))
          .writeAsBytes(List<int>.filled(4096, 0x5a));

      expect(await manager.unlockWithBiometrics(reason: 'test'), isFalse);

      expect(manager.status, VaultStatus.locked);
      expect(await manager.hasBiometricKey(), isFalse);
    }, timeout: _slow);
  });

  group('Mac 上把数据文件夹改了名', () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.macOS);
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('重新打开是首次设置，能建新库；改回原名后旧库用旧密码照常打开', () async {
      final old = await newVaultWithItem();
      await old.lock();
      final aside = Directory('${dir.path}-old');
      addTearDown(() async {
        if (await aside.exists()) await aside.delete(recursive: true);
      });
      await dir.rename(aside.path);
      await dir.create();

      final fresh = SessionManager();
      await fresh.initialize();
      expect(fresh.status, VaultStatus.uninitialized);
      expect(await recordFile().exists(), isFalse);
      await fresh.setupMasterPassword(_newPassword);
      await fresh.lock();
      expect(await fresh.unlockWithPassword(_newPassword), isTrue);
      await fresh.lock();

      await dir.delete(recursive: true);
      await aside.rename(dir.path);
      final back = SessionManager();
      await back.initialize();
      expect(await back.unlockWithPassword(_oldPassword), isTrue);
      expect(await readItem(back), _plainJson);
      await back.lock();
    }, timeout: _slow);

    test('只丢了数据库、密钥记录还在：不算改名，仍是锁定', () async {
      final manager = await newVaultWithItem();
      await manager.lock();
      await File(p.join(dir.path, 'vault.db')).delete();

      final restarted = SessionManager();
      await restarted.initialize();
      expect(restarted.status, VaultStatus.locked);
    }, timeout: _slow);
  });

  group('设置主密码', () {
    test('旧版本建的库验证块没落盘：不当成未初始化删库，用主密码解锁后补回验证块和密钥记录',
        () async {
      final manager = await newVaultWithItem();
      await manager.saveMasterKeyForBiometrics();
      final salt =
          (await SharedPreferences.getInstance()).getString('vault_salt')!;
      await manager.lock();

      // 旧版本建库时不写密钥记录
      await recordFile().delete();
      SharedPreferences.setMockInitialValues({'vault_salt': salt});
      final restarted = SessionManager();
      await restarted.initialize();

      expect(restarted.status, VaultStatus.locked);
      await expectLater(
        restarted.setupMasterPassword(_newPassword),
        throwsA(isA<VaultOperationException>()),
      );
      // 没有验证块无法核对保存的密钥，先不放行，但也不删
      expect(await restarted.unlockWithBiometrics(reason: 'test'), isFalse);
      expect(await restarted.hasBiometricKey(), isTrue);
      // 缺验证块时没法补写密钥记录
      expect(await recordFile().exists(), isFalse);

      expect(await restarted.unlockWithPassword(_oldPassword), isTrue);
      expect(await readItem(restarted), _plainJson);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('vault_verify'), isTrue);
      expect(await readJson(recordFile()), {
        'pending': false,
        'salt': salt,
        'verify': prefs.getString('vault_verify'),
      });
      await restarted.lock();

      // 验证块补回后走正常校验，生物识别也恢复可用
      expect(await restarted.unlockWithPassword(_newPassword), isFalse);
      expect(await restarted.unlockWithBiometrics(reason: 'test'), isTrue);
      expect(await readItem(restarted), _plainJson);
      await restarted.lock();
    }, timeout: _slow);

    test('缺验证块又没有 SQLCipher 时不放行：明文库用什么密码都能打开', () async {
      final manager = await newVaultWithItem();
      final salt =
          (await SharedPreferences.getInstance()).getString('vault_salt')!;
      await manager.lock();

      await recordFile().delete();
      SharedPreferences.setMockInitialValues({'vault_salt': salt});
      debugAllowPlainSqlite = false;
      final restarted = SessionManager();
      await restarted.initialize();

      expect(restarted.status, VaultStatus.locked);
      expect(await restarted.unlockWithPassword(_oldPassword), isFalse);
      expect(restarted.status, VaultStatus.locked);
      expect(
        (await SharedPreferences.getInstance()).containsKey('vault_verify'),
        isFalse,
      );
    }, timeout: _slow);

    test('打开后别的窗口先建好了库：不删它，转到锁定状态，用那个库的主密码解锁', () async {
      final second = SessionManager();
      await second.initialize();
      expect(second.status, VaultStatus.uninitialized);
      final other = await newVaultWithItem();
      await other.lock();
      // 这个进程里的设置还是启动时读到的
      SharedPreferences.setMockInitialValues({});

      await expectLater(
        second.setupMasterPassword(_newPassword),
        throwsA(isKind(VaultErrorKind.vaultAlreadyExists)),
      );
      expect(second.status, VaultStatus.locked);
      expect(await second.unlockWithPassword(_newPassword), isFalse);
      expect(await second.unlockWithPassword(_oldPassword), isTrue);
      expect(await readItem(second), _plainJson);
      await second.lock();
    }, timeout: _slow);

    test('有数据库却没有能用的 salt：能新建，原来的文件改名留着，不覆盖以前留的', () async {
      final db = File(p.join(dir.path, 'vault.db'));
      for (final (i, suffix) in ['.broken', '.broken2'].indexed) {
        await db.writeAsString('old vault $i');
        await recordFile().writeAsString('{"salt":');
        SharedPreferences.setMockInitialValues({});
        final manager = SessionManager();
        await manager.initialize();
        expect(manager.status, VaultStatus.uninitialized);

        await manager.setupMasterPassword(_oldPassword);
        await manager.lock();
        expect(await manager.unlockWithPassword(_oldPassword), isTrue);
        await manager.lock();

        expect(await File('${db.path}$suffix').readAsString(), 'old vault $i');
        expect(await File('${recordFile().path}$suffix').readAsString(),
            '{"salt":');
      }
    }, timeout: _slow);

    test('只写入了 salt、也没有数据库文件时不算已初始化，可以重新设置', () async {
      SharedPreferences.setMockInitialValues({'vault_salt': 'AAAAAAAAAAAAAAAAAAAAAA=='});
      final manager = SessionManager();
      await manager.initialize();
      expect(manager.status, VaultStatus.uninitialized);

      await manager.setupMasterPassword(_oldPassword);
      await manager.lock();

      expect(await manager.unlockWithPassword(_oldPassword), isTrue);

      await manager.lock();
    }, timeout: _slow);

    test('新建密码库时残留的密钥记录换成新库的，它对应的是已删除的旧库', () async {
      final record = recordFile();
      await record.writeAsString('not json');
      final manager = SessionManager();
      await manager.initialize();
      expect(manager.status, VaultStatus.uninitialized);

      await manager.setupMasterPassword(_oldPassword);
      await manager.lock();

      final prefs = await SharedPreferences.getInstance();
      expect(await readJson(record), {
        'pending': false,
        'salt': prefs.getString('vault_salt'),
        'verify': prefs.getString('vault_verify'),
      });
      expect(await manager.unlockWithPassword(_oldPassword), isTrue);

      await manager.lock();
    }, timeout: _slow);
  });

  group('密钥记录（自动填充扩展从这里读 salt 和验证块）', () {
    Future<Map<String, Object>> prefsSnapshot() async {
      final prefs = await SharedPreferences.getInstance();
      return {
        'vault_salt': prefs.getString('vault_salt')!,
        'vault_verify': prefs.getString('vault_verify')!,
      };
    }

    test('全新安装：建库时就写，内容和 SharedPreferences 一致，不留临时文件', () async {
      final manager = await newVaultWithItem();
      final saved = await prefsSnapshot();

      expect(await readJson(recordFile()), {
        'pending': false,
        'salt': saved['vault_salt'],
        'verify': saved['vault_verify'],
      });
      expect(await File('${recordFile().path}.tmp').exists(), isFalse);

      await manager.lock();
    }, timeout: _slow);

    test('建库后 SharedPreferences 一点都没落盘：靠密钥记录找回，不当成新用户', () async {
      final manager = await newVaultWithItem();
      final saved = await prefsSnapshot();
      await manager.lock();

      SharedPreferences.setMockInitialValues({});
      final restarted = SessionManager();
      await restarted.initialize();

      expect(restarted.status, VaultStatus.locked);
      expect(await prefsSnapshot(), saved);
      expect(await restarted.unlockWithPassword(_oldPassword), isTrue);
      expect(await readItem(restarted), _plainJson);
      await restarted.lock();
    }, timeout: _slow);

    test('旧版本建的库没有密钥记录：启动时用 SharedPreferences 补写，数据和密码不变', () async {
      final manager = await newVaultWithItem();
      final saved = await prefsSnapshot();
      await manager.lock();
      await recordFile().delete();

      final restarted = SessionManager();
      await restarted.initialize();

      expect(restarted.status, VaultStatus.locked);
      expect(await readJson(recordFile()), {
        'pending': false,
        'salt': saved['vault_salt'],
        'verify': saved['vault_verify'],
      });
      expect(await prefsSnapshot(), saved);
      expect(await restarted.unlockWithPassword(_newPassword), isFalse);
      expect(await restarted.unlockWithPassword(_oldPassword), isTrue);
      expect(await readItem(restarted), _plainJson);
      await restarted.lock();
    }, timeout: _slow);

    test('补写到一半被杀（只留下写了一半的临时文件）：下次启动接着补', () async {
      final manager = await newVaultWithItem();
      final saved = await prefsSnapshot();
      await manager.lock();
      await recordFile().delete();
      final tmp = File('${recordFile().path}.tmp');
      await tmp.writeAsString('{"pending":false,"salt":"');

      final restarted = SessionManager();
      await restarted.initialize();

      expect(await readJson(recordFile()), {
        'pending': false,
        'salt': saved['vault_salt'],
        'verify': saved['vault_verify'],
      });
      expect(await tmp.exists(), isFalse);
      expect(await restarted.unlockWithPassword(_oldPassword), isTrue);
      expect(await readItem(restarted), _plainJson);
      await restarted.lock();
    }, timeout: _slow);

    test('补写失败不影响解锁，下次能写时再补上', () async {
      final manager = await newVaultWithItem();
      final saved = await prefsSnapshot();
      await manager.lock();
      await recordFile().delete();
      // 记录的位置被一个目录占着，rename 会失败
      final blocker = Directory(recordFile().path);
      await blocker.create();

      final restarted = SessionManager();
      await restarted.initialize();
      expect(restarted.status, VaultStatus.locked);
      expect(await restarted.unlockWithPassword(_oldPassword), isTrue);
      expect(await readItem(restarted), _plainJson);
      await restarted.lock();
      expect(await recordFile().exists(), isFalse);

      await blocker.delete();
      expect(await restarted.unlockWithPassword(_oldPassword), isTrue);
      expect(await readJson(recordFile()), {
        'pending': false,
        'salt': saved['vault_salt'],
        'verify': saved['vault_verify'],
      });
      await restarted.lock();
    }, timeout: _slow);

    test('已有密钥记录时不拿 SharedPreferences 覆盖它', () async {
      final manager = await newVaultWithItem();
      final saved = await prefsSnapshot();
      await manager.lock();
      final before = await recordFile().readAsString();

      // SharedPreferences 里是别的值（比如没落盘、读到了旧内容）
      SharedPreferences.setMockInitialValues({
        'vault_salt': 'c3RhbGUtc2FsdC1zdGFsZQ==',
        'vault_verify': 'stale-verify',
      });
      final restarted = SessionManager();
      await restarted.initialize();

      expect(await recordFile().readAsString(), before);
      expect(await prefsSnapshot(), saved);
      expect(await restarted.unlockWithPassword(_oldPassword), isTrue);
      await restarted.lock();
    }, timeout: _slow);

    for (final (name, broken) in [
      ('是空的', <int>[]),
      ('写了一半', utf8.encode('{"pending":false,"salt":"AA')),
      ('不是文字', [0xff, 0xfe, 0x00, 0x80]),
      ('缺字段', utf8.encode('{"pending":false}')),
    ]) {
      test('记录$name：用 SharedPreferences 里的重写一份，照常解锁', () async {
        final manager = await newVaultWithItem();
        final saved = await prefsSnapshot();
        await manager.lock();
        await recordFile().writeAsBytes(broken);

        final restarted = SessionManager();
        await restarted.initialize();
        expect(restarted.status, VaultStatus.locked);
        expect(await restarted.unlockWithPassword(_oldPassword), isTrue);
        expect(await readItem(restarted), _plainJson);
        expect(await readJson(recordFile()), {
          'pending': false,
          'salt': saved['vault_salt'],
          'verify': saved['vault_verify'],
        });
        final kept = File('${recordFile().path}.broken');
        expect(await kept.exists(), broken.isNotEmpty);
        await restarted.lock();
      }, timeout: _slow);
    }

    test('记录坏了又留着改密前的快照：分不清是哪一份密钥，什么都不动', () async {
      final manager = await newVaultWithItem();
      await manager.lock();
      await recordFile().writeAsString('{"pend');
      await snapshotFile().writeAsString('snapshot');

      final restarted = SessionManager();
      await restarted.initialize();
      await expectLater(
        restarted.unlockWithPassword(_oldPassword),
        throwsA(anything),
      );
      expect(await recordFile().readAsString(), '{"pend');
      expect(await snapshotFile().readAsString(), 'snapshot');
    }, timeout: _slow);

    test('修改主密码后记录换成新的 salt 和验证块', () async {
      final manager = await newVaultWithItem();
      final before = await prefsSnapshot();

      await manager.changeMasterPassword(_oldPassword, _newPassword);

      final after = await prefsSnapshot();
      expect(after['vault_salt'], isNot(before['vault_salt']));
      expect(await readJson(recordFile()), {
        'pending': false,
        'salt': after['vault_salt'],
        'verify': after['vault_verify'],
      });
      await manager.lock();
    }, timeout: _slow);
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
