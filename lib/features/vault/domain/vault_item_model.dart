import 'dart:convert';

const _sentinel = Object();

// ── 图标类型 ──────────────────────────────────────────────────────────

enum VaultIconType {
  auto,   // 0：根据条目类型显示 Material 图标（默认）
  preset, // 1：内置品牌图标（assets/icons/brands/）
  custom, // 2：用户自定义图片（存于 app support dir）
}

extension VaultIconTypeX on VaultIconType {
  int get dbValue => index;
  static VaultIconType fromDb(int v) =>
      v >= 0 && v < VaultIconType.values.length ? VaultIconType.values[v] : VaultIconType.auto;
}

// ── 条目类型 ──────────────────────────────────────────────────────────

enum VaultItemType { login, card, identity, secureNote }

extension VaultItemTypeX on VaultItemType {
  int get dbValue => index;
  static VaultItemType fromDb(int v) => VaultItemType.values[v];
}

/// 密码条目列表展示模型（不含解密内容）
class VaultItemModel {
  final String id;
  final String? categoryId;
  final VaultItemType type;
  final String title;
  final String? subtitle;
  final bool isFavorite;
  final int createdAt;
  final int updatedAt;
  final int? lastUsedAt;
  final int useCount;

  /// 软删除时间戳（ms），null 表示正常条目，非 null 表示在废纸篓中
  final int? deletedAt;

  /// 图标类型
  final VaultIconType iconType;

  /// 图标值：品牌名（如 "google"）或自定义图片文件名
  final String? iconValue;

  const VaultItemModel({
    required this.id,
    this.categoryId,
    required this.type,
    required this.title,
    this.subtitle,
    required this.isFavorite,
    required this.createdAt,
    required this.updatedAt,
    this.lastUsedAt,
    required this.useCount,
    this.deletedAt,
    this.iconType = VaultIconType.auto,
    this.iconValue,
  });

  VaultItemModel copyWith({
    String? id,
    Object? categoryId = _sentinel,
    VaultItemType? type,
    String? title,
    Object? subtitle = _sentinel,
    bool? isFavorite,
    int? createdAt,
    int? updatedAt,
    Object? lastUsedAt = _sentinel,
    int? useCount,
    Object? deletedAt = _sentinel,
    VaultIconType? iconType,
    Object? iconValue = _sentinel,
  }) {
    return VaultItemModel(
      id: id ?? this.id,
      categoryId: categoryId == _sentinel ? this.categoryId : categoryId as String?,
      type: type ?? this.type,
      title: title ?? this.title,
      subtitle: subtitle == _sentinel ? this.subtitle : subtitle as String?,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastUsedAt: lastUsedAt == _sentinel ? this.lastUsedAt : lastUsedAt as int?,
      useCount: useCount ?? this.useCount,
      deletedAt: deletedAt == _sentinel ? this.deletedAt : deletedAt as int?,
      iconType: iconType ?? this.iconType,
      iconValue: iconValue == _sentinel ? this.iconValue : iconValue as String?,
    );
  }
}

/// 密码条目完整详情（含解密内容）
class VaultItemDetail {
  final VaultItemModel item;
  final LoginData? loginData;
  final CardData? cardData;
  final IdentityData? identityData;
  final SecureNoteData? secureNoteData;

  /// 这个版本不认识的字段，原样留着。以后的版本加了新字段，在旧版本的设备上改个标题
  /// 再同步回去，不能把它弄丢
  final Map<String, Object?> extra;

  const VaultItemDetail({
    required this.item,
    this.loginData,
    this.cardData,
    this.identityData,
    this.secureNoteData,
    this.extra = const {},
  });

  static const _knownKeys = {
    VaultItemType.login: {
      'urls',
      'username',
      'password',
      'totp',
      'notes',
      'customFields',
      'passwordHistory',
    },
    VaultItemType.card: {
      'cardholderName',
      'number',
      'brand',
      'expMonth',
      'expYear',
      'cvv',
      'notes',
      'customFields',
    },
    VaultItemType.identity: {
      'firstName',
      'lastName',
      'email',
      'phone',
      'address',
      'notes',
      'customFields',
    },
    VaultItemType.secureNote: {'notes', 'customFields'},
  };

  String toEncryptedJson() => jsonEncode({
    ...?switch (item.type) {
      VaultItemType.login => loginData?.toJson(),
      VaultItemType.card => cardData?.toJson(),
      VaultItemType.identity => identityData?.toJson(),
      VaultItemType.secureNote => secureNoteData?.toJson(),
    },
    ...extra,
  });

  static VaultItemDetail fromDecryptedJson(VaultItemModel item, String json) {
    final map = jsonDecode(json) as Map<String, dynamic>;
    final extra = _unknown(map, _knownKeys[item.type]!);
    switch (item.type) {
      case VaultItemType.login:
        return VaultItemDetail(
          item: item,
          loginData: LoginData.fromJson(map),
          extra: extra,
        );
      case VaultItemType.card:
        return VaultItemDetail(
          item: item,
          cardData: CardData.fromJson(map),
          extra: extra,
        );
      case VaultItemType.identity:
        return VaultItemDetail(
          item: item,
          identityData: IdentityData.fromJson(map),
          extra: extra,
        );
      case VaultItemType.secureNote:
        return VaultItemDetail(
          item: item,
          secureNoteData: SecureNoteData.fromJson(map),
          extra: extra,
        );
    }
  }
}

Map<String, Object?> _unknown(Map<Object?, Object?> json, Set<String> known) =>
    {
      for (final e in json.entries)
        if (e.key case final String key when !known.contains(key)) key: e.value,
    };

// ── Login ─────────────────────────────────────────────────────────────

class CustomField {
  final String name;
  final String value;
  final bool hidden;

  /// 见 [VaultItemDetail.extra]
  final Map<String, Object?> extra;

  const CustomField({
    required this.name,
    required this.value,
    this.hidden = false,
    this.extra = const {},
  });

  static const knownKeys = {'name', 'value', 'hidden'};

  Map<String, dynamic> toJson() => {
    'name': name,
    'value': value,
    'hidden': hidden,
    ...extra,
  };

  factory CustomField.fromJson(Map<String, dynamic> json) => CustomField(
    name: json['name'] as String? ?? '',
    value: json['value'] as String? ?? '',
    hidden: json['hidden'] as bool? ?? false,
    extra: _unknown(json, knownKeys),
  );
}

List<CustomField> _customFieldsFromJson(Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final e in raw)
      if (e is Map) CustomField.fromJson(e.cast<String, dynamic>()),
  ];
}

/// 密码历史的一条：被替换下来的旧密码和替换它的时间（ms）。
class PasswordHistoryEntry {
  final String password;
  final int changedAt;

  /// 见 [VaultItemDetail.extra]
  final Map<String, Object?> extra;

  const PasswordHistoryEntry({
    required this.password,
    required this.changedAt,
    this.extra = const {},
  });

  Map<String, dynamic> toJson() => {
    'password': password,
    'changedAt': changedAt,
    ...extra,
  };

  /// 内容不完整的记录返回 null，读的时候跳过，不能让一条坏记录拖累整个条目。
  static PasswordHistoryEntry? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final password = json['password'];
    final changedAt = json['changedAt'];
    if (password is! String || password.isEmpty || changedAt is! num) {
      return null;
    }
    return PasswordHistoryEntry(
      password: password,
      changedAt: changedAt.toInt(),
      extra: _unknown(json, const {'password', 'changedAt'}),
    );
  }
}

/// 密码历史最多保留的条数。
const kPasswordHistoryLimit = 10;

/// 保存时调用：密码改了就把旧密码压到历史最前面，只留最近 [limit] 条。
///
/// 旧密码为空（之前没设密码）或没改时原样返回。
List<PasswordHistoryEntry> pushPasswordHistory(
  List<PasswordHistoryEntry> history, {
  required String? oldPassword,
  required String? newPassword,
  required int now,
  int limit = kPasswordHistoryLimit,
}) {
  if (oldPassword == null || oldPassword.isEmpty) return history;
  if (oldPassword == (newPassword ?? '')) return history;
  return [
    PasswordHistoryEntry(password: oldPassword, changedAt: now),
    ...history,
  ].take(limit).toList();
}

class LoginData {
  final List<String> urls;
  final String? username;
  final String? password;
  final String? totp;
  final String? notes;
  final List<CustomField> customFields;

  /// 以前用过的密码，最新的在前。旧数据没有这个字段，读出来是空列表。
  final List<PasswordHistoryEntry> passwordHistory;

  const LoginData({
    this.urls = const [],
    this.username,
    this.password,
    this.totp,
    this.notes,
    this.customFields = const [],
    this.passwordHistory = const [],
  });

  Map<String, dynamic> toJson() => {
    'urls': urls,
    'username': username,
    'password': password,
    'totp': totp,
    'notes': notes,
    'customFields': customFields.map((f) => f.toJson()).toList(),
    if (passwordHistory.isNotEmpty)
      'passwordHistory': passwordHistory.map((e) => e.toJson()).toList(),
  };

  factory LoginData.fromJson(Map<String, dynamic> json) => LoginData(
    urls: (json['urls'] as List<dynamic>?)?.cast<String>() ?? [],
    username: json['username'] as String?,
    password: json['password'] as String?,
    totp: json['totp'] as String?,
    notes: json['notes'] as String?,
    customFields:
        (json['customFields'] as List<dynamic>?)
            ?.map((e) => CustomField.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [],
    passwordHistory: [
      if (json['passwordHistory'] is List)
        for (final e in json['passwordHistory'] as List)
          if (PasswordHistoryEntry.tryFromJson(e) case final entry?) entry,
    ],
  );
}

// ── Card ─────────────────────────────────────────────────────────────

class CardData {
  final String? cardholderName;
  final String? number;
  final String? brand;
  final String? expMonth;
  final String? expYear;
  final String? cvv;
  final String? notes;
  final List<CustomField> customFields;

  const CardData({
    this.cardholderName,
    this.number,
    this.brand,
    this.expMonth,
    this.expYear,
    this.cvv,
    this.notes,
    this.customFields = const [],
  });

  Map<String, dynamic> toJson() => {
    'cardholderName': cardholderName,
    'number': number,
    'brand': brand,
    'expMonth': expMonth,
    'expYear': expYear,
    'cvv': cvv,
    'notes': notes,
    // 没有自定义字段时不写，和旧版本写出的内容保持一致
    if (customFields.isNotEmpty)
      'customFields': customFields.map((f) => f.toJson()).toList(),
  };

  factory CardData.fromJson(Map<String, dynamic> json) => CardData(
    cardholderName: json['cardholderName'] as String?,
    number: json['number'] as String?,
    brand: json['brand'] as String?,
    expMonth: json['expMonth'] as String?,
    expYear: json['expYear'] as String?,
    cvv: json['cvv'] as String?,
    notes: json['notes'] as String?,
    customFields: _customFieldsFromJson(json['customFields']),
  );
}

// ── Identity ─────────────────────────────────────────────────────────

class IdentityData {
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? phone;
  final String? address;
  final String? notes;
  final List<CustomField> customFields;

  const IdentityData({
    this.firstName,
    this.lastName,
    this.email,
    this.phone,
    this.address,
    this.notes,
    this.customFields = const [],
  });

  Map<String, dynamic> toJson() => {
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'phone': phone,
    'address': address,
    'notes': notes,
    if (customFields.isNotEmpty)
      'customFields': customFields.map((f) => f.toJson()).toList(),
  };

  factory IdentityData.fromJson(Map<String, dynamic> json) => IdentityData(
    firstName: json['firstName'] as String?,
    lastName: json['lastName'] as String?,
    email: json['email'] as String?,
    phone: json['phone'] as String?,
    address: json['address'] as String?,
    notes: json['notes'] as String?,
    customFields: _customFieldsFromJson(json['customFields']),
  );
}

// ── SecureNote ────────────────────────────────────────────────────────

class SecureNoteData {
  final String notes;
  final List<CustomField> customFields;

  const SecureNoteData({required this.notes, this.customFields = const []});

  Map<String, dynamic> toJson() => {
    'notes': notes,
    if (customFields.isNotEmpty)
      'customFields': customFields.map((f) => f.toJson()).toList(),
  };

  factory SecureNoteData.fromJson(Map<String, dynamic> json) => SecureNoteData(
    notes: json['notes'] as String? ?? '',
    customFields: _customFieldsFromJson(json['customFields']),
  );
}
