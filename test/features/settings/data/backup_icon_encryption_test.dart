import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/crypto/field_encryptor.dart';
import 'package:password_vault/core/crypto/key_derivation.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/settings/data/backup_service.dart';
import 'package:password_vault/features/vault/data/icon_storage.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

const _pathProvider = MethodChannel('plugins.flutter.io/path_provider');
const _salt = 'MDEyMzQ1Njc4OWFiY2RlZg==';
const _password = 'correct horse battery staple';
const _iconName = 'logo.png';

/// 备份文件里除了加密的 payload 不能有别的用户内容：自定义图标也要加密。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late Directory supportDir;
  late Uint8List fieldKey;
  late AppDatabase db;
  late VaultRepository repo;
  late CategoryRepository categoryRepo;

  // IconStorage 会把目录缓存下来，整个文件共用一个
  setUpAll(() async {
    supportDir = await Directory.systemTemp.createTemp('backup_icon_test');
    messenger.setMockMethodCallHandler(
      _pathProvider,
      (_) async => supportDir.path,
    );
    fieldKey = (await KeyDerivationService.deriveKeys(
      password: _password,
      saltBase64: _salt,
    ))
        .fieldKey;
  });

  tearDownAll(() async {
    messenger.setMockMethodCallHandler(_pathProvider, null);
    await supportDir.delete(recursive: true);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({'vault_salt': _salt});
    db = AppDatabase(NativeDatabase.memory());
    repo = VaultRepository(db: db, fieldKey: fieldKey);
    categoryRepo = CategoryRepository(db: db);
  });

  tearDown(() async {
    await db.close();
    final icon = await IconStorage.getFile(_iconName);
    if (await icon.exists()) await icon.delete();
  });

  Uint8List png() =>
      Uint8List.fromList(img.encodePng(img.Image(width: 8, height: 8)));

  Future<void> createItem({required bool customIcon}) => repo.create(
        VaultItemModel(
          id: 'a',
          type: VaultItemType.login,
          title: 'GitHub',
          isFavorite: false,
          createdAt: 1,
          updatedAt: 1,
          useCount: 0,
          iconType: customIcon ? VaultIconType.custom : VaultIconType.auto,
          iconValue: customIcon ? _iconName : null,
        ),
        '{"username":"octocat","password":"secret"}',
        preserveMetadata: true,
      );

  Future<Map<String, dynamic>> payloadOf(Uint8List backup) async {
    final entry = ZipDecoder().decodeBytes(backup).findFile('data.json')!;
    final header = jsonDecode(utf8.decode(entry.content as List<int>))
        as Map<String, dynamic>;
    return jsonDecode(
      await FieldEncryptor.decrypt(
        header['encryptedPayload'] as String,
        fieldKey,
      ),
    ) as Map<String, dynamic>;
  }

  Future<VaultItem> restoreInto(Uint8List backup) async {
    final restoreDb = AppDatabase(NativeDatabase.memory());
    addTearDown(restoreDb.close);
    final result = await BackupService.import(
      backup,
      _password,
      VaultRepository(
        db: restoreDb,
        fieldKey: Uint8List.fromList(List<int>.filled(32, 7)),
      ),
      CategoryRepository(db: restoreDb),
    );
    expect(result.errors, isEmpty);
    return (await restoreDb.getAllVaultItems()).single;
  }

  test('自定义图标在加密的 payload 里，zip 里没有明文图标文件', () async {
    await IconStorage.saveImage(png(), _iconName);
    await createItem(customIcon: true);

    final backup =
        await BackupService.generateBackupBytes(repo, categoryRepo, fieldKey);

    final names = ZipDecoder().decodeBytes(backup).files.map((f) => f.name);
    expect(names, ['data.json']);
    final icons = (await payloadOf(backup))['icons'] as Map<String, dynamic>;
    expect(icons.keys, [_iconName]);
    expect(
      base64Decode(icons[_iconName] as String),
      await (await IconStorage.getFile(_iconName)).readAsBytes(),
    );
  });

  test('恢复时从加密的 payload 里还原图标', () async {
    await IconStorage.saveImage(png(), _iconName);
    await createItem(customIcon: true);
    final backup =
        await BackupService.generateBackupBytes(repo, categoryRepo, fieldKey);
    final icon = await IconStorage.getFile(_iconName);
    await icon.delete();

    final restored = await restoreInto(backup);

    expect(restored.iconType, VaultIconType.custom.dbValue);
    expect(restored.iconValue, _iconName);
    expect(await icon.exists(), isTrue);
  });

  test('旧备份的图标在 zip 的 icons/ 下，照样能恢复', () async {
    await createItem(customIcon: true);
    final payload = await payloadOf(
      await BackupService.generateBackupBytes(repo, categoryRepo, fieldKey),
    );
    expect(payload.containsKey('icons'), isFalse, reason: '图标文件不存在时不写');
    final dataJson = utf8.encode(jsonEncode({
      'version': 3,
      'createdAt': 1,
      'pbkdf2SaltBase64': _salt,
      'encryptedPayload':
          await FieldEncryptor.encrypt(jsonEncode(payload), fieldKey),
    }));
    final iconBytes = png();
    final legacy = Uint8List.fromList(ZipEncoder().encode(
      Archive()
        ..addFile(ArchiveFile('data.json', dataJson.length, dataJson))
        ..addFile(
          ArchiveFile('icons/$_iconName', iconBytes.length, iconBytes),
        ),
    ));

    final restored = await restoreInto(legacy);

    expect(restored.iconType, VaultIconType.custom.dbValue);
    expect(await (await IconStorage.getFile(_iconName)).exists(), isTrue);
  });

  test('没有自定义图标时 payload 不带 icons 字段，指纹和以前一样', () async {
    await createItem(customIcon: false);

    final backup =
        await BackupService.generateBackupBytes(repo, categoryRepo, fieldKey);

    expect((await payloadOf(backup)).keys, ['items', 'categories']);
  });

  test('备份里的图标内容坏了，条目照常导入，改用默认图标', () async {
    await IconStorage.saveImage(png(), _iconName);
    await createItem(customIcon: true);
    final payload = await payloadOf(
      await BackupService.generateBackupBytes(repo, categoryRepo, fieldKey),
    );
    payload['icons'] = {_iconName: 'not base64 !!'};
    final dataJson = utf8.encode(jsonEncode({
      'version': 3,
      'createdAt': 1,
      'pbkdf2SaltBase64': _salt,
      'encryptedPayload':
          await FieldEncryptor.encrypt(jsonEncode(payload), fieldKey),
    }));
    final broken = Uint8List.fromList(ZipEncoder().encode(
      Archive()..addFile(ArchiveFile('data.json', dataJson.length, dataJson)),
    ));

    final restored = await restoreInto(broken);

    expect(restored.iconType, VaultIconType.auto.dbValue);
    expect(restored.iconValue, isNull);
  });
}
