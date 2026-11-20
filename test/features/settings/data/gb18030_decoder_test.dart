import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/features/settings/data/bitwarden_importer.dart';
import 'package:password_vault/features/settings/data/gb18030_decoder.dart';

// 期望的字节由 Python 的 gb18030 编解码器生成，和码表的来源独立核对
void main() {
  test('中文 Excel 另存的 GBK CSV 能读出原文，密码里的空格和标点不变', () {
    const bytes = [
      195, 251, 179, 198, 44, 205, 248, 214, 183, 44, 195, 220, 194, 235, 10, //
      211, 202, 207, 228, 44, 104, 116, 116, 112, 115, 58, 47, 47, 192, 253,
      215, 211, 46, 99, 110, 44, 80, 64, 115, 115, 32, 214, 208, 206, 196,
      163, 161, 10,
    ];
    expect(
      BwImporter.decodeText(bytes),
      '名称,网址,密码\n邮箱,https://例子.cn,P@ss 中文！\n',
    );
  });

  test('GB18030 的四字节字符（扩展 A 区汉字、表情）能读', () {
    expect(decodeGb18030([0x81, 0x39, 0xEE, 0x39]), '㐀');
    expect(decodeGb18030([0x94, 0x39, 0xFC, 0x36]), '😀');
  });

  test('拼音字母和符号按码表对应', () {
    expect(decodeGb18030([0xA8, 0xA6, 0xA8, 0xBF]), 'éǹ');
    expect(decodeGb18030([0xA2, 0xE3]), '€');
    // GB18030-2005 把 A8BC 改成了 ḿ（2000 版是私用区字符）
    expect(decodeGb18030([0xA8, 0xBC]), 'ḿ');
  });

  test('Windows 代码页 936 的单字节 0x80 是欧元符号', () {
    expect(decodeGb18030([0x31, 0x80]), '1€');
  });

  test('不完整或不合法的序列报错，不用替换字符', () {
    for (final bad in [
      [0xFF],
      [0xCD], // 只有首字节
      [0xCD, 0x20], // 尾字节不在范围内
      [0xCD, 0x7F],
      [0x81, 0x30], // 四字节序列只有一半
      [0x81, 0x30, 0x81],
      [0x81, 0x30, 0x20, 0x30],
      [0x84, 0x31, 0xA5, 0x30], // BMP 四字节区之后的空洞
      [0xE3, 0x32, 0x9A, 0x36], // 超过 U+10FFFF
    ]) {
      expect(() => decodeGb18030(bad), throwsFormatException, reason: '$bad');
    }
  });
}
