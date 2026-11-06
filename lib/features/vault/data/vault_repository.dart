import 'dart:ui';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:uuid/uuid.dart';

import '../../../core/crypto/field_encryptor.dart';
import '../../../core/database/app_database.dart';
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

  /// 保存编辑。不写 createdAt 和使用统计：[item] 是打开编辑页时的快照，
  /// 写回去会让这期间的使用记录丢失。
  Future<void> update(VaultItemModel item, String plainJson) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final encryptedData = await FieldEncryptor.encrypt(plainJson, _fieldKey);
    final old = await (_db.select(_db.vaultItems)
          ..where((t) => t.id.equals(item.id)))
        .getSingleOrNull();

    await _db.patchVaultItem(
      item.id,
      VaultItemsCompanion(
        categoryId: Value(item.categoryId),
        type: Value(item.type.dbValue),
        title: Value(item.title),
        subtitle: Value(item.subtitle),
        isFavorite: Value(item.isFavorite ? 1 : 0),
        encryptedData: Value(encryptedData),
        updatedAt: Value(now),
        iconType: Value(item.iconType.dbValue),
        iconValue: Value(item.iconValue),
      ),
    );
    // 换图后旧文件不再被引用，留着就是磁盘上的明文残留
    if (old != null &&
        (item.iconType != VaultIconType.custom ||
            item.iconValue != old.iconValue)) {
      await _deleteIconFile(old);
    }
    onChanged?.call();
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

  /// 彻底删除单条（废纸篓中永久删除），同时清理自定义图标文件
  Future<void> deletePermanently(String id) async {
    // 先检查是否有自定义图标需要清理
    final row = await (_db.select(_db.vaultItems)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    await _db.deleteVaultItem(id);
    if (row != null) await _deleteIconFile(row);
    onChanged?.call();
  }

  /// 删除 [row] 的自定义图标文件。文件是附属品，删不掉不能拦住条目本身的操作。
  Future<void> _deleteIconFile(VaultItem row) async {
    if (row.iconType != VaultIconType.custom.dbValue || row.iconValue == null) {
      return;
    }
    try {
      await IconStorage.delete(row.iconValue!);
    } catch (e) {
      debugPrint('Deleting icon file failed: ${e.runtimeType}');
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

    var purged = 0;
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
      if (row.iconType == VaultIconType.custom.dbValue &&
          row.iconValue != null) {
        try {
          await IconStorage.delete(row.iconValue!);
        } catch (_) {
          // 单个图标删除失败不阻塞清理
        }
      }
    }
    if (purged > 0) onChanged?.call();
    return purged;
  }

  /// 清空废纸篓（同时清理自定义图标文件，避免明文残留）
  Future<void> emptyTrash() async {
    final trashed = await (_db.select(_db.vaultItems)
          ..where((t) => t.deletedAt.isNotNull()))
        .get();
    for (final row in trashed) {
      if (row.iconType == VaultIconType.custom.dbValue &&
          row.iconValue != null) {
        try {
          await IconStorage.delete(row.iconValue!);
        } catch (_) {
          // 单个图标删除失败不阻塞清空操作
        }
      }
    }
    await _db.emptyTrash();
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
