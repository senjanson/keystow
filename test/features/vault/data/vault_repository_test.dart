import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show ComparableExpr, Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:password_vault/core/crypto/field_encryptor.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/settings/data/backup_service.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';

VaultItemModel _model(String id) => VaultItemModel(
      id: id,
      type: VaultItemType.login,
      title: id,
      isFavorite: false,
      createdAt: 1,
      updatedAt: 1,
      useCount: 0,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late VaultRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = VaultRepository(
      db: db,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
    );
  });

  tearDown(() => db.close());

  Future<VaultItem> row(String id) => (db.select(db.vaultItems)
        ..where((t) => t.id.equals(id)))
      .getSingle();

  group('update', () {
    test('用旧快照保存时不回退使用统计和创建时间', () async {
      final created = await repo.create(_model('a'), '{}');
      final snapshot = created;

      await repo.recordUsage('a');
      await repo.recordUsage('a');
      final before = await row('a');

      await repo.update(snapshot.copyWith(title: 'renamed'), '{}');

      final after = await row('a');
      expect(after.title, 'renamed');
      expect(after.useCount, 2);
      expect(after.lastUsedAt, before.lastUsedAt);
      expect(after.createdAt, before.createdAt);
    });

    test('可以把副标题清空', () async {
      final created = await repo.create(
        _model('a').copyWith(subtitle: 'me'),
        '{}',
      );

      await repo.update(created.copyWith(subtitle: null), '{}');

      expect((await row('a')).subtitle, isNull);
    });
  });

  test('确认框开着时条目被恢复了，永久删除不会删掉它', () async {
    await repo.create(_model('a'), '{}');
    await repo.delete('a');
    await repo.restore('a');

    expect(await repo.deletePermanently('a'), isFalse);
    expect((await repo.getAll()).single.id, 'a');

    await repo.delete('a');
    expect(await repo.deletePermanently('a'), isTrue);
    expect(await db.getAllVaultItemsIncludingTrash(), isEmpty);
  });

  test('recordUsage 会通知列表 stream 刷新', () async {
    await repo.create(_model('a'), '{}');
    final counts = <int>[];
    final sub = repo.watchAll().listen((items) {
      counts.add(items.single.useCount);
    });
    await pumpEventQueue();

    await repo.recordUsage('a');
    await pumpEventQueue();
    await sub.cancel();

    expect(counts.last, 1);
  });

  group('purgeExpiredTrash', () {
    Future<void> trash(String id, Duration ago) async {
      await repo.create(_model(id), '{}');
      await (db.update(db.vaultItems)..where((t) => t.id.equals(id))).write(
        VaultItemsCompanion(
          deletedAt: Value(
            DateTime.now().subtract(ago).millisecondsSinceEpoch,
          ),
        ),
      );
    }

    test('只删除超过 30 天的废纸篓条目', () async {
      await repo.create(_model('active'), '{}');
      await trash('fresh', const Duration(days: 29));
      await trash('expired', const Duration(days: 31));
      var changed = 0;
      repo.onChanged = () => changed++;

      expect(await repo.purgeExpiredTrash(), 1);

      final remaining = await db.getAllVaultItemsIncludingTrash();
      expect(remaining.map((r) => r.id).toSet(), {'active', 'fresh'});
      expect(changed, 1);
    });

    test('清理途中被恢复的条目不会被删除', () async {
      const count = 100;
      for (var i = 0; i < count; i++) {
        await trash('x$i', const Duration(days: 31));
      }
      Future<List<VaultItem>> expired() => (db.select(db.vaultItems)
            ..where(
              (t) => t.deletedAt.isSmallerThanValue(
                DateTime.now()
                    .subtract(const Duration(days: 30))
                    .millisecondsSinceEpoch,
              ),
            ))
          .get();

      final purge = repo.purgeExpiredTrash();
      // 等清理开始删除，此时它手里已是完整的过期列表，最后一条排在最后才删
      var rows = await expired();
      while (rows.length == count) {
        rows = await expired();
      }
      final target = rows.last.id;
      await repo.restore(target);
      expect((await row(target)).deletedAt, isNull);

      expect(await purge, count - 1);
      expect((await row(target)).deletedAt, isNull);
    });

    test('没有过期条目时不触发备份', () async {
      await trash('fresh', const Duration(days: 1));
      var changed = 0;
      repo.onChanged = () => changed++;

      expect(await repo.purgeExpiredTrash(), 0);
      expect(changed, 0);
    });
  });

  group('自定义图标文件', () {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
    late Directory supportDir;

    setUpAll(() async {
      supportDir = await Directory.systemTemp.createTemp('vault_repo_test');
      messenger.setMockMethodCallHandler(
        pathChannel,
        (_) async => supportDir.path,
      );
    });

    tearDownAll(() async {
      messenger.setMockMethodCallHandler(pathChannel, null);
      await supportDir.delete(recursive: true);
    });

    Future<File> iconFile(String name) async {
      final file = File(p.join(supportDir.path, 'custom_icons', name));
      await file.create(recursive: true);
      return file;
    }

    Future<VaultItemModel> withIcon(String id, String filename) => repo.create(
          _model(id).copyWith(
            iconType: VaultIconType.custom,
            iconValue: filename,
          ),
          '{}',
        );

    test('换图保存后删除旧文件，新文件保留', () async {
      final oldIcon = await iconFile('old.png');
      final newIcon = await iconFile('new.png');
      final created = await withIcon('a', 'old.png');

      await repo.update(created.copyWith(iconValue: 'new.png'), '{}');

      expect((await row('a')).iconValue, 'new.png');
      expect(await oldIcon.exists(), isFalse);
      expect(await newIcon.exists(), isTrue);
    });

    test('换成非自定义图标也删除旧文件', () async {
      final oldIcon = await iconFile('old2.png');
      final created = await withIcon('a', 'old2.png');

      await repo.update(
        created.copyWith(iconType: VaultIconType.auto, iconValue: null),
        '{}',
      );

      expect(await oldIcon.exists(), isFalse);
    });

    test('换下来的图标还有没选的那份在用，不删', () async {
      final oldIcon = await iconFile('old3.png');
      final created = await withIcon('a', 'old3.png');
      await db.into(db.syncConflicts).insert(
            SyncConflictsCompanion.insert(
              id: 'c',
              itemId: 'a',
              encryptedData: await FieldEncryptor.encrypt(
                jsonEncode({
                  'iconType': VaultIconType.custom.dbValue,
                  'iconValue': 'old3.png',
                }),
                Uint8List.fromList(List<int>.filled(32, 4)),
              ),
              updatedAt: 1,
            ),
          );

      await repo.update(
        created.copyWith(iconType: VaultIconType.auto, iconValue: null),
        '{}',
      );

      expect(await oldIcon.exists(), isTrue);
    });

    test('图标没变时不删文件', () async {
      final icon = await iconFile('same.png');
      final created = await withIcon('a', 'same.png');

      await repo.update(created.copyWith(title: 'renamed'), '{}');

      expect(await icon.exists(), isTrue);
    });

    test('旧文件删不掉不影响保存', () async {
      final created = await withIcon('a', '../unsafe.png');

      await repo.update(
        created.copyWith(iconType: VaultIconType.auto, iconValue: null),
        '{}',
      );

      expect((await row('a')).iconType, VaultIconType.auto.dbValue);
    });

    test('彻底删除时图标文件删不掉也要删掉条目', () async {
      await withIcon('a', '../unsafe.png');

      await repo.delete('a');
      await repo.deletePermanently('a');

      expect(await db.getAllVaultItemsIncludingTrash(), isEmpty);
    });

    test('彻底删除会清理图标文件', () async {
      final icon = await iconFile('gone.png');
      await withIcon('a', 'gone.png');

      await repo.delete('a');
      await repo.deletePermanently('a');

      expect(await icon.exists(), isFalse);
    });

    for (final (name, remove) in <(String, Future<void> Function())>[
      ('彻底删除', () => repo.deletePermanently('a')),
      ('清空废纸篓', () => repo.emptyTrash()),
      ('到期清理', () => repo.purgeExpiredTrash(retention: Duration.zero)),
    ]) {
      test('$name也清掉没选的那份的图标，坏掉的一份不碍事', () async {
        final own = await iconFile('own.png');
        final copy = await iconFile('copy.png');
        final other = await iconFile('other.png');
        await withIcon('a', 'own.png');
        await withIcon('b', 'own-b.png');
        Future<void> conflict(String id, String itemId, String data) =>
            db.into(db.syncConflicts).insert(
                  SyncConflictsCompanion.insert(
                    id: id,
                    itemId: itemId,
                    encryptedData: data,
                    updatedAt: 1,
                  ),
                );
        Future<String> withCopyIcon(String file) => FieldEncryptor.encrypt(
              jsonEncode({
                'iconType': VaultIconType.custom.dbValue,
                'iconValue': file,
              }),
              Uint8List.fromList(List<int>.filled(32, 4)),
            );
        await conflict('1', 'a', 'z');
        await conflict('2', 'a', await withCopyIcon('copy.png'));
        await conflict('3', 'b', await withCopyIcon('other.png'));
        // 别的条目、别的副本也在用的不能删
        final ownB = await iconFile('own-b.png');
        await conflict('4', 'a', await withCopyIcon('own-b.png'));
        await conflict('5', 'a', await withCopyIcon('other.png'));

        await repo.delete('a');
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await remove();

        expect([for (final i in await db.getAllVaultItemsIncludingTrash()) i.id],
            ['b']);
        expect(await own.exists(), isFalse);
        expect(await copy.exists(), isFalse);
        expect(await other.exists(), isTrue);
        expect(await ownB.exists(), isTrue);
      });
    }
  });

  test('搜索词首尾的空格不参与匹配', () async {
    await repo.create(_model('github'), '{}');
    final container = ProviderContainer(
      overrides: [vaultRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);

    // iOS 键盘选联想词后会自动补一个空格
    final notifier = container.read(searchNotifierProvider.notifier);
    notifier.search('github ');
    await notifier.refresh();

    final results = container.read(searchNotifierProvider).value!;
    expect(results.map((i) => i.id), ['github']);
  });

  group('备份', () {
    test('fieldKey 已被清零时拒绝生成备份', () async {
      await expectLater(
        BackupService.generateBackupBytes(
          repo,
          CategoryRepository(db: db),
          Uint8List(32),
        ),
        throwsStateError,
      );
    });

    test('非 UTF-8 文件报告为备份损坏，而不是抛 FormatException', () async {
      await expectLater(
        BackupService.import(
          Uint8List.fromList([0xFF, 0xFE, 0x00, 0x01]),
          'password',
          repo,
          CategoryRepository(db: db),
        ),
        throwsA(
          isA<VaultOperationException>()
              .having((e) => e.kind, 'kind', VaultErrorKind.backupCorrupted),
        ),
      );
    });
  });
}
