import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/crypto/field_encryptor.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/tables.dart';
import '../../vault/domain/vault_item_model.dart';
import '../data/sync_store.dart';
import '../data/version_vector.dart';
import 'icon_files.dart';
import 'sync_conflict_service.dart';

const snapshotLifetime = Duration(days: 7);

typedef _Versions = Map<String, List<String>>;

/// 第一次合并前的本机快照。整份用 fieldKey 加密，只留最近一份。
class VaultSnapshots {
  VaultSnapshots({
    required AppDatabase db,
    required Uint8List fieldKey,
    required SyncStore store,
    required IconFiles icons,
  })  : _db = db,
        _fieldKey = fieldKey,
        _store = store,
        _icons = icons;

  final AppDatabase _db;
  final Uint8List _fieldKey;
  final SyncStore _store;
  final IconFiles _icons;

  /// 快照里的图标最多占这么多，超出的不存（撤销后变成默认图标）
  static const _maxIconBytes = 20 * 1024 * 1024;

  Future<SyncSnapshot?> _latest() => (_db.select(_db.syncSnapshots)
        ..orderBy([(t) => OrderingTerm.desc(t.id)])
        ..limit(1))
      .getSingleOrNull();

  /// 可以撤销到什么时候，没有快照是 null。过期的顺手删掉。
  Future<DateTime?> undoUntil(DateTime now) async {
    final cutoff = now.subtract(snapshotLifetime).millisecondsSinceEpoch;
    await (_db.delete(_db.syncSnapshots)
          ..where((t) => t.createdAt.isSmallerOrEqualValue(cutoff)))
        .go();
    // 每次刷新都会查，只读这一列：整份快照可能有几十 MB
    final latest = _db.syncSnapshots.createdAt.max();
    final row = await (_db.selectOnly(_db.syncSnapshots)..addColumns([latest]))
        .getSingle();
    final createdAt = row.read(latest);
    return createdAt == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(createdAt).add(snapshotLifetime);
  }

  Future<void> clear() => _db.delete(_db.syncSnapshots).go();

  /// 合并前调用，和合并在同一个事务里
  Future<void> take({
    required String peerId,
    required String selfId,
    required DateTime now,
  }) async {
    await _store.stamp();
    final items = await _db.select(_db.vaultItems).get();
    final icons = <String, String>{};
    var iconBytes = 0;
    for (final name in await _usedIcons()) {
      final bytes = await _icons.read(name);
      if (bytes == null || iconBytes + bytes.length > _maxIconBytes) continue;
      iconBytes += bytes.length;
      icons[name] = base64Encode(bytes);
    }
    final json = jsonEncode({
      'self': selfId,
      'items': [
        for (final i in items)
          {
            ...i.toJson(),
            // 整份再加密一次，里面放明文：修改主密码时只要换外面这一层
            'encryptedData':
                await FieldEncryptor.decrypt(i.encryptedData, _fieldKey),
          },
      ],
      'categories': [
        for (final c in await _db.select(_db.categories).get()) c.toJson(),
      ],
      'conflicts': [
        for (final c in await _db.select(_db.syncConflicts).get())
          {
            ...c.toJson(),
            'encryptedData':
                await FieldEncryptor.decrypt(c.encryptedData, _fieldKey),
          },
      ],
      'versions': await _versions(),
      'icons': icons,
    });
    await clear();
    await _db.into(_db.syncSnapshots).insert(
          SyncSnapshotsCompanion.insert(
            createdAt: now.millisecondsSinceEpoch,
            peerId: peerId,
            encryptedData: await FieldEncryptor.encrypt(json, _fieldKey),
          ),
        );
  }

  /// 合并完成后调用：合并本身也由本机写入，要和用户之后的改动分开
  Future<void> markMerged() async {
    final row = (await _latest())!;
    final json = jsonDecode(
      await FieldEncryptor.decrypt(row.encryptedData, _fieldKey),
    ) as Map<String, dynamic>;
    json['versions'] = await _versions();
    await (_db.update(_db.syncSnapshots)..where((t) => t.id.equals(row.id)))
        .write(
      SyncSnapshotsCompanion(
        encryptedData: Value(
          await FieldEncryptor.encrypt(jsonEncode(json), _fieldKey),
        ),
      ),
    );
  }

  /// 条目和没选的那几份用的自定义图标。条目的排在前面：放不下时先留它们的
  Future<Set<String>> _usedIcons() async => {
        for (final i in await _db.select(_db.vaultItems).get())
          if (i.iconType == VaultIconType.custom.dbValue)
            if (i.iconValue case final name?) name,
        ...await SyncConflictService(
          db: _db,
          fieldKey: _fieldKey,
          icons: _icons,
        ).referencedIcons(skipUnreadable: true),
      };

  Future<_Versions> _versions() async => {
        for (final r in await _db.select(_db.syncRecords).get())
          '${r.kind}/${r.id}': [r.contentVersion, r.metaVersion],
      };

  /// 恢复到合并前，返回不再用到的图标。调用前要先解除全部配对。
  ///
  /// - 合并带进来的条目删掉，合并前就有的恢复成当时的内容；
  /// - 合并之后在**这台设备上**新增或改过的，留着现在的样子；
  /// - 合并之后在这台设备上彻底删掉的，放回废纸篓；
  /// - 还没选的冲突跟着条目走：恢复的条目配合并前的冲突，在这台设备上选过的不再出现。
  ///
  /// 最后清掉版本记录（见 [SyncStore.resetHistory]）。以后再配对时，和对方不一样的
  /// 条目会当成两边都改过，两份都留，不会用旧内容盖掉对方的，也不会把对方的删掉。
  Future<Set<String>> restore({
    required String selfId,
    required DateTime now,
  }) =>
      _db.transaction(() async {
        await _db.customStatement('PRAGMA defer_foreign_keys = ON;');
        await _store.stamp();
        final row = await _latest();
        if (row == null) return const <String>{};
        final json = jsonDecode(
          await FieldEncryptor.decrypt(row.encryptedData, _fieldKey),
        ) as Map<String, dynamic>;
        final own = {json['self'] as String, selfId};
        final base = (json['versions'] as Map).cast<String, List<dynamic>>();
        final current = await _versions();

        // 这台设备在 [part]（0 内容，1 状态）上有没有新的改动
        bool touched(int kind, String id, int part) {
          final now = current['$kind/$id'];
          if (now == null) return false;
          final then = base['$kind/$id'];
          final before = then == null
              ? VersionVector.empty
              : VersionVector.parse(then[part] as String);
          return VersionVector.parse(now[part]).counters.entries.any(
                (e) =>
                    own.contains(e.key.split('-').first) &&
                    e.value > before[e.key],
              );
        }

        final savedItems = {
          for (final i in json['items'] as List)
            (i as Map)['id'] as String:
                VaultItem.fromJson(i.cast<String, dynamic>()),
        };
        final savedCategories = {
          for (final c in json['categories'] as List)
            (c as Map)['id'] as String:
                Category.fromJson(c.cast<String, dynamic>()),
        };
        final savedConflicts = {
          // 旧格式的快照里没有
          for (final c in json['conflicts'] as List? ?? const [])
            (c as Map)['id'] as String:
                SyncConflict.fromJson(c.cast<String, dynamic>()),
        };
        final icons = (json['icons'] as Map).cast<String, String>();
        final usedIcons = await _usedIcons();

        // 条目
        final nowItems = {
          for (final i in await _db.select(_db.vaultItems).get()) i.id: i,
        };
        final keptContent = <String>{};
        for (final item in nowItems.values) {
          final content = touched(SyncKinds.item, item.id, 0);
          final meta = touched(SyncKinds.item, item.id, 1);
          if (content) keptContent.add(item.id);
          final saved = savedItems[item.id];
          if (saved == null) {
            if (content || meta) continue;
            await _db.deleteVaultItem(item.id);
            continue;
          }
          await _db.patchVaultItem(
            item.id,
            VaultItemsCompanion(
              type: content ? const Value.absent() : Value(saved.type),
              title: content ? const Value.absent() : Value(saved.title),
              subtitle: content ? const Value.absent() : Value(saved.subtitle),
              iconType: content ? const Value.absent() : Value(saved.iconType),
              iconValue:
                  content ? const Value.absent() : Value(saved.iconValue),
              createdAt:
                  content ? const Value.absent() : Value(saved.createdAt),
              updatedAt:
                  content ? const Value.absent() : Value(saved.updatedAt),
              encryptedData: content
                  ? const Value.absent()
                  : Value(
                      await FieldEncryptor.encrypt(
                        saved.encryptedData,
                        _fieldKey,
                      ),
                    ),
              categoryId: meta ? const Value.absent() : Value(saved.categoryId),
              isFavorite: meta ? const Value.absent() : Value(saved.isFavorite),
              sortOrder: meta ? const Value.absent() : Value(saved.sortOrder),
              // 合并后改过内容的，不能又放回废纸篓
              deletedAt: meta || (content && saved.deletedAt != null)
                  ? const Value.absent()
                  : Value(saved.deletedAt),
            ),
          );
        }
        for (final saved in savedItems.values) {
          if (nowItems.containsKey(saved.id)) continue;
          await _db.into(_db.vaultItems).insert(
                saved.copyWith(
                  encryptedData: await FieldEncryptor.encrypt(
                    saved.encryptedData,
                    _fieldKey,
                  ),
                  deletedAt: touched(SyncKinds.item, saved.id, 0)
                      ? Value(saved.deletedAt ?? now.millisecondsSinceEpoch)
                      : Value(saved.deletedAt),
                ),
              );
        }

        // 分类：还有条目或子分类在用的不能删
        final nowCategories = {
          for (final c in await _db.select(_db.categories).get()) c.id: c,
        };
        final used = <String>{};
        void use(String? id) {
          while (id != null && used.add(id)) {
            id = nowCategories[id]?.parentId;
          }
        }

        for (final i in await _db.select(_db.vaultItems).get()) {
          use(i.categoryId);
        }
        for (final c in nowCategories.values) {
          if (touched(SyncKinds.category, c.id, 0) ||
              touched(SyncKinds.category, c.id, 1)) {
            use(c.id);
          }
        }
        for (final c in nowCategories.values) {
          final saved = savedCategories[c.id];
          if (saved == null) {
            if (!used.contains(c.id)) await _db.deleteCategory(c.id);
          } else if (!touched(SyncKinds.category, c.id, 0) &&
              !touched(SyncKinds.category, c.id, 1)) {
            await _db.updateCategory(saved.toCompanion(false));
          }
        }
        for (final saved in savedCategories.values) {
          if (nowCategories.containsKey(saved.id)) continue;
          await _db.into(_db.categories).insert(saved);
        }

        // 恢复成合并前内容的条目，合并后才有的冲突不用留了
        final nowConflicts = <String>{};
        for (final c in await _db.select(_db.syncConflicts).get()) {
          nowConflicts.add(c.id);
          if (keptContent.contains(c.itemId) ||
              savedConflicts.containsKey(c.id)) {
            continue;
          }
          await (_db.delete(_db.syncConflicts)..where((t) => t.id.equals(c.id)))
              .go();
        }
        for (final saved in savedConflicts.values) {
          if (nowConflicts.contains(saved.id) ||
              keptContent.contains(saved.itemId) ||
              !savedItems.containsKey(saved.itemId)) {
            continue;
          }
          // 条目被彻底删掉时冲突是跟着没的，不是用户选过了
          if (nowItems.containsKey(saved.itemId) &&
              touched(SyncKinds.conflict, saved.id, 0)) {
            continue;
          }
          await _db.into(_db.syncConflicts).insert(
                saved.copyWith(
                  encryptedData: await FieldEncryptor.encrypt(
                    saved.encryptedData,
                    _fieldKey,
                  ),
                ),
              );
        }

        // 合并后换掉、选掉的图标已经没人用了，不写回来：以后没有地方再清理它
        final needed = await _usedIcons();
        for (final e in icons.entries) {
          if (needed.contains(e.key) && !await _icons.exists(e.key)) {
            await _icons.save(e.key, base64Decode(e.value));
          }
        }
        await _store.repairReferences();
        await clear();
        await _store.resetHistory();
        return usedIcons.difference(await _usedIcons());
      });
}
