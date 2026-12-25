import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/database/tables.dart';
import 'version_vector.dart';

typedef Fields = Map<String, Object?>;

/// 一条数据同步时的完整状态。彻底删除的只有版本，没有 [content] 和 [meta]。
@immutable
class SyncRecordState {
  const SyncRecordState({
    required this.kind,
    required this.id,
    required this.contentVersion,
    required this.metaVersion,
    this.content,
    this.meta,
    this.editor,
  });

  factory SyncRecordState.fromJson(Map<String, dynamic> j) => SyncRecordState(
        kind: j['k'] as int,
        id: j['id'] as String,
        contentVersion: VersionVector.fromJson(j['cv'] as Map<String, dynamic>),
        metaVersion: VersionVector.fromJson(j['mv'] as Map<String, dynamic>),
        content: (j['c'] as Map?)?.cast<String, Object?>(),
        meta: (j['m'] as Map?)?.cast<String, Object?>(),
        editor: j['e'] as String?,
      );

  final int kind;
  final String id;
  final VersionVector contentVersion;
  final VersionVector metaVersion;
  final Fields? content;
  final Fields? meta;
  final String? editor;

  bool get deleted => content == null;

  bool isSeenBy(SyncRecordState other) =>
      contentVersion.isSeenBy(other.contentVersion) &&
      metaVersion.isSeenBy(other.metaVersion);

  Map<String, Object?> toJson() => {
        'k': kind,
        'id': id,
        'cv': contentVersion.toJson(),
        'mv': metaVersion.toJson(),
        if (content != null) 'c': content,
        if (meta != null) 'm': meta,
        if (editor != null) 'e': editor,
      };
}

@immutable
class MergeResult {
  const MergeResult(this.state, {this.metaChanged = false, this.loser});

  final SyncRecordState state;

  /// 结果和两边都不一样（比如一边收藏、一边换分类），要当成本机的新改动再传出去，
  /// 否则版本相同、内容却不同
  final bool metaChanged;

  /// 两边都改过内容时没被采用的那一份
  final SyncRecordState? loser;
}

/// 键排好序再编码。条目的加密内容是 JSON 字符串，字段顺序可能不同，先解开。
String canonicalJson(Object? value) {
  Object? normalize(Object? v) => switch (v) {
        Map() => {
            for (final k in v.keys.cast<String>().toList()..sort())
              k: normalize(v[k]),
          },
        List() => [for (final e in v) normalize(e)],
        _ => v,
      };
  return jsonEncode(normalize(value));
}

/// 用户看得到的内容，不含时间
String contentIdentity(Fields content) => canonicalJson({
      for (final e in content.entries)
        if (e.key != 'updatedAt' && e.key != 'createdAt')
          e.key: e.key == 'plain' ? jsonDecode(e.value! as String) : e.value,
    });

/// 合并同一条数据的两个版本。两台设备各自合并，结果必须相同，所以每个选择都只看
/// 数据本身，不看哪边是本机。
MergeResult mergeRecord(SyncRecordState local, SyncRecordState remote) {
  assert(local.kind == remote.kind && local.id == remote.id);
  if (remote.isSeenBy(local)) return MergeResult(local);
  if (local.isSeenBy(remote)) return MergeResult(remote);

  final cv = local.contentVersion.merge(remote.contentVersion);
  final mv = local.metaVersion.merge(remote.metaVersion);
  SyncRecordState build(SyncRecordState content, Fields? meta) =>
      SyncRecordState(
        kind: local.kind,
        id: local.id,
        contentVersion: cv,
        metaVersion: mv,
        content: content.content,
        meta: meta,
        editor: content.editor,
      );

  // 一边彻底删除，另一边有它没见过的改动：保留改过的
  if (local.deleted || remote.deleted) {
    final deleted = local.deleted ? local : remote;
    final alive = local.deleted ? remote : local;
    // 冲突副本的内容不会变，没见过的版本只是对方自己也生成了一份。选过了就是选过了
    final kept = local.kind == SyncKinds.conflict ? deleted : alive;
    return MergeResult(build(kept, kept.meta));
  }

  final content = _pickContent(local, remote);
  final meta = _mergeMeta(local, remote);
  final changed = !mapEquals(meta, local.meta) && !mapEquals(meta, remote.meta);
  // 版本已经包含了对方的状态，但取的是另一个值，同样要当成新改动
  final order = local.metaVersion.compareTo(remote.metaVersion);
  final stale = switch (order) {
    VersionOrder.after || VersionOrder.equal => !mapEquals(meta, local.meta),
    VersionOrder.before => !mapEquals(meta, remote.meta),
    VersionOrder.concurrent => false,
  };
  return MergeResult(
    build(content.winner, meta),
    metaChanged: changed || stale,
    loser: content.loser,
  );
}

({SyncRecordState winner, SyncRecordState? loser}) _pickContent(
  SyncRecordState a,
  SyncRecordState b,
) {
  switch (a.contentVersion.compareTo(b.contentVersion)) {
    case VersionOrder.equal:
    case VersionOrder.after:
      return (winner: a, loser: null);
    case VersionOrder.before:
      return (winner: b, loser: null);
    case VersionOrder.concurrent:
      final ta = a.content!['updatedAt']! as int;
      final tb = b.content!['updatedAt']! as int;
      final order = ta != tb
          ? ta.compareTo(tb)
          : canonicalJson(a.content).compareTo(canonicalJson(b.content));
      final winner = order >= 0 ? a : b;
      final loser = order >= 0 ? b : a;
      // 分类改名撞上了就用较晚的，不值得让用户选
      final same = a.kind != SyncKinds.item ||
          contentIdentity(a.content!) == contentIdentity(b.content!);
      return (winner: winner, loser: same ? null : loser);
  }
}

Fields? _mergeMeta(SyncRecordState a, SyncRecordState b) {
  final order = a.metaVersion.compareTo(b.metaVersion);
  if (order == VersionOrder.equal) return a.meta;

  Fields result;
  if (order == VersionOrder.concurrent) {
    // 状态没有修改时间，按固定的规则选
    result = {
      for (final key in {...?a.meta?.keys, ...?b.meta?.keys})
        key: _pickMeta(key, a.meta?[key], b.meta?[key]),
    };
  } else {
    result = {...(order == VersionOrder.after ? a : b).meta!};
  }

  // 一边移入废纸篓，另一边不知道、又改了内容：保留改过的，从废纸篓里拿出来
  bool trashedBlindly(SyncRecordState trashed, SyncRecordState edited) =>
      trashed.meta?['deletedAt'] != null &&
      edited.meta?['deletedAt'] == null &&
      !trashed.metaVersion.isSeenBy(edited.metaVersion) &&
      !edited.contentVersion.isSeenBy(trashed.contentVersion);
  if (result['deletedAt'] != null &&
      (trashedBlindly(a, b) || trashedBlindly(b, a))) {
    result['deletedAt'] = null;
  }
  return result;
}

Object? _pickMeta(String key, Object? a, Object? b) {
  if (a == b) return a;
  // 有值的优先：进了废纸篓、放进了某个分类
  if (a == null) return b;
  if (b == null) return a;
  if (a is int && b is int) {
    // 收藏优先于没收藏；排序取小的
    return key == 'isFavorite' ? (a > b ? a : b) : (a < b ? a : b);
  }
  return a.toString().compareTo(b.toString()) <= 0 ? a : b;
}
