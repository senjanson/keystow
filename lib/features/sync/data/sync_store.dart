import 'dart:convert';

import 'package:cryptography/cryptography.dart'
    show SecretBoxAuthenticationError;
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import '../../../core/crypto/field_encryptor.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/tables.dart';
import '../../vault/domain/vault_item_model.dart';
import 'sync_merge.dart';
import 'version_vector.dart';

typedef SyncKey = (int kind, String id);

/// 一次 [SyncStore.apply] 改了什么。
class ApplyResult {
  /// 新增、修改、删除的条目和分类数（不含版本更新）
  int changed = 0;

  /// 新产生的冲突数
  int conflicts = 0;

  /// 没选的那些份有没有变（新增、删除、对方同步来的都算）
  bool conflictsChanged = false;

  /// 本机没有的自定义图标，要再向对方要
  final missingIcons = <String>{};

  /// 不再被引用的自定义图标，事务提交后才能删文件
  final orphanedIcons = <String>{};
}

/// 同步用的数据库读写：盖版本号、列出版本、导出和合并。不管网络。
class SyncStore {
  SyncStore({
    required AppDatabase db,
    required Uint8List fieldKey,
    required this.deviceId,
  })  : _db = db,
        _fieldKey = fieldKey;

  final AppDatabase _db;
  final Uint8List _fieldKey;
  final String deviceId;

  /// 给本机改过的数据盖上新版本号。几次改动合成一次，对方只关心最后的样子。
  Future<void> stamp() => _db.transaction(() async {
        // 条目已经彻底删除，它没选的那份不能还留着密码。先查再删：空删也会发出“数据
        // 变了”的通知，又引来一次同步，空闲时就停不下来
        final left = _db.selectOnly(_db.syncConflicts)
          ..addColumns([_db.syncConflicts.id])
          ..join([
            innerJoin(
              _db.syncRecords,
              _db.syncRecords.kind.equals(SyncKinds.item) &
                  _db.syncRecords.id.equalsExp(_db.syncConflicts.itemId) &
                  _db.syncRecords.deleted.isNotValue(0),
            ),
          ]);
        final ids = [
          for (final r in await left.get()) r.read(_db.syncConflicts.id)!,
        ];
        for (final id in ids) {
          await (_db.delete(_db.syncConflicts)..where((t) => t.id.equals(id)))
              .go();
        }
        final rows = await (_db.select(_db.syncRecords)
              ..where((t) => t.dirty.isBiggerThanValue(0)))
            .get();
        for (final r in rows) {
          String next(String version, String? counter) => counter == null
              ? version
              : VersionVector.parse(version).bump(counter).encode();
          await _writeRecord(
            r.kind,
            r.id,
            contentVersion: next(r.contentVersion, r.dirty & 1 != 0 ? deviceId : null),
            metaVersion: next(
              r.metaVersion,
              r.dirty & 2 != 0
                  ? deviceId
                  : (r.dirty & 4 != 0 ? cascadeCounter(deviceId) : null),
            ),
            deleted: r.deleted,
            editor: r.dirty & 1 != 0 ? deviceId : r.editor,
          );
        }
      });

  /// 全部数据的版本。对方拿去和自己的比，只要缺的。
  Future<List<SyncRecordState>> summary() async {
    await stamp();
    return [
      for (final r in await _db.select(_db.syncRecords).get())
        SyncRecordState(
          kind: r.kind,
          id: r.id,
          contentVersion: VersionVector.parse(r.contentVersion),
          metaVersion: VersionVector.parse(r.metaVersion),
        ),
    ];
  }

  /// 对方的 [remote] 里，本机没见过的那些
  Future<List<SyncKey>> missingFrom(Iterable<SyncRecordState> remote) async {
    final own = {for (final r in await summary()) (r.kind, r.id): r};
    return [
      for (final r in remote)
        if (own[(r.kind, r.id)] case final mine
            when mine == null || !r.isSeenBy(mine))
          (r.kind, r.id),
    ];
  }

  /// 按 [keys] 导出完整内容。条目用本机的字段密钥解开，只能经加密连接发送。
  ///
  /// 引用到的分类一起导出：对方要数据时，条目可能刚被放进一个对方还不知道的分类，
  /// 不带上的话，对方会当成分类已删、把条目改成无分类，再传回来。
  ///
  /// 解不开的条目跳过，一条坏数据不能让其他的都同步不了。
  Future<List<SyncRecordState>> export(Iterable<SyncKey> keys) =>
      _db.transaction(() async {
        await stamp();
        final seen = {...keys};
        final queue = [...seen];
        final rows = queue.length > 20 ? await _Rows.read(_db) : null;
        final out = <SyncRecordState>[];
        for (var i = 0; i < queue.length; i++) {
          final (kind, id) = queue[i];
          final SyncRecordState? state;
          try {
            state = await _load(kind, id, rows);
          } on SecretBoxAuthenticationError {
            // 锁定时密钥会被清零，这时全都解不开，不能当成坏数据跳过
            if (_fieldKey.every((b) => b == 0)) throw FieldKeyWipedError();
            debugPrint('Sync export skipped an unreadable record');
            continue;
          }
          if (state == null) continue;
          out.add(state);
          final category = switch (kind) {
            SyncKinds.item => state.meta?['categoryId'],
            SyncKinds.category => state.meta?['parentId'],
            _ => null,
          };
          if (category is String && seen.add((SyncKinds.category, category))) {
            queue.add((SyncKinds.category, category));
          }
        }
        return out;
      });

  Future<List<SyncRecordState>> exportAll() => _db.transaction(
        () async => export([for (final r in await summary()) (r.kind, r.id)]),
      );

  /// 把对方的数据合并进来，全部成功或全部不变。
  Future<ApplyResult> apply(List<SyncRecordState> incoming) =>
      _db.transaction(() async {
        // 条目、分类互相引用，先后顺序不定，提交时再检查
        await _db.customStatement('PRAGMA defer_foreign_keys = ON;');
        await stamp();
        final result = ApplyResult();
        final removed = <String>[];
        final sorted = [...incoming]..sort((a, b) =>
            _applyOrder(a.kind).compareTo(_applyOrder(b.kind)));
        for (final remote in sorted) {
          final local = await _load(remote.kind, remote.id);
          if (remote.kind == SyncKinds.conflict) {
            await _applyConflict(local, remote, result);
            continue;
          }
          if (local == null) {
            // 对方已删、本机从没有过：只记下“已删”
            await _save(remote, null, result);
            continue;
          }
          if (remote.isSeenBy(local)) continue;
          final merged = mergeRecord(local, remote);
          if (merged.state.deleted &&
              !local.deleted &&
              remote.kind == SyncKinds.category) {
            removed.add(remote.id);
          }
          await _save(merged.state, local, result,
              dirty: merged.metaChanged ? 2 : 0);
          if (merged.loser != null) {
            await _saveConflict(merged.loser!, result);
            result.conflicts++;
          }
        }
        await _dropSameConflicts(
          {
            for (final r in incoming)
              if (r.kind == SyncKinds.item)
                r.id
              else if (r.content?['itemId'] case final String id)
                id,
          },
          result,
        );
        await repairReferences();
        return result;
      });

  /// 三台设备时，没选的那份可能和后来胜出的一样。这样的没什么可选，留着的话，条目再
  /// 改一次它又会冒出来。
  ///
  /// 只清比现在早的：时间相同说明就是这一份，真正胜出的可能还没传到。旧版本留下的
  /// 副本里可能有条目没有的历史密码，这样的也不清。
  Future<void> _dropSameConflicts(
    Set<String> itemIds,
    ApplyResult result,
  ) async {
    for (final row in await _db.select(_db.syncConflicts).get()) {
      if (!itemIds.contains(row.itemId)) continue;
      try {
        final item = (await _load(SyncKinds.item, row.itemId))?.content;
        if (item == null || row.updatedAt >= (item['updatedAt']! as int)) {
          continue;
        }
        final copy = (jsonDecode(
          await FieldEncryptor.decrypt(row.encryptedData, _fieldKey),
        ) as Map)
            .cast<String, Object?>();
        if (contentIdentity(copy) != contentIdentity(item) ||
            bringsHistory(copy, item)) {
          continue;
        }
        // 坏掉的一份不能拦住同步。格式不对时抛的可能是 TypeError
        // ignore: avoid_catches_without_on_clauses
      } catch (_) {
        if (_fieldKey.every((b) => b == 0)) throw FieldKeyWipedError();
        continue;
      }
      await (_db.delete(_db.syncConflicts)..where((t) => t.id.equals(row.id)))
          .go();
      result.conflictsChanged = true;
    }
  }

  /// 条目排在冲突前面写，这里条目已经是合并后的样子。
  Future<void> _applyConflict(
    SyncRecordState? local,
    SyncRecordState remote,
    ApplyResult result,
  ) async {
    final itemId = (remote.content ?? local?.content)?['itemId'] as String?;
    final item = itemId == null
        ? null
        : await (_db.select(_db.syncRecords)
              ..where(
                (t) => t.kind.equals(SyncKinds.item) & t.id.equals(itemId),
              ))
            .getSingleOrNull();
    // 条目在本机已经彻底删除。不写也不记：条目要是又回来了，下次会再要一次
    if (!remote.deleted && item != null && item.deleted != 0) return;
    if (local == null) return _save(remote, null, result);
    if (remote.isSeenBy(local)) return;

    final live = local.deleted ? remote : local;
    final gone = local.deleted ? local : remote;
    // 一边是跟着条目删的，但条目有人改过、留了下来：没选的那份也留下。算作新改动，
    // 让其他设备也找回来
    final back = !live.deleted &&
        gone.deleted &&
        gone.withItem &&
        item != null &&
        !gone.isSeenBy(live);
    if (!back) return _save(mergeRecord(local, remote).state, local, result);
    await _save(
      SyncRecordState(
        kind: live.kind,
        id: live.id,
        contentVersion: live.contentVersion.merge(gone.contentVersion),
        metaVersion: live.metaVersion.merge(gone.metaVersion),
        content: live.content,
        meta: live.meta,
        editor: live.editor,
      ),
      local,
      result,
      // 内容没变，标成内容的话，修改的设备会变成本机
      dirty: 2,
    );
  }

  /// 第一次合并用：一边还在、另一边以前彻底删过，保留在的那份。版本包含两边的，
  /// 再算作本机的新改动，对方的“已删”就不会把它带走。
  Future<void> revive(
    SyncRecordState live,
    SyncRecordState deleted,
    ApplyResult result,
  ) async {
    await _save(
      SyncRecordState(
        kind: live.kind,
        id: live.id,
        contentVersion: live.contentVersion.merge(deleted.contentVersion),
        metaVersion: live.metaVersion.merge(deleted.metaVersion),
        content: live.content,
        meta: live.meta,
        editor: live.editor,
      ),
      await _load(live.kind, live.id),
      result,
      dirty: 3,
    );
  }

  /// 第一次合并用：一边彻底删了、另一边还在废纸篓里，两边都彻底删掉。版本包含两边的，
  /// 再算作本机的新改动，对方那份才会跟着删。
  Future<void> bury(
    SyncRecordState trashed,
    SyncRecordState deleted,
    ApplyResult result,
  ) async {
    await _save(
      SyncRecordState(
        kind: trashed.kind,
        id: trashed.id,
        contentVersion: trashed.contentVersion.merge(deleted.contentVersion),
        metaVersion: trashed.metaVersion.merge(deleted.metaVersion),
      ),
      await _load(trashed.kind, trashed.id),
      result,
      dirty: 3,
    );
  }

  /// 忘掉全部版本，把现有数据都当成这台设备刚写的，“已删”的记录也不留。
  ///
  /// 恢复了旧内容又解除全部配对之后用：留着版本的话，旧内容会显得比其他设备上的新
  /// 内容还新，以后再配对就把新的盖掉了。[deviceId] 之后必须换一个没用过的。
  Future<void> resetHistory() => _db.transaction(() async {
        await (_db.delete(_db.syncRecords)..where((t) => t.deleted.equals(0).not()))
            .go();
        await _db.update(_db.syncRecords).write(
              const SyncRecordsCompanion(
                contentVersion: Value('{}'),
                metaVersion: Value('{}'),
                dirty: Value(3),
              ),
            );
      });

  /// [remote] 里有没有比本机记录的还大的“本机计数”。有的话说明本机的库被换成了
  /// 旧的，接着用这个标识会让两份不同的内容用上同一个版本号。
  Future<bool> behindOwnHistory(Iterable<SyncRecordState> remote) async {
    final cascade = cascadeCounter(deviceId);
    final suspects = [
      for (final r in remote)
        if (r.contentVersion[deviceId] > 0 ||
            r.metaVersion[deviceId] > 0 ||
            r.metaVersion[cascade] > 0)
          r,
    ];
    if (suspects.isEmpty) return false;
    final own = {
      for (final r in await _db.select(_db.syncRecords).get())
        (r.kind, r.id): r,
    };
    int count(String? version, String counter) =>
        version == null ? 0 : VersionVector.parse(version)[counter];
    return suspects.any((r) {
      final mine = own[(r.kind, r.id)];
      return r.contentVersion[deviceId] > count(mine?.contentVersion, deviceId) ||
          r.metaVersion[deviceId] > count(mine?.metaVersion, deviceId) ||
          r.metaVersion[cascade] > count(mine?.metaVersion, cascade);
    });
  }

  static int _applyOrder(int kind) =>
      kind == SyncKinds.category ? 0 : (kind == SyncKinds.item ? 1 : 2);

  // ── 读 ────────────────────────────────────────────────────────

  Future<SyncRecordState?> _load(int kind, String id, [_Rows? rows]) async {
    final r = rows != null
        ? rows.records[(kind, id)]
        : await (_db.select(_db.syncRecords)
              ..where((t) => t.kind.equals(kind) & t.id.equals(id)))
            .getSingleOrNull();
    if (r == null) return null;
    Fields? content;
    Fields? meta;
    if (r.deleted == 0) {
      switch (kind) {
        case SyncKinds.item:
          final row = rows?.items[id] ??
              await (_db.select(_db.vaultItems)..where((t) => t.id.equals(id)))
                  .getSingle();
          content = {
            'type': row.type,
            'title': row.title,
            'subtitle': row.subtitle,
            'iconType': row.iconType,
            'iconValue': row.iconValue,
            'createdAt': row.createdAt,
            'updatedAt': row.updatedAt,
            'plain': await FieldEncryptor.decrypt(row.encryptedData, _fieldKey),
          };
          meta = {
            'categoryId': row.categoryId,
            'isFavorite': row.isFavorite,
            'sortOrder': row.sortOrder,
            'deletedAt': row.deletedAt,
          };
        case SyncKinds.category:
          final row = rows?.categories[id] ??
              await (_db.select(_db.categories)..where((t) => t.id.equals(id)))
                  .getSingle();
          content = {
            'name': row.name,
            'icon': row.icon,
            'colorValue': row.colorValue,
            'createdAt': row.createdAt,
            'updatedAt': row.updatedAt,
          };
          meta = {'parentId': row.parentId, 'sortOrder': row.sortOrder};
        case SyncKinds.conflict:
          final row = rows?.conflicts[id] ??
              await (_db.select(_db.syncConflicts)..where((t) => t.id.equals(id)))
                  .getSingle();
          content = {
            'itemId': row.itemId,
            'updatedAt': row.updatedAt,
            'plain': await FieldEncryptor.decrypt(row.encryptedData, _fieldKey),
          };
          meta = const {};
      }
    }
    return SyncRecordState(
      kind: kind,
      id: id,
      contentVersion: VersionVector.parse(r.contentVersion),
      metaVersion: VersionVector.parse(r.metaVersion),
      content: content,
      meta: meta,
      editor: r.editor,
      withItem: r.deleted == 2,
    );
  }

  // ── 写 ────────────────────────────────────────────────────────

  Future<void> _save(
    SyncRecordState state,
    SyncRecordState? local,
    ApplyResult result, {
    int dirty = 0,
  }) async {
    final exists = local != null && !local.deleted;
    if (state.deleted) {
      if (exists) await _deleteRow(state.kind, state.id, local, result);
    } else if (local == null ||
        local.deleted ||
        canonicalJson([state.content, state.meta]) !=
            canonicalJson([local.content, local.meta])) {
      switch (state.kind) {
        case SyncKinds.item:
          await _writeItem(state, local, result, exists: exists);
        case SyncKinds.category:
          await _writeCategory(state, exists: exists);
        case SyncKinds.conflict:
          await _writeConflict(state, result);
        default:
          throw FormatException('unknown kind ${state.kind}');
      }
      if (state.kind != SyncKinds.conflict) result.changed++;
    }
    // 上面的写入触发了“本机改过”的标记，这里换成合并出来的版本
    await _writeRecord(
      state.kind,
      state.id,
      contentVersion: state.contentVersion.encode(),
      metaVersion: state.metaVersion.encode(),
      deleted: !state.deleted ? 0 : (state.withItem ? 2 : 1),
      editor: state.editor,
      dirty: dirty,
    );
  }

  Future<void> _deleteRow(
    int kind,
    String id,
    SyncRecordState local,
    ApplyResult result,
  ) async {
    switch (kind) {
      case SyncKinds.item:
        _noteOrphan(local.content, null, result);
        // 没选的那几份跟着条目一起删，图标也没用了
        final copies = await (_db.select(_db.syncConflicts)
              ..where((t) => t.itemId.equals(id)))
            .get();
        for (final c in copies) {
          try {
            _noteOrphan(
              (jsonDecode(
                await FieldEncryptor.decrypt(c.encryptedData, _fieldKey),
              ) as Map)
                  .cast<String, Object?>(),
              null,
              result,
            );
            // 坏掉的一份不能拦住同步。格式不对时抛的可能是 TypeError
            // ignore: avoid_catches_without_on_clauses
          } catch (e) {
            debugPrint('Reading conflict icon failed: ${e.runtimeType}');
          }
        }
        await _db.deleteVaultItem(id);
        result.changed++;
      case SyncKinds.category:
        // 引用它的条目和子分类由 repairReferences 处理
        await _db.deleteCategory(id);
        result.changed++;
      case SyncKinds.conflict:
        _noteOrphan(
          (jsonDecode(local.content!['plain']! as String) as Map)
              .cast<String, Object?>(),
          null,
          result,
        );
        await (_db.delete(_db.syncConflicts)..where((t) => t.id.equals(id)))
            .go();
        result.conflictsChanged = true;
    }
  }

  void _noteOrphan(Fields? before, Fields? after, ApplyResult result) {
    if (before == null ||
        before['iconType'] != VaultIconType.custom.dbValue ||
        before['iconValue'] == null ||
        before['iconValue'] == after?['iconValue']) {
      return;
    }
    result.orphanedIcons.add(before['iconValue']! as String);
  }

  void _needIcon(Object? type, Object? value, ApplyResult result) {
    if (type == VaultIconType.custom.dbValue && value != null) {
      result.missingIcons.add(value as String);
    }
  }

  Future<void> _writeItem(
    SyncRecordState s,
    SyncRecordState? local,
    ApplyResult result, {
    required bool exists,
  }) async {
    final c = s.content!;
    final m = s.meta!;
    _noteOrphan(local?.content, c, result);
    _needIcon(c['iconType'], c['iconValue'], result);
    final row = VaultItemsCompanion(
      id: Value(s.id),
      type: Value(c['type']! as int),
      title: Value(c['title']! as String),
      subtitle: Value(c['subtitle'] as String?),
      iconType: Value(c['iconType']! as int),
      iconValue: Value(c['iconValue'] as String?),
      createdAt: Value(c['createdAt']! as int),
      updatedAt: Value(c['updatedAt']! as int),
      encryptedData: Value(
        await FieldEncryptor.encrypt(c['plain']! as String, _fieldKey),
      ),
      categoryId: Value(m['categoryId'] as String?),
      isFavorite: Value(m['isFavorite']! as int),
      sortOrder: Value(m['sortOrder']! as int),
      deletedAt: Value(m['deletedAt'] as int?),
    );
    // 不用 replace：使用次数、最近使用是本机的，不能清零
    if (exists) {
      await _db.patchVaultItem(s.id, row);
    } else {
      await _db.insertVaultItem(row);
    }
  }

  Future<void> _writeCategory(SyncRecordState s, {required bool exists}) async {
    final c = s.content!;
    final m = s.meta!;
    final row = CategoriesCompanion(
      id: Value(s.id),
      name: Value(c['name']! as String),
      icon: Value(c['icon'] as String?),
      colorValue: Value(c['colorValue'] as int?),
      createdAt: Value(c['createdAt']! as int),
      updatedAt: Value(c['updatedAt']! as int),
      parentId: Value(m['parentId'] as String?),
      sortOrder: Value(m['sortOrder']! as int),
    );
    if (exists) {
      await _db.updateCategory(row);
    } else {
      await _db.insertCategory(row);
    }
  }

  Future<void> _writeConflict(SyncRecordState s, ApplyResult result) async {
    final c = s.content!;
    final copy = jsonDecode(c['plain']! as String) as Map;
    _needIcon(copy['iconType'], copy['iconValue'], result);
    result.conflictsChanged = true;
    await _db.into(_db.syncConflicts).insertOnConflictUpdate(
          SyncConflictsCompanion(
            id: Value(s.id),
            itemId: Value(c['itemId']! as String),
            updatedAt: Value(c['updatedAt']! as int),
            encryptedData: Value(
              await FieldEncryptor.encrypt(c['plain']! as String, _fieldKey),
            ),
            editor: Value(s.editor),
          ),
        );
  }

  /// 留下没被采用的一份。两台设备各自合并时算出同样的 ID，不会变成两份。
  Future<void> _saveConflict(SyncRecordState loser, ApplyResult result) async {
    final plain = canonicalJson({
      ...loser.content!,
      'plain': canonicalJson(jsonDecode(loser.content!['plain']! as String)),
    });
    final id = await conflictIdOf(loser.id, loser.content!);
    // 已经有了；或者已经选过一次、删掉了的，不再出现
    final known = await _load(SyncKinds.conflict, id);
    if (known != null && !known.withItem) return;
    _needIcon(loser.content!['iconType'], loser.content!['iconValue'], result);
    result.conflictsChanged = true;
    await _db.into(_db.syncConflicts).insert(
          SyncConflictsCompanion.insert(
            id: id,
            itemId: loser.id,
            encryptedData: await FieldEncryptor.encrypt(plain, _fieldKey),
            updatedAt: loser.content!['updatedAt']! as int,
            editor: Value(loser.editor),
          ),
        );
    await stamp();
    await (_db.update(_db.syncRecords)
          ..where((t) => t.kind.equals(SyncKinds.conflict) & t.id.equals(id)))
        .write(SyncRecordsCompanion(editor: Value(loser.editor)));
  }

  /// 引用的分类不在了就改成无分类；分类互相成了对方的上级就断开。都算本机的改动。
  Future<void> repairReferences() async {
    final categories = await _db.getAllCategories();
    final parents = {for (final c in categories) c.id: c.parentId};
    final items = await _db.getAllVaultItemsIncludingTrash();
    for (final item in items) {
      if (item.categoryId != null && !parents.containsKey(item.categoryId)) {
        await _db.patchVaultItem(
          item.id,
          const VaultItemsCompanion(categoryId: Value(null)),
        );
      }
    }
    for (final id in parents.keys.toList()..sort()) {
      final seen = {id};
      var parent = parents[id];
      while (parent != null && parents.containsKey(parent) && seen.add(parent)) {
        parent = parents[parent];
      }
      if (parent == null) continue;
      if (parents.containsKey(parent) && parent != id) continue;
      parents[id] = null;
      await (_db.update(_db.categories)..where((t) => t.id.equals(id)))
          .write(const CategoriesCompanion(parentId: Value(null)));
    }
  }

  Future<void> _writeRecord(
    int kind,
    String id, {
    required String contentVersion,
    required String metaVersion,
    required int deleted,
    required String? editor,
    int dirty = 0,
  }) =>
      _db.into(_db.syncRecords).insertOnConflictUpdate(
            SyncRecordsCompanion(
              kind: Value(kind),
              id: Value(id),
              contentVersion: Value(contentVersion),
              metaVersion: Value(metaVersion),
              dirty: Value(dirty),
              deleted: Value(deleted),
              editor: Value(editor),
            ),
          );
}

/// 一次读出全部，导出很多条时不用一条条查
class _Rows {
  _Rows(this.records, this.items, this.categories, this.conflicts);

  static Future<_Rows> read(AppDatabase db) async => _Rows(
        {
          for (final r in await db.select(db.syncRecords).get())
            (r.kind, r.id): r,
        },
        {for (final r in await db.select(db.vaultItems).get()) r.id: r},
        {for (final r in await db.select(db.categories).get()) r.id: r},
        {for (final r in await db.select(db.syncConflicts).get()) r.id: r},
      );

  final Map<SyncKey, SyncRecord> records;
  final Map<String, VaultItem> items;
  final Map<String, Category> categories;
  final Map<String, SyncConflict> conflicts;
}
