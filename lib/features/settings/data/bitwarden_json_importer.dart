import 'dart:convert';

import '../../vault/domain/vault_item_model.dart';
import 'import_entry.dart';

/// 选的是 Bitwarden 加密过的 JSON 导出（账号加密或设了文件密码），里面读不出明文。
class EncryptedImportFileException implements Exception {
  const EncryptedImportFileException();

  @override
  String toString() => 'EncryptedImportFileException';
}

/// Bitwarden 的未加密 JSON 导出（个人密码库和组织密码库）。
///
/// CSV 导出里只有登录和安全备注，银行卡和身份只在 JSON 里。
class BitwardenJsonExport {
  final List<Object?> _items;

  /// 文件夹 / 集合的 id → 名字。
  final Map<String, String> _folderNames;

  BitwardenJsonExport._(this._items, this._folderNames);

  int get length => _items.length;

  /// 解析文本形式的导出，不是 JSON 或不是 Bitwarden 的导出时返回 null。
  static BitwardenJsonExport? parseText(String json) {
    final Object? decoded;
    try {
      decoded = jsonDecode(json);
    } on FormatException {
      return null;
    }
    return tryParse(decoded);
  }

  /// [decoded] 不是 Bitwarden 的导出时返回 null；是加密的导出时抛
  /// [EncryptedImportFileException]。
  static BitwardenJsonExport? tryParse(Object? decoded) {
    if (decoded is! Map) return null;
    if (decoded['encrypted'] == true) {
      throw const EncryptedImportFileException();
    }
    final items = decoded['items'];
    if (items is! List) return null;
    final names = <String, String>{};
    for (final key in const ['folders', 'collections']) {
      final list = decoded[key];
      if (list is! List) continue;
      for (final f in list) {
        if (f is Map && f['id'] is String && f['name'] is String) {
          names[f['id'] as String] = f['name'] as String;
        }
      }
    }
    return BitwardenJsonExport._(items, names);
  }

  /// 第 [index] 条。已在回收站或没有内容的返回 null（跳过）。
  ImportEntry? entryAt(int index) {
    final item = _items[index];
    if (item is! Map) return null;
    final name = _str(item['name']) ?? '';
    if (item['deletedDate'] != null) return null;
    final passkeys = _map(item['login'])['fido2Credentials'];
    return _convert(item, name)?.withSource(
      createdAt: _millis(item['creationDate']),
      updatedAt: _millis(item['revisionDate']),
      lostPasskey: passkeys is List && passkeys.isNotEmpty,
    );
  }

  static int? _millis(Object? raw) =>
      DateTime.tryParse(_str(raw) ?? '')?.millisecondsSinceEpoch;

  ImportEntry? _convert(Map item, String name) {
    final folder = _folderOf(item);
    final favorite = item['favorite'] == true;
    final notes = importNonEmpty(_str(item['notes']));
    final fields = _customFields(item['fields']);

    switch (item['type']) {
      case 1:
        final login = _map(item['login']);
        return ImportEntry.login(
          name,
          LoginData(
            urls: [
              if (login['uris'] is List)
                for (final u in login['uris'] as List)
                  if (u is Map)
                    if (importNonEmpty(_str(u['uri'])) case final uri?) uri,
            ],
            username: importNonEmpty(_str(login['username'])),
            password: importSecret(_str(login['password'])),
            totp: importNonEmpty(_str(login['totp'])),
            notes: notes,
            customFields: fields,
            passwordHistory: _passwordHistory(item['passwordHistory']),
          ),
          folder: folder,
          favorite: favorite,
        );
      case 2:
        return ImportEntry.note(
          name,
          SecureNoteData(
              notes: _str(item['notes']) ?? '', customFields: fields),
          folder: folder,
          favorite: favorite,
        );
      case 3:
        final card = _map(item['card']);
        final month = int.tryParse(_str(card['expMonth'])?.trim() ?? '');
        return ImportEntry.card(
          name,
          CardData(
            cardholderName: importNonEmpty(_str(card['cardholderName'])),
            number: importNonEmpty(_str(card['number']))
                ?.replaceAll(RegExp(r'[\s-]'), ''),
            brand: importNonEmpty(_str(card['brand'])),
            // Bitwarden 存的是 "6"，这里的月份是两位
            expMonth: month == null
                ? importNonEmpty(_str(card['expMonth']))
                : month.toString().padLeft(2, '0'),
            expYear: importNonEmpty(_str(card['expYear'])),
            cvv: importSecret(_str(card['code'])),
            notes: notes,
            customFields: fields,
          ),
          folder: folder,
          favorite: favorite,
        );
      case 4:
        final id = _map(item['identity']);
        return ImportEntry.identity(
          name,
          IdentityData(
            firstName: importNonEmpty(_str(id['firstName'])),
            lastName: importNonEmpty(_str(id['lastName'])),
            email: importNonEmpty(_str(id['email'])),
            phone: importNonEmpty(_str(id['phone'])),
            address: importNonEmpty([
              for (final key in const [
                'address1',
                'address2',
                'address3',
                'city',
                'state',
                'postalCode',
                'country',
              ])
                if (importNonEmpty(_str(id[key])) case final part?) part,
            ].join('\n')),
            notes: notes,
            // 这里的身份没有对应栏位的内容放进自定义字段，不能丢
            customFields: [
              ...importExtraFields(
                {
                  'Title': _str(id['title']),
                  'Middle name': _str(id['middleName']),
                  'Company': _str(id['company']),
                  'Username': _str(id['username']),
                  'SSN': _str(id['ssn']),
                  'Passport number': _str(id['passportNumber']),
                  'License number': _str(id['licenseNumber']),
                },
                hidden: const {'SSN', 'Passport number', 'License number'},
              ),
              ...fields,
            ],
          ),
          folder: folder,
          favorite: favorite,
        );
      case 5:
        // SSH 密钥没有对应的类型，存成安全备注，私钥默认隐藏
        final key = _map(item['sshKey']);
        return ImportEntry.note(
          name,
          SecureNoteData(
            notes: _str(item['notes']) ?? '',
            customFields: [
              ...importExtraFields(
                {
                  'Private key': _str(key['privateKey']),
                  'Public key': _str(key['publicKey']),
                  'Fingerprint': _str(key['keyFingerprint']),
                },
                hidden: const {'Private key'},
              ),
              ...fields,
            ],
          ),
          folder: folder,
          favorite: favorite,
        );
      default:
        // 还不认识的类型（比如 Bitwarden 新加的银行账户、护照）：
        // 能读到的内容存成安全备注，默认隐藏；什么内容都没有就跳过
        final extra = [
          for (final e in item.entries)
            if (e.value is Map)
              for (final f in (e.value as Map).entries)
                if (f.value is String || f.value is num)
                  if (importNonEmpty(_str(f.value)) case final value?)
                    CustomField(
                      name: f.key.toString(),
                      value: value,
                      hidden: true,
                    ),
        ];
        if (notes == null && fields.isEmpty && extra.isEmpty) return null;
        return ImportEntry.note(
          name,
          SecureNoteData(
            notes: _str(item['notes']) ?? '',
            customFields: [...extra, ...fields],
          ),
          folder: folder,
          favorite: favorite,
        );
    }
  }

  /// 个人库用 folderId；组织库没有文件夹，用第一个集合。
  String? _folderOf(Map item) {
    final folderId = item['folderId'];
    if (folderId is String && _folderNames[folderId] != null) {
      return _folderNames[folderId];
    }
    final collections = item['collectionIds'];
    if (collections is List) {
      for (final id in collections) {
        if (_folderNames[id] case final name?) return name;
      }
    }
    return null;
  }

  /// 字段类型：0 文本、1 隐藏、2 开关、3 关联到别的栏位（没有自己的值，不导入）。
  static List<CustomField> _customFields(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final f in raw)
        if (f is Map && f['type'] != 3)
          if (_str(f['name']) != null || _str(f['value']) != null)
            CustomField(
              name: _str(f['name']) ?? '',
              value: _str(f['value']) ?? '',
              hidden: f['type'] == 1,
            ),
    ];
  }

  static List<PasswordHistoryEntry> _passwordHistory(Object? raw) {
    if (raw is! List) return const [];
    final entries = <PasswordHistoryEntry>[];
    for (final h in raw) {
      if (h is! Map) continue;
      final password = _str(h['password']);
      final usedAt = DateTime.tryParse(_str(h['lastUsedDate']) ?? '');
      if (password == null || password.isEmpty || usedAt == null) continue;
      entries.add(PasswordHistoryEntry(
        password: password,
        changedAt: usedAt.millisecondsSinceEpoch,
      ));
    }
    // 最新的在前，和这里保存的顺序一致
    entries.sort((a, b) => b.changedAt.compareTo(a.changedAt));
    return entries.take(kPasswordHistoryLimit).toList();
  }

  static Map _map(Object? raw) => raw is Map ? raw : const {};

  static String? _str(Object? raw) => switch (raw) {
        null => null,
        String s => s,
        _ => raw.toString(),
      };
}
