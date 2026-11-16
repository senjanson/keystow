import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/features/vault/domain/title_sort.dart';

List<String> _sorted(List<String> titles) =>
    [...titles]..sort((a, b) => titleSortKey(a).compareTo(titleSortKey(b)));

void main() {
  test('中文标题按拼音排，不按码位排', () {
    // 码位顺序是 信(4FE1) < 身(8EAB)，拼音顺序是 shen < xin
    expect(_sorted(['测试信用卡', '测试身份']), ['测试身份', '测试信用卡']);
  });

  test('中英文混排时按读音落在字母表里', () {
    expect(
      _sorted(['Zoom', '阿里云', 'GitHub', '微信', 'apple']),
      ['阿里云', 'apple', 'GitHub', '微信', 'Zoom'],
    );
  });

  test('多音字按词读', () {
    expect(titleSortKey('重庆银行'), 'chong qing yin hang');
  });

  test('没有中文时只转小写', () {
    expect(titleSortKey('GitHub 2'), 'github 2');
    expect(titleSortKey(''), '');
  });
}
