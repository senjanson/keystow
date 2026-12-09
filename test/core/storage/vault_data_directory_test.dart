import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:password_vault/core/storage/vault_data_directory.dart';

void main() {
  late Directory root;
  late Directory legacy;
  late String container;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('vault_dir_test');
    legacy = Directory(p.join(root.path, 'legacy'));
    await legacy.create();
    container = p.join(root.path, 'group');
  });

  tearDown(() async {
    await root.delete(recursive: true);
  });

  Directory groupSupport() =>
      Directory(p.join(container, 'Library', 'Application Support'));

  Future<void> writeFile(Directory dir, String name, String contents) async {
    final f = File(p.join(dir.path, name));
    await f.parent.create(recursive: true);
    await f.writeAsString(contents);
  }

  String? readFile(Directory dir, String name) {
    final f = File(p.join(dir.path, name));
    return f.existsSync() ? f.readAsStringSync() : null;
  }

  group('resolveVaultDataLocation', () {
    test('App Group 可用时整组数据库文件和图标都搬进容器', () async {
      for (final suffix in vaultDatabaseFileSuffixes) {
        await writeFile(legacy, 'vault.db$suffix', 'db$suffix');
      }
      await writeFile(legacy, 'custom_icons/a.png', 'icon-a');
      await writeFile(legacy, 'unrelated.txt', 'keep');

      final location = await resolveVaultDataLocation(
        legacyDir: legacy,
        appGroupContainerPath: container,
      );

      expect(location.inAppGroup, isTrue);
      expect(location.directory.path, groupSupport().path);
      for (final suffix in vaultDatabaseFileSuffixes) {
        expect(readFile(groupSupport(), 'vault.db$suffix'), 'db$suffix');
        expect(readFile(legacy, 'vault.db$suffix'), isNull);
      }
      expect(readFile(groupSupport(), 'custom_icons/a.png'), 'icon-a');
      expect(Directory(p.join(legacy.path, 'custom_icons')).existsSync(),
          isFalse);
      // 不认识的文件不动
      expect(readFile(legacy, 'unrelated.txt'), 'keep');
    });

    test('新安装没有旧数据时直接用容器', () async {
      final location = await resolveVaultDataLocation(
        legacyDir: legacy,
        appGroupContainerPath: container,
      );
      expect(location.inAppGroup, isTrue);
      expect(groupSupport().existsSync(), isTrue);
    });

    test('App Group 不可用且没搬过时继续用旧目录', () async {
      await writeFile(legacy, 'vault.db', 'db');
      final location = await resolveVaultDataLocation(
        legacyDir: legacy,
        appGroupContainerPath: null,
      );
      expect(location.inAppGroup, isFalse);
      expect(location.directory.path, legacy.path);
      expect(readFile(legacy, 'vault.db'), 'db');
    });

    test('搬过之后 App Group 失效时报错，不把空的旧目录当密码库', () async {
      await writeFile(legacy, 'vault.db', 'db');
      await resolveVaultDataLocation(
        legacyDir: legacy,
        appGroupContainerPath: container,
      );

      expect(
        () => resolveVaultDataLocation(
          legacyDir: legacy,
          appGroupContainerPath: null,
        ),
        throwsA(isA<AppGroupUnavailableException>()),
      );
    });

    test('重复执行不影响已搬好的数据', () async {
      await writeFile(legacy, 'vault.db', 'db');
      await resolveVaultDataLocation(
        legacyDir: legacy,
        appGroupContainerPath: container,
      );
      await writeFile(groupSupport(), 'vault.db', 'db-updated');

      await resolveVaultDataLocation(
        legacyDir: legacy,
        appGroupContainerPath: container,
      );
      expect(readFile(groupSupport(), 'vault.db'), 'db-updated');
    });
  });

  group('moveVaultFiles', () {
    test('上次中途中断时接着搬剩下的文件', () async {
      // 主文件已经搬过去，WAL 和图标还在旧目录
      await writeFile(groupSupport(), 'vault.db', 'db');
      await writeFile(legacy, 'vault.db-wal', 'wal');
      await writeFile(groupSupport(), 'custom_icons/a.png', 'icon-a');
      await writeFile(legacy, 'custom_icons/b.png', 'icon-b');

      await moveVaultFiles(from: legacy, to: groupSupport());

      expect(readFile(groupSupport(), 'vault.db'), 'db');
      expect(readFile(groupSupport(), 'vault.db-wal'), 'wal');
      expect(readFile(groupSupport(), 'custom_icons/a.png'), 'icon-a');
      expect(readFile(groupSupport(), 'custom_icons/b.png'), 'icon-b');
      expect(readFile(legacy, 'vault.db-wal'), isNull);
    });

    test('目标已有同名文件时两边都保留，不覆盖', () async {
      await writeFile(legacy, 'vault.db', 'old');
      await writeFile(groupSupport(), 'vault.db', 'new');
      await writeFile(legacy, 'custom_icons/a.png', 'old-icon');
      await writeFile(groupSupport(), 'custom_icons/a.png', 'new-icon');

      await moveVaultFiles(from: legacy, to: groupSupport());

      expect(readFile(groupSupport(), 'vault.db'), 'new');
      expect(readFile(legacy, 'vault.db'), 'old');
      expect(readFile(groupSupport(), 'custom_icons/a.png'), 'new-icon');
      expect(readFile(legacy, 'custom_icons/a.png'), 'old-icon');
    });
  });

  group('vaultDataLocation', () {
    tearDown(() {
      debugIsIOSOverride = null;
      debugAppGroupContainerPath = null;
      debugResetVaultDataLocation();
    });

    test('iOS 上结果在进程内缓存，只搬一次', () async {
      var calls = 0;
      debugIsIOSOverride = true;
      debugAppGroupContainerPath = () async {
        calls++;
        return container;
      };
      // getApplicationSupportDirectory 走 path_provider 的 method channel
      TestWidgetsFlutterBinding.ensureInitialized();
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      messenger.setMockMethodCallHandler(channel, (_) async => legacy.path);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      final results = await Future.wait([
        vaultDataLocation(),
        vaultDataLocation(),
      ]);
      await vaultDataLocation();

      expect(calls, 1);
      expect(results.every((l) => l.inAppGroup), isTrue);
      expect(results.first.directory.path, groupSupport().path);
    });
  });
}
