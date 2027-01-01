/// 记录哪些数据改过的触发器。
///
/// 写库的地方有几十处（编辑、导入、恢复备份、清空废纸篓），逐处加代码会漏，漏一处
/// 就是一次丢数据，所以放在数据库里统一做。
///
/// 使用次数、最近使用不同步，不算改动。只改了 encrypted_data 也不算：修改主密码时
/// 会把所有条目重新加密一遍，内容没变；真正的编辑一定会同时更新 updated_at。
///
/// dirty 和 deleted 各个值的意思见 SyncRecords。
const _itemContent = [
  'type',
  'title',
  'subtitle',
  'icon_type',
  'icon_value',
  'created_at',
  'updated_at',
];
const _itemMeta = ['category_id', 'is_favorite', 'sort_order', 'deleted_at'];
const _categoryContent = ['name', 'icon', 'color_value', 'updated_at'];
const _categoryMeta = ['parent_id', 'sort_order'];
const _conflictContent = ['item_id', 'updated_at'];

String _differs(List<String> columns) =>
    columns.map((c) => 'OLD.$c IS NOT NEW.$c').join(' OR ');

String _mark(int kind, String row, String dirty, String deleted) => """
  INSERT INTO sync_records (kind, id, dirty, deleted)
  VALUES ($kind, $row.id, $dirty, $deleted)
  ON CONFLICT (kind, id)
  DO UPDATE SET dirty = dirty | excluded.dirty, deleted = excluded.deleted;
""";

/// 状态改了算 2。只是引用的分类被删、跟着变成无分类的算 4：那不是用户对这一条做的
/// 改动，不能让别处彻底删除的它又回来。
String _metaMark(String reference, List<String> meta) {
  final others = _differs([
    for (final c in meta)
      if (c != reference) c,
  ]);
  return 'CASE WHEN NOT (${_differs(meta)}) THEN 0 '
      'WHEN ($others) OR NEW.$reference IS NOT NULL '
      'OR EXISTS (SELECT 1 FROM categories WHERE id = OLD.$reference) '
      'THEN 2 ELSE 4 END';
}

Iterable<String> _triggers(
  String table,
  int kind,
  List<String> content,
  List<String> meta, [
  String? reference,
]) sync* {
  final contentChanged = _differs(content);
  final metaChanged = meta.isEmpty ? '0' : _differs(meta);
  final metaMark = reference == null ? '0' : _metaMark(reference, meta);
  yield 'CREATE TRIGGER IF NOT EXISTS sync_${table}_insert '
      'AFTER INSERT ON $table BEGIN '
      "${_mark(kind, 'NEW', '3', '0')} END;";
  // 条目彻底删除后，它的冲突副本也没用了，留着就是删不干净的密码
  final cleanup = table == 'vault_items'
      ? 'DELETE FROM sync_conflicts WHERE item_id = OLD.id; '
      : '';
  // 冲突副本没了，是用户选过了，还是跟着条目一起删的
  final deleted = table == 'sync_conflicts'
      ? '(CASE WHEN EXISTS (SELECT 1 FROM vault_items WHERE id = OLD.item_id) '
          'THEN 1 ELSE 2 END)'
      : '1';
  yield 'CREATE TRIGGER IF NOT EXISTS sync_${table}_delete '
      'AFTER DELETE ON $table BEGIN '
      "$cleanup${_mark(kind, 'OLD', '3', deleted)} END;";
  yield 'CREATE TRIGGER IF NOT EXISTS sync_${table}_update '
      'AFTER UPDATE OF ${[...content, ...meta].join(', ')} ON $table '
      'WHEN $contentChanged OR $metaChanged BEGIN '
      "${_mark(kind, 'NEW', '(CASE WHEN $contentChanged THEN 1 ELSE 0 END) | '
          '($metaMark)', '0')} END;";
}

/// 建触发器，并给已有的数据补上记录。[kind] 见 SyncKinds。
final List<String> syncTriggerStatements = [
  ..._triggers('vault_items', 0, _itemContent, _itemMeta, 'category_id'),
  ..._triggers('categories', 1, _categoryContent, _categoryMeta, 'parent_id'),
  ..._triggers('sync_conflicts', 2, _conflictContent, const []),
];

/// 触发器的写法变了时，升级要先删掉旧的再建
final List<String> syncTriggerDropStatements = [
  for (final table in ['vault_items', 'categories', 'sync_conflicts'])
    for (final event in ['insert', 'delete', 'update'])
      'DROP TRIGGER IF EXISTS sync_${table}_$event',
];

const List<String> syncBackfillStatements = [
  'INSERT OR IGNORE INTO sync_records (kind, id, dirty) '
      'SELECT 0, id, 3 FROM vault_items',
  'INSERT OR IGNORE INTO sync_records (kind, id, dirty) '
      'SELECT 1, id, 3 FROM categories',
];
