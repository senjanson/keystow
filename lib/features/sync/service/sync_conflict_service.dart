import 'dart:convert';

import 'package:cryptography/cryptography.dart' show Sha256;
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/crypto/field_encryptor.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/tables.dart';
import '../../vault/domain/vault_item_model.dart';
import '../data/sync_merge.dart';
import '../domain/sync_models.dart';
import 'first_merge.dart' show mergePasswordHistory;
import 'icon_files.dart';

/// 设备标识对应的名字和平台
typedef DeviceLookup = ({String? name, bool isSelf, DevicePlatform? platform})
    Function(String? editor);

/// “两边都改过”的列出和选择。
class SyncConflictService {
  SyncConflictService({
    required AppDatabase db,
    required Uint8List fieldKey,
    required IconFiles icons,
  })  : _db = db,
        _fieldKey = fieldKey,
        _icons = icons;

  final AppDatabase _db;
  final Uint8List _fieldKey;
  final IconFiles _icons;

  Future<List<ItemConflict>> list(DeviceLookup device) async {
    final out = <ItemConflict>[];
    final rows = await (_db.select(_db.syncConflicts)
          ..orderBy([
            (t) => OrderingTerm.desc(t.updatedAt),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .get();
    for (final row in rows) {
      final item = await _item(row.itemId);
      if (item == null) continue;
      final content = await _contentOf(item);
      final current = _fields(content);
      final other = _fields(await _copyOf(row));
      final keys = [
        for (final k in {...current.keys, ...other.keys})
          if (current[k] != other[k]) k,
      ];
      if (keys.isEmpty) continue;
      final record = await (_db.select(_db.syncRecords)
            ..where(
              (t) => t.kind.equals(SyncKinds.item) & t.id.equals(item.id),
            ))
          .getSingleOrNull();
      final mine = device(record?.editor);
      // 改完还没盖版本号的，记录里还是上一个修改的设备
      final editor = (record?.dirty ?? 0) & 1 != 0 ? device(_self) : mine;
      ConflictVersion version(
        ({String? name, bool isSelf, DevicePlatform? platform}) d,
        int updatedAt,
        Map<String, String> fields,
      ) =>
          ConflictVersion(
            deviceName: d.name,
            isSelf: d.isSelf,
            platform: d.platform,
            updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAt),
            fields: [for (final k in keys) ConflictField(k, fields[k] ?? '')],
          );
      out.add(
        ItemConflict(
          id: row.id,
          itemId: item.id,
          title: item.title,
          current: version(editor, item.updatedAt, current),
          other: version(device(row.editor), row.updatedAt, other),
          revision: await _revision(content),
        ),
      );
    }
    return out;
  }

  static const _self = 'self';

  static Future<String> _revision(Fields content) async =>
      base64Encode((await Sha256().hash(utf8.encode(contentIdentity(content))))
          .bytes);

  /// [revision] 是用户看到的那份（[ItemConflict.revision]）。条目之后又变了就不改，
  /// 返回 false：“用另一份”是整条写回，会把刚同步来的修改盖掉。
  Future<bool> resolve(
    String conflictId,
    String revision,
    ConflictChoice choice,
    DateTime now,
  ) =>
      _db.transaction(() async {
        final row = await (_db.select(_db.syncConflicts)
              ..where((t) => t.id.equals(conflictId)))
            .getSingleOrNull();
        // 在另一台设备上已经选过了
        if (row == null) return true;
        final item = await _item(row.itemId);
        if (item != null) {
          final current = await _contentOf(item);
          // “两份都留”不改现在这份，变了也不要紧
          if (choice != ConflictChoice.keepBoth &&
              await _revision(current) != revision) {
            return false;
          }
          final other = await _copyOf(row);
          switch (choice) {
            case ConflictChoice.keepCurrent:
              await _keep(item, current, other, now);
            case ConflictChoice.useOther:
              await _use(item, current, other, now);
            case ConflictChoice.keepBoth:
              await _split(conflictId, item, other, now);
          }
        }
        // 删除也会同步，其他设备上跟着消失
        await (_db.delete(_db.syncConflicts)
              ..where((t) => t.id.equals(conflictId)))
            .go();
        return true;
      });

  Future<void> _keep(
    VaultItem item,
    Fields current,
    Fields other,
    DateTime now,
  ) async {
    final plain = _plain(current);
    final merged = _withHistory(plain, _plain(other), now);
    if (canonicalJson(merged) == canonicalJson(plain)) return;
    await _db.patchVaultItem(
      item.id,
      VaultItemsCompanion(
        encryptedData: Value(
          await FieldEncryptor.encrypt(jsonEncode(merged), _fieldKey),
        ),
        updatedAt: Value(_after(item, now)),
      ),
    );
  }

  Future<void> _use(
    VaultItem item,
    Fields current,
    Fields other,
    DateTime now,
  ) async {
    final merged = _withHistory(_plain(other), _plain(current), now);
    final iconGone = await _iconGone(other);
    await _db.patchVaultItem(
      item.id,
      VaultItemsCompanion(
        type: Value(other['type']! as int),
        title: Value(other['title']! as String),
        subtitle: Value(other['subtitle'] as String?),
        iconType:
            iconGone ? const Value.absent() : Value(other['iconType']! as int),
        iconValue: iconGone
            ? const Value.absent()
            : Value(other['iconValue'] as String?),
        encryptedData: Value(
          await FieldEncryptor.encrypt(jsonEncode(merged), _fieldKey),
        ),
        updatedAt: Value(_after(item, now)),
      ),
    );
  }

  Future<void> _split(
    String conflictId,
    VaultItem item,
    Fields other,
    DateTime now,
  ) async {
    // 由冲突的 ID 推出来：两台设备各点了一次“两份都要”，合起来还是只多一条
    final id = const Uuid().v5(Namespace.oid.value, conflictId);
    if (await _item(id) != null) return;
    final iconGone = await _iconGone(other);
    // 两条不能共用一个图标文件：删掉其中一条时文件会被删
    final sharedIcon = other['iconType'] == VaultIconType.custom.dbValue &&
        other['iconValue'] == item.iconValue;
    final auto = iconGone || sharedIcon;
    await _db.insertVaultItem(
      VaultItemsCompanion(
        id: Value(id),
        type: Value(other['type']! as int),
        title: Value(other['title']! as String),
        subtitle: Value(other['subtitle'] as String?),
        iconType: Value(
          auto ? VaultIconType.auto.dbValue : other['iconType']! as int,
        ),
        iconValue: Value(auto ? null : other['iconValue'] as String?),
        createdAt: Value(other['createdAt']! as int),
        updatedAt: Value(now.millisecondsSinceEpoch),
        encryptedData: Value(
          await FieldEncryptor.encrypt(other['plain']! as String, _fieldKey),
        ),
        categoryId: Value(item.categoryId),
        isFavorite: Value(item.isFavorite),
        // 原来那条在废纸篓里的话，新的也放进去，免得悄悄冒出来
        deletedAt: Value(item.deletedAt),
      ),
    );
  }

  /// 触发器靠更新时间判断内容有没有变，一定要比原来的大
  static int _after(VaultItem item, DateTime now) {
    final ms = now.millisecondsSinceEpoch;
    return ms > item.updatedAt ? ms : item.updatedAt + 1;
  }

  /// [kept] 留下，[dropped] 的密码和历史都收进 [kept] 的历史
  static Map<String, Object?> _withHistory(
    Map<String, Object?> kept,
    Map<String, Object?> dropped,
    DateTime now,
  ) {
    final password = dropped['password'];
    final history = mergePasswordHistory(kept, {
      'passwordHistory': [
        if (password is String &&
            password.isNotEmpty &&
            password != kept['password'])
          {'password': password, 'changedAt': now.millisecondsSinceEpoch},
        if (dropped['passwordHistory'] case final List<Object?> old) ...old,
      ],
    });
    return {...kept, if (history.isNotEmpty) 'passwordHistory': history};
  }

  Future<VaultItem?> _item(String id) =>
      (_db.select(_db.vaultItems)..where((t) => t.id.equals(id)))
          .getSingleOrNull();

  Future<bool> _iconGone(Fields content) async =>
      content['iconType'] == VaultIconType.custom.dbValue &&
      (content['iconValue'] == null ||
          !await _icons.exists(content['iconValue']! as String));

  Future<Fields> _contentOf(VaultItem i) async => {
        'type': i.type,
        'title': i.title,
        'subtitle': i.subtitle,
        'iconType': i.iconType,
        'iconValue': i.iconValue,
        'createdAt': i.createdAt,
        'plain': await FieldEncryptor.decrypt(i.encryptedData, _fieldKey),
      };

  Future<Fields> _copyOf(SyncConflict c) async =>
      (jsonDecode(await FieldEncryptor.decrypt(c.encryptedData, _fieldKey))
              as Map)
          .cast<String, Object?>();

  /// 冲突副本里引用的自定义图标，清理图标文件时要留着
  Future<Set<String>> referencedIcons() async {
    final out = <String>{};
    for (final row in await _db.select(_db.syncConflicts).get()) {
      final c = await _copyOf(row);
      if (c['iconType'] == VaultIconType.custom.dbValue &&
          c['iconValue'] is String) {
        out.add(c['iconValue']! as String);
      }
    }
    return out;
  }

  static Map<String, Object?> _plain(Fields content) =>
      jsonDecode(content['plain']! as String) as Map<String, Object?>;

  /// 给用户对比的字段。键名约定见 [ConflictField.key]
  static Map<String, String> _fields(Fields content) {
    final out = <String, String>{'title': content['title']! as String};
    for (final e in _plain(content).entries) {
      if (e.key == 'passwordHistory') continue;
      if (e.key == 'customFields') {
        if (e.value case final List<Object?> fields) {
          for (final f in fields) {
            if (f is! Map) continue;
            final prefix = f['hidden'] == true ? 'hidden' : 'custom';
            var key = '$prefix:${f['name'] ?? ''}';
            // 允许同名
            while (out.containsKey(key)) {
              key = '$key ';
            }
            out[key] = '${f['value'] ?? ''}';
          }
        }
        continue;
      }
      out[e.key] = switch (e.value) {
        null => '',
        final List<Object?> l => l.join('\n'),
        final v => '$v',
      };
    }
    out['icon'] = '${content['iconType']}:${content['iconValue'] ?? ''}';
    return {
      for (final e in out.entries)
        if (e.value.isNotEmpty) e.key: e.value,
    };
  }
}
