import 'package:lpinyin/lpinyin.dart';

final _chineseRun = RegExp(r'[一-鿿]+');

/// 标题按字母排序用的键：中文换成拼音，其余转小写。
///
/// 直接比较字符串的话中文是按 Unicode 码位排的，和读音无关，用户找不到规律。
String titleSortKey(String title) {
  try {
    return title
        .splitMapJoin(
          _chineseRun,
          // 整段一起转：多音字要靠前后文才能读对（重庆、银行）
          onMatch: (m) =>
              ' ${PinyinHelper.getPinyinE(m[0]!, separator: ' ', defPinyin: '', format: PinyinFormat.WITHOUT_TONE)} ',
          onNonMatch: (s) => s.toLowerCase(),
        )
        .trim();
  } catch (_) {
    return title.toLowerCase();
  }
}
