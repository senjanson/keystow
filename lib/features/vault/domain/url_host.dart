final _schemePrefix = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.\-]*://');

/// 取网址的主机名（小写），用于显示和搜索。
///
/// 没写 scheme 的按 https 处理（example.com/login → example.com）；
/// 解析不出主机名时原样返回去掉首尾空白的值。
String urlHost(String raw) {
  final value = raw.trim();
  // 带空白的不是网址，Uri 会把空格转义成 %20 当主机名
  if (value.isEmpty || value.contains(RegExp(r'\s'))) return value;
  final uri =
      Uri.tryParse(_schemePrefix.hasMatch(value) ? value : 'https://$value');
  final host = uri?.host ?? '';
  return host.isEmpty ? value : host.toLowerCase();
}
