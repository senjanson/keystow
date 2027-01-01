import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/platform/credential_identity_sync.dart';

import '../../auth/providers/auth_provider.dart';
import '../../categories/providers/category_provider.dart';
import '../../settings/data/auto_backup_service.dart';
import '../../settings/data/cloud_backup_service.dart';
import '../data/vault_repository.dart';
import '../data/vault_search_index_controller.dart';
import '../domain/title_sort.dart';
import '../domain/vault_item_model.dart';

/// 列表排序方式
enum VaultSortOrder {
  grouped,      // 分组（收藏 → 分类 → 其他，默认）
  alphabetical, // 字母 A→Z
  recentlyUsed, // 最近使用（lastUsedAt 降序）
  addedTime,    // 添加时间（createdAt 降序）
}

/// 列表排序方式在 app_settings 里的 key
const vaultListSortSettingKey = 'vaultListSort';

/// 列表分类筛选在 app_settings 里的 key（空字符串表示全部）
const vaultListCategoryFilterSettingKey = 'vaultListCategoryFilter';

/// 存在 app_settings 里的一项列表设置。先用默认值，读到存的值后再换上；
/// 读完之前用户已经改过的话，以用户改的为准。
class PersistedSettingNotifier<T> extends StateNotifier<T> {
  final AppDatabase? _db;
  final String _key;
  final T Function(String raw) _decode;
  final String Function(T value) _encode;
  bool _changedByUser = false;

  PersistedSettingNotifier(
    this._db,
    this._key,
    super.initial, {
    required T Function(String raw) decode,
    required String Function(T value) encode,
  })  : _decode = decode,
        _encode = encode {
    _load();
  }

  Future<void> _load() async {
    final db = _db;
    if (db == null) return;
    try {
      final raw = await db.getSetting(_key);
      if (raw == null || !mounted || _changedByUser) return;
      state = _decode(raw);
    } catch (e) {
      debugPrint('Loading $_key failed: ${e.runtimeType}');
    }
  }

  void set(T value) {
    _changedByUser = true;
    if (value == state) return;
    state = value;
    _db?.setSetting(_key, _encode(value)).catchError((Object e) {
      // 锁定后库已关闭之类，设置没存下来不影响使用
      debugPrint('Saving $_key failed: ${e.runtimeType}');
    });
  }
}

/// 列表排序方式，重启后保留
final vaultSortOrderProvider = StateNotifierProvider<
    PersistedSettingNotifier<VaultSortOrder>, VaultSortOrder>((ref) {
  return PersistedSettingNotifier<VaultSortOrder>(
    ref.watch(vaultRepositoryProvider)?.db,
    vaultListSortSettingKey,
    VaultSortOrder.grouped,
    decode: (raw) =>
        VaultSortOrder.values.asNameMap()[raw] ?? VaultSortOrder.grouped,
    encode: (v) => v.name,
  );
});

/// 列表按分类筛选（null = 全部），切页签、重启后保留
final vaultCategoryFilterProvider =
    StateNotifierProvider<PersistedSettingNotifier<String?>, String?>((ref) {
  return PersistedSettingNotifier<String?>(
    ref.watch(vaultRepositoryProvider)?.db,
    vaultListCategoryFilterSettingKey,
    null,
    decode: (raw) => raw.isEmpty ? null : raw,
    encode: (v) => v ?? '',
  );
});

/// 搜索框里的内容，null 表示没在搜索。放在 provider 里，切页签回来还在；锁定时清掉。
final vaultSearchQueryProvider = StateProvider<String?>((ref) {
  ref.watch(vaultRepositoryProvider);
  return null;
});

/// 主列表的滚动位置。切页签时页面会销毁，位置记在这里；锁定时归零。
class VaultListScrollMemory {
  double offset = 0;
}

final vaultListScrollMemoryProvider = Provider<VaultListScrollMemory>((ref) {
  ref.watch(vaultRepositoryProvider);
  return VaultListScrollMemory();
});

/// VaultRepository 单例（解锁状态下有效）
///
/// 必须同时 watch [vaultStatusProvider]：SessionManager 是单例，
/// 只 watch sessionManagerProvider 的话，lock→unlock 循环后本 provider
/// 不会重建，会持有已关闭的旧 AppDatabase 引用，导致后续 DB 操作报
/// "isolate channel closed"。
final vaultRepositoryProvider = Provider<VaultRepository?>((ref) {
  ref.watch(vaultStatusProvider);
  ref.watch(sessionRevisionProvider);
  final manager = ref.watch(sessionManagerProvider);
  final db = manager.database;
  final fieldKey = manager.fieldKey;
  if (db == null || fieldKey == null) return null;
  final repo = VaultRepository(db: db, fieldKey: fieldKey);
  // 绑定在当前 zone：导入在事务里写入，计时器要是也在事务的 zone 里创建，几秒后
  // 备份会去用已经结束的事务，正式版里一直等不到结果
  repo.onChanged = Zone.current.bindCallback(() {
    // 延迟 read：避免在构造 vaultRepositoryProvider 期间读取另一个 provider
    final categoryRepo = ref.read(categoryRepositoryProvider);
    if (categoryRepo == null) return;
    AutoBackupService.scheduleBackup(repo, categoryRepo, fieldKey);
  });
  // 上次的改动没来得及备份（App 被杀或备份失败），备份文件被删掉了，或者新开的云备份
  // 还没成功过，解锁后补做一次
  var disposed = false;
  ref.onDispose(() => disposed = true);
  () async {
    final needed = await AutoBackupService.hasUnbackedChanges() ||
        await AutoBackupService.localBackupMissing() ||
        await AutoBackupService.cloudNeverBackedUp();
    if (needed && !disposed) repo.onChanged?.call();
    // 每次都查：iCloud 一直空间不足的话，首页要提醒；里面的备份被删掉了，也要补一份
    final iCloud = await CloudBackupService.iCloudUploadState();
    if (iCloud == ICloudUploadState.missing && !needed && !disposed) {
      repo.onChanged?.call();
    }
  }();
  return repo;
});

/// 锁定时要给一个空列表：给空的数据流的话，Riverpod 会留着上一次的值，标题和用户名
/// 锁定后还在内存里。
Stream<List<VaultItemModel>> _emptyWhenLocked() => Stream.value(const []);

/// 全量密码列表流
///
/// 唯一的 DB 列表监听入口。若需要"收藏"或"按分类"的派生视图，
/// 在消费端基于此 provider 本地过滤即可（参见 vault_list_screen 中
/// 的分组和分类过滤逻辑），避免为每种过滤维度都开一条 DB stream。
final vaultListProvider = StreamProvider<List<VaultItemModel>>((ref) {
  final repo = ref.watch(vaultRepositoryProvider);
  if (repo == null) return _emptyWhenLocked();
  return repo.watchAll();
});

/// 排序键缓存：id → (标题, 键)。标题没变就不重新转拼音；锁定时清空。
final _titleSortKeyCacheProvider =
    Provider<Map<String, (String, String)>>((ref) {
  ref.watch(vaultRepositoryProvider);
  return {};
});

/// 每个条目按字母排序用的键（见 [titleSortKey]）。
///
/// 转拼音不便宜，几千条时不能每次列表变化都全部重算：按 (id, 标题) 缓存，
/// 只算新增和改了标题的条目。
final vaultTitleSortKeysProvider = Provider<Map<String, String>>((ref) {
  final items = ref.watch(vaultListProvider).valueOrNull ?? const [];
  final cache = ref.watch(_titleSortKeyCacheProvider);
  final result = <String, String>{};
  for (final item in items) {
    final cached = cache[item.id];
    if (cached != null && cached.$1 == item.title) {
      result[item.id] = cached.$2;
      continue;
    }
    final key = titleSortKey(item.title);
    cache[item.id] = (item.title, key);
    result[item.id] = key;
  }
  cache.removeWhere((id, _) => !result.containsKey(id));
  return result;
});

/// 内存搜索索引（标题、用户名、网址主机名、备注、拼音）。
///
/// 解锁后列表页一显示就开始建，条目变化时跟着更新；锁定时仓库变成 null，
/// 旧的索引随之销毁并清空，里面解密后的明文不留在内存里。
final vaultSearchIndexProvider = Provider<VaultSearchIndexController?>((ref) {
  final repo = ref.watch(vaultRepositoryProvider);
  if (repo == null) return null;
  final controller = VaultSearchIndexController(repo);
  ref.onDispose(controller.dispose);
  ref.listen<AsyncValue<List<VaultItemModel>>>(
    vaultListProvider,
    (_, next) {
      final items = next.valueOrNull;
      if (items != null) controller.sync(items);
    },
    fireImmediately: true,
  );
  return controller;
});

/// iOS 键盘上方的密码建议（`ASCredentialIdentityStore`）：解锁期间跟着条目变化，
/// 把登录条目的域名和用户名（不含密码）整体同步给系统。锁定后不清空，系统里
/// 仍显示建议，点了以后扩展先解锁再填。只在 iOS 上做事。
final credentialIdentitySyncProvider =
    Provider<CredentialIdentitySyncController?>((ref) {
  if (!CredentialIdentityChannel.isSupported) return null;
  final repo = ref.watch(vaultRepositoryProvider);
  if (repo == null) return null;
  var latest = const <VaultItemModel>[];
  Future<List<VaultItemDetail>> load() async {
    try {
      return await repo.getAllDetails();
    } catch (e) {
      // 有一条解不开整批就失败，退回一条条读，解不开的跳过
      debugPrint('Credential identity bulk load failed: ${e.runtimeType}');
      final details = <VaultItemDetail>[];
      for (final item in latest) {
        if (item.type != VaultItemType.login) continue;
        try {
          final detail = await repo.getDetail(item.id);
          if (detail != null) details.add(detail);
        } catch (e) {
          debugPrint('Credential identity skipped an item: ${e.runtimeType}');
        }
      }
      return details;
    }
  }

  final controller = CredentialIdentitySyncController(load);
  ref.onDispose(controller.dispose);
  ref.listen<AsyncValue<List<VaultItemModel>>>(
    vaultListProvider,
    (_, next) {
      final items = next.valueOrNull;
      if (items == null) return;
      latest = items;
      controller.sync();
    },
    fireImmediately: true,
  );
  return controller;
});

/// 单条密码详情（解密）
///
/// 必须 autoDispose：否则解密后的明文会缓存到进程结束，锁定后也还在内存里，
/// 恢复备份后还会读到旧内容。
final vaultItemDetailProvider =
    FutureProvider.autoDispose.family<VaultItemDetail?, String>((ref, id) async {
  final repo = ref.watch(vaultRepositoryProvider);
  if (repo == null) return null;
  return repo.getDetail(id);
});

/// 废纸篓列表流
final trashListProvider = StreamProvider<List<VaultItemModel>>((ref) {
  final repo = ref.watch(vaultRepositoryProvider);
  if (repo == null) return _emptyWhenLocked();
  return repo.watchTrash();
});

/// Cmd+F 搜索激活信号（每次递增，VaultListScreen 监听后激活搜索栏）
final searchActivateProvider = StateProvider<int>((ref) => 0);

/// 搜索结果。在内存索引里查（见 [vaultSearchIndexProvider]），不再查数据库。
///
/// 输入有 [debounce] 的防抖；查询期间保留上一次的结果（状态是带旧值的 loading），
/// 界面不会每敲一个字就清空重建。
class SearchNotifier extends StateNotifier<AsyncValue<List<VaultItemModel>>> {
  final Ref _ref;
  Timer? _timer;
  int _seq = 0;
  String _query = '';

  static const debounce = Duration(milliseconds: 180);

  SearchNotifier(this._ref) : super(const AsyncValue.data([]));

  /// 输入变化时调用，[debounce] 之后才真正查询
  void search(String query) {
    _query = query;
    _timer?.cancel();
    if (query.trim().isEmpty) {
      _seq++;
      state = const AsyncValue.data([]);
      return;
    }
    state = const AsyncLoading<List<VaultItemModel>>().copyWithPrevious(state);
    _timer = Timer(debounce, () => _run(query));
  }

  /// 条目变化后立即按当前查询词重新查
  Future<void> refresh() async {
    if (_query.trim().isEmpty) return;
    _timer?.cancel();
    await _run(_query);
  }

  Future<void> _run(String query) async {
    final seq = ++_seq;
    final controller = _ref.read(vaultSearchIndexProvider);
    if (controller == null) {
      state = const AsyncValue.data([]);
      return;
    }
    try {
      final List<VaultItemModel> items =
          _ref.read(vaultListProvider).valueOrNull ??
              await _ref.read<Future<List<VaultItemModel>>>(
                vaultListProvider.future,
              );
      if (!mounted || seq != _seq) return;
      await controller.sync(items);
      if (!mounted || seq != _seq) return;
      // 同步期间列表可能又变了：按最新的列表给结果，已删除的条目不能出现
      final latest = _ref.read(vaultListProvider).valueOrNull ?? items;
      final byId = {for (final i in latest) i.id: i};
      final ids = controller.search(query, [for (final i in latest) i.id]);
      state = AsyncValue.data([
        for (final id in ids)
          if (byId[id] case final item?) item,
      ]);
    } catch (e, st) {
      if (mounted && seq == _seq) state = AsyncValue.error(e, st);
    }
  }

  void clear() {
    _timer?.cancel();
    _seq++;
    _query = '';
    state = const AsyncValue.data([]);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final searchNotifierProvider =
    StateNotifierProvider<SearchNotifier, AsyncValue<List<VaultItemModel>>>((ref) {
  ref.watch(vaultRepositoryProvider);
  return SearchNotifier(ref);
});
