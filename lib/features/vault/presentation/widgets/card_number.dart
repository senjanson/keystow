import 'package:flutter/services.dart';

/// 纯数字的卡号每 4 位加一个空格。含其他字符（导入来的写法）时原样返回。
String groupCardNumber(String number) {
  final trimmed = number.trim();
  if (!RegExp(r'^[\d ]+$').hasMatch(trimmed)) return trimmed;
  final digits = trimmed.replaceAll(' ', '');
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && i % 4 == 0) buf.write(' ');
    buf.write(digits[i]);
  }
  return buf.toString();
}

/// 保存时去掉分组用的空格：复制出来直接能贴进支付表单。
String ungroupCardNumber(String text) {
  final trimmed = text.trim();
  if (!RegExp(r'^[\d ]+$').hasMatch(trimmed)) return trimmed;
  return trimmed.replaceAll(' ', '');
}

/// 全角、阿拉伯语和波斯语键盘打出来的数字换成普通数字的字符码，不是数字时为 null
int? _asciiDigit(int code) {
  for (final zero in const [0x30, 0xFF10, 0x0660, 0x06F0]) {
    if (code >= zero && code <= zero + 9) return 0x30 + code - zero;
  }
  return null;
}

/// 有效期、CVV：只留数字，最多 [maxLength] 位
List<TextInputFormatter> digitFormatters(int maxLength) => [
      TextInputFormatter.withFunction(
        // 一个换一个，光标位置不用动
        (_, value) => value.copyWith(
          text: String.fromCharCodes([
            for (final code in value.text.codeUnits) _asciiDigit(code) ?? code,
          ]),
        ),
      ),
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(maxLength),
    ];

/// 卡号输入时只留数字（最多 19 位），每 4 位自动加空格。
class CardNumberFormatter extends TextInputFormatter {
  static const _maxDigits = 19;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digitsBeforeCursor = 0;
    final cursor = newValue.selection.end.clamp(0, newValue.text.length);
    final digits = StringBuffer();
    for (var i = 0; i < newValue.text.length; i++) {
      final code = _asciiDigit(newValue.text.codeUnitAt(i));
      if (code == null) continue;
      if (digits.length >= _maxDigits) break;
      digits.writeCharCode(code);
      if (i < cursor) digitsBeforeCursor++;
    }
    final text = groupCardNumber(digits.toString());
    // 光标前面有几个数字，就放在第几个数字后面
    final offset = digitsBeforeCursor == 0
        ? 0
        : digitsBeforeCursor + (digitsBeforeCursor - 1) ~/ 4;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset.clamp(0, text.length)),
    );
  }
}

/// 详情页里遮挡卡号：只露出最后 4 位。
String maskCardNumber(String number) {
  final digits = number.replaceAll(RegExp(r'\D'), '');
  if (digits.length <= 4) return '•' * 8;
  return '•••• •••• •••• ${digits.substring(digits.length - 4)}';
}
