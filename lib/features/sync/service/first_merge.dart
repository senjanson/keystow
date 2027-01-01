import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/crypto/field_encryptor.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/tables.dart';
import '../../vault/domain/vault_item_model.dart';
import '../data/sync_merge.dart';
import '../data/sync_store.dart';
import '../domain/sync_models.dart';

/// 第一次合并的计划：预览和真正合并都由它算，数字才对得上。
class MergePlan {
  const MergePlan({
    required this.preview,
    required this.duplicates,
    required this.kept,
    required this.buried,
    required this.versions,
    required this.localKeys,
  });

  final MergePreview preview;

  /// 标题、网址、用户名、密码全相同的一对：本机的 ID、对方的 ID
  final List<(String local, String remote)> duplicates;

  /// 一边删过、另一边还在，但删的那边另有一条完全一样的：还在用，不用问，合成一条
  final Set<String> kept;

  /// 一边彻底删了、另一边还在废纸篓里：两边都不要了
  final Set<String> buried;

  /// 本机还在用、对方删过的，算计划时是哪一版
  final Map<String, String> versions;
  final Set<SyncKey> localKeys;
}

bool _live(SyncRecordState s) =>
    s.kind == SyncKinds.item && !s.deleted && s.meta!['deletedAt'] == null;

Map<String, Object?> _plain(SyncRecordState s) =>
    jsonDecode(s.content!['plain']! as String) as Map<String, Object?>;

String _text(Object? v) => v is String ? v : '';

List<String> _urls(Map<String, Object?> plain) => [
      if (plain['urls'] case final List<Object?> urls)
        for (final u in urls)
          if (u is String && u.trim().isNotEmpty) u.trim(),
    ]..sort();

bool _isEmpty(Object? v) =>
    v == null || (v is String && v.isEmpty) || (v is List && v.isEmpty);

const _loginKeys = {'urls', 'username', 'password'};

/// 对得上才可能是同一条。登录之外的类型没有这四项，要求内容完全一样
String _identity(SyncRecordState s) {
  final plain = _plain(s);
  final type = s.content!['type'];
  return jsonEncode([
    type,
    s.content!['title'],
    if (type == VaultItemTypes.login) ...[
      _urls(plain),
      _text(plain['username']),
      _text(plain['password']),
    ] else
      canonicalJson(plain),
  ]);
}

/// 合成一条时，备注、验证码密钥、自定义字段会不会丢：两边都有而且不一样就不能合
bool _lossless(SyncRecordState a, SyncRecordState b) {
  final pa = _plain(a);
  final pb = _plain(b);
  return {...pa.keys, ...pb.keys}
      .difference(_loginKeys)
      .difference({'passwordHistory'}).every(
    (k) =>
        _isEmpty(pa[k]) ||
        _isEmpty(pb[k]) ||
        canonicalJson(pa[k]) == canonicalJson(pb[k]),
  );
}

String _version(SyncRecordState s) =>
    '${s.contentVersion.encode()}|${s.metaVersion.encode()}';

/// 条目在另一边的废纸篓里还有一份。合并后内容还是 [live] 这样，才能拿它去和重复的比：
/// 不然合掉的那条里的密码就没了
bool _settled(SyncRecordState live, SyncRecordState? other) {
  if (other == null || other.deleted) return true;
  final merged = mergeRecord(live, other);
  return merged.loser == null &&
      canonicalJson(merged.state.content) == canonicalJson(live.content);
}

MergePlan planFirstMerge(
  List<SyncRecordState> local,
  List<SyncRecordState> remote,
) {
  final own = {for (final s in local) (s.kind, s.id): s};
  final theirs = {for (final s in remote) (s.kind, s.id): s};

  var same = 0;
  var onlyLocal = 0;
  var onlyRemote = 0;
  final localOnly = <SyncRecordState>[];
  final remoteOnly = <SyncRecordState>[];

  // 同一个 ID：以前配对过，或者两边恢复过同一份备份
  for (final s in local.where(_live)) {
    final other = theirs[(s.kind, s.id)];
    if (other != null && _live(other)) {
      same++;
    } else {
      localOnly.add(s);
    }
  }
  for (final s in remote.where(_live)) {
    final mine = own[(s.kind, s.id)];
    if (mine == null || !_live(mine)) remoteOnly.add(s);
  }

  // 还有冲突没处理的不合：被合掉的那条会连同冲突里的另一个密码一起删掉
  final unresolved = {
    for (final s in [...local, ...remote])
      if (s.kind == SyncKinds.conflict && !s.deleted)
        s.content!['itemId']! as String,
  };
  // 一对一：本机自己就有两条一样的，只和对方的一条合
  final duplicates = <(String, String)>[];
  final byIdentity = <String, List<SyncRecordState>>{};
  for (final s in remoteOnly) {
    if (unresolved.contains(s.id) || !_settled(s, own[(s.kind, s.id)])) {
      continue;
    }
    (byIdentity[_identity(s)] ??= []).add(s);
  }
  final restLocal = <SyncRecordState>[];
  for (final s in localOnly) {
    final candidates =
        unresolved.contains(s.id) || !_settled(s, theirs[(s.kind, s.id)])
            ? null
            : byIdentity[_identity(s)];
    final match = candidates?.where((c) => _lossless(s, c)).firstOrNull;
    if (match == null) {
      restLocal.add(s);
    } else {
      candidates!.remove(match);
      duplicates.add((s.id, match.id));
    }
  }
  same += duplicates.length;
  final matched = {for (final d in duplicates) d.$2};
  final restRemote = [
    for (final s in remoteOnly)
      if (!matched.contains(s.id)) s,
  ];
  // 另一边有记录，是在那边删过的
  bool known(Map<SyncKey, SyncRecordState> side, String id) =>
      side.containsKey((SyncKinds.item, id));
  RemovedItem removedItem(SyncRecordState s, {required bool here}) =>
      RemovedItem(
        id: s.id,
        title: s.content!['title']! as String,
        subtitle: s.content!['subtitle'] as String?,
        here: here,
      );
  final removed = [
    for (final s in restLocal)
      if (known(theirs, s.id)) removedItem(s, here: false),
    for (final s in restRemote)
      if (known(own, s.id)) removedItem(s, here: true),
  ]..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
  restLocal.removeWhere((s) => known(theirs, s.id));
  restRemote.removeWhere((s) => known(own, s.id));
  onlyLocal = restLocal.length;
  onlyRemote = restRemote.length;

  return MergePlan(
    duplicates: duplicates,
    kept: {
      for (final (mine, other) in duplicates) ...[
        if (known(theirs, mine)) mine,
        if (known(own, other)) other,
      ],
    },
    buried: {
      for (final s in local)
        if (theirs[(s.kind, s.id)] case final other?
            when s.kind == SyncKinds.item &&
                s.deleted != other.deleted &&
                !_live(s) &&
                !_live(other))
          s.id,
    },
    versions: {
      for (final r in removed)
        if (!r.here) r.id: _version(own[(SyncKinds.item, r.id)]!),
    },
    localKeys: {
      for (final s in local)
        if (!s.deleted) (s.kind, s.id),
    },
    preview: MergePreview(
      localTotal: local.where(_live).length,
      remoteTotal: remote.where(_live).length,
      onlyLocal: onlyLocal,
      onlyRemote: onlyRemote,
      same: same,
      similar: _similar(restLocal, restRemote),
      removed: removed,
    ),
  );
}

/// 标题相同，网址、用户名、密码里最多一项不同
List<SimilarItem> _similar(
  List<SyncRecordState> local,
  List<SyncRecordState> remote,
) {
  bool login(SyncRecordState s) => s.content!['type'] == VaultItemTypes.login;
  Map<SimilarDiff, String> keys(SyncRecordState s) {
    final plain = _plain(s);
    final title = _text(s.content!['title']).trim().toLowerCase();
    final urls = _urls(plain);
    final user = _text(plain['username']);
    final password = _text(plain['password']);
    return {
      // 四项都相同的要最先比，不然会算成密码不同
      SimilarDiff.other: jsonEncode([title, urls, user, password]),
      SimilarDiff.password: jsonEncode([title, urls, user]),
      SimilarDiff.website: jsonEncode([title, user, password]),
      SimilarDiff.username: jsonEncode([title, urls, password]),
    };
  }

  final index = <SimilarDiff, Map<String, List<SyncRecordState>>>{
    for (final d in SimilarDiff.values) d: {},
  };
  for (final s in remote.where(login)) {
    for (final e in keys(s).entries) {
      (index[e.key]![e.value] ??= []).add(s);
    }
  }
  final used = <String>{};
  final out = <SimilarItem>[];
  for (final s in local.where(login)) {
    for (final e in keys(s).entries) {
      final match = index[e.key]![e.value]
          ?.where((r) => !used.contains(r.id))
          .firstOrNull;
      if (match == null) continue;
      used.add(match.id);
      out.add(
        SimilarItem(
          localId: s.id,
          title: s.content!['title']! as String,
          subtitle: s.content!['subtitle'] as String?,
          diff: e.key,
        ),
      );
      break;
    }
  }
  return out;
}

/// 在本机完成第一次合并。[remote] 是对方的全部数据。要在事务里调用。
///
/// 一边删过、另一边还在用的，[delete] 里的放进两边的废纸篓，其余保留。[previewed] 是
/// 用户看到的那份计划：预览之后才变的条目，用户没有同意过删，不按 [delete] 做。
Future<ApplyResult> applyFirstMerge({
  required AppDatabase db,
  required SyncStore store,
  required Uint8List fieldKey,
  required List<SyncRecordState> remote,
  MergePlan? previewed,
  Set<String> delete = const {},
}) async {
  // 条目可能引用还没写进来的分类
  await db.customStatement('PRAGMA defer_foreign_keys = ON;');
  final local = await store.exportAll();
  // 预览之后本机可能又改过，按现在的重新算
  final plan = planFirstMerge(local, remote);
  final seen = previewed ?? plan;
  final own = {for (final s in local) (s.kind, s.id): s};

  final others = {for (final s in remote) (s.kind, s.id): s};
  // 冲突一边还在、一边没了，多半是在那边选过了，不用再选。但那边如果是把条目彻底删了，
  // 条目会恢复，里面还没选的那份也要跟着回来
  bool resolved(SyncRecordState mine, SyncRecordState theirs) {
    if (theirs.kind != SyncKinds.conflict) return false;
    final (live, goneSide) = mine.deleted ? (theirs, own) : (mine, others);
    final item = goneSide[(SyncKinds.item, live.content!['itemId'])];
    return !(item?.deleted ?? false);
  }

  final buried = <String>{};
  final revived = ApplyResult();
  final normal = <SyncRecordState>[];
  for (final theirs in remote) {
    final mine = own[(theirs.kind, theirs.id)];
    if (mine == null ||
        mine.deleted == theirs.deleted ||
        resolved(mine, theirs)) {
      normal.add(theirs);
    } else if (theirs.kind == SyncKinds.item &&
        plan.buried.contains(theirs.id) &&
        seen.buried.contains(theirs.id)) {
      // 看着预览时才扔进废纸篓的不算，它还能找回
      buried.add(theirs.id);
      await (mine.deleted
          ? store.bury(theirs, mine, revived)
          : store.bury(mine, theirs, revived));
    } else if (mine.deleted) {
      await store.revive(theirs, mine, revived);
    } else {
      await store.revive(mine, theirs, revived);
    }
  }
  final result = await store.apply(normal);
  result
    ..changed += revived.changed
    ..missingIcons.addAll(revived.missingIcons)
    ..orphanedIcons.addAll(revived.orphanedIcons);

  // 条目没了，里面还没选的那份也不能留
  final gone = buried.toList();
  // 一条语句里的参数个数有上限
  for (var i = 0; i < gone.length; i += 500) {
    final ids = gone.skip(i).take(500);
    await (db.delete(db.syncConflicts)..where((t) => t.itemId.isIn(ids))).go();
  }
  final asked = {for (final r in seen.preview.removed) r.id};
  final trash = {
    for (final RemovedItem(:id) in plan.preview.removed)
      if (asked.contains(id))
        // 预览之后这台又改过的留着
        id: delete.contains(id) && plan.versions[id] == seen.versions[id],
    for (final id in plan.kept) id: false,
  };
  for (final MapEntry(key: id, value: gone) in trash.entries) {
    final row = await (db.select(db.vaultItems)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    // 早就在废纸篓里的也重新放一次，从现在起算 30 天
    if (row == null || !gone && row.deletedAt == null) continue;
    await (gone ? db.softDeleteVaultItem(id) : db.restoreVaultItem(id));
    result.changed++;
  }

  await _mergeCategories(db, plan.localKeys, {
    for (final s in remote)
      if (!s.deleted) (s.kind, s.id),
  });
  for (final (a, b) in plan.duplicates) {
    await _mergePair(db, fieldKey, a, b, result);
  }
  await store.repairReferences();
  await store.stamp();
  return result;
}

/// 同名的分类合成一个，留较早建的。从最上层往下，上级是同一个才算同名。
Future<void> _mergeCategories(
  AppDatabase db,
  Set<SyncKey> local,
  Set<SyncKey> remote,
) async {
  final all = {for (final c in await db.getAllCategories()) c.id: c};
  final parents = {for (final c in all.values) c.id: c.parentId};
  bool only(Set<SyncKey> a, Set<SyncKey> b, String id) =>
      a.contains((SyncKinds.category, id)) &&
      !b.contains((SyncKinds.category, id));

  var level = <String?>{null};
  final visited = <String>{};
  while (level.isNotEmpty) {
    final here = [
      for (final c in all.values)
        if (level.contains(parents[c.id]) && visited.add(c.id)) c,
    ];
    final next = <String?>{};
    final byName = <(String?, String), Category>{
      for (final c in here)
        if (only(local, remote, c.id)) (parents[c.id], c.name.trim()): c,
    };
    final dropped = <String>{};
    for (final c in here) {
      if (!only(remote, local, c.id)) continue;
      final mine = byName.remove((parents[c.id], c.name.trim()));
      if (mine == null) continue;
      final keepMine = mine.createdAt != c.createdAt
          ? mine.createdAt < c.createdAt
          : mine.id.compareTo(c.id) < 0;
      final keep = keepMine ? mine.id : c.id;
      final drop = keepMine ? c.id : mine.id;
      await (db.update(db.vaultItems)..where((t) => t.categoryId.equals(drop)))
          .write(VaultItemsCompanion(categoryId: Value(keep)));
      await (db.update(db.categories)..where((t) => t.parentId.equals(drop)))
          .write(CategoriesCompanion(parentId: Value(keep)));
      await db.deleteCategory(drop);
      for (final child in all.keys) {
        if (parents[child] == drop) parents[child] = keep;
      }
      dropped.add(drop);
    }
    for (final c in here) {
      if (!dropped.contains(c.id)) next.add(c.id);
    }
    level = next;
  }
}

/// 两条合成一条：留较早建的，另一条有、它没有的补进来，再把另一条彻底删掉。
Future<void> _mergePair(
  AppDatabase db,
  Uint8List fieldKey,
  String a,
  String b,
  ApplyResult result,
) async {
  final rows = await (db.select(db.vaultItems)..where((t) => t.id.isIn([a, b])))
      .get()
    ..sort(
      (x, y) => x.createdAt != y.createdAt
          ? x.createdAt.compareTo(y.createdAt)
          : x.id.compareTo(y.id),
    );
  if (rows.length != 2) return;
  final [keep, drop] = rows;
  Future<Map<String, Object?>> open(VaultItem row) async =>
      jsonDecode(await FieldEncryptor.decrypt(row.encryptedData, fieldKey))
          as Map<String, Object?>;
  final plain = await open(keep);
  final other = await open(drop);
  final merged = {...plain};
  for (final e in other.entries) {
    if (_isEmpty(merged[e.key]) && !_isEmpty(e.value)) merged[e.key] = e.value;
  }
  final history = mergePasswordHistory(plain, other);
  if (history.isNotEmpty) merged['passwordHistory'] = history;

  final takeIcon = keep.iconType == VaultIconType.auto.dbValue &&
      drop.iconType != VaultIconType.auto.dbValue;
  if (takeIcon || canonicalJson(merged) != canonicalJson(plain)) {
    // 内容变了，更新时间一定要跟着变，触发器靠它判断
    final latest =
        keep.updatedAt > drop.updatedAt ? keep.updatedAt : drop.updatedAt;
    await db.patchVaultItem(
      keep.id,
      VaultItemsCompanion(
        encryptedData: Value(
          await FieldEncryptor.encrypt(jsonEncode(merged), fieldKey),
        ),
        updatedAt: Value(latest == keep.updatedAt ? latest + 1 : latest),
        iconType: Value(takeIcon ? drop.iconType : keep.iconType),
        iconValue: Value(takeIcon ? drop.iconValue : keep.iconValue),
      ),
    );
  }
  // 用掉的那条如果已经换了分类（同名分类合并），这里读到的就是换过的
  await db.patchVaultItem(
    keep.id,
    VaultItemsCompanion(
      isFavorite: Value(keep.isFavorite | drop.isFavorite),
      categoryId: Value(keep.categoryId ?? drop.categoryId),
      useCount: Value(keep.useCount + drop.useCount),
    ),
  );
  await db.deleteVaultItem(drop.id);
  if (!takeIcon &&
      drop.iconType == VaultIconType.custom.dbValue &&
      drop.iconValue != null) {
    result.orphanedIcons.add(drop.iconValue!);
  }
}

/// 两份密码历史合在一起：同一个密码只留最近的一次，最新的在前。
List<Map<String, Object?>> mergePasswordHistory(
  Map<String, Object?> a,
  Map<String, Object?> b,
) {
  final latest = <String, int>{};
  for (final plain in [a, b]) {
    final raw = plain['passwordHistory'];
    if (raw is! List) continue;
    for (final e in raw) {
      final entry = PasswordHistoryEntry.tryFromJson(e);
      if (entry == null) continue;
      final known = latest[entry.password];
      if (known == null || known < entry.changedAt) {
        latest[entry.password] = entry.changedAt;
      }
    }
  }
  final sorted = latest.entries.toList()
    ..sort((x, y) => y.value.compareTo(x.value));
  return [
    for (final e in sorted.take(kPasswordHistoryLimit))
      {'password': e.key, 'changedAt': e.value},
  ];
}
