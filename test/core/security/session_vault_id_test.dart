import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/settings/data/vault_id.dart';

const _password = 'master-password';
const _slow = Timeout(Duration(minutes: 3));

/// A3：建库后、每次解锁后确保密码库有 ID。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
  const authChannel = MethodChannel('plugins.flutter.io/local_auth');

  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('pv_vault_id_test');
    messenger.setMockMethodCallHandler(pathChannel, (_) async => dir.path);
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    debugAllowPlainSqlite = true;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  tearDown(() async {
    messenger.setMockMethodCallHandler(pathChannel, null);
    messenger.setMockMethodCallHandler(authChannel, null);
    debugAllowPlainSqlite = false;
    await dir.delete(recursive: true);
  });

  test('建库后就有 ID，解锁后不变', () async {
    final manager = SessionManager();
    await manager.initialize();
    await manager.setupMasterPassword(_password);

    final id = await manager.database!.getSetting(vaultIdSettingKey);
    expect(id, matches(vaultIdPattern));

    await manager.lock();
    expect(await manager.unlockWithPassword(_password), isTrue);
    expect(await manager.database!.getSetting(vaultIdSettingKey), id);
    await manager.lock();
  }, timeout: _slow);

  test('旧版本建的库（没有 ID）用主密码解锁时补生成', () async {
    final manager = SessionManager();
    await manager.initialize();
    await manager.setupMasterPassword(_password);
    await manager.database!.customStatement(
      'DELETE FROM app_settings WHERE key = ?',
      [vaultIdSettingKey],
    );
    await manager.lock();

    expect(await manager.unlockWithPassword(_password), isTrue);
    expect(
      await manager.database!.getSetting(vaultIdSettingKey),
      matches(vaultIdPattern),
    );
    await manager.lock();
  }, timeout: _slow);

  test('生物识别解锁也会补生成', () async {
    messenger.setMockMethodCallHandler(authChannel, (_) async => true);
    final manager = SessionManager();
    await manager.initialize();
    await manager.setupMasterPassword(_password);
    await manager.saveMasterKeyForBiometrics();
    await manager.database!.customStatement(
      'DELETE FROM app_settings WHERE key = ?',
      [vaultIdSettingKey],
    );
    await manager.lock();

    expect(await manager.unlockWithBiometrics(reason: 'unlock'), isTrue);
    expect(
      await manager.database!.getSetting(vaultIdSettingKey),
      matches(vaultIdPattern),
    );
    await manager.lock();
  }, timeout: _slow);

  test('写 ID 失败不影响解锁', () async {
    final manager = SessionManager();
    await manager.initialize();
    await manager.setupMasterPassword(_password);
    await manager.database!.customStatement(
      'DELETE FROM app_settings WHERE key = ?',
      [vaultIdSettingKey],
    );
    // 让 app_settings 写不进去
    await manager.database!.customStatement(
      "CREATE TRIGGER no_settings BEFORE INSERT ON app_settings "
      "BEGIN SELECT RAISE(ABORT, 'read only'); END",
    );
    await manager.lock();

    expect(await manager.unlockWithPassword(_password), isTrue);
    expect(manager.status, VaultStatus.unlocked);
    expect(await manager.database!.getSetting(vaultIdSettingKey), isNull);
    await manager.lock();
  }, timeout: _slow);
}
