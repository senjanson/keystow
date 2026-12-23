import 'package:flutter/material.dart';

import 'key_shape.dart';

/// 一把钥匙和它所在色块的四个颜色。浅色、深色模式共用。
class KeyPalette {
  /// 色块底色
  final Color ground;

  /// 钥匙亮面
  final Color key;

  /// 钥匙暗面
  final Color keyShade;

  /// 写在色块上的文字、图标，和 [ground] 的对比度不低于 4.5:1
  final Color ink;

  const KeyPalette._(this.ground, this.key, this.keyShade, this.ink);

  static const violet = KeyPalette._(
    Color(0xFFCDB9F5),
    Color(0xFF2A2448),
    Color(0xFF130F26),
    Color(0xFF1A1530),
  );
  static const coral = KeyPalette._(
    Color(0xFFFFC4B8),
    Color(0xFFE0303B),
    Color(0xFFAE1424),
    Color(0xFF3F0A0E),
  );
  static const forest = KeyPalette._(
    Color(0xFF12452F),
    Color(0xFF46E383),
    Color(0xFF1FB55B),
    Color(0xFFE9FFF1),
  );
  static const yellow = KeyPalette._(
    Color(0xFFF9CB40),
    Color(0xFF322B22),
    Color(0xFF15110D),
    Color(0xFF2A2110),
  );
  static const blue = KeyPalette._(
    Color(0xFFBFD8FF),
    Color(0xFF1D6CF0),
    Color(0xFF0D48B0),
    Color(0xFF0A2147),
  );
  static const pink = KeyPalette._(
    Color(0xFFFFCADB),
    Color(0xFFF0407C),
    Color(0xFFBD1956),
    Color(0xFF4A0A22),
  );
  static const mint = KeyPalette._(
    Color(0xFFBDEBC8),
    Color(0xFF12A150),
    Color(0xFF087535),
    Color(0xFF06331A),
  );
  static const peach = KeyPalette._(
    Color(0xFFFFD9B0),
    Color(0xFF7C3FF2),
    Color(0xFF5422BF),
    Color(0xFF2E1405),
  );
  static const aqua = KeyPalette._(
    Color(0xFFBFEBF0),
    Color(0xFF0E7C8C),
    Color(0xFF08525E),
    Color(0xFF062F36),
  );
  static const navy = KeyPalette._(
    Color(0xFF1B2A5C),
    Color(0xFF8FB4FF),
    Color(0xFF5C86E8),
    Color(0xFFEAF0FF),
  );
  static const sand = KeyPalette._(
    Color(0xFFE9E0D0),
    Color(0xFF7A4A2B),
    Color(0xFF54301A),
    Color(0xFF2A1F14),
  );
  static const slate = KeyPalette._(
    Color(0xFFD5D9E0),
    Color(0xFF2B3340),
    Color(0xFF151A22),
    Color(0xFF161B24),
  );

  /// 顺序参与“编号 → 颜色”的计算，不能改，只能在末尾追加。
  static const values = [
    violet,
    coral,
    forest,
    yellow,
    blue,
    pink,
    mint,
    peach,
    aqua,
    navy,
    sand,
    slate
  ];

  /// 底色偏深的几组，上面的半透明按钮要反过来用
  bool get isDark => ground.computeLuminance() < .2;

  /// 有内置品牌图标的条目用配好的颜色，其余按编号从固定的几组里取。
  ///
  /// 只看编号和图标名，绝不能传入密码、用户名等内容，理由见 [KeyShape]。
  static KeyPalette of({required String itemId, String? brandKey}) =>
      _brands[brandKey] ?? forId(itemId);

  static KeyPalette forId(String id) =>
      values[(KeyRandom('color$id').next() * 12).floor()];

  /// 废纸篓里的钥匙：褪成灰色
  static KeyPalette faded(Brightness brightness) =>
      brightness == Brightness.dark ? _fadedDark : _fadedLight;

  static const _fadedLight = KeyPalette._(
    Color(0xFFEDECE9),
    Color(0xFFC6C3BD),
    Color(0xFFA9A69F),
    Color(0xFF17151C),
  );
  static const _fadedDark = KeyPalette._(
    Color(0xFF211F29),
    Color(0xFF6C687A),
    Color(0xFF504C5E),
    Color(0xFFF6F4FA),
  );
}

/// 内置品牌图标 → 颜色，按图标的主色挑最接近的一组。
const Map<String, KeyPalette> _brands = {
  '163mail': KeyPalette.coral,
  '1password': KeyPalette.blue,
  'adobe': KeyPalette.coral,
  'airbnb': KeyPalette.coral,
  'alipay': KeyPalette.blue,
  'amazon': KeyPalette.yellow,
  'anthropic': KeyPalette.coral,
  'apple': KeyPalette.sand,
  'atlassian': KeyPalette.yellow,
  'aws': KeyPalette.violet,
  'azure': KeyPalette.blue,
  'baidu': KeyPalette.blue,
  'bilibili': KeyPalette.pink,
  'bitwarden': KeyPalette.blue,
  'blizzard': KeyPalette.blue,
  'canva': KeyPalette.aqua,
  'ccb': KeyPalette.blue,
  'cloudflare': KeyPalette.blue,
  'cmb': KeyPalette.coral,
  'dashlane': KeyPalette.aqua,
  'didi': KeyPalette.peach,
  'digitalocean': KeyPalette.blue,
  'dingding': KeyPalette.blue,
  'discord': KeyPalette.navy,
  'douyin': KeyPalette.coral,
  'dropbox': KeyPalette.blue,
  'ebay': KeyPalette.blue,
  'epic': KeyPalette.navy,
  'facetime': KeyPalette.mint,
  'feishu': KeyPalette.blue,
  'figma': KeyPalette.peach,
  'firebase': KeyPalette.yellow,
  'gcp': KeyPalette.blue,
  'github': KeyPalette.violet,
  'gitlab': KeyPalette.slate,
  'gmail': KeyPalette.coral,
  'google': KeyPalette.blue,
  'heroku': KeyPalette.sand,
  'icbc': KeyPalette.coral,
  'icloud': KeyPalette.blue,
  'instagram': KeyPalette.pink,
  'iqiyi': KeyPalette.mint,
  'jd': KeyPalette.coral,
  'jike': KeyPalette.yellow,
  'jira': KeyPalette.blue,
  'lastpass': KeyPalette.coral,
  'line': KeyPalette.mint,
  'linkedin': KeyPalette.blue,
  'lyft': KeyPalette.pink,
  'mastercard': KeyPalette.coral,
  'meituan': KeyPalette.yellow,
  'meta': KeyPalette.yellow,
  'microsoft': KeyPalette.blue,
  'netease': KeyPalette.coral,
  'netflix': KeyPalette.coral,
  'nintendo': KeyPalette.coral,
  'nordvpn': KeyPalette.navy,
  'notion': KeyPalette.yellow,
  'openai': KeyPalette.violet,
  'outlook': KeyPalette.blue,
  'paypal': KeyPalette.blue,
  'pinduoduo': KeyPalette.coral,
  'playstation': KeyPalette.blue,
  'protonmail': KeyPalette.navy,
  'qq': KeyPalette.coral,
  'qqmail': KeyPalette.yellow,
  'revolut': KeyPalette.navy,
  'riot': KeyPalette.coral,
  'shopify': KeyPalette.mint,
  'signal': KeyPalette.navy,
  'skype': KeyPalette.blue,
  'slack': KeyPalette.pink,
  'spdb': KeyPalette.navy,
  'spotify': KeyPalette.forest,
  'steam': KeyPalette.blue,
  'stripe': KeyPalette.navy,
  'surfshark': KeyPalette.aqua,
  'taobao': KeyPalette.coral,
  'telegram': KeyPalette.blue,
  'tiktok': KeyPalette.aqua,
  'tmall': KeyPalette.coral,
  'trello': KeyPalette.blue,
  'twitter': KeyPalette.slate,
  'twitter_x': KeyPalette.sand,
  'uber': KeyPalette.yellow,
  'vercel': KeyPalette.violet,
  'visa': KeyPalette.blue,
  'wechat': KeyPalette.mint,
  'weibo': KeyPalette.yellow,
  'whatsapp': KeyPalette.mint,
  'wise': KeyPalette.mint,
  'wordpress': KeyPalette.blue,
  'xbox': KeyPalette.mint,
  'xiaohongshu': KeyPalette.coral,
  'yahoo': KeyPalette.violet,
  'youku': KeyPalette.aqua,
  'youtube': KeyPalette.coral,
  'zhihu': KeyPalette.blue,
  'zoom': KeyPalette.blue,
};
