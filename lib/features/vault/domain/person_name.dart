/// 中日韩表意文字、日文假名、韩文音节。姓或名里有这些字符时按东亚习惯拼接。
final _cjk = RegExp(
  r'[぀-ヿ㐀-䶿一-鿿豈-﫿가-힯]',
);

/// 把身份条目的名（[firstName]）和姓（[lastName]）拼成显示用的姓名。
///
/// 姓或名含 CJK 字符时按「姓 + 名」无空格拼接（张 + 三 → 张三），
/// 其他情况保持「名 空格 姓」（John Smith）。两者都空时返回空字符串。
String formatPersonName(String? firstName, String? lastName) {
  final first = (firstName ?? '').trim();
  final last = (lastName ?? '').trim();
  if (_cjk.hasMatch(first) || _cjk.hasMatch(last)) return '$last$first';
  return [first, last].where((s) => s.isNotEmpty).join(' ');
}
