import '../../vault/domain/vault_item_model.dart';
import 'import_entry.dart';

/// Enpass 的 JSON 导出：`{folders: [...], items: [...]}`，每个条目的内容都在 `fields` 里。
///
/// 结构对照 Bitwarden 的 `enpass-json-importer.ts`、Proton Pass 的 Enpass 读取器
/// 和两边的样本。
class EnpassJsonExport {
  EnpassJsonExport._();

  /// [decoded] 不是 Enpass 的导出时返回 null。
  static ImportBatch? tryParse(Object? decoded) {
    if (decoded is! Map || decoded['items'] is! List) return null;
    final items = (decoded['items'] as List).whereType<Map>().toList();
    // Bitwarden 的 JSON 也有 items，靠 Enpass 独有的键区分
    final looksLikeEnpass = items.every(
      (i) => i.containsKey('template_type') || i.containsKey('category'),
    );
    if (!looksLikeEnpass || decoded.containsKey('encrypted')) return null;

    final folders = _folderPaths(decoded['folders']);
    return ImportBatch.map(items, (i) => _entry(i, folders));
  }

  /// 文件夹 uuid → 完整路径（父文件夹在前，用 `/` 连接）。
  static Map<String, String> _folderPaths(Object? raw) {
    final byId = <String, Map>{};
    if (raw is List) {
      for (final f in raw) {
        if (f is Map && f['uuid'] is String) byId[f['uuid'] as String] = f;
      }
    }
    String path(String id, Set<String> seen) {
      final f = byId[id]!;
      final title = (f['title'] ?? '').toString().trim();
      final parent = f['parent_uuid'];
      // seen 防止父子关系成环时死循环
      if (parent is String && byId.containsKey(parent) && seen.add(parent)) {
        final parentPath = path(parent, seen);
        return parentPath.isEmpty ? title : '$parentPath/$title';
      }
      return title;
    }

    return {
      for (final id in byId.keys) id: path(id, {id})
    };
  }

  static ImportEntry? _entry(Map item, Map<String, String> folderPaths) {
    // 回收站里的不导入，和别的来源一致；归档的照常导入
    if (_isTrue(item['trashed'])) return null;
    final attachments = item['attachments'];
    return _convert(item, folderPaths).withSource(
      lostAttachment: attachments is List && attachments.isNotEmpty,
    );
  }

  static ImportEntry _convert(Map item, Map<String, String> folderPaths) {
    final title = importNonEmpty(_str(item['title']));
    final notes = _str(item['note']) ?? '';
    final favorite = _isTrue(item['favorite']);
    final category = (_str(item['category']) ?? '').toLowerCase();
    final template = (_str(item['template_type']) ?? '').toLowerCase();

    final folderIds =
        item['folders'] is List ? item['folders'] as List : const [];
    final folderNames = [
      for (final id in folderIds)
        if (importNonEmpty(folderPaths[id]) case final p?) p,
    ];
    final extra = <CustomField>[
      // 一个条目可以在多个文件夹里，这里只有一个分类，其余的记下来
      if (folderNames.length > 1)
        CustomField(name: 'Folders', value: folderNames.skip(1).join(', ')),
      if (item['attachments'] is List)
        for (final a in item['attachments'] as List)
          if (a is Map && importNonEmpty(_str(a['name'])) != null)
            // 附件存不下，至少留下文件名
            CustomField(name: 'Attachment', value: _str(a['name'])!.trim()),
    ];
    final folder = folderNames.isEmpty ? null : folderNames.first;

    final fields = <_Field>[
      if (item['fields'] is List)
        for (final f in item['fields'] as List)
          if (f is Map &&
              f['type'] != 'section' &&
              // 删掉的字段还留在导出里，导进来等于把它复活
              !_isTrue(f['deleted']))
            _Field(f),
    ];

    if (template.startsWith('creditcard.') || category == 'creditcard') {
      return _card(title, fields, notes, extra, folder, favorite);
    }
    if (template.startsWith('identity.') || category == 'identity') {
      return _identity(title, fields, notes, extra, folder, favorite);
    }
    final hasPassword =
        fields.any((f) => f.type == 'password' && f.value.isNotEmpty);
    if (template.startsWith('login.') ||
        template.startsWith('password.') ||
        category == 'login' ||
        category == 'password' ||
        hasPassword) {
      return _login(title, fields, notes, extra, folder, favorite);
    }
    return ImportEntry.note(
      title ?? '',
      SecureNoteData(notes: notes, customFields: [..._rest(fields), ...extra]),
      folder: folder,
      favorite: favorite,
    );
  }

  static ImportEntry _login(
    String? title,
    List<_Field> fields,
    String notes,
    List<CustomField> extra,
    String? folder,
    bool favorite,
  ) {
    final usernameField = _take(fields, (f) => f.type == 'username');
    final emailField = _take(fields, (f) => f.type == 'email');
    final passwordField = _take(fields, (f) => f.type == 'password');
    final totp = _take(fields, (f) => f.type == 'totp')?.value.trim();
    final urls = <String>[];
    for (var u = _take(fields, (f) => f.type == 'url');
        u != null;
        u = _take(fields, (f) => f.type == 'url')) {
      if (u.value.trim().isNotEmpty) urls.add(u.value.trim());
    }
    // Enpass 把用户名和邮箱分成两栏，这里只有用户名：用户名为空时用邮箱，
    // 两个都有时邮箱放进自定义字段
    final username = importNonEmpty(usernameField?.value) ??
        importNonEmpty(emailField?.value);
    final name =
        title ?? (urls.isEmpty ? null : importTitleFromUrl(urls.first));
    return ImportEntry.login(
      name ?? username ?? '',
      LoginData(
        urls: urls,
        username: username,
        password: importSecret(passwordField?.value),
        totp: importNonEmpty(totp),
        notes: importNonEmpty(notes),
        customFields: [
          if (importNonEmpty(usernameField?.value) != null &&
              emailField != null)
            emailField.toCustom(),
          ..._rest(fields),
          ...extra,
        ],
        // 不确定历史里是否包含当前值，去掉和当前密码相同的
        passwordHistory: [
          for (final h
              in passwordField?.history ?? const <PasswordHistoryEntry>[])
            if (h.password != passwordField?.value) h,
        ],
      ),
      folder: folder,
      favorite: favorite,
    );
  }

  static ImportEntry _card(
    String? title,
    List<_Field> fields,
    String notes,
    List<CustomField> extra,
    String? folder,
    bool favorite,
  ) {
    final holder =
        importNonEmpty(_take(fields, (f) => f.type == 'ccName')?.value);
    final name = title ?? holder ?? '';
    final expiry = _take(fields, (f) => f.type == 'ccExpiry');
    final (month, year) = importSplitExpiry(expiry?.value);
    return ImportEntry.card(
      name,
      CardData(
        cardholderName: holder,
        number:
            importNonEmpty(_take(fields, (f) => f.type == 'ccNumber')?.value)
                ?.replaceAll(RegExp(r'[\s-]'), ''),
        brand: importNonEmpty(_take(fields, (f) => f.type == 'ccType')?.value),
        expMonth: month,
        expYear: year,
        cvv: importSecret(_take(fields, (f) => f.type == 'ccCvc')?.value),
        notes: importNonEmpty(notes),
        customFields: [
          // 有效期是用户随手填的文本，认不出格式时原样留着
          if (month == null && expiry != null && expiry.value.trim().isNotEmpty)
            expiry.toCustom(),
          ..._rest(fields),
          ...extra,
        ],
      ),
      folder: folder,
      favorite: favorite,
    );
  }

  /// 身份模板里的字段大多是 text 类型，只能按模板固定的 uid 区分，
  /// 编号对照 Proton Pass 的 `ENPASS_IDENTITY_FIELD_MAP`。
  static ImportEntry _identity(
    String? title,
    List<_Field> fields,
    String notes,
    List<CustomField> extra,
    String? folder,
    bool favorite,
  ) {
    String? byUid(List<int> uids) {
      for (final uid in uids) {
        final f =
            _take(fields, (f) => f.uid == uid && f.value.trim().isNotEmpty);
        if (f != null) return f.value.trim();
      }
      return null;
    }

    final first = byUid(const [130]);
    final last = byUid(const [132]);
    final email = byUid(const [165]) ??
        importNonEmpty(
            _take(fields, (f) => f.type == 'email' && f.value.isNotEmpty)
                ?.value);
    final phone = byUid(const [149, 151, 140]) ??
        importNonEmpty(
            _take(fields, (f) => f.type == 'phone' && f.value.isNotEmpty)
                ?.value);
    final address = [
      for (final uid in const [143, 144, 145, 147, 146])
        if (byUid([uid]) case final part?) part,
    ].join('\n');
    final name =
        title ?? [if (first != null) first, if (last != null) last].join(' ');
    return ImportEntry.identity(
      name,
      IdentityData(
        firstName: first,
        lastName: last,
        email: email,
        phone: phone,
        address: importNonEmpty(address),
        notes: importNonEmpty(notes),
        customFields: [..._rest(fields), ...extra],
      ),
      folder: folder,
      favorite: favorite,
    );
  }

  static _Field? _take(List<_Field> fields, bool Function(_Field) test) {
    // 同类型有好几个时优先取有值的
    var i = fields.indexWhere((f) => test(f) && f.value.trim().isNotEmpty);
    if (i < 0) i = fields.indexWhere(test);
    return i < 0 ? null : fields.removeAt(i);
  }

  static List<CustomField> _rest(List<_Field> fields) => [
        for (final f in fields)
          if (f.hidden ? f.value.isNotEmpty : f.value.trim().isNotEmpty)
            f.toCustom(),
      ];
}

class _Field {
  final String label;
  final String type;
  final String value;
  final bool sensitive;
  final int? uid;
  final List<PasswordHistoryEntry> history;

  _Field(Map f)
      : label = _str(f['label']) ?? '',
        type = _str(f['type']) ?? '',
        value = _str(f['value']) ?? '',
        sensitive = _isTrue(f['sensitive']),
        uid = f['uid'] is num ? (f['uid'] as num).toInt() : null,
        history = _history(f['history']);

  /// PIN、交易密码、身份模板里的社保号（uid 212）在 Enpass 里不一定标了 sensitive
  bool get hidden =>
      sensitive ||
      uid == 212 ||
      const {'password', 'pin', 'ccCvc', 'ccPin', 'ccTxnpassword', 'totp'}
          .contains(type);

  CustomField toCustom() => CustomField(
        name: label.isEmpty ? type : label,
        // 密码、PIN 首尾的空格也是值的一部分
        value: type == 'multiline' || hidden ? value : value.trim(),
        hidden: hidden,
      );

  static List<PasswordHistoryEntry> _history(Object? raw) {
    if (raw is! List) return const [];
    final entries = <PasswordHistoryEntry>[
      for (final h in raw)
        if (h is Map &&
            h['encrypted'] != true &&
            (_str(h['value']) ?? '').isNotEmpty &&
            h['updated_at'] is num)
          PasswordHistoryEntry(
            password: _str(h['value'])!,
            changedAt: ((h['updated_at'] as num) * 1000).toInt(),
          ),
    ];
    entries.sort((a, b) => b.changedAt.compareTo(a.changedAt));
    return entries.take(kPasswordHistoryLimit).toList();
  }
}

bool _isTrue(Object? raw) => raw == true || (raw is num && raw > 0);

String? _str(Object? raw) => switch (raw) {
      null => null,
      String s => s,
      _ => raw.toString(),
    };
