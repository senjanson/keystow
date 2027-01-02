import 'dart:convert';

import 'package:cryptography/cryptography.dart' show Sha256;
import 'package:flutter/foundation.dart';

import '../../../core/database/tables.dart';
import '../../vault/domain/vault_item_model.dart';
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
    this.withItem = false,
  });

  factory SyncRecordState.fromJson(Map<String, dynamic> j) => SyncRecordState(
        kind: j['k'] as int,
        id: j['id'] as String,
        contentVersion: VersionVector.fromJson(j['cv'] as Map<String, dynamic>),
        metaVersion: VersionVector.fromJson(j['mv'] as Map<String, dynamic>),
        content: (j['c'] as Map?)?.cast<String, Object?>(),
        meta: (j['m'] as Map?)?.cast<String, Object?>(),
        editor: j['e'] as String?,
        withItem: j['d'] == 2,
      );

  final int kind;
  final String id;
  final VersionVector contentVersion;
  final VersionVector metaVersion;
  final Fields? content;
  final Fields? meta;
  final String? editor;

  /// 冲突副本是跟着条目一起删的，不是用户选过了。条目又回来时它也要回来
  final bool withItem;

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
        if (withItem) 'd': 2,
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

/// 用户要选的内容，不含时间和密码历史：历史合得起来，不用选
String contentIdentity(Fields content) => canonicalJson({
      for (final e in content.entries)
        if (e.key != 'updatedAt' && e.key != 'createdAt')
          e.key: e.key == 'plain'
              ? ({..._plain(content)}..remove('passwordHistory'))
              : e.value,
    });

/// 内容里用的自定义图标文件，没有是 null
String? customIconOf(Map<dynamic, dynamic> content) =>
    content['iconType'] == VaultIconType.custom.dbValue
        ? content['iconValue'] as String?
        : null;

Map<String, Object?> _plain(Fields content) =>
    jsonDecode(content['plain']! as String) as Map<String, Object?>;

/// [itemId] 没选的那份 [loser] 存成冲突时的 ID。各台设备、合并和编辑都用它，同一份才
/// 不会让用户选两次。历史不算：同一份在不同设备上合进来的历史可能不同。
Future<String> conflictIdOf(String itemId, Fields loser) async {
  final identity = canonicalJson([
    loser['createdAt'],
    loser['updatedAt'],
    contentIdentity(loser),
  ]);
  final hash = await Sha256().hash(utf8.encode('$itemId|$identity'));
  return hash.bytes
      .take(16)
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join();
}

/// 两份密码历史合在一起：同一个密码只留最近的一次，最新的在前。
/// 结果和 [a]、[b] 的先后无关。
List<Map<String, Object?>> mergePasswordHistory(
  Map<String, Object?> a,
  Map<String, Object?> b,
) {
  int order(PasswordHistoryEntry x, PasswordHistoryEntry y) {
    final byTime = y.changedAt.compareTo(x.changedAt);
    if (byTime != 0) return byTime;
    final byPassword = x.password.compareTo(y.password);
    return byPassword != 0
        ? byPassword
        : canonicalJson(x.toJson()).compareTo(canonicalJson(y.toJson()));
  }

  final latest = <String, PasswordHistoryEntry>{};
  for (final plain in [a, b]) {
    final raw = plain['passwordHistory'];
    if (raw is! List) continue;
    for (final e in raw) {
      final entry = PasswordHistoryEntry.tryFromJson(e);
      if (entry == null) continue;
      final known = latest[entry.password];
      if (known == null || order(entry, known) < 0) {
        latest[entry.password] = entry;
      }
    }
  }
  return [
    for (final e in (latest.values.toList()..sort(order))
        .take(kPasswordHistoryLimit))
      e.toJson(),
  ];
}

/// [from] 的历史里有没有 [to] 还没有的密码
bool bringsHistory(Fields from, Fields to) {
  final own = _plain(to);
  return canonicalJson(mergePasswordHistory(own, _plain(from))) !=
      canonicalJson(mergePasswordHistory(own, const {}));
}

/// 两边同时改过时，历史都合进 [winner]。不管内容一不一样都要合：只在一样时合的话，
/// 三台设备合并的先后不同，历史就不同，版本却一样，以后也不会再同步
SyncRecordState _withBothHistories(
  SyncRecordState winner,
  SyncRecordState loser,
) {
  // 类型都换了，历史没有地方放：塞进安全备注里，用户看不到也删不掉。三台设备、有人改
  // 类型、同步又都断在半路时，历史可能因此不一样，下次编辑后恢复
  if (winner.content!['type'] != loser.content!['type']) return winner;
  final plain = _plain(winner.content!);
  final history = mergePasswordHistory(plain, _plain(loser.content!));
  final own = plain['passwordHistory'] ?? const <Object?>[];
  if (canonicalJson(history) == canonicalJson(own)) return winner;
  return SyncRecordState(
    kind: winner.kind,
    id: winner.id,
    contentVersion: winner.contentVersion,
    metaVersion: winner.metaVersion,
    content: {
      ...winner.content!,
      'plain': jsonEncode({...plain, 'passwordHistory': history}),
    },
    meta: winner.meta,
    editor: winner.editor,
  );
}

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
        withItem: content.withItem,
      );

  if (local.deleted && remote.deleted) {
    // 有一台选过了，就是选过了
    final kept = local.withItem ? remote : local;
    return MergeResult(build(kept, null));
  }
  // 一边彻底删除，另一边有它没见过的改动：保留改过的
  if (local.deleted || remote.deleted) {
    final deleted = local.deleted ? local : remote;
    final alive = local.deleted ? remote : local;
    // 冲突副本的内容不会变，没见过的版本只是对方自己也生成了一份。选过了就是选过了
    final kept =
        local.kind == SyncKinds.conflict || _onlyCascaded(alive, deleted)
            ? deleted
            : alive;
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

/// [alive] 上 [deleted] 没见过的改动，只有“分类被删、跟着变成无分类”。用户没有再动过
/// 它，不能因此让彻底删除的东西回来。
bool _onlyCascaded(SyncRecordState alive, SyncRecordState deleted) =>
    alive.contentVersion.isSeenBy(deleted.contentVersion) &&
    alive.metaVersion.counters.entries.every(
      (e) => isCascadeCounter(e.key) || e.value <= deleted.metaVersion[e.key],
    );

/// 大的那份留下。历史放在最后比：合并时历史会变，先比它的话，三台设备合并的先后
/// 不同，选中的就不同，版本却一样
int _compareContent(SyncRecordState a, SyncRecordState b) {
  int time(SyncRecordState s, String key) => s.content![key] as int? ?? 0;
  for (final order in [
    () => time(a, 'updatedAt').compareTo(time(b, 'updatedAt')),
    () => contentIdentity(a.content!).compareTo(contentIdentity(b.content!)),
    () => time(a, 'createdAt').compareTo(time(b, 'createdAt')),
    () => (a.editor ?? '').compareTo(b.editor ?? ''),
  ]) {
    final result = order();
    if (result != 0) return result;
  }
  return canonicalJson(a.content).compareTo(canonicalJson(b.content));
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
      final order = _compareContent(a, b);
      final winner = order >= 0 ? a : b;
      final loser = order >= 0 ? b : a;
      // 分类改名撞上了就用较晚的，不值得让用户选
      if (a.kind != SyncKinds.item) return (winner: winner, loser: null);
      return (
        winner: _withBothHistories(winner, loser),
        loser: contentIdentity(a.content!) == contentIdentity(b.content!)
            ? null
            : loser,
      );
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
    // 收藏优先于没收藏；排序取小的；两边都删了按较晚的一次算，不能提前清掉
    return key == 'isFavorite' || key == 'deletedAt'
        ? (a > b ? a : b)
        : (a < b ? a : b);
  }
  return a.toString().compareTo(b.toString()) <= 0 ? a : b;
}
