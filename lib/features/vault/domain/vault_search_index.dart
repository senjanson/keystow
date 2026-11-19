import 'package:lpinyin/lpinyin.dart';

import 'title_sort.dart';
import 'url_host.dart';
import 'vault_item_model.dart';

final _chineseChar = RegExp(r'[一-鿿]');
final _whitespace = RegExp(r'\s+');

/// 一个条目参与搜索的文字（已转小写）。里面有解密后的内容，只能留在内存里，
/// 锁定时随 [VaultSearchIndex.clear] 丢掉。
class VaultSearchDocument {
  /// 标题
  final String title;

  /// 标题的拼音：全拼和首字母，都去掉空格。标题里没有中文时为空。
  final List<String> pinyin;

  /// 用户名、网址主机名、备注等其他字段
  final List<String> others;

  const VaultSearchDocument({
    required this.title,
    this.pinyin = const [],
    this.others = const [],
  });

  /// 解密失败的条目只按列表里能看到的标题、副标题搜。
  factory VaultSearchDocument.fromModel(VaultItemModel item) =>
      VaultSearchDocument(
        title: item.title.toLowerCase(),
        pinyin: titlePinyinKeys(item.title),
        others: [
          if ((item.subtitle ?? '').isNotEmpty) item.subtitle!.toLowerCase(),
        ],
      );

  factory VaultSearchDocument.fromDetail(VaultItemDetail detail) {
    final item = detail.item;
    final others = <String?>[item.subtitle];
    switch (item.type) {
      case VaultItemType.login:
        final d = detail.loginData;
        others
          ..add(d?.username)
          ..addAll((d?.urls ?? const <String>[]).map(urlHost))
          ..add(d?.notes);
      case VaultItemType.card:
        final d = detail.cardData;
        others
          ..add(d?.cardholderName)
          ..add(d?.notes);
      case VaultItemType.identity:
        final d = detail.identityData;
        others
          ..add(d?.email)
          ..add(d?.notes);
      case VaultItemType.secureNote:
        others.add(detail.secureNoteData?.notes);
    }
    return VaultSearchDocument(
      title: item.title.toLowerCase(),
      pinyin: titlePinyinKeys(item.title),
      others: [
        for (final o in others)
          if (o != null && o.trim().isNotEmpty) o.toLowerCase(),
      ],
    );
  }
}

/// 标题的拼音搜索键：全拼（zhongguoyinhang）和首字母（zgyh），去掉空格。
List<String> titlePinyinKeys(String title) {
  if (!_chineseChar.hasMatch(title)) return const [];
  final full = titleSortKey(title).replaceAll(_whitespace, '');
  String initials;
  try {
    initials = PinyinHelper.getShortPinyin(title)
        .toLowerCase()
        .replaceAll(_whitespace, '');
  } catch (_) {
    initials = '';
  }
  return [
    if (full.isNotEmpty) full,
    if (initials.isNotEmpty && initials != full) initials,
  ];
}

class _Entry {
  final int updatedAt;
  final VaultSearchDocument doc;
  const _Entry(this.updatedAt, this.doc);
}

/// 内存里的搜索索引：条目 id → 参与搜索的文字。
class VaultSearchIndex {
  final _entries = <String, _Entry>{};

  int get length => _entries.length;

  bool contains(String id) => _entries.containsKey(id);

  /// 索引里这条是不是 [updatedAt] 时的内容
  bool isFresh(String id, int updatedAt) =>
      _entries[id]?.updatedAt == updatedAt;

  void put(String id, int updatedAt, VaultSearchDocument doc) =>
      _entries[id] = _Entry(updatedAt, doc);

  /// 删掉不在 [ids] 里的条目
  void retainOnly(Set<String> ids) =>
      _entries.removeWhere((id, _) => !ids.contains(id));

  void clear() => _entries.clear();

  /// 返回匹配的条目 id，按 [order] 里的先后排：标题（含拼音）命中的在前，
  /// 只命中其他字段的在后。不在 [order] 里的条目不返回。
  ///
  /// 查询词去掉首尾空白、不区分大小写；拼音按去掉空格后的查询词比较。
  List<String> search(String query, List<String> order) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final compact = q.replaceAll(_whitespace, '');
    final titleHits = <String>[];
    final otherHits = <String>[];
    for (final id in order) {
      final doc = _entries[id]?.doc;
      if (doc == null) continue;
      if (doc.title.contains(q) ||
          doc.pinyin.any((p) => p.contains(compact))) {
        titleHits.add(id);
      } else if (doc.others.any((o) => o.contains(q))) {
        otherHits.add(id);
      }
    }
    return [...titleHits, ...otherHits];
  }
}
