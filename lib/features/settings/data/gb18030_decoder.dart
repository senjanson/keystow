import 'gb18030_table.dart';

/// 严格按 GB18030-2005 解码（兼容 GBK / GB2312，它们是 GB18030 的子集）。
///
/// 遇到不合法的字节序列抛 [FormatException]，不用替换字符：替换会悄悄改掉密码。
String decodeGb18030(List<int> bytes) {
  final out = StringBuffer();
  var i = 0;
  Never invalid() =>
      throw FormatException('Invalid GB18030 sequence', bytes, i);

  while (i < bytes.length) {
    final b1 = bytes[i];
    if (b1 < 0x80) {
      out.writeCharCode(b1);
      i++;
      continue;
    }
    // Windows 的 GBK（代码页 936）把单字节 0x80 当欧元符号；GB18030 里它不是合法的
    // 首字节，不会和别的字符冲突，照 936 处理，免得 Excel 存的文件整份读不了
    if (b1 == 0x80) {
      out.writeCharCode(0x20AC);
      i++;
      continue;
    }
    if (b1 == 0xFF || i + 1 >= bytes.length) invalid();
    final b2 = bytes[i + 1];

    if (b2 >= 0x30 && b2 <= 0x39) {
      if (i + 3 >= bytes.length) invalid();
      final b3 = bytes[i + 2];
      final b4 = bytes[i + 3];
      if (b3 < 0x81 || b3 > 0xFE || b4 < 0x30 || b4 > 0x39) invalid();
      final linear =
          (((b1 - 0x81) * 10 + (b2 - 0x30)) * 126 + (b3 - 0x81)) * 10 +
              (b4 - 0x30);
      final codePoint = _fourByte(linear);
      if (codePoint == null) invalid();
      out.writeCharCode(codePoint);
      i += 4;
      continue;
    }

    final trail = b2 >= 0x40 && b2 <= 0x7E
        ? b2 - 0x40
        : (b2 >= 0x80 && b2 <= 0xFE ? b2 - 0x41 : -1);
    if (trail < 0) invalid();
    out.writeCharCode(
        gb18030TwoByteTable.codeUnitAt((b1 - 0x81) * 190 + trail));
    i += 2;
  }
  return out.toString();
}

/// 四字节序列的线性序号 → 码位，不是合法的序列返回 null。
int? _fourByte(int linear) {
  // 0x90308130 起是 U+10000–U+10FFFF，一一顺序对应
  const supplementaryStart = 189000;
  if (linear >= supplementaryStart) {
    final codePoint = 0x10000 + linear - supplementaryStart;
    return codePoint <= 0x10FFFF ? codePoint : null;
  }
  if (linear > 39419) return null;
  // 找最后一个起点不大于 linear 的分段
  const ranges = gb18030FourByteRanges;
  var lo = 0;
  var hi = ranges.length ~/ 2 - 1;
  while (lo < hi) {
    final mid = (lo + hi + 1) ~/ 2;
    if (ranges[mid * 2] <= linear) {
      lo = mid;
    } else {
      hi = mid - 1;
    }
  }
  return ranges[lo * 2 + 1] + linear - ranges[lo * 2];
}
