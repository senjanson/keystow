import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/data/vault_search_index_controller.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';

VaultItemModel _model(String id, String title) => VaultItemModel(
      id: id,
      type: VaultItemType.login,
      title: title,
      isFavorite: false,
      createdAt: 1,
      updatedAt: 1,
      useCount: 0,
    );

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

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

  String login({String? notes, List<String> urls = const []}) =>
      jsonEncode(LoginData(notes: notes, urls: urls).toJson());

  group('VaultSearchIndexController', () {
    test('条目改了内容后重新索引，删掉的条目从索引里去掉', () async {
      await repo.create(_model('a', 'Alpha'), login(notes: 'first note'));
      final controller = VaultSearchIndexController(repo);
      await controller.sync(await repo.getAll());
      expect(controller.search('first', ['a']), ['a']);

      // updatedAt 是毫秒，确保变了
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await repo.update(_model('a', 'Alpha'), login(notes: 'second note'));
      await controller.sync(await repo.getAll());
      expect(controller.search('first', ['a']), isEmpty);
      expect(controller.search('second', ['a']), ['a']);

      await repo.delete('a');
      await controller.sync(await repo.getAll());
      expect(controller.index.length, 0);
    });

    test('条目很多时整库读一次，内容同样能搜到', () async {
      for (var i = 0; i < 30; i++) {
        await repo.create(_model('i$i', 'Item $i'), login(notes: 'note-$i'));
      }
      final controller = VaultSearchIndexController(repo);
      final items = await repo.getAll();
      await controller.sync(items);
      expect(controller.index.length, 30);
      expect(
        controller.search('note-17', [for (final i in items) i.id]),
        ['i17'],
      );
    });

    test('dispose 清空索引，之后同步也不再写入明文', () async {
      await repo.create(_model('a', 'Alpha'), login(notes: 'secret note'));
      final controller = VaultSearchIndexController(repo);
      final items = await repo.getAll();
      await controller.sync(items);
      expect(controller.index.length, 1);

      controller.dispose();
      expect(controller.index.length, 0);
      await controller.sync(items);
      expect(controller.index.length, 0);
      expect(controller.search('secret', ['a']), isEmpty);
    });

    test('解密失败的条目按标题索引，不拖累其他条目', () async {
      await repo.create(_model('ok', 'Good'), login(notes: 'findme'));
      await repo.create(_model('bad', 'Broken title'), login());
      await db.customStatement(
        "UPDATE vault_items SET encrypted_data = 'garbage' WHERE id = 'bad'",
      );
      final controller = VaultSearchIndexController(repo);
      await controller.sync(await repo.getAll());
      expect(controller.search('findme', ['ok', 'bad']), ['ok']);
      expect(controller.search('broken', ['ok', 'bad']), ['bad']);
    });
  });

  group('SearchNotifier', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: [vaultRepositoryProvider.overrideWithValue(repo)],
      );
      // 列表 stream 要有人监听才会一直更新
      container.listen(vaultListProvider, (_, __) {});
      container.listen(searchNotifierProvider, (_, __) {});
    });

    tearDown(() => container.dispose());

    Future<void> waitDebounce() => Future<void>.delayed(
          SearchNotifier.debounce + const Duration(milliseconds: 150),
        );

    test('防抖之后才查询，按网址主机名和备注能搜到', () async {
      await repo.create(
        _model('gh', 'Code host'),
        login(urls: ['https://github.com/x'], notes: 'work'),
      );
      final notifier = container.read(searchNotifierProvider.notifier);

      notifier.search('github');
      // 防抖期间还没出结果
      expect(container.read(searchNotifierProvider).valueOrNull, isEmpty);
      await waitDebounce();
      expect(
        container.read(searchNotifierProvider).value!.map((i) => i.id),
        ['gh'],
      );

      notifier.search('work');
      await waitDebounce();
      expect(
        container.read(searchNotifierProvider).value!.map((i) => i.id),
        ['gh'],
      );
    });

    test('输入新字符时保留上一次的结果，不先清空', () async {
      await repo.create(_model('a', 'Alpha'), login());
      final notifier = container.read(searchNotifierProvider.notifier);
      notifier.search('alp');
      await waitDebounce();
      expect(container.read(searchNotifierProvider).value, hasLength(1));

      notifier.search('alph');
      final pending = container.read(searchNotifierProvider);
      expect(pending.isLoading, isTrue);
      expect(pending.value, hasLength(1));
      await waitDebounce();
      expect(container.read(searchNotifierProvider).isLoading, isFalse);
    });

    test('只按最后一次输入出结果', () async {
      await repo.create(_model('a', 'Alpha'), login());
      await repo.create(_model('b', 'Beta'), login());
      final notifier = container.read(searchNotifierProvider.notifier);
      notifier.search('alpha');
      notifier.search('beta');
      await waitDebounce();
      expect(
        container.read(searchNotifierProvider).value!.map((i) => i.id),
        ['b'],
      );
    });

    test('清空搜索词立即清空结果', () async {
      await repo.create(_model('a', 'Alpha'), login());
      final notifier = container.read(searchNotifierProvider.notifier);
      notifier.search('alpha');
      await waitDebounce();
      notifier.search('');
      expect(container.read(searchNotifierProvider).value, isEmpty);
    });

    test('条目删除后刷新，结果里不再有它', () async {
      await repo.create(_model('a', 'Alpha'), login());
      final notifier = container.read(searchNotifierProvider.notifier);
      notifier.search('alpha');
      await waitDebounce();
      expect(container.read(searchNotifierProvider).value, hasLength(1));

      await repo.delete('a');
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await notifier.refresh();
      expect(container.read(searchNotifierProvider).value, isEmpty);
    });
  });

  test('锁定后列表和废纸篓不再留着条目', () async {
    await repo.create(_model('a', 'Alpha'), login());
    await repo.create(_model('b', 'Beta'), login());
    await repo.delete('b');
    final live = StateProvider<VaultRepository?>((_) => repo);
    final c = ProviderContainer(
      overrides: [
        vaultRepositoryProvider.overrideWith((ref) => ref.watch(live)),
      ],
    );
    addTearDown(c.dispose);
    for (final provider in [vaultListProvider, trashListProvider]) {
      c.listen(provider, (_, __) {});
      expect(await c.read(provider.future), hasLength(1));
    }

    c.read(live.notifier).state = null;
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(c.read(vaultListProvider).valueOrNull, isEmpty);
    expect(c.read(trashListProvider).valueOrNull, isEmpty);
  });

  group('列表设置持久化', () {
    test('排序和分类筛选写进 app_settings，新的会话读回来', () async {
      final first = ProviderContainer(
        overrides: [vaultRepositoryProvider.overrideWithValue(repo)],
      );
      first
          .read(vaultSortOrderProvider.notifier)
          .set(VaultSortOrder.alphabetical);
      first.read(vaultCategoryFilterProvider.notifier).set('cat-1');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      first.dispose();

      expect(await db.getSetting(vaultListSortSettingKey), 'alphabetical');
      expect(await db.getSetting(vaultListCategoryFilterSettingKey), 'cat-1');

      final second = ProviderContainer(
        overrides: [vaultRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(second.dispose);
      second.listen(vaultSortOrderProvider, (_, __) {});
      second.listen(vaultCategoryFilterProvider, (_, __) {});
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(second.read(vaultSortOrderProvider), VaultSortOrder.alphabetical);
      expect(second.read(vaultCategoryFilterProvider), 'cat-1');

      second.read(vaultCategoryFilterProvider.notifier).set(null);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(await db.getSetting(vaultListCategoryFilterSettingKey), '');
    });

    test('存的排序值认不出时用默认', () async {
      await db.setSetting(vaultListSortSettingKey, 'bogus');
      final c = ProviderContainer(
        overrides: [vaultRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(c.dispose);
      c.listen(vaultSortOrderProvider, (_, __) {});
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(c.read(vaultSortOrderProvider), VaultSortOrder.grouped);
    });

    test('读回存的值之前用户已经改了，以用户改的为准', () async {
      await db.setSetting(vaultListSortSettingKey, 'addedTime');
      final c = ProviderContainer(
        overrides: [vaultRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(c.dispose);
      c.read(vaultSortOrderProvider.notifier).set(VaultSortOrder.recentlyUsed);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(c.read(vaultSortOrderProvider), VaultSortOrder.recentlyUsed);
    });
  });

  test('拼音排序键按 (id, 标题) 缓存，标题改了才重算', () async {
    await repo.create(_model('a', '中国'), login());
    final c = ProviderContainer(
      overrides: [vaultRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(c.dispose);
    c.listen(vaultTitleSortKeysProvider, (_, __) {});
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(c.read(vaultTitleSortKeysProvider)['a'], 'zhong guo');

    await repo.update(_model('a', '银行'), login());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(c.read(vaultTitleSortKeysProvider)['a'], 'yin hang');
  });
}
