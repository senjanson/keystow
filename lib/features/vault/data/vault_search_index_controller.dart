import 'package:flutter/foundation.dart' show debugPrint;

import '../domain/vault_item_model.dart';
import '../domain/vault_search_index.dart';
import 'vault_repository.dart';

/// 维护内存里的搜索索引：解锁后建，条目变化时只重新解密变了的条目，锁定时丢掉。
///
/// 索引里是解密后的明文（用户名、备注等），只能活在一次解锁里：
/// 创建它的 provider 随仓库在锁定时销毁，并调用 [dispose] 清空。
class VaultSearchIndexController {
  final VaultRepository _repo;
  final VaultSearchIndex _index = VaultSearchIndex();
  Future<void> _pending = Future<void>.value();
  bool _disposed = false;

  /// 变化的条目超过这个数就整库读一次，比一条条查快
  static const _bulkThreshold = 20;

  VaultSearchIndexController(this._repo);

  VaultSearchIndex get index => _index;

  /// 让索引跟上 [items]。按调用顺序串行执行，返回这次同步完成的 Future；
  /// 同步失败不会抛出，失败的条目按标题和副标题索引。
  Future<void> sync(List<VaultItemModel> items) {
    final next = _pending.then((_) => _syncNow(items));
    _pending = next.catchError((Object e) {
      debugPrint('Search index sync failed: ${e.runtimeType}');
    });
    return _pending;
  }

  /// 在 [order]（列表里的条目 id，按显示顺序）里搜索，见 [VaultSearchIndex.search]
  List<String> search(String query, List<String> order) =>
      _disposed ? const [] : _index.search(query, order);

  Future<void> _syncNow(List<VaultItemModel> items) async {
    if (_disposed) return;
    _index.retainOnly({for (final i in items) i.id});
    final stale = [
      for (final i in items)
        if (!_index.isFresh(i.id, i.updatedAt)) i,
    ];
    if (stale.isEmpty) return;

    if (stale.length > _bulkThreshold) {
      try {
        final details = await _repo.getAllDetails();
        if (_disposed) return;
        final byId = {for (final d in details) d.item.id: d};
        for (final item in stale) {
          final detail = byId[item.id];
          _index.put(
            item.id,
            item.updatedAt,
            detail == null
                ? VaultSearchDocument.fromModel(item)
                : VaultSearchDocument.fromDetail(detail),
          );
        }
        return;
      } catch (e) {
        // 有一条解不开整批就失败，退回一条条读
        debugPrint('Search index bulk load failed: ${e.runtimeType}');
        if (_disposed) return;
      }
    }

    for (final item in stale) {
      VaultSearchDocument doc;
      try {
        final detail = await _repo.getDetail(item.id);
        doc = detail == null
            ? VaultSearchDocument.fromModel(item)
            : VaultSearchDocument.fromDetail(detail);
      } catch (e) {
        // 只记类型：解析失败的异常文本可能带着解密后的内容
        debugPrint('Search index skipped an item: ${e.runtimeType}');
        doc = VaultSearchDocument.fromModel(item);
      }
      if (_disposed) return;
      _index.put(item.id, item.updatedAt, doc);
    }
  }

  /// 锁定时调用：丢掉索引里的明文，之后的同步和搜索都不再做事
  void dispose() {
    _disposed = true;
    _index.clear();
  }
}
