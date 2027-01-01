import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/features/vault/presentation/widgets/card_number.dart';

TextEditingValue _typed(String text, {int? cursor}) => TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor ?? text.length),
    );

void main() {
  test('纯数字卡号每 4 位分组，保存时去掉空格', () {
    expect(groupCardNumber('4111111111111111'), '4111 1111 1111 1111');
    expect(groupCardNumber('4111 11111111 1111'), '4111 1111 1111 1111');
    expect(groupCardNumber('378282246310005'), '3782 8224 6310 005');
    expect(ungroupCardNumber(' 4111 1111 1111 1111 '), '4111111111111111');
  });

  test('含其他字符的旧写法原样保留', () {
    expect(groupCardNumber('4111-1111-1111-1111'), '4111-1111-1111-1111');
    expect(ungroupCardNumber('4111-1111-1111-1111'), '4111-1111-1111-1111');
  });

  test('遮挡时只露出最后 4 位', () {
    expect(maskCardNumber('4111111111111234'), '•••• •••• •••• 1234');
    expect(maskCardNumber('4111-1111-1111-1234'), '•••• •••• •••• 1234');
    expect(maskCardNumber('123'), isNot(contains('123')));
  });

  group('输入时自动分组', () {
    final formatter = CardNumberFormatter();

    for (final (name, pasted) in const [
      ('全角', '４１１１１１１１１１１１１２３４'),
      ('阿拉伯', '٤١١١ ١١١١ ١١١١ ١٢٣٤'),
      ('波斯', '۴۱۱۱۱۱۱۱۱۱۱۱۱۲۳۴'),
      ('混着写', '4１1１ １111 1１１1 1٢3４'),
    ]) {
      test('粘贴$name数字，换成普通数字', () {
        final value = formatter.formatEditUpdate(
          TextEditingValue.empty,
          _typed(pasted),
        );
        expect(value.text, '4111 1111 1111 1234');
        expect(value.selection.baseOffset, value.text.length);
      });
    }

    test('逐位输入', () {
      final value =
          formatter.formatEditUpdate(_typed('4111'), _typed('41111'));
      expect(value.text, '4111 1');
      expect(value.selection.baseOffset, 6);
    });

    test('粘贴带分隔符的卡号，只留数字且最多 19 位', () {
      final value = formatter.formatEditUpdate(
        TextEditingValue.empty,
        _typed('4111-1111-1111-1111-9999999'),
      );
      expect(value.text, '4111 1111 1111 1111 999');
    });

    test('在中间删除时光标留在原来的数字后面', () {
      // "4111 1111" 在第二组开头删掉一位：光标在 "4111 " 之后
      final value = formatter.formatEditUpdate(
        _typed('4111 1111', cursor: 6),
        _typed('4111 111', cursor: 5),
      );
      expect(value.text, '4111 111');
      expect(value.selection.baseOffset, 4);
    });
  });
}
