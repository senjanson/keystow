import 'dart:convert';

import '../../sync/data/sync_merge.dart' show canonicalJson;
import 'person_name.dart';
import 'vault_item_model.dart';

/// 列表里显示的摘要：登录是用户名，银行卡是持卡人，身份是姓名。
String? vaultItemSubtitle(VaultItemDetail detail) {
  final text = switch (detail.item.type) {
    VaultItemType.login => detail.loginData?.username,
    VaultItemType.card => detail.cardData?.cardholderName,
    VaultItemType.identity => formatPersonName(
        detail.identityData?.firstName,
        detail.identityData?.lastName,
      ),
    VaultItemType.secureNote => null,
  };
  final trimmed = (text ?? '').trim();
  return trimmed.isEmpty ? null : trimmed;
}

class VaultItemEditMerge {
  /// 要保存的内容
  final VaultItemDetail merged;

  /// 有密码以外的内容两边都改了时，库里原来的那一份：两边都改过的地方是它的值，
  /// 其余和 [merged] 一样，让用户选的时候只看到真正不同的地方。
  final VaultItemDetail? other;

  /// 用户改了标题、图标、类型或里面的字段
  final bool contentEdited;

  /// 用户改了分类或收藏
  final bool metaEdited;

  const VaultItemEditMerge(
    this.merged,
    this.other, {
    required this.contentEdited,
    required this.metaEdited,
  });
}

/// 保存编辑时合并三份内容：[base] 是打开编辑页时的，[edited] 是表单里的，
/// [current] 是库里现在的（编辑期间可能被同步改过）。
///
/// 库里没变的用表单的；变过、用户没动的留库里的；两边都改了的用表单的，库里的密码
/// 记进密码历史，其他内容放进 [VaultItemEditMerge.other]。
///
/// [textChanged]：输入框里的文字和打开时不一样，哪怕只差空白。
VaultItemEditMerge mergeVaultItemEdit({
  required VaultItemDetail base,
  required VaultItemDetail edited,
  required VaultItemDetail current,
  required int now,
  bool textChanged = false,
}) {
  // 收藏只有两个值，两边都改过就一定相同。分类和同步时一样不让用户选，用刚选的
  final isFavorite = current.item.isFavorite == base.item.isFavorite
      ? edited.item.isFavorite
      : current.item.isFavorite;
  final categoryId = edited.item.categoryId == base.item.categoryId
      ? current.item.categoryId
      : edited.item.categoryId;
  final metaEdited = edited.item.isFavorite != base.item.isFavorite ||
      edited.item.categoryId != base.item.categoryId;
  if (!textChanged && !_contentEdited(base, edited)) {
    return VaultItemEditMerge(
      VaultItemDetail.fromDecryptedJson(
        current.item.copyWith(
          isFavorite: isFavorite,
          categoryId: categoryId,
          deletedAt: null,
        ),
        current.toEncryptedJson(),
      ),
      null,
      contentEdited: false,
      metaEdited: metaEdited,
    );
  }

  var conflict = false;

  /// 返回（保存的，另一份里的）
  (T, T) pick<T>(String key, T base, T edited, T current) {
    if (_same(current, base) ||
        // 不认识的部分变了不算，保存时按库里的接回去
        key == 'customFields' &&
            _same(_formValue(key, current), _formValue(key, base))) {
      return (edited, edited);
    }
    final mine = _formValue(key, edited);
    // 表单会去掉首尾空格之类，比较时不能把这些当成用户改的
    if (_same(mine, _formValue(key, base))) return (current, current);
    if (_same(mine, _formValue(key, current))) return (edited, edited);
    if (key != 'password') conflict = true;
    return (edited, current);
  }

  final (title, otherTitle) =
      pick('title', base.item.title, edited.item.title, current.item.title);
  (VaultIconType, String?) iconOf(VaultItemDetail d) =>
      (d.item.iconType, d.item.iconValue);
  List<Object?> iconKey(VaultItemDetail d) =>
      [d.item.iconType.dbValue, d.item.iconValue];
  final (iconKept, iconOther) =
      pick('icon', iconKey(base), iconKey(edited), iconKey(current));
  (VaultIconType, String?) icon(List<Object?> key) =>
      _same(key, iconKey(current)) ? iconOf(current) : iconOf(edited);

  final Map<String, Object?> data;
  final Map<String, Object?> otherData;
  if (current.item.type == edited.item.type) {
    final b = _data(base);
    final e = _data(edited);
    final c = _data(current);
    if (e['customFields'] case final List<Object?> fields) {
      e['customFields'] = _withFieldExtras(fields, c['customFields']);
    }
    // 表单不知道这些字段，用库里的
    data = {...current.extra};
    otherData = {...current.extra};
    for (final key in {...e.keys, ...c.keys}) {
      if (key == 'passwordHistory' ||
          edited.extra.containsKey(key) ||
          current.extra.containsKey(key)) {
        continue;
      }
      final (kept, other) = pick(key, b[key], e[key], c[key]);
      data[key] = kept;
      otherData[key] = other;
    }
  } else {
    // 类型都换了，字段对不上，整份留着让用户选
    conflict = true;
    data = {
      ..._data(edited),
      if (edited.item.type == base.item.type) ...base.extra,
    };
    otherData = _data(current);
  }

  if (edited.item.type == VaultItemType.login) {
    data['passwordHistory'] = [
      for (final h in pushPasswordHistory(
        current.loginData?.passwordHistory ?? const [],
        oldPassword: current.loginData?.password,
        newPassword: data['password'] as String?,
        now: now,
      ))
        h.toJson(),
    ];
  }
  if (current.loginData?.passwordHistory case final history?) {
    otherData['passwordHistory'] = [for (final h in history) h.toJson()];
  }

  VaultItemDetail build(
    VaultItemModel item,
    Map<String, Object?> data,
  ) {
    final detail = VaultItemDetail.fromDecryptedJson(item, jsonEncode(data));
    return VaultItemDetail.fromDecryptedJson(
      item.copyWith(subtitle: vaultItemSubtitle(detail)),
      detail.toEncryptedJson(),
    );
  }

  final (keptIconType, keptIconValue) = icon(iconKept);
  final merged = build(
    edited.item.copyWith(
      title: title,
      iconType: keptIconType,
      iconValue: keptIconValue,
      isFavorite: isFavorite,
      categoryId: categoryId,
      deletedAt: null,
    ),
    data,
  );
  if (!conflict) {
    return VaultItemEditMerge(
      merged,
      null,
      contentEdited: true,
      metaEdited: metaEdited,
    );
  }

  final (otherIconType, otherIconValue) = icon(iconOther);
  return VaultItemEditMerge(
    merged,
    build(
      current.item.copyWith(
        title: otherTitle,
        iconType: otherIconType,
        iconValue: otherIconValue,
      ),
      otherData,
    ),
    contentEdited: true,
    metaEdited: metaEdited,
  );
}

/// 和打开时比，不管库里现在是什么。表单会去掉首尾空格之类，这些不算。
bool _contentEdited(VaultItemDetail base, VaultItemDetail edited) {
  if (base.item.type != edited.item.type ||
      base.item.iconType != edited.item.iconType ||
      base.item.iconValue != edited.item.iconValue ||
      base.item.title.trim() != edited.item.title.trim()) {
    return true;
  }
  final b = _data(base);
  final e = _data(edited);
  return {...b.keys, ...e.keys}.any(
    (key) =>
        key != 'passwordHistory' &&
        !base.extra.containsKey(key) &&
        !edited.extra.containsKey(key) &&
        !_same(_formValue(key, b[key]), _formValue(key, e[key])),
  );
}

/// 自定义字段里这个版本不认识的部分，按名称（改了名称的按值）从 [source] 接回来。
List<Object?> _withFieldExtras(List<Object?> fields, Object? source) {
  Map<String, Object?> extras(Map<String, Object?> f) => {
        for (final e in f.entries)
          if (!CustomField.knownKeys.contains(e.key)) e.key: e.value,
      };
  final out = fields.cast<Map<String, Object?>>().toList();
  final pool = [
    if (source is List) ...source.cast<Map<String, Object?>>(),
  ];
  final open = {for (var i = 0; i < out.length; i++) i};
  String name(Map<String, Object?> f) => '${f['name']}'.trim();
  final rules = <bool Function(Map<String, Object?>, Map<String, Object?>)>[
    (a, b) => name(a) == name(b) && a['value'] == b['value'],
    (a, b) => name(a) != '' && name(a) == name(b),
    (a, b) => a['value'] != '' && a['value'] == b['value'],
  ];
  for (final matches in rules) {
    for (final i in [...open]) {
      final at = pool.indexWhere((f) => matches(out[i], f));
      if (at < 0) continue;
      open.remove(i);
      out[i] = {...out[i], ...extras(pool.removeAt(at))};
    }
  }
  return out;
}

Map<String, Object?> _data(VaultItemDetail detail) =>
    jsonDecode(detail.toEncryptedJson()) as Map<String, Object?>;

/// 没有自定义字段时不写这个键，等于空列表
bool _same(Object? a, Object? b) =>
    canonicalJson(_orNull(a)) == canonicalJson(_orNull(b));

Object? _orNull(Object? v) => v == '' || (v is List && v.isEmpty) ? null : v;

/// 按编辑页保存时的规则整理：密码和 CVV 原样保存，其余去掉首尾空格，
/// 卡号去掉分组的空格，列表去掉空的。
Object? _formValue(String key, Object? value) => switch (value) {
      _ when key == 'password' || key == 'cvv' || key == 'icon' => value,
      final String s when key == 'number' => s.replaceAll(' ', ''),
      final String s => s.trim(),
      final List<Object?> list when key == 'urls' => [
          for (final u in list)
            if ('$u'.trim() case final url when url.isNotEmpty) url,
        ],
      final List<Object?> list when key == 'customFields' => [
          for (final f in list.cast<Map<String, Object?>>())
            if ('${f['name']}'.trim() case final name
                when name.isNotEmpty || f['value'] != '')
              {'name': name, 'value': f['value'], 'hidden': f['hidden']},
        ],
      _ => value,
    };
