import 'dart:convert';

import 'package:archive/archive.dart';

import '../../vault/domain/vault_item_model.dart';
import 'import_entry.dart';

/// 1Password 的 `.1pux` 导出：一个 zip，里面的 `export.data` 是
/// `accounts[] → vaults[] → items[]` 的 JSON。
///
/// 结构照 1Password 官方的 1PUX 格式说明（support.1password.com/1pux-format），
/// 字段细节对照 Bitwarden 的 `onepassword-1pux-importer.ts` 和 Proton Pass 的
/// 1PUX 读取器及其样本。
class OnePuxExport {
  OnePuxExport._();

  /// [archive] 里没有 `export.data` 时返回 null（不是 1PUX）。
  static ImportBatch? tryParse(Archive archive) {
    final file = archive.findFile('export.data');
    if (file == null) return null;
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(file.readBytes() ?? const []));
    } on FormatException {
      return null;
    }
    return fromJson(decoded);
  }

  /// [decoded] 是 `export.data` 解析出来的 JSON，结构不对时返回 null。
  static ImportBatch? fromJson(Object? decoded) {
    if (decoded is! Map || decoded['accounts'] is! List) return null;
    final items = <(Map, String?)>[];
    for (final account in decoded['accounts'] as List) {
      if (account is! Map || account['vaults'] is! List) continue;
      for (final vault in account['vaults'] as List) {
        if (vault is! Map || vault['items'] is! List) continue;
        final name = _str(_map(vault['attrs'])['name']);
        for (final item in vault['items'] as List) {
          if (item is Map) items.add((item, importNonEmpty(name)));
        }
      }
    }
    return ImportBatch.map(items, (i) => _entry(i.$1, i.$2));
  }

  static ImportEntry? _entry(Map item, String? vaultName) {
    // 官方只列了 active 和 archived 两种状态。归档的照常导入（这里没有归档的概念，
    // 丢掉就是丢数据）；万一出现回收站状态，和别的来源一样不导入
    final state = _str(item['state'])?.toLowerCase();
    if (state == 'trashed' || state == 'deleted') return null;
    final details = _map(item['details']);
    return _convert(item, vaultName)?.withSource(
      lostAttachment: _map(details['documentAttributes']).isNotEmpty ||
          _Fields.fromSections(details['sections']).hasFile,
    );
  }

  static ImportEntry? _convert(Map item, String? vaultName) {
    final overview = _map(item['overview']);
    final details = _map(item['details']);
    final title = importNonEmpty(_str(overview['title']));
    final category = _str(item['categoryUuid']) ?? '';
    final favorite = (item['favIndex'] is num) && (item['favIndex'] as num) > 0;
    final notes = _str(details['notesPlain']) ?? '';
    final fields = _Fields.fromSections(details['sections']);

    final tags = overview['tags'];
    final extra = <CustomField>[
      if (tags is List && tags.isNotEmpty)
        CustomField(
            name: 'Tags', value: tags.map(_str).whereType<String>().join(', ')),
      if (_str(_map(details['documentAttributes'])['fileName'])
          case final name?)
        // 附件存不下，至少留下文件名
        CustomField(name: 'Attachment', value: name),
    ];

    switch (category) {
      case '002':
        return _card(title, fields, notes, extra, vaultName, favorite);
      case '003':
        return ImportEntry.note(
          title ?? '',
          SecureNoteData(
              notes: notes, customFields: [...fields.rest(), ...extra]),
          folder: vaultName,
          favorite: favorite,
        );
      case '004':
        return _identity(title, fields, notes, extra, vaultName, favorite);
    }

    // 登录（001）、密码（005），以及数据库、Wi-Fi、服务器、API 凭据这些带账号密码的类别
    final loginFields = details['loginFields'];
    String? username;
    String? password = importSecret(_str(details['password']));
    final formFields = <CustomField>[];
    if (loginFields is List) {
      for (final f in loginFields) {
        if (f is! Map) continue;
        final value = _str(f['value']) ?? '';
        switch (_str(f['designation'])) {
          case 'username':
            username ??= importNonEmpty(value);
          case 'password':
            password ??= importSecret(value);
          default:
            // 网页表单上记下来的其他输入框
            if (value.isEmpty || f['fieldType'] == 'C') continue;
            formFields.add(CustomField(
              name: _str(f['name']) ?? _str(f['id']) ?? '',
              value: value,
              hidden: f['fieldType'] == 'P',
            ));
        }
      }
    }
    // 不是 001 的类别，账号密码在 section 里
    username ??=
        importNonEmpty(fields.take(const ['username', 'network_name']));
    password ??= importSecret(
      fields.take(const ['password', 'wireless_password', 'credential']),
    );
    final totp = fields.takeTotp();

    final urls = <String>[];
    final rawUrls = overview['urls'];
    if (rawUrls is List) {
      for (final u in rawUrls) {
        if (importNonEmpty(_str(_map(u)['url'])) case final url?) urls.add(url);
      }
    }
    if (importNonEmpty(_str(overview['url'])) case final url?
        when !urls.contains(url)) {
      urls.insert(0, url);
    }
    if (category == '110') {
      if (importNonEmpty(fields.take(const ['url'])) case final url?) {
        urls.add(url);
      }
    }

    final custom = [...formFields, ...fields.rest(), ...extra];
    final history = _history(details['passwordHistory']);
    final hasLogin = username != null ||
        password != null ||
        urls.isNotEmpty ||
        totp != null ||
        // 安全备注里放不下旧密码
        history.isNotEmpty;
    final name =
        title ?? (urls.isEmpty ? null : importTitleFromUrl(urls.first));
    if (!hasLogin) {
      // 软件许可、银行账户、证件、文档这类没有账号密码的：存成安全备注，字段都留着
      if (notes.trim().isEmpty && custom.isEmpty) return null;
      return ImportEntry.note(
        name ?? '',
        SecureNoteData(notes: notes, customFields: custom),
        folder: vaultName,
        favorite: favorite,
      );
    }
    return ImportEntry.login(
      name ?? username ?? '',
      LoginData(
        urls: urls,
        username: username,
        password: password,
        totp: totp,
        notes: importNonEmpty(notes),
        customFields: custom,
        passwordHistory: history,
      ),
      folder: vaultName,
      favorite: favorite,
    );
  }

  static ImportEntry _card(
    String? title,
    _Fields fields,
    String notes,
    List<CustomField> extra,
    String? folder,
    bool favorite,
  ) {
    final holder = importNonEmpty(fields.take(const ['cardholder']));
    final name = title ?? holder ?? '';
    final (month, year) = _monthYear(fields.takeRaw('expiry'));
    return ImportEntry.card(
      name,
      CardData(
        cardholderName: holder,
        number: importNonEmpty(fields.take(const ['ccnum']))
            ?.replaceAll(RegExp(r'[\s-]'), ''),
        // 旧导出是 creditCardType，新导出是 menu（比如 "mc"），都是字符串
        brand: importNonEmpty(fields.take(const ['type'])),
        expMonth: month,
        expYear: year,
        cvv: importSecret(fields.take(const ['cvv'])),
        notes: importNonEmpty(notes),
        customFields: [...fields.rest(), ...extra],
      ),
      folder: folder,
      favorite: favorite,
    );
  }

  static ImportEntry _identity(
    String? title,
    _Fields fields,
    String notes,
    List<CustomField> extra,
    String? folder,
    bool favorite,
  ) {
    final first = importNonEmpty(fields.take(const ['firstname']));
    final last = importNonEmpty(fields.take(const ['lastname']));
    final name =
        title ?? [if (first != null) first, if (last != null) last].join(' ');
    return ImportEntry.identity(
      name,
      IdentityData(
        firstName: first,
        lastName: last,
        email: importNonEmpty(fields.take(const ['email'])),
        phone: importNonEmpty(
          fields.take(const ['defphone', 'cellphone', 'homephone', 'busphone']),
        ),
        address: importNonEmpty(fields.take(const ['address'])),
        notes: importNonEmpty(notes),
        customFields: [...fields.rest(), ...extra],
      ),
      folder: folder,
      favorite: favorite,
    );
  }

  static List<PasswordHistoryEntry> _history(Object? raw) {
    if (raw is! List) return const [];
    final entries = <PasswordHistoryEntry>[];
    for (final h in raw) {
      final value = _str(_map(h)['value']);
      final time = _map(h)['time'];
      if (value == null || value.isEmpty || time is! num) continue;
      // 官方是秒；Bitwarden 说也见过 13 位的毫秒
      final ms = time > 100000000000 ? time.toInt() : (time * 1000).toInt();
      entries.add(PasswordHistoryEntry(password: value, changedAt: ms));
    }
    entries.sort((a, b) => b.changedAt.compareTo(a.changedAt));
    return entries.take(kPasswordHistoryLimit).toList();
  }

  /// monthYear 是 YYYYMM 形式的整数。
  static (String?, String?) _monthYear(Object? raw) {
    final value = raw is num ? raw.toInt().toString() : _str(raw) ?? '';
    if (value.length != 6) return (null, null);
    final month = int.tryParse(value.substring(4));
    if (month == null || month < 1 || month > 12) return (null, null);
    return (value.substring(4), value.substring(0, 4));
  }
}

/// 条目 sections 里的全部字段，按 id 取出有对应栏位的，剩下的变成自定义字段。
class _Fields {
  final List<_Field> _all;

  _Fields(this._all);

  factory _Fields.fromSections(Object? sections) {
    final all = <_Field>[];
    if (sections is List) {
      for (final s in sections) {
        final fields = _map(s)['fields'];
        if (fields is! List) continue;
        for (final f in fields) {
          if (f is! Map || f['value'] is! Map) continue;
          final value = f['value'] as Map;
          if (value.isEmpty) continue;
          // value 对象只有一个键，键名就是值的类型
          final type = value.keys.first.toString();
          all.add(_Field(
            id: _str(f['id']) ?? '',
            title: _str(f['title']) ?? '',
            type: type,
            raw: value.values.first,
          ));
        }
      }
    }
    return _Fields(all);
  }

  bool get hasFile => _all.any((f) => f.type == 'file');

  /// 第一个 id 在 [ids] 里且有值的字段，按文本取出并移除。
  String? take(List<String> ids) {
    for (final id in ids) {
      final i = _all.indexWhere((f) => f.id == id && f.text.isNotEmpty);
      if (i >= 0) return _all.removeAt(i).text;
    }
    return null;
  }

  /// 取出原始值（比如 monthYear 的整数）。
  Object? takeRaw(String id) {
    final i = _all.indexWhere((f) => f.id == id);
    return i < 0 ? null : _all.removeAt(i).raw;
  }

  /// 第一个 TOTP 字段放进验证码，其余的留在自定义字段里。
  String? takeTotp() {
    final i =
        _all.indexWhere((f) => f.type == 'totp' && f.text.trim().isNotEmpty);
    return i < 0 ? null : _all.removeAt(i).text.trim();
  }

  List<CustomField> rest() => [
        for (final f in _all)
          if (f.text.trim().isNotEmpty)
            CustomField(
              name: f.title.isNotEmpty ? f.title : f.id,
              value: f.text,
              hidden: const {'concealed', 'totp', 'sshKey'}.contains(f.type),
            ),
      ];
}

class _Field {
  final String id;
  final String title;
  final String type;
  final Object? raw;

  _Field({
    required this.id,
    required this.title,
    required this.type,
    required this.raw,
  });

  /// 按值的类型转成文本：日期是 unix 秒，monthYear 是 YYYYMM，email 和地址是对象。
  String get text {
    final value = raw;
    switch (type) {
      case 'date':
        if (value is! num) return _str(value) ?? '';
        final d = DateTime.fromMillisecondsSinceEpoch(
          (value * 1000).toInt(),
          isUtc: true,
        );
        return '${d.year.toString().padLeft(4, '0')}-'
            '${d.month.toString().padLeft(2, '0')}-'
            '${d.day.toString().padLeft(2, '0')}';
      case 'monthYear':
        final s = value is num ? value.toInt().toString() : _str(value) ?? '';
        return s.length == 6 ? '${s.substring(4)}/${s.substring(0, 4)}' : s;
      case 'email':
        return value is Map
            ? _str(value['email_address']) ?? ''
            : _str(value) ?? '';
      case 'address':
        if (value is! Map) return _str(value) ?? '';
        return [
          for (final key in const ['street', 'city', 'state', 'zip', 'country'])
            if (importNonEmpty(_str(value[key])) case final part?) part,
        ].join('\n');
      case 'sshKey':
        if (value is! Map) return _str(value) ?? '';
        // Bitwarden 说外层的 privateKey 格式不稳定，metadata 里的是 PKCS#8
        return _str(_map(value['metadata'])['privateKey']) ??
            _str(value['privateKey']) ??
            '';
      case 'file':
        return value is Map ? _str(value['fileName']) ?? '' : '';
      default:
        return value is Map || value is List
            ? jsonEncode(value)
            : _str(value) ?? '';
    }
  }
}

Map _map(Object? raw) => raw is Map ? raw : const {};

String? _str(Object? raw) => switch (raw) {
      null => null,
      String s => s,
      _ => raw.toString(),
    };
