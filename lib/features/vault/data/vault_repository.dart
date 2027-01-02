import 'dart:convert';
import 'dart:ui';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:uuid/uuid.dart';

import '../../../core/crypto/field_encryptor.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/tables.dart' show SyncKinds;
import '../../sync/data/sync_merge.dart'
    show canonicalJson, conflictIdOf, customIconOf;
import '../domain/vault_item_edit_merge.dart';
import '../domain/vault_item_model.dart';
import 'icon_storage.dart';

const _uuid = Uuid();

class VaultRepository {
  final AppDatabase _db;
  final Uint8List _fieldKey;

  /// 数据变更回调（create / update / delete / toggleFavorite 后触发）
  VoidCallback? onChanged;

  VaultRepository({required AppDatabase db, required Uint8List fieldKey})
    : _db = db,
      _fieldKey = fieldKey;

  /// 暴露底层数据库（供备份服务等基础设施直接操作表/事务；普通业务代码请勿使用）
  AppDatabase get db => _db;

  /// 暴露字段加密密钥（供备份服务等基础设施复用，不得对外传递）
  Uint8List get fieldKey => _fieldKey;

  // ── 私有转换 ─────────────────────────────────────────────────────

  VaultItemModel _toModel(VaultItem row) => VaultItemModel(
    id: row.id,
    categoryId: row.categoryId,
    type: VaultItemTypeX.fromDb(row.type),
    title: row.title,
    subtitle: row.subtitle,
    isFavorite: row.isFavorite == 1,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
    lastUsedAt: row.lastUsedAt,
    useCount: row.useCount,
    deletedAt: row.deletedAt,
    iconType: VaultIconTypeX.fromDb(row.iconType),
    iconValue: row.iconValue,
  );

  Future<VaultItemDetail> _toDetail(VaultItem row) async {
    final model = _toModel(row);
    final plainJson = await FieldEncryptor.decrypt(row.encryptedData, _fieldKey);
    return VaultItemDetail.fromDecryptedJson(model, plainJson);
  }

  // ── 读取（流） ─────────────────────────────────────────────────

  Stream<List<VaultItemModel>> watchAll() =>
      _db.watchAllVaultItems().map((rows) => rows.map(_toModel).toList());

  // ── 读取（单次） ──────────────────────────────────────────────

  Future<List<VaultItemModel>> getAll() async {
    final rows = await _db.getAllVaultItems();
    return rows.map(_toModel).toList();
  }

  Future<List<VaultItemModel>> search(String query) async {
    final rows = await _db.searchItems(query);
    return rows.map(_toModel).toList();
  }

  Future<VaultItemDetail?> getDetail(String id) async {
    final row = await (_db.select(_db.vaultItems)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (row == null) return null;
    return _toDetail(row);
  }

  /// 一次性读取所有条目并解密（供备份导出用）
  ///
  /// 相比循环调用 [getDetail]，只做一次 DB 查询，消除 N+1；
  /// 解密串行执行避免在低端设备上同时占满 CPU。
  ///
  /// [includeTrash] 为 true 时同时返回废纸篓中的条目，供备份导出使用。
  Future<List<VaultItemDetail>> getAllDetails({bool includeTrash = false}) async {
    final rows = includeTrash
        ? await _db.getAllVaultItemsIncludingTrash()
        : await _db.getAllVaultItems();
    final results = <VaultItemDetail>[];
    for (final row in rows) {
      results.add(await _toDetail(row));
    }
    return results;
  }

  // ── 写入 ──────────────────────────────────────────────────────

  Future<VaultItemModel> create(
    VaultItemModel item,
    String plainJson, {
    bool preserveMetadata = false,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = item.id.isEmpty ? _uuid.v4() : item.id;
    final encryptedData = await FieldEncryptor.encrypt(plainJson, _fieldKey);
    final createdAt = preserveMetadata ? item.createdAt : now;
    final updatedAt = preserveMetadata ? item.updatedAt : now;
    final lastUsedAt = preserveMetadata ? item.lastUsedAt : null;
    final useCount = preserveMetadata ? item.useCount : 0;

    await _db.insertVaultItem(
      VaultItemsCompanion(
        id: Value(id),
        categoryId: Value(item.categoryId),
        type: Value(item.type.dbValue),
        title: Value(item.title),
        subtitle: Value(item.subtitle),
        isFavorite: Value(item.isFavorite ? 1 : 0),
        encryptedData: Value(encryptedData),
        createdAt: Value(createdAt),
        updatedAt: Value(updatedAt),
        lastUsedAt: Value(lastUsedAt),
        useCount: Value(useCount),
        iconType: Value(item.iconType.dbValue),
        iconValue: Value(item.iconValue),
      ),
    );

    onChanged?.call();
    return item.copyWith(
      id: id,
      createdAt: createdAt,
      updatedAt: updatedAt,
      lastUsedAt: lastUsedAt,
      useCount: useCount,
    );
  }

  /// 保存编辑，返回实际存下的条目。不写 createdAt 和使用统计：[item] 是打开编辑页时的
  /// 快照，写回去会让这期间的使用记录丢失。
  ///
  /// [base] 是打开编辑页时的完整内容。编辑期间条目可能被同步改过，给了 [base] 就只写
  /// 用户改过的地方（见 [mergeVaultItemEdit]）；被移进废纸篓或彻底删除的，保存后又回到
  /// 列表里，和同步时“改过的优先于删除”一致。
  ///
  /// 什么都没改就点保存时不写库，否则会盖掉别的设备上真正的改动、让删掉的又回来；
  /// 条目已经被彻底删除的话返回 null。
  ///
  /// 比较时不算首尾空白，因为表单会自动去掉。[textChanged] 为 true 表示用户自己动过
  /// 输入框里的文字，只改了空白也要存。
  Future<VaultItemModel?> update(
    VaultItemModel item,
    String plainJson, {
    VaultItemDetail? base,
    bool textChanged = false,
  }) async {
    final (saved, orphan, written) = await _db.transaction(() async {
      final old = await (_db.select(_db.vaultItems)
            ..where((t) => t.id.equals(item.id)))
          .getSingleOrNull();
      final now = DateTime.now().millisecondsSinceEpoch;
      // 同步靠更新时间判断内容有没有变、谁更新，一定要比原来的大（对方的时钟可能更快）
      final updatedAt =
          old != null && old.updatedAt >= now ? old.updatedAt + 1 : now;
      var model = item.copyWith(updatedAt: updatedAt);
      var plain = plainJson;
      VaultItemDetail? other;
      if (base != null) {
        final merge = mergeVaultItemEdit(
          base: base,
          edited: VaultItemDetail.fromDecryptedJson(model, plainJson),
          current: old == null ? base : await _toDetail(old),
          now: now,
          textChanged: textChanged,
        );
        if (!merge.contentEdited && !merge.metaEdited) {
          return (old == null ? null : _toModel(old), null, false);
        }
        model = await _dropMissingReferences(merge.merged.item, old);
        if (!merge.contentEdited && old != null) {
          // 只改了分类或收藏，内容不能算改过：另一台刚改的密码会被这里的旧密码盖掉
          await _db.patchVaultItem(
            old.id,
            VaultItemsCompanion(
              categoryId: Value(model.categoryId),
              isFavorite: Value(model.isFavorite ? 1 : 0),
              deletedAt: const Value(null),
            ),
          );
          return (model, null, true);
        }
        model = model.copyWith(updatedAt: updatedAt);
        plain = merge.merged.toEncryptedJson();
        other = merge.other;
      }

      final row = VaultItemsCompanion(
        categoryId: Value(model.categoryId),
        type: Value(model.type.dbValue),
        title: Value(model.title),
        subtitle: Value(model.subtitle),
        isFavorite: Value(model.isFavorite ? 1 : 0),
        encryptedData: Value(await FieldEncryptor.encrypt(plain, _fieldKey)),
        updatedAt: Value(updatedAt),
        iconType: Value(model.iconType.dbValue),
        iconValue: Value(model.iconValue),
        deletedAt: base == null ? const Value.absent() : const Value(null),
      );
      if (old == null && base != null) {
        await _db.insertVaultItem(
          row.copyWith(
            id: Value(model.id),
            createdAt: Value(model.createdAt),
            lastUsedAt: Value(model.lastUsedAt),
            useCount: Value(model.useCount),
          ),
        );
      } else {
        // 要在写条目之前：写了之后就查不到库里那份是哪台设备改的
        if (other != null) await _saveConflict(other);
        await _db.patchVaultItem(model.id, row);
      }

      // 换图后旧文件可能没人用了，留着就是磁盘上的明文残留
      return (model, old == null ? null : _iconOf(old), true);
    });
    if (orphan != null && orphan != _iconOfModel(saved)) {
      await deleteUnusedIcons({orphan});
    }
    if (written) onChanged?.call();
    return saved;
  }

  /// 编辑期间分类可能被删掉了；条目被彻底删除时图标文件也跟着删了。
  Future<VaultItemModel> _dropMissingReferences(
    VaultItemModel model,
    VaultItem? old,
  ) async {
    final categoryId = model.categoryId;
    if (categoryId != null) {
      final category = await (_db.select(_db.categories)
            ..where((t) => t.id.equals(categoryId)))
          .getSingleOrNull();
      if (category == null) model = model.copyWith(categoryId: null);
    }
    if (old == null && model.iconType == VaultIconType.custom) {
      final icon = model.iconValue;
      if (icon == null || !await (await IconStorage.getFile(icon)).exists()) {
        model = model.copyWith(iconType: VaultIconType.auto, iconValue: null);
      }
    }
    return model;
  }

  /// 保存编辑时两边都改了同一处：把没采用的那份放进“两边都改过”，由用户选。
  /// 内容的格式与 SyncStore 合并时留下的一样。
  Future<void> _saveConflict(VaultItemDetail other) async {
    final item = other.item;
    final content = {
      'type': item.type.dbValue,
      'title': item.title,
      'subtitle': item.subtitle,
      'iconType': item.iconType.dbValue,
      'iconValue': item.iconValue,
      'createdAt': item.createdAt,
      'updatedAt': item.updatedAt,
      'plain': canonicalJson(jsonDecode(other.toEncryptedJson())),
    };
    final plain = canonicalJson(content);
    final id = await conflictIdOf(item.id, content);
    Future<SyncRecord?> record(int kind, String id) =>
        (_db.select(_db.syncRecords)
              ..where((t) => t.kind.equals(kind) & t.id.equals(id)))
            .getSingleOrNull();
    // 跟着条目一起删掉的（2）可以再有，用户选过的（1）不行
    final known = await record(SyncKinds.conflict, id);
    if (known != null && known.deleted != 2) return;
    final source = await record(SyncKinds.item, item.id);
    // 还没盖版本号的是本机改的，记录里的设备是更早的那一次
    final editor =
        source == null || source.dirty & 1 != 0 ? null : source.editor;
    await _db.into(_db.syncConflicts).insert(
          SyncConflictsCompanion.insert(
            id: id,
            itemId: item.id,
            encryptedData: await FieldEncryptor.encrypt(plain, _fieldKey),
            updatedAt: item.updatedAt,
            editor: Value(editor),
          ),
        );
    // 只标状态改过：标内容的话，盖版本号时修改的设备会变成本机
    await (_db.update(_db.syncRecords)
          ..where((t) => t.kind.equals(SyncKinds.conflict) & t.id.equals(id)))
        .write(
      SyncRecordsCompanion(dirty: const Value(2), editor: Value(editor)),
    );
  }

  /// 软删除：移入废纸篓
  Future<void> delete(String id) async {
    await _db.softDeleteVaultItem(id);
    onChanged?.call();
  }

  // ── 废纸篓 ────────────────────────────────────────────────────────

  Stream<List<VaultItemModel>> watchTrash() =>
      _db.watchTrashedItems().map((rows) => rows.map(_toModel).toList());

  /// 从废纸篓恢复条目
  Future<void> restore(String id) async {
    await _db.restoreVaultItem(id);
    onChanged?.call();
  }

  /// 彻底删除废纸篓里的一条，同时清理自定义图标文件。确认框开着时可能被另一台设备
  /// 恢复了，已经不在废纸篓里的不删，返回 false。
  Future<bool> deletePermanently(String id) async {
    final (deleted, icons) = await _db.transaction(() async {
      final row = await (_db.select(_db.vaultItems)
            ..where((t) => t.id.equals(id) & t.deletedAt.isNotNull()))
          .getSingleOrNull();
      if (row == null) return (null, const <String>{});
      final icons = (await _conflictIcons())[id] ?? const <String>{};
      await _db.deleteVaultItem(id);
      return (row, icons);
    });
    if (deleted == null) return false;
    await deleteUnusedIcons({_iconOf(deleted), ...icons});
    onChanged?.call();
    return true;
  }

  static String? _iconOf(VaultItem row) =>
      row.iconType == VaultIconType.custom.dbValue ? row.iconValue : null;

  static String? _iconOfModel(VaultItemModel? item) =>
      item?.iconType == VaultIconType.custom ? item?.iconValue : null;

  /// 各个条目没选的那几份用的自定义图标。条目彻底删除时它们跟着删掉，要在那之前取
  Future<Map<String, Set<String>>> _conflictIcons() async {
    final out = <String, Set<String>>{};
    for (final c in await _db.select(_db.syncConflicts).get()) {
      try {
        final icon = customIconOf(
          jsonDecode(await FieldEncryptor.decrypt(c.encryptedData, _fieldKey))
              as Map,
        );
        if (icon != null) (out[c.itemId] ??= {}).add(icon);
        // 读不出来的一份不能拦住删除。格式不对时抛的可能是 TypeError
        // ignore: avoid_catches_without_on_clauses
      } catch (e) {
        debugPrint('Reading conflict icon failed: ${e.runtimeType}');
      }
    }
    return out;
  }

  /// 删除 [names] 里已经没有条目、也没有“没选的那份”在用的图标文件。要在改动提交之后
  /// 调用。文件是附属品，删不掉不能拦住条目本身的操作。
  Future<void> deleteUnusedIcons(Set<String?> names) async {
    final candidates = names.nonNulls.toSet();
    if (candidates.isEmpty) return;
    final Set<String> used;
    try {
      used = {
        for (final i in await _db.getAllVaultItemsIncludingTrash())
          if (_iconOf(i) case final name?) name,
        for (final icons in (await _conflictIcons()).values) ...icons,
      };
      // 锁定时数据库已经关了，抛的是 StateError
      // ignore: avoid_catches_without_on_clauses
    } catch (e) {
      debugPrint('Checking icon use failed: ${e.runtimeType}');
      return;
    }
    // 刚好锁定了：密钥已经清零，副本读不出来，不知道还有没有在用，留着
    if (_fieldKey.every((b) => b == 0)) return;
    for (final name in candidates.difference(used)) {
      try {
        await IconStorage.delete(name);
      } catch (e) {
        debugPrint('Deleting icon file failed: ${e.runtimeType}');
      }
    }
  }

  /// 彻底删除在废纸篓里超过 [retention] 的条目（废纸篓页面向用户承诺了 30 天清除），
  /// 返回删除的条数。
  Future<int> purgeExpiredTrash({
    Duration retention = const Duration(days: 30),
  }) async {
    final cutoff = DateTime.now().subtract(retention).millisecondsSinceEpoch;
    final expired = await (_db.select(_db.vaultItems)
          ..where((t) => t.deletedAt.isSmallerThanValue(cutoff)))
        .get();
    if (expired.isEmpty) return 0;
    final icons = await _conflictIcons();

    var purged = 0;
    final gone = <String?>{};
    for (final row in expired) {
      // 上面查询之后用户可能已恢复这一条，删除时要再判断一次
      final deleted = await (_db.delete(_db.vaultItems)
            ..where(
              (t) =>
                  t.id.equals(row.id) & t.deletedAt.isSmallerThanValue(cutoff),
            ))
          .go();
      if (deleted == 0) continue;
      purged++;
      gone.addAll([_iconOf(row), ...?icons[row.id]]);
    }
    await deleteUnusedIcons(gone);
    if (purged > 0) onChanged?.call();
    return purged;
  }

  /// 清空废纸篓（同时清理自定义图标文件，避免明文残留）
  Future<void> emptyTrash() async {
    // 放在一个事务里：查完到删之间被恢复的条目不会被删，它的图标也要留着
    final (trashed, icons) = await _db.transaction(() async {
      final rows = await (_db.select(_db.vaultItems)
            ..where((t) => t.deletedAt.isNotNull()))
          .get();
      final icons = await _conflictIcons();
      await _db.emptyTrash();
      return (rows, icons);
    });
    await deleteUnusedIcons({
      for (final row in trashed) ...[_iconOf(row), ...?icons[row.id]],
    });
    onChanged?.call();
  }

  Future<void> toggleFavorite(VaultItemModel item) async {
    await (_db.update(_db.vaultItems)..where((t) => t.id.equals(item.id))).write(
      VaultItemsCompanion(isFavorite: Value(item.isFavorite ? 0 : 1)),
    );
    onChanged?.call();
  }

  /// 记录使用：更新 lastUsedAt 和 useCount（打开详情/复制字段时调用）
  /// 注意：不触发 onChanged，避免每次查看都触发自动备份
  Future<void> recordUsage(String id) => _db.incrementUseCount(id);
}
