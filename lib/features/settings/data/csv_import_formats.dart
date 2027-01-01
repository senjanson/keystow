import 'dart:convert';

import '../../vault/domain/vault_item_model.dart';
import 'import_entry.dart';

/// 支持的 CSV 来源。
enum CsvImportFormat {
  /// folder,favorite,type,name,notes,fields,reprompt,login_uri,login_username,login_password,login_totp
  bitwarden,

  /// Chrome / Edge：name,url,username,password,note（较早的版本没有 note）
  chrome,

  /// Safari / iCloud 钥匙串：Title,URL,Username,Password,Notes,OTPAuth
  safari,

  /// 1Password：Title,Url,Username,Password,OTPAuth,Favorite,Archived,Tags,Notes
  onePassword,

  /// LastPass：url,username,password,totp,extra,name,grouping,fav（旧版没有 totp）
  lastPass,

  /// Firefox：url,username,password,httpRealm,formActionOrigin,guid,timeCreated,…
  firefox,

  /// KeePassXC：Group,Title,Username,Password,URL,Notes,TOTP,Icon,Last Modified,Created
  keePassXc,

  /// KeePass 2 的「KeePass CSV (1.x)」：Account,Login Name,Password,Web Site,Comments
  keePass,

  /// Dashlane 的 credentials.csv：username,username2,username3,title,password,note,url,category,otpSecret
  /// （新版最后一列是 otpUrl）
  dashlane,

  /// Dashlane 的 securenotes.csv：title,note
  dashlaneNotes,

  /// Dashlane 的 payments.csv：type,account_name,account_holder,cc_number,code,
  /// expiration_month,expiration_year,routing_number,account_number,country,issuing_bank
  /// （新版多 note、name 两列）
  dashlanePayments,

  /// Dashlane 的 ids.csv：type,number,name,issue_date,expiration_date,place_of_issue,state
  dashlaneIds,

  /// Dashlane 的 personalInfo.csv：type,title,first_name,middle_name,last_name,login,
  /// date_of_birth,place_of_birth,email,email_type,item_name,phone_number,address,…
  /// 每行只填和自己的 type 有关的列
  dashlanePersonalInfo,

  /// Proton Pass：type,name,url,email,username,password,note,totp,createTime,modifyTime,vault
  protonPass,

  /// NordPass：name,url,additional_urls,username,password,note,cardholdername,cardnumber,
  /// cvc,pin,expirydate,zipcode,folder,full_name,phone_number,email,address1,address2,
  /// city,country,state,type,custom_fields（旧版列更少，最老的没有 type）
  nordPass,

  /// RoboForm：Name,Url,MatchUrl,Login,Pwd,Note,Folder,RfFieldsV2
  /// （旧版是 Name,Url,Login,Pwd,Note,Folder,Rf_fields）
  roboForm,
}

/// 按表头判断是哪种导出格式，认不出返回 null。
///
/// 顺序有讲究：好几家的表头都包含 name / title、url、username、password，
/// 要先用各家独有的列认出来，剩下的才当成 Chrome 或 Safari，否则它们独有的列
/// （备注、验证码、文件夹）会被悄悄丢掉。
CsvImportFormat? detectCsvFormat(List<String> headers) {
  final h = headers.map((e) => e.trim().toLowerCase()).toSet();
  bool all(List<String> keys) => h.containsAll(keys);
  bool any(List<String> keys) => keys.any(h.contains);

  if (all(const ['type', 'name']) &&
      any(const ['login_username', 'login_password', 'login_uri'])) {
    return CsvImportFormat.bitwarden;
  }
  if (all(const ['url', 'username', 'password', 'extra', 'name'])) {
    return CsvImportFormat.lastPass;
  }
  if (all(const ['name', 'url', 'username', 'password']) &&
      any(const ['cardnumber', 'additional_urls', 'cardholdername'])) {
    return CsvImportFormat.nordPass;
  }
  if (all(const ['type', 'name', 'url', 'username', 'password', 'totp']) &&
      any(const ['vault', 'email', 'createtime'])) {
    return CsvImportFormat.protonPass;
  }
  if (all(const ['type', 'number', 'name', 'issue_date', 'expiration_date'])) {
    return CsvImportFormat.dashlaneIds;
  }
  if (all(const ['type', 'first_name', 'last_name', 'item_name'])) {
    return CsvImportFormat.dashlanePersonalInfo;
  }
  if (all(const ['type', 'account_name', 'cc_number'])) {
    return CsvImportFormat.dashlanePayments;
  }
  if (all(const ['title', 'note']) && !any(const ['password', 'url'])) {
    return CsvImportFormat.dashlaneNotes;
  }
  if (all(const ['username', 'title', 'password', 'url']) &&
      any(const ['otpsecret', 'otpurl', 'username2', 'category'])) {
    return CsvImportFormat.dashlane;
  }
  if (all(const ['title', 'url', 'username', 'password']) &&
      any(const ['favorite', 'archived', 'tags'])) {
    return CsvImportFormat.onePassword;
  }
  if (all(const ['group', 'title', 'username', 'password', 'url'])) {
    return CsvImportFormat.keePassXc;
  }
  if (all(const ['title', 'url', 'username', 'password'])) {
    return CsvImportFormat.safari;
  }
  if (all(const ['name', 'url', 'username', 'password'])) {
    return CsvImportFormat.chrome;
  }
  if (all(const ['url', 'username', 'password']) &&
      any(const ['httprealm', 'formactionorigin', 'guid'])) {
    return CsvImportFormat.firefox;
  }
  if (all(const ['account', 'login name', 'password', 'web site'])) {
    return CsvImportFormat.keePass;
  }
  if (all(const ['name', 'url', 'login', 'pwd'])) {
    return CsvImportFormat.roboForm;
  }
  return null;
}

/// 把一行转成 [ImportEntry]。这一行没有可导入的内容时返回 null（跳过）。
ImportEntry? csvRowToEntry(
  CsvImportFormat format,
  List<String> headers,
  List<String> fields,
) {
  final row = _Row(headers, fields);
  return switch (format) {
    CsvImportFormat.bitwarden => _bitwarden(row),
    CsvImportFormat.chrome => _simpleLogin(
        row,
        title: row['name'],
        notes: row.has('note') ? row['note'] : row['notes'],
      ),
    CsvImportFormat.safari => _simpleLogin(
        row,
        title: row['title'],
        notes: row['notes'],
        totp: row['otpauth'],
      ),
    CsvImportFormat.onePassword => _simpleLogin(
        row,
        title: row['title'],
        notes: row['notes'],
        totp: row['otpauth'],
        // 这里一个条目只有一个分类，多个标签时取第一个
        folder: row['tags'].split(RegExp('[;,]')).first,
        favorite: _isTrue(row['favorite']),
      ),
    CsvImportFormat.lastPass => _lastPass(row),
    // Firefox 不导出名字，用域名当标题。chrome://FirefoxAccounts 那一行是
    // Firefox 同步账号自己的凭据，不是网站密码
    CsvImportFormat.firefox => row['url'].trim().startsWith('chrome://')
        ? null
        : _simpleLogin(row, title: importTitleFromUrl(row['url'])),
    CsvImportFormat.keePassXc => _simpleLogin(
        row,
        title: row['title'],
        notes: row['notes'],
        totp: row['totp'],
        folder: _keePassGroup(row['group']),
      ),
    CsvImportFormat.keePass => _simpleLogin(
        row,
        title: row['account'],
        url: row['web site'],
        username: row['login name'],
        notes: row['comments'],
      ),
    CsvImportFormat.dashlane => _simpleLogin(
        row,
        title: row['title'],
        notes: row['note'],
        totp: row.has('otpurl') && row['otpurl'].trim().isNotEmpty
            ? row['otpurl']
            : row['otpsecret'],
        folder: row['category'],
        customFields: importExtraFields({
          'username2': row['username2'],
          'username3': row['username3'],
        }),
      ),
    CsvImportFormat.dashlaneNotes => row['title'].trim().isEmpty
        ? null
        : ImportEntry.note(
            row['title'].trim(),
            SecureNoteData(notes: row['note']),
          ),
    CsvImportFormat.dashlanePayments => _dashlanePayment(row),
    CsvImportFormat.dashlaneIds => _dashlaneId(row),
    CsvImportFormat.dashlanePersonalInfo => _dashlanePersonalInfo(row),
    CsvImportFormat.protonPass => _protonPass(row),
    CsvImportFormat.nordPass => _nordPass(row),
    CsvImportFormat.roboForm => _roboForm(row, headers, fields),
  };
}

/// 一行数据，按表头（不分大小写）取值，没有这一列时是空字符串。
class _Row {
  final Map<String, String> _values = {};

  _Row(List<String> headers, List<String> fields) {
    for (int j = 0; j < headers.length && j < fields.length; j++) {
      _values.putIfAbsent(headers[j].trim().toLowerCase(), () => fields[j]);
    }
  }

  String operator [](String key) => _values[key] ?? '';

  bool has(String key) => _values.containsKey(key);
}

bool _isTrue(String value) =>
    const {'1', 'true', 'yes'}.contains(value.trim().toLowerCase());

/// Chrome 存的手机应用密码，网址是 `android://签名@包名/`。换成自动填充认的
/// `androidapp://包名`，其余的只去掉首尾空白。
String _importUrl(String url) {
  final trimmed = url.trim();
  final package = _chromeAppUrl.firstMatch(trimmed)?.group(1);
  return package == null ? trimmed : 'androidapp://$package';
}

final _chromeAppUrl =
    RegExp(r'^android://[\w+/=-]+@(\w+(?:\.\w+)+)/?$', caseSensitive: false);

/// 只有一个网址的普通登录。没有标题时用网址代替。
///
/// [url]、[username] 不传时读 `url`、`username` 两列，密码读 `password` 列。
ImportEntry? _simpleLogin(
  _Row row, {
  required String title,
  String? url,
  String? username,
  String? password,
  String? notes,
  String? totp,
  String? folder,
  bool favorite = false,
  List<CustomField> customFields = const [],
  List<String> moreUrls = const [],
}) {
  final link = _importUrl(url ?? row['url']);
  final name = title.trim().isEmpty ? link : title;
  return ImportEntry.login(
    name,
    LoginData(
      // 网址里可以有逗号，不能像 Bitwarden 的 login_uri 那样按逗号拆
      urls: [
        if (link.isNotEmpty) link,
        for (final u in moreUrls)
          if (u.trim().isNotEmpty) _importUrl(u),
      ],
      username: importNonEmpty(username ?? row['username']),
      password: importSecret(password ?? row['password']),
      totp: importNonEmpty(totp),
      notes: importNonEmpty(notes),
      customFields: customFields,
    ),
    folder: importNonEmpty(folder),
    favorite: favorite,
  );
}

// ── Bitwarden ─────────────────────────────────────────────────────────

ImportEntry? _bitwarden(_Row row) {
  // type 是关键字不是用户数据，放在最后一列时可能带着行尾空白
  final type = row['type'].trim();
  final name = row['name'];
  final folder = importNonEmpty(row['folder']);
  final favorite = row['favorite'].trim() == '1';

  if (type == 'login') {
    return ImportEntry.login(
      name,
      LoginData(
        urls: _splitUris(row['login_uri']),
        username: importNonEmpty(row['login_username']),
        password: importSecret(row['login_password']),
        totp: importNonEmpty(row['login_totp']),
        notes: importNonEmpty(row['notes']),
        customFields: _parseBitwardenFields(row['fields']),
      ),
      folder: folder,
      favorite: favorite,
    );
  }
  if (type == 'note') {
    // CSV 里的字段不带类型，并进正文，不能丢
    return ImportEntry.note(
      name,
      SecureNoteData(
        notes: [
          if (row['notes'].isNotEmpty) row['notes'],
          if (row['fields'].isNotEmpty) row['fields'],
        ].join('\n\n'),
      ),
      folder: folder,
      favorite: favorite,
    );
  }
  return null;
}

/// Bitwarden 把一个条目的多个网址用逗号拼在 login_uri 一列里。
///
/// 网址的路径里也可以有逗号，那种不能拆，否则网址被截断，还可能多出一个别人的域名。
/// 逗号后面是 `协议://`，或者前面只有域名（域名里不会有逗号）时才是分隔符。
List<String> _splitUris(String raw) {
  final uris = <String>[];
  for (final part in raw.split(',')) {
    if (uris.isEmpty ||
        _uriScheme.hasMatch(part) ||
        !uris.last.replaceFirst(_uriScheme, '').contains(RegExp('[/?#]'))) {
      uris.add(part);
    } else {
      uris.last = '${uris.last},$part';
    }
  }
  return uris.map((u) => u.trim()).where((u) => u.isNotEmpty).toList();
}

final _uriScheme = RegExp(r'^\s*[a-zA-Z][a-zA-Z0-9+.\-]*://');

/// Bitwarden 的 fields 列：每行一个 `name: value`。没有分隔符的行算上一个值的换行。
/// CSV 不带字段类型，默认隐藏，免得密保答案之类的直接显示出来。
List<CustomField> _parseBitwardenFields(String raw) {
  final fields = <CustomField>[];
  for (final line in raw.split(RegExp(r'\r\n|\r|\n'))) {
    // 字段开始之后的空行是值的一部分，跳过就会悄悄改掉多行的值
    if (line.isEmpty && fields.isEmpty) continue;
    final delimiter = line.indexOf(': ');
    if (delimiter >= 0) {
      fields.add(CustomField(
        name: line.substring(0, delimiter),
        value: line.substring(delimiter + 2),
        hidden: true,
      ));
    } else if (fields.isNotEmpty) {
      final last = fields.removeLast();
      fields.add(CustomField(
        name: last.name,
        value: '${last.value}\n$line',
        hidden: true,
      ));
    } else {
      fields.add(CustomField(name: '', value: line, hidden: true));
    }
  }
  return fields;
}

// ── LastPass ──────────────────────────────────────────────────────────

/// LastPass 没有单独的备注类型：安全备注、银行卡、地址都是网址为 `http://sn`
/// 的行，内容在 extra 列里。银行卡和地址的 extra 是一行一个 `键:值`。
ImportEntry? _lastPass(_Row row) {
  final group = importNonEmpty(row['grouping']);
  final folder = group == '(none)' ? null : group;
  final favorite = _isTrue(row['fav']);
  final extra = row['extra'];

  if (row['url'].trim() != 'http://sn') {
    return _simpleLogin(
      row,
      title: row['name'],
      // 没填网址的条目导出来是 http://
      url: row['url'].trim() == 'http://' ? '' : row['url'],
      notes: extra,
      totp: row['totp'],
      folder: folder,
      favorite: favorite,
    );
  }

  final name = row['name'].trim();
  if (name.isEmpty) return null;
  final typed = extra.startsWith('NoteType:') ? _lastPassNote(extra) : null;
  final noteType = typed?.remove('NoteType');
  typed?.remove('Language');

  if (typed != null && noteType == 'Credit Card') {
    final (month, year) = _lastPassExpiry(typed.remove('Expiration Date'));
    return ImportEntry.card(
      name,
      CardData(
        cardholderName: importNonEmpty(typed.remove('Name on Card')),
        number: importNonEmpty(typed.remove('Number'))
            ?.replaceAll(RegExp(r'[\s-]'), ''),
        brand: importNonEmpty(typed.remove('Type')),
        expMonth: month,
        expYear: year,
        cvv: importSecret(typed.remove('Security Code')),
        notes: importNonEmpty(typed.remove('Notes')),
        customFields: importExtraFields(typed),
      ),
      folder: folder,
      favorite: favorite,
    );
  }
  if (typed != null && noteType == 'Address') {
    return ImportEntry.identity(
      name,
      IdentityData(
        firstName: importNonEmpty(typed.remove('First Name')),
        lastName: importNonEmpty(typed.remove('Last Name')),
        email: importNonEmpty(typed.remove('Email Address')),
        phone: importNonEmpty(typed.remove('Phone')),
        address: importNonEmpty([
          for (final key in const [
            'Address 1',
            'Address 2',
            'Address 3',
            'City / Town',
            'County',
            'State',
            'Zip / Postal Code',
            'Country',
          ])
            if (importNonEmpty(typed.remove(key)) case final part?) part,
        ].join('\n')),
        notes: importNonEmpty(typed.remove('Notes')),
        customFields: importExtraFields(typed),
      ),
      folder: folder,
      favorite: favorite,
    );
  }
  // 普通备注和别的类型（银行账户、Wi-Fi 等）：正文原样保留
  return ImportEntry.note(
    name,
    SecureNoteData(notes: extra),
    folder: folder,
    favorite: favorite,
  );
}

/// 把 `键:值` 一行一个的备注拆开。Notes 排在最后，后面的行都是它的内容。
Map<String, String?> _lastPassNote(String extra) {
  final values = <String, String?>{};
  String? last;
  for (final line in extra.split(RegExp(r'\r\n|\r|\n'))) {
    final colon = line.indexOf(':');
    if (last != 'Notes' && colon > 0) {
      last = line.substring(0, colon);
      final value = line.substring(colon + 1);
      // 没填的日期导出来是一个逗号
      values[last] = value.trim() == ',' ? '' : value;
    } else if (last != null) {
      values[last] = '${values[last]}\n$line';
    }
  }
  return values;
}

const _monthNames = [
  'january',
  'february',
  'march',
  'april',
  'may',
  'june',
  'july',
  'august',
  'september',
  'october',
  'november',
  'december',
];

/// LastPass 的有效期是 `June,2030` 这样的英文月份加年份。
(String?, String?) _lastPassExpiry(String? raw) {
  final parts = (raw ?? '').split(',');
  if (parts.length != 2) return importSplitExpiry(raw);
  final month = _monthNames.indexOf(parts[0].trim().toLowerCase()) + 1;
  final year = importNonEmpty(parts[1]);
  return (month == 0 ? null : month.toString().padLeft(2, '0'), year);
}

// ── KeePassXC ─────────────────────────────────────────────────────────

/// 分组是完整路径（`Root/Work`），去掉最上层的根分组；直接放在根分组下的不归类。
String? _keePassGroup(String group) {
  final parts = group.split('/').where((p) => p.trim().isNotEmpty).toList();
  if (parts.length <= 1) return null;
  return parts.skip(1).join('/');
}

// ── Dashlane ──────────────────────────────────────────────────────────

/// payments.csv 的一行：银行卡导入成银行卡，银行账户没有对应的类型，存成安全备注。
ImportEntry? _dashlanePayment(_Row row) {
  final type = row['type'].trim().toLowerCase();
  final holder = importNonEmpty(row['account_name']);
  final title = importNonEmpty(row['name']) ??
      holder ??
      importNonEmpty(row['issuing_bank']) ??
      importNonEmpty(row['account_holder']);
  if (title == null) return null;

  if (type == 'bank') {
    return ImportEntry.note(
      title,
      SecureNoteData(
        notes: row['note'],
        customFields: importExtraFields(
          {
            'Account holder': row['account_holder'],
            'Account number': row['account_number'],
            'Routing number': row['routing_number'],
            'Bank': row['issuing_bank'],
            'Country': row['country'],
          },
          hidden: const {'Account number'},
        ),
      ),
    );
  }
  final month = int.tryParse(row['expiration_month'].trim());
  return ImportEntry.card(
    title,
    CardData(
      cardholderName: holder,
      number:
          importNonEmpty(row['cc_number'])?.replaceAll(RegExp(r'[\s-]'), ''),
      expMonth: month == null
          ? importNonEmpty(row['expiration_month'])
          : month.toString().padLeft(2, '0'),
      expYear: importNonEmpty(row['expiration_year']),
      cvv: importSecret(row['code']),
      notes: importNonEmpty(row['note']),
      customFields: importExtraFields({
        'Bank': row['issuing_bank'],
        'Country': row['country'],
      }),
    ),
  );
}

/// ids.csv 的一行：证件导入成身份，号码默认隐藏。持证人只有全名一栏，放在名里，
/// 不去猜哪部分是姓。
ImportEntry? _dashlaneId(_Row row) {
  final type = row['type'].trim().toLowerCase();
  final number = importNonEmpty(row['number']);
  final holder = importNonEmpty(row['name']);
  if (number == null && holder == null) return null;
  final label = switch (type) {
    'card' => 'ID card',
    'passport' => 'Passport',
    'license' => "Driver's license",
    'social_security' => 'Social security number',
    'tax_number' => 'Tax number',
    _ => importNonEmpty(row['type']) ?? 'ID',
  };
  return ImportEntry.identity(
    holder == null ? label : '$label ($holder)',
    IdentityData(
      firstName: holder,
      customFields: importExtraFields(
        {
          label: number,
          'Issue date': _dashlaneDate(row['issue_date']),
          'Expiration date': _dashlaneDate(row['expiration_date']),
          'Place of issue': row['place_of_issue'],
          'State': row['state'],
        },
        hidden: {label},
      ),
    ),
  );
}

/// personalInfo.csv 的一行：姓名、邮箱、电话、地址、网址各自一行，每行导入成一个身份。
/// 不把几行拼成一个人：同一个文件里可以有好几个人的信息，拼错了比分开更难收拾。
ImportEntry? _dashlanePersonalInfo(_Row row) {
  final type = row['type'].trim().toLowerCase();
  final itemName = importNonEmpty(row['item_name']);
  final first = importNonEmpty(row['first_name']);
  final last = importNonEmpty(row['last_name']);
  final email = importNonEmpty(row['email']);
  final phone = importNonEmpty(row['phone_number']);
  final address = importNonEmpty([
    for (final key in const ['address', 'city', 'state', 'zip', 'country'])
      if (importNonEmpty(row[key]) case final part?) part,
  ].join('\n'));
  final title = (type == 'name'
          ? importNonEmpty([
              for (final key in const [
                'first_name',
                'middle_name',
                'last_name'
              ])
                if (importNonEmpty(row[key]) case final part?) part,
            ].join(' '))
          : null) ??
      itemName ??
      email ??
      phone ??
      importNonEmpty(row['url']) ??
      address;
  if (title == null) return null;
  return ImportEntry.identity(
    title,
    IdentityData(
      firstName: first,
      lastName: last,
      email: email,
      phone: phone,
      address: address,
      customFields: importExtraFields({
        'Title': row['title'],
        'Middle name': row['middle_name'],
        'Username': row['login'],
        'Date of birth': _dashlaneDate(row['date_of_birth']),
        'Place of birth': row['place_of_birth'],
        'Email type': row['email_type'],
        // 名字行用拼出来的姓名当标题，item_name 不能丢
        if (type == 'name') 'Item name': row['item_name'],
        'Recipient': row['address_recipient'],
        'Building': row['address_building'],
        'Apartment': row['address_apartment'],
        'Floor': row['address_floor'],
        'Door code': row['address_door_code'],
        'Job title': row['job_title'],
        'Website': row['url'],
      }),
    ),
  );
}

/// Dashlane 的日期是不补零的 `2022-1-30`，补成 `2022-01-30`；认不出时原样返回。
String _dashlaneDate(String raw) {
  final m = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$').firstMatch(raw.trim());
  if (m == null) return raw;
  return '${m[1]}-${m[2]!.padLeft(2, '0')}-${m[3]!.padLeft(2, '0')}';
}

// ── Proton Pass ───────────────────────────────────────────────────────

ImportEntry? _protonPass(_Row row) {
  final type = row['type'].trim().toLowerCase();
  final folder = importNonEmpty(row['vault']);
  final name = row['name'].trim();

  if (type == 'login' || type == 'alias') {
    // Proton Pass 把邮箱和用户名分成两列，这里只有一个用户名：
    // 用户名为空时用邮箱，两个都有时邮箱放进自定义字段
    final username = importNonEmpty(row['username']);
    final email = importNonEmpty(row['email']);
    // 多个网址用「, 」拼在一列里
    final urls = row['url'].split(', ');
    return _simpleLogin(
      row,
      title: row['name'],
      url: urls.first,
      moreUrls: urls.skip(1).toList(),
      username: username ?? email ?? '',
      notes: row['note'],
      totp: row['totp'],
      folder: folder,
      customFields: importExtraFields({
        if (username != null) 'email': email,
      }),
    );
  }
  if (name.isEmpty) return null;

  // 银行卡和身份没有自己的列，整个内容是 note 列里的一段 JSON
  final json = (type == 'creditcard' || type == 'identity')
      ? _jsonObject(row['note'])
      : null;
  if (json != null && type == 'creditcard') {
    final (month, year) =
        importSplitExpiry(json.remove('expirationDate')?.toString());
    json.remove('cardType'); // 只是个类型编号
    return ImportEntry.card(
      name,
      CardData(
        cardholderName: importNonEmpty(_text(json.remove('cardholderName'))),
        number: importNonEmpty(_text(json.remove('number')))
            ?.replaceAll(RegExp(r'[\s-]'), ''),
        expMonth: month,
        expYear: year,
        cvv: importSecret(_text(json.remove('verificationNumber'))),
        notes: importNonEmpty(_text(json.remove('note'))),
        customFields: _leftoverFields(json, hidden: const {'pin'}),
      ),
      folder: folder,
    );
  }
  if (json != null && type == 'identity') {
    final fullName = importNonEmpty(_text(json.remove('fullName')));
    final firstName = importNonEmpty(_text(json.remove('firstName')));
    return ImportEntry.identity(
      name,
      IdentityData(
        // 只填了全名时放在名里，不去猜哪部分是姓
        firstName: firstName ?? fullName,
        lastName: importNonEmpty(_text(json.remove('lastName'))),
        email: importNonEmpty(_text(json.remove('email'))),
        phone: importNonEmpty(_text(json.remove('phoneNumber'))),
        address: importNonEmpty([
          for (final key in const [
            'streetAddress',
            'city',
            'stateOrProvince',
            'zipOrPostalCode',
            'countryOrRegion',
          ])
            if (importNonEmpty(_text(json.remove(key))) case final part?) part,
        ].join('\n')),
        notes: importNonEmpty(_text(json.remove('note'))),
        customFields: [
          if (firstName != null && fullName != null)
            CustomField(name: 'fullName', value: fullName),
          ..._leftoverFields(
            json,
            hidden: const {
              'socialSecurityNumber',
              'passportNumber',
              'licenseNumber',
            },
          ),
        ],
      ),
      folder: folder,
    );
  }
  // 备注，以及认不出的类型：note 列的内容存成安全备注
  if (type != 'note' && row['note'].trim().isEmpty) return null;
  return ImportEntry.note(
    name,
    SecureNoteData(notes: row['note']),
    folder: folder,
  );
}

/// [raw] 是 JSON 对象时返回它（可以修改的副本），否则返回 null。
Map<String, Object?>? _jsonObject(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map) return {...decoded.cast<String, Object?>()};
  } on FormatException {
    // 不是 JSON
  }
  return null;
}

String? _text(Object? value) => switch (value) {
      null => null,
      String s => s,
      _ => value.toString(),
    };

/// JSON 里没有对应栏位的内容都变成自定义字段，不能丢。空的值不要。
List<CustomField> _leftoverFields(
  Map<String, Object?> json, {
  Set<String> hidden = const {},
}) =>
    [
      for (final e in json.entries)
        if (e.value case final value?
            when value is! Iterable || value.isNotEmpty)
          if (value is! Map || value.isNotEmpty)
            if (value is! String || value.trim().isNotEmpty)
              CustomField(
                name: e.key,
                value: value is String ? value.trim() : jsonEncode(value),
                hidden: hidden.contains(e.key),
              ),
    ];

// ── NordPass ──────────────────────────────────────────────────────────

ImportEntry? _nordPass(_Row row) {
  final folder = importNonEmpty(row['folder']);
  final name = row['name'].trim();
  final notes = importNonEmpty(row['note']);
  final custom = _nordPassCustomFields(row['custom_fields']);

  switch (_nordPassType(row)) {
    case 'folder':
      // 文件夹自己占一行，用到它的条目会带着文件夹名
      return null;
    case 'note':
      if (name.isEmpty) return null;
      return ImportEntry.note(
        name,
        SecureNoteData(notes: row['note'], customFields: custom),
        folder: folder,
      );
    case 'credit_card':
      if (name.isEmpty) return null;
      final (month, year) = importSplitExpiry(row['expirydate']);
      return ImportEntry.card(
        name,
        CardData(
          cardholderName: importNonEmpty(row['cardholdername']),
          number: importNonEmpty(row['cardnumber'])
              ?.replaceAll(RegExp(r'[\s-]'), ''),
          expMonth: month,
          expYear: year,
          cvv: importSecret(row['cvc']),
          notes: notes,
          customFields: [
            ...importExtraFields(
              {
                'PIN': row['pin'],
                'Zip code': row['zipcode'],
                // 有效期认不出格式时原样留着
                if (month == null) 'Expiry date': row['expirydate'],
              },
              hidden: const {'PIN'},
            ),
            ...custom,
          ],
        ),
        folder: folder,
      );
    case 'identity':
      if (name.isEmpty) return null;
      return ImportEntry.identity(
        name,
        IdentityData(
          // NordPass 只有全名一栏，放在名里，不去猜哪部分是姓
          firstName: importNonEmpty(row['full_name']),
          email: importNonEmpty(row['email']),
          phone: importNonEmpty(row['phone_number']),
          address: importNonEmpty([
            for (final key in const [
              'address1',
              'address2',
              'city',
              'state',
              'zipcode',
              'country',
            ])
              if (importNonEmpty(row[key]) case final part?) part,
          ].join('\n')),
          notes: notes,
          customFields: custom,
        ),
        folder: folder,
      );
    default:
      return _simpleLogin(
        row,
        title: row['name'],
        notes: row['note'],
        folder: folder,
        moreUrls: _nordPassUrls(row['additional_urls']),
        customFields: custom,
      );
  }
}

/// 这一行的类型。老版本没有 type 列，按填了哪些列来判断。
String _nordPassType(_Row row) {
  final type = row['type'].trim().toLowerCase();
  if (const {'password', 'note', 'credit_card', 'identity', 'folder'}
      .contains(type)) {
    return type;
  }
  bool filled(List<String> keys) => keys.any((k) => row[k].trim().isNotEmpty);
  if (filled(const ['url', 'username', 'password'])) return 'password';
  if (filled(const ['cardnumber', 'cardholdername', 'cvc'])) {
    return 'credit_card';
  }
  if (filled(const ['full_name', 'phone_number', 'address1', 'city'])) {
    return 'identity';
  }
  if (filled(const ['note'])) return 'note';
  // 只有名字的行是文件夹
  return 'folder';
}

/// additional_urls 是 JSON 数组；不是 JSON 时按换行或逗号拆。
List<String> _nordPassUrls(String raw) {
  final value = raw.trim();
  if (value.isEmpty) return const [];
  try {
    final decoded = jsonDecode(value);
    if (decoded is List) return [for (final u in decoded) u.toString()];
  } on FormatException {
    // 不是 JSON，按下面的方式拆
  }
  return value.split(RegExp(r'[\n,]'));
}

/// custom_fields 是 JSON 数组，每项有 label、value、type（hidden 表示隐藏）。
/// 不是这个格式时整段放进一个字段，不能丢。
List<CustomField> _nordPassCustomFields(String raw) {
  final value = raw.trim();
  if (value.isEmpty) return const [];
  try {
    final decoded = jsonDecode(value);
    if (decoded is List) {
      return [
        for (final f in decoded)
          if (f is Map)
            CustomField(
              name: (f['label'] ?? '').toString(),
              value: (f['value'] ?? '').toString(),
              hidden: f['type'] == 'hidden',
            ),
      ];
    }
  } on FormatException {
    // 不是 JSON，按下面的方式处理
  }
  return [CustomField(name: 'custom_fields', value: value, hidden: true)];
}

// ── RoboForm ──────────────────────────────────────────────────────────

/// 新版的字段是 `名字,,,类型,值`，旧版（Rf_fields）是 `名字:类型:值`。
/// 类型是 txt 或 pwd；值里可以有逗号和冒号，所以只认前面固定的几段。
final _roboFormField =
    RegExp(r'^(.*?),[^,]*,[^,]*,([^,]*),(.*)$', dotAll: true);
final _roboFormOldField = RegExp(r'^(.*?):(txt|pwd):(.*)$', dotAll: true);

/// RfFieldsV2 之后每个单元格是一个字段，所以数据行比表头长，要按位置读。
ImportEntry? _roboForm(_Row row, List<String> headers, List<String> fields) {
  final start = headers.indexWhere((h) =>
      const {'rffieldsv2', 'rf_fields'}.contains(h.trim().toLowerCase()));
  final login = row['login'];
  final password = row['pwd'];
  final custom = <CustomField>[];
  String? totp;
  if (start >= 0) {
    for (int i = start; i < fields.length; i++) {
      if (fields[i].trim().isEmpty) continue;
      final m = _roboFormField.firstMatch(fields[i]) ??
          _roboFormOldField.firstMatch(fields[i]);
      if (m == null) {
        custom.add(CustomField(name: '', value: fields[i], hidden: true));
        continue;
      }
      // 名字以 $ 结尾的是 RoboForm 自己的标准字段
      var name = m.group(1)!;
      if (name.endsWith(r'$')) name = name.substring(0, name.length - 1);
      if (name == '-no-name-') name = '';
      final value = m.group(3)!;
      if (name.toUpperCase() == 'TOTP KEY') {
        totp ??= value;
        continue;
      }
      // 用户名和密码已经在 Login、Pwd 两列里了，不重复存
      if (value.isEmpty || value == login || value == password) continue;
      custom.add(CustomField(
        name: name,
        value: value,
        hidden: m.group(2)!.trim().toLowerCase() == 'pwd',
      ));
    }
  }
  // 文件夹是 `/Work` 这样带开头斜杠的路径
  final folder = row['folder'].replaceFirst(RegExp(r'^[/\\]+'), '');

  // 安全备注只有名字和备注
  if (row['url'].trim().isEmpty &&
      login.isEmpty &&
      password.isEmpty &&
      custom.isEmpty &&
      totp == null) {
    final name = row['name'].trim();
    if (name.isEmpty) return null;
    return ImportEntry.note(
      name,
      SecureNoteData(notes: row['note']),
      folder: importNonEmpty(folder),
    );
  }
  return _simpleLogin(
    row,
    title: row['name'],
    username: login,
    password: password,
    notes: row['note'],
    totp: totp,
    folder: folder,
    customFields: custom,
  );
}
