import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/features/vault/domain/person_name.dart';

void main() {
  test('中文按姓 + 名无空格拼接', () {
    expect(formatPersonName('三', '张'), '张三');
    expect(formatPersonName('小明', '欧阳'), '欧阳小明');
    expect(formatPersonName(' 三 ', ' 张 '), '张三');
  });

  test('只有姓或只有名时直接显示', () {
    expect(formatPersonName('三', null), '三');
    expect(formatPersonName(null, '张'), '张');
    expect(formatPersonName('', 'Smith'), 'Smith');
  });

  test('一边是中文时也按东亚顺序', () {
    expect(formatPersonName('Lei', '李'), '李Lei');
  });

  test('日文、韩文同样按姓 + 名', () {
    expect(formatPersonName('太郎', '山田'), '山田太郎');
    expect(formatPersonName('민준', '김'), '김민준');
  });

  test('其他语言保持名 空格 姓', () {
    expect(formatPersonName('John', 'Smith'), 'John Smith');
    expect(formatPersonName('José', 'García'), 'José García');
    expect(formatPersonName(null, null), '');
  });
}
