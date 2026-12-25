import 'dart:convert';

import 'package:cryptography/cryptography.dart' show Sha256;
import 'package:drift/drift.dart';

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
  int conflicts = 0;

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
        final rows = await (_db.select(_db.syncRecords)
              ..where((t) => t.dirty.isBiggerThanValue(0)))
            .get();
        for (final r in rows) {
          String next(String version, bool changed) => changed
              ? VersionVector.parse(version).bump(deviceId).encode()
              : version;
          await _writeRecord(
            r.kind,
            r.id,
            contentVersion: next(r.contentVersion, r.dirty & 1 != 0),
            metaVersion: next(r.metaVersion, r.dirty & 2 != 0),
            deleted: r.deleted == 1,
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
  Future<List<SyncRecordState>> export(Iterable<SyncKey> keys) =>
      _db.transaction(() async {
        await stamp();
        return [
          for (final (kind, id) in keys)
            if (await _load(kind, id) case final state?) state,
        ];
      });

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
          await _save(merged.state, local, result, metaDirty: merged.metaChanged);
          if (merged.loser != null) {
            await _saveConflict(merged.loser!);
            result.conflicts++;
          }
        }
        await _repairReferences();
        return result;
      });

  static int _applyOrder(int kind) =>
      kind == SyncKinds.category ? 0 : (kind == SyncKinds.item ? 1 : 2);

  // ── 读 ────────────────────────────────────────────────────────

  Future<SyncRecordState?> _load(int kind, String id) async {
    final r = await (_db.select(_db.syncRecords)
          ..where((t) => t.kind.equals(kind) & t.id.equals(id)))
        .getSingleOrNull();
    if (r == null) return null;
    Fields? content;
    Fields? meta;
    if (r.deleted == 0) {
      switch (kind) {
        case SyncKinds.item:
          final row = await (_db.select(_db.vaultItems)
                ..where((t) => t.id.equals(id)))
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
          final row = await (_db.select(_db.categories)
                ..where((t) => t.id.equals(id)))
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
          final row = await (_db.select(_db.syncConflicts)
                ..where((t) => t.id.equals(id)))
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
    );
  }

  // ── 写 ────────────────────────────────────────────────────────

  Future<void> _save(
    SyncRecordState state,
    SyncRecordState? local,
    ApplyResult result, {
    bool metaDirty = false,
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
          await _writeConflict(state, exists: exists);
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
      deleted: state.deleted,
      editor: state.editor,
      dirty: metaDirty ? 2 : 0,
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
        await _db.deleteVaultItem(id);
        result.changed++;
      case SyncKinds.category:
        // 引用它的条目和子分类由 _repairReferences 处理
        await _db.deleteCategory(id);
        result.changed++;
      case SyncKinds.conflict:
        await (_db.delete(_db.syncConflicts)..where((t) => t.id.equals(id)))
            .go();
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

  Future<void> _writeItem(
    SyncRecordState s,
    SyncRecordState? local,
    ApplyResult result, {
    required bool exists,
  }) async {
    final c = s.content!;
    final m = s.meta!;
    _noteOrphan(local?.content, c, result);
    if (c['iconType'] == VaultIconType.custom.dbValue &&
        c['iconValue'] != null) {
      result.missingIcons.add(c['iconValue']! as String);
    }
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

  Future<void> _writeConflict(SyncRecordState s, {required bool exists}) async {
    final c = s.content!;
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
  Future<void> _saveConflict(SyncRecordState loser) async {
    final plain = canonicalJson({
      ...loser.content!,
      'plain': canonicalJson(jsonDecode(loser.content!['plain']! as String)),
    });
    final hash = await Sha256().hash(utf8.encode('${loser.id}|$plain'));
    final id = hash.bytes
        .take(16)
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    // 已经选过一次、删掉了的不再出现
    if (await _load(SyncKinds.conflict, id) != null) return;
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
  Future<void> _repairReferences() async {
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
    required bool deleted,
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
              deleted: Value(deleted ? 1 : 0),
              editor: Value(editor),
            ),
          );
}
