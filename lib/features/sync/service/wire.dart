import 'dart:convert';
import 'dart:typed_data';

import '../../../core/database/tables.dart';
import '../../vault/data/icon_storage.dart';
import '../../vault/domain/vault_item_model.dart';
import '../data/sync_merge.dart';
import '../data/version_vector.dart';

/// 应用层协议版本，握手后第一条消息里互相告诉对方。握手本身的格式另有版本号
/// （secure_channel.dart），不变的话旧版本也能连上，才说得出“请更新”。
///
/// 2：分类被删的联动改动单独计数，合并密码历史、彻底删除的规则也变了。和 1 混用会拒收
/// 对方的版本号，或者版本相同内容却不同，所以不能一起用。
const protocolVersion = 2;

/// 还能一起用的最旧版本
const minProtocolVersion = 2;

/// 对方发来的内容不合格式。不带细节：内容里可能有密码。
class WireException implements Exception {
  const WireException(this.message);
  final String message;

  @override
  String toString() => 'WireException: $message';
}

typedef Message = Map<String, Object?>;

Uint8List encodeMessage(Message message) => utf8.encode(jsonEncode(message));

Message decodeMessage(Uint8List bytes) {
  try {
    final m = jsonDecode(utf8.decode(bytes));
    if (m is Map<String, Object?> && m['t'] is String) return m;
  } on FormatException {
    // 异常文本带原文，不能往外抛
  }
  throw const WireException('bad message');
}

/// 握手后互相发的第一条
class Hello {
  const Hello({
    required this.version,
    required this.minVersion,
    required this.name,
    required this.platform,
    this.port = 0,
  });

  final int version;
  final int minVersion;
  final String name;
  final String platform;

  /// 自己监听的端口。对方只被动接受过连接时，靠它知道以后该连哪里
  final int port;

  Message toJson() => {
        't': 'hello',
        'v': version,
        'min': minVersion,
        'name': name,
        'os': platform,
        'port': port,
      };

  static Hello parse(Message m) {
    if (m case {
          't': 'hello',
          'v': final int v,
          'min': final int min,
          'name': final String name,
          'os': final String os,
        }) {
      return Hello(
        version: v,
        minVersion: min,
        name: cleanName(name),
        platform: os,
        port: switch (m['port']) {
          final int p when p > 0 && p < 65536 => p,
          _ => 0,
        },
      );
    }
    throw const WireException('bad hello');
  }
}

const maxNameLength = 40;

/// 设备名来自对方，要显示在界面上：去掉控制字符和能把文字方向翻过来的字符
String cleanName(String raw) {
  final name = raw
      .replaceAll(
        RegExp(
          '[\u0000-\u001f\u007f-\u009f\u200b-\u200f\u2028-\u202e\u2066-\u2069\ufeff]',
        ),
        '',
      )
      .trim();
  final short = String.fromCharCodes(name.runes.take(maxNameLength)).trim();
  return short.isEmpty ? '?' : short;
}

/// 截到最多 [bytes] 字节，不切断字符
String truncateUtf8(String s, int bytes) {
  final out = StringBuffer();
  var used = 0;
  for (final rune in s.runes) {
    final c = String.fromCharCode(rune);
    used += utf8.encode(c).length;
    if (used > bytes) break;
    out.write(c);
  }
  return out.toString();
}

// ── 数据 ─────────────────────────────────────────────────────────

const _maxRecords = 200000;
const _maxVersionEntries = 5000;
const _maxCounter = 1 << 40;
const _maxTime = 1 << 52;
const _maxJsonDepth = 16;
final _replicaPattern = RegExp(r'^[0-9a-f]{16}(-[0-9a-f]{8})?$');
final _counterPattern = RegExp(r'^[0-9a-f]{16}(-[0-9a-f]{8})?(-c)?$');

/// 只有版本，没有内容
List<SyncRecordState> parseVersions(Object? raw) => [
      for (final r in _records(raw)) _record(r, withContent: false),
    ];

/// 带内容。写进数据库的一定要先过这里：类型不对的条目写进去，整个列表都打不开
List<SyncRecordState> parseRecords(Object? raw) => [
      for (final r in _records(raw)) _record(r, withContent: true),
    ];

/// 本机导出的数据里，对方会拒收的那些不发，免得一条坏数据让整批失败
bool isSendable(SyncRecordState state) {
  try {
    _record(state.toJson(), withContent: true);
    return true;
  } on WireException {
    return false;
  }
}

List<(int, String)> parseKeys(Object? raw) => [
      for (final k in _records(raw))
        if (k case [final int kind, final String id] when _validKey(kind, id))
          (kind, id)
        else
          throw const WireException('bad key'),
    ];

List<Object?> _records(Object? raw) {
  if (raw is! List || raw.length > _maxRecords) {
    throw const WireException('bad list');
  }
  return raw;
}

bool _validKey(int kind, String id) =>
    kind >= SyncKinds.item &&
    kind <= SyncKinds.conflict &&
    id.isNotEmpty &&
    id.length <= 1024;

SyncRecordState _record(Object? raw, {required bool withContent}) {
  if (raw is! Map) throw const WireException('bad record');
  final kind = raw['k'];
  final id = raw['id'];
  if (kind is! int || id is! String || !_validKey(kind, id)) {
    throw const WireException('bad record key');
  }
  final content = raw['c'];
  final meta = raw['m'];
  final editor = raw['e'];
  if ((content == null) != (meta == null) ||
      (!withContent && content != null)) {
    throw const WireException('bad record');
  }
  final gone = raw['d'];
  if (gone != null && (gone != 2 || content != null)) {
    throw const WireException('bad record');
  }
  if (editor != null &&
      (editor is! String || !_replicaPattern.hasMatch(editor))) {
    throw const WireException('bad editor');
  }
  return SyncRecordState(
    kind: kind,
    id: id,
    contentVersion: _version(raw['cv']),
    metaVersion: _version(raw['mv']),
    content: content == null ? null : _content(kind, content),
    meta: meta == null ? null : _meta(kind, meta),
    editor: editor as String?,
    withItem: gone == 2,
  );
}

VersionVector _version(Object? raw) {
  if (raw is! Map || raw.length > _maxVersionEntries) {
    throw const WireException('bad version');
  }
  final counters = <String, int>{};
  for (final e in raw.entries) {
    final device = e.key;
    final count = e.value;
    if (device is! String ||
        !_counterPattern.hasMatch(device) ||
        count is! int ||
        count < 1 ||
        count > _maxCounter) {
      throw const WireException('bad version');
    }
    counters[device] = count;
  }
  return VersionVector(counters);
}

// 只取认识的字段，其余丢掉
Fields _content(int kind, Object raw) {
  if (raw is! Map) throw const WireException('bad content');
  return switch (kind) {
    SyncKinds.item => _itemContent(raw),
    SyncKinds.category => {
        'name': _string(raw['name']),
        'icon': _stringOrNull(raw['icon']),
        'colorValue': _intOrNull(raw['colorValue']),
        'createdAt': _time(raw['createdAt']),
        'updatedAt': _time(raw['updatedAt']),
      },
    _ => {
        'itemId': _string(raw['itemId']),
        'updatedAt': _time(raw['updatedAt']),
        'plain': _conflictPlain(_string(raw['plain'])),
      },
  };
}

Fields _meta(int kind, Object raw) {
  if (raw is! Map) throw const WireException('bad meta');
  return switch (kind) {
    SyncKinds.item => {
        'categoryId': _stringOrNull(raw['categoryId']),
        'isFavorite': _int(raw['isFavorite'], 0, 1),
        'sortOrder': _int(raw['sortOrder'], -_maxTime, _maxTime),
        'deletedAt': raw['deletedAt'] == null ? null : _time(raw['deletedAt']),
      },
    SyncKinds.category => {
        'parentId': _stringOrNull(raw['parentId']),
        'sortOrder': _int(raw['sortOrder'], -_maxTime, _maxTime),
      },
    _ => const {},
  };
}

Fields _itemContent(Map<Object?, Object?> raw) {
  final type = _int(raw['type'], 0, VaultItemType.values.length - 1);
  final iconType =
      _int(raw['iconType'], 0, VaultIconType.values.length - 1);
  final iconValue = _stringOrNull(raw['iconValue']);
  // 图标文件名会拼进路径
  if (iconType == VaultIconType.custom.dbValue &&
      iconValue != null &&
      !isIconName(iconValue)) {
    throw const WireException('bad icon name');
  }
  final plain = _string(raw['plain']);
  _checkPlain(type, plain);
  return {
    'type': type,
    'title': _string(raw['title']),
    'subtitle': _stringOrNull(raw['subtitle']),
    'iconType': iconType,
    'iconValue': iconValue,
    'createdAt': _time(raw['createdAt']),
    'updatedAt': _time(raw['updatedAt']),
    'plain': plain,
  };
}

/// 冲突副本里是另一份条目，选“用这份”时会写回条目表，所以同样要查
String _conflictPlain(String plain) {
  final Object? copy;
  try {
    copy = jsonDecode(plain);
  } on FormatException {
    throw const WireException('bad conflict');
  }
  if (copy is! Map) throw const WireException('bad conflict');
  _itemContent(copy);
  return plain;
}

/// [plain] 是不是一份完整的冲突副本。备份里的也要查：选“用这份”时会写回条目表
bool isConflictCopy(String plain) {
  try {
    _conflictPlain(plain);
    return true;
  } on WireException {
    return false;
  }
}

bool isIconName(String name) =>
    name.length <= 128 && IconStorage.isSafeFilename(name);

/// 每一条都要能被 App 解析：有一条解析不了，整库备份、导出都会失败
void _checkPlain(int type, String plain) {
  final Object? map;
  try {
    map = jsonDecode(plain);
  } on FormatException {
    throw const WireException('bad item');
  }
  if (map is! Map<String, Object?> || _tooDeep(map, _maxJsonDepth)) {
    throw const WireException('bad item');
  }
  try {
    final detail = VaultItemDetail.fromDecryptedJson(
      VaultItemModel(
        id: '',
        type: VaultItemTypeX.fromDb(type),
        title: '',
        isFavorite: false,
        useCount: 0,
        createdAt: 0,
        updatedAt: 0,
      ),
      plain,
    );
    // cast 出来的列表用到时才检查类型
    detail.toEncryptedJson();
    // 类型不对时抛的是 TypeError
    // ignore: avoid_catches_without_on_clauses
  } catch (_) {
    throw const WireException('bad item');
  }
}

bool _tooDeep(Object? v, int left) {
  if (left == 0) return true;
  return switch (v) {
    Map() => v.values.any((e) => _tooDeep(e, left - 1)),
    List() => v.any((e) => _tooDeep(e, left - 1)),
    _ => false,
  };
}

String _string(Object? v) =>
    v is String ? v : throw const WireException('bad text');

String? _stringOrNull(Object? v) => v == null ? null : _string(v);

int _int(Object? v, int min, int max) => v is int && v >= min && v <= max
    ? v
    : throw const WireException('bad number');

int? _intOrNull(Object? v) => v == null ? null : _int(v, -_maxTime, _maxTime);

int _time(Object? v) => _int(v, -_maxTime, _maxTime);

// ── 图标 ─────────────────────────────────────────────────────────

const maxIconBytes = 2 * 1024 * 1024;

/// 看起来是正常大小的 PNG。解码前先看尺寸：几 KB 的文件能写成几万像素宽，解开会把
/// 内存占满
bool isSmallPng(Uint8List bytes) {
  const signature = [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a];
  if (bytes.length < 33 || bytes.length > maxIconBytes) return false;
  for (var i = 0; i < signature.length; i++) {
    if (bytes[i] != signature[i]) return false;
  }
  if (ascii.decode(bytes.sublist(12, 16), allowInvalid: true) != 'IHDR') {
    return false;
  }
  final data = ByteData.sublistView(bytes);
  final width = data.getUint32(16);
  final height = data.getUint32(20);
  return width > 0 && height > 0 && width <= 1024 && height <= 1024;
}
