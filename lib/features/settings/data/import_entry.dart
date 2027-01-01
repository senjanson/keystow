import 'dart:convert';

import '../../vault/domain/person_name.dart';
import '../../vault/domain/vault_item_model.dart';

/// 从别的密码管理器读出来、还没写进密码库的一条数据。
///
/// 各种来源（CSV、Bitwarden JSON）都先转成它，后面的去重、建分类、写入只有一套。
class ImportEntry {
  /// 来源里没有标题时是空的，写入时换成“未命名”。
  final String title;

  /// 来源里的文件夹 / 分组名，导入时变成分类。
  final String? folder;
  final bool favorite;

  final LoginData? login;
  final CardData? card;
  final IdentityData? identity;
  final SecureNoteData? note;

  /// 来源里记的创建和修改时间（毫秒），没有时是 null，写入时用导入的时间。
  final int? createdAt;
  final int? updatedAt;

  /// 原来带着通行密钥，这里存不下，没有导入。
  final bool lostPasskey;

  /// 原来带着附件，只留下了文件名。
  final bool lostAttachment;

  const ImportEntry._(
    this.title, {
    required this.folder,
    required this.favorite,
    required this.login,
    required this.card,
    required this.identity,
    required this.note,
    required this.createdAt,
    required this.updatedAt,
    required this.lostPasskey,
    required this.lostAttachment,
  });

  const ImportEntry.login(
    this.title,
    LoginData data, {
    this.folder,
    this.favorite = false,
  })  : login = data,
        card = null,
        identity = null,
        note = null,
        createdAt = null,
        updatedAt = null,
        lostPasskey = false,
        lostAttachment = false;

  const ImportEntry.card(
    this.title,
    CardData data, {
    this.folder,
    this.favorite = false,
  })  : login = null,
        card = data,
        identity = null,
        note = null,
        createdAt = null,
        updatedAt = null,
        lostPasskey = false,
        lostAttachment = false;

  const ImportEntry.identity(
    this.title,
    IdentityData data, {
    this.folder,
    this.favorite = false,
  })  : login = null,
        card = null,
        identity = data,
        note = null,
        createdAt = null,
        updatedAt = null,
        lostPasskey = false,
        lostAttachment = false;

  const ImportEntry.note(
    this.title,
    SecureNoteData data, {
    this.folder,
    this.favorite = false,
  })  : login = null,
        card = null,
        identity = null,
        note = data,
        createdAt = null,
        updatedAt = null,
        lostPasskey = false,
        lostAttachment = false;

  /// 补上来源里的时间，以及哪些东西没能导进来。
  ImportEntry withSource({
    int? createdAt,
    int? updatedAt,
    bool lostPasskey = false,
    bool lostAttachment = false,
  }) =>
      ImportEntry._(
        title,
        folder: folder,
        favorite: favorite,
        login: login,
        card: card,
        identity: identity,
        note: note,
        createdAt: createdAt,
        updatedAt: updatedAt,
        lostPasskey: lostPasskey,
        lostAttachment: lostAttachment,
      );

  VaultItemType get type {
    if (login != null) return VaultItemType.login;
    if (card != null) return VaultItemType.card;
    if (identity != null) return VaultItemType.identity;
    return VaultItemType.secureNote;
  }

  /// 除了标题什么都没有。
  bool get isEmpty =>
      plainJson ==
      jsonEncode(switch (type) {
        VaultItemType.login => const LoginData().toJson(),
        VaultItemType.card => const CardData().toJson(),
        VaultItemType.identity => const IdentityData().toJson(),
        VaultItemType.secureNote => const SecureNoteData(notes: '').toJson(),
      });

  /// 列表里显示的副标题，规则和编辑页保存时一致。
  String? get subtitle {
    final value = switch (type) {
      VaultItemType.login => login!.username,
      VaultItemType.card => card!.cardholderName,
      VaultItemType.identity =>
        formatPersonName(identity!.firstName, identity!.lastName),
      VaultItemType.secureNote => null,
    };
    return (value == null || value.isEmpty) ? null : value;
  }

  /// 要加密保存的内容。
  String get plainJson => jsonEncode(switch (type) {
        VaultItemType.login => login!.toJson(),
        VaultItemType.card => card!.toJson(),
        VaultItemType.identity => identity!.toJson(),
        VaultItemType.secureNote => note!.toJson(),
      });
}

/// 去掉首尾空白，空的返回 null。
String? importNonEmpty(String? s) =>
    (s == null || s.trim().isEmpty) ? null : s.trim();

/// 密码类的值：首尾的空格也是值的一部分，不能 trim，只把空的变成 null。
String? importSecret(String? s) => (s == null || s.isEmpty) ? null : s;

/// 把非空的值拼成自定义字段，空的不加。值原样保留：SSH 私钥少了最后的换行就用不了。
List<CustomField> importExtraFields(
  Map<String, String?> values, {
  Set<String> hidden = const {},
}) =>
    [
      for (final e in values.entries)
        if (importNonEmpty(e.value) != null)
          CustomField(
            name: e.key,
            value: e.value!,
            hidden: hidden.contains(e.key),
          ),
    ];

/// 没有标题时用网址的域名当标题，解析不出域名就用网址本身。
String importTitleFromUrl(String url) {
  final trimmed = url.trim();
  final host = Uri.tryParse(trimmed)?.host ?? '';
  if (host.isEmpty) return trimmed;
  return host.startsWith('www.') ? host.substring(4) : host;
}

/// 把有效期拆成（月, 年）。认得 `MM/YY`、`MM/YYYY`、`YYYY-MM`、`MM-YYYY`，
/// 认不出时两个都是 null。两位的年份补成 20xx。
(String?, String?) importSplitExpiry(String? raw) {
  final value = raw?.trim() ?? '';
  final parts = value.split(RegExp(r'[/\-. ]+'));
  if (parts.length != 2) return (null, null);
  final a = int.tryParse(parts[0]);
  final b = int.tryParse(parts[1]);
  if (a == null || b == null) return (null, null);
  final yearFirst = parts[0].length == 4;
  final month = yearFirst ? b : a;
  var year = yearFirst ? a : b;
  if (month < 1 || month > 12) return (null, null);
  if (year < 100) year += 2000;
  return (month.toString().padLeft(2, '0'), year.toString());
}

/// 一个导出文件里读出来的全部条目，交给 `BwImporter.importBatch` 写入。
///
/// 只有数据，没有闭包：在 isolate 里解密、解析完可以直接传回来。
class ImportBatch {
  /// 每项是 [ImportEntry]、null（跳过）或 [_ImportEntryError]（这一条读不出来）。
  final List<Object?> _items;

  const ImportBatch._(this._items);

  /// 逐条转换。某一条转换时抛异常只记成这一条的错误，不影响别的条目。
  factory ImportBatch.build(
      int count, ImportEntry? Function(int index) convert) {
    return ImportBatch._([
      for (int i = 0; i < count; i++) _tryConvert(() => convert(i)),
    ]);
  }

  /// 按顺序逐条转换 [sources]，规则同 [ImportBatch.build]。
  static ImportBatch map<T>(
    Iterable<T> sources,
    ImportEntry? Function(T source) convert,
  ) =>
      ImportBatch._([for (final s in sources) _tryConvert(() => convert(s))]);

  /// 把几个文件读出来的条目接在一起（比如 Dashlane 的 zip 里有好几个 CSV）。
  factory ImportBatch.concat(Iterable<ImportBatch> batches) =>
      ImportBatch._([for (final b in batches) ...b._items]);

  int get length => _items.length;

  /// 第 [index] 条，null 表示跳过；这一条读不出来时抛异常。
  ImportEntry? entryAt(int index) {
    final item = _items[index];
    if (item is _ImportEntryError) throw item;
    return item as ImportEntry?;
  }

  static Object? _tryConvert(ImportEntry? Function() convert) {
    try {
      return convert();
    } catch (e) {
      return _ImportEntryError(e.toString());
    }
  }
}

class _ImportEntryError implements Exception {
  final String message;

  const _ImportEntryError(this.message);

  @override
  String toString() => message;
}

/// 文件密码（或 KeePass 的主密码 / 密钥文件）不对。
class ImportWrongPasswordException implements Exception {
  const ImportWrongPasswordException();

  @override
  String toString() => 'ImportWrongPasswordException';
}

/// 认得这种文件，但它用了还不支持的版本或加密方式。[detail] 是给用户看的技术名称
/// （比如 `Twofish`、`KDBX 2.0`），不需要翻译。
class UnsupportedImportFileException implements Exception {
  final String detail;

  const UnsupportedImportFileException(this.detail);

  @override
  String toString() => 'UnsupportedImportFileException($detail)';
}
