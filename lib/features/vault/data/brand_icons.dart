/// 品牌图标分类
///
/// 实际显示文案由 i18n 提供（见 `loc.brandCat*`）。
enum BrandCategory {
  popular,
  cnSocial,
  cnShopping,
  cnFinance,
  globalTech,
  globalSocial,
  globalFinance,
  cloud,
  email,
  gaming,
  security,
}

/// 内置品牌图标目录
class BrandIconInfo {
  final String key;          // 与 assets/icons/brands/{key}.png 对应
  final String label;        // 展示名称（品牌名，不需要翻译）
  final BrandCategory category;

  const BrandIconInfo({
    required this.key,
    required this.label,
    required this.category,
  });

  String get assetPath => 'assets/icons/brands/$key.png';
}

/// 分类显示顺序（picker 按此顺序分组）
const kBrandIconCategoryOrder = [
  BrandCategory.popular,
  BrandCategory.cnSocial,
  BrandCategory.cnShopping,
  BrandCategory.cnFinance,
  BrandCategory.globalTech,
  BrandCategory.globalSocial,
  BrandCategory.globalFinance,
  BrandCategory.cloud,
  BrandCategory.email,
  BrandCategory.gaming,
  BrandCategory.security,
];

const kBrandIcons = <BrandIconInfo>[
  // ── 热门 ──────────────────────────────────────────────────────
  BrandIconInfo(key: 'wechat',       label: '微信',        category: BrandCategory.popular),
  BrandIconInfo(key: 'alipay',       label: '支付宝',      category: BrandCategory.popular),
  BrandIconInfo(key: 'apple',        label: 'Apple',       category: BrandCategory.popular),
  BrandIconInfo(key: 'google',       label: 'Google',      category: BrandCategory.popular),
  BrandIconInfo(key: 'github',       label: 'GitHub',      category: BrandCategory.popular),
  BrandIconInfo(key: 'qq',           label: 'QQ',          category: BrandCategory.popular),
  BrandIconInfo(key: 'weibo',        label: '微博',        category: BrandCategory.popular),
  BrandIconInfo(key: 'taobao',       label: '淘宝',        category: BrandCategory.popular),
  BrandIconInfo(key: 'twitter_x',    label: 'X',           category: BrandCategory.popular),
  BrandIconInfo(key: 'microsoft',    label: 'Microsoft',   category: BrandCategory.popular),
  BrandIconInfo(key: 'openai',       label: 'OpenAI',      category: BrandCategory.popular),
  BrandIconInfo(key: 'anthropic',    label: 'Anthropic',   category: BrandCategory.popular),

  // ── 中国社交/通讯 ──────────────────────────────────────────────
  BrandIconInfo(key: 'wechat',       label: '微信',        category: BrandCategory.cnSocial),
  BrandIconInfo(key: 'qq',           label: 'QQ',          category: BrandCategory.cnSocial),
  BrandIconInfo(key: 'weibo',        label: '微博',        category: BrandCategory.cnSocial),
  BrandIconInfo(key: 'bilibili',     label: 'B站',         category: BrandCategory.cnSocial),
  BrandIconInfo(key: 'douyin',       label: '抖音',        category: BrandCategory.cnSocial),
  BrandIconInfo(key: 'tiktok',       label: 'TikTok',      category: BrandCategory.cnSocial),
  BrandIconInfo(key: 'xiaohongshu',  label: '小红书',      category: BrandCategory.cnSocial),
  BrandIconInfo(key: 'zhihu',        label: '知乎',        category: BrandCategory.cnSocial),
  BrandIconInfo(key: 'jike',         label: '即刻',        category: BrandCategory.cnSocial),
  BrandIconInfo(key: 'dingding',     label: '钉钉',        category: BrandCategory.cnSocial),
  BrandIconInfo(key: 'feishu',       label: '飞书',        category: BrandCategory.cnSocial),
  BrandIconInfo(key: '163mail',      label: '网易邮箱',    category: BrandCategory.cnSocial),
  BrandIconInfo(key: 'qqmail',       label: 'QQ邮箱',      category: BrandCategory.cnSocial),

  // ── 中国购物/生活 ──────────────────────────────────────────────
  BrandIconInfo(key: 'alipay',       label: '支付宝',      category: BrandCategory.cnShopping),
  BrandIconInfo(key: 'taobao',       label: '淘宝',        category: BrandCategory.cnShopping),
  BrandIconInfo(key: 'tmall',        label: '天猫',        category: BrandCategory.cnShopping),
  BrandIconInfo(key: 'jd',           label: '京东',        category: BrandCategory.cnShopping),
  BrandIconInfo(key: 'pinduoduo',    label: '拼多多',      category: BrandCategory.cnShopping),
  BrandIconInfo(key: 'meituan',      label: '美团',        category: BrandCategory.cnShopping),
  BrandIconInfo(key: 'didi',         label: '滴滴',        category: BrandCategory.cnShopping),
  BrandIconInfo(key: 'baidu',        label: '百度',        category: BrandCategory.cnShopping),
  BrandIconInfo(key: 'netease',      label: '网易',        category: BrandCategory.cnShopping),
  BrandIconInfo(key: 'iqiyi',        label: '爱奇艺',      category: BrandCategory.cnShopping),
  BrandIconInfo(key: 'youku',        label: '优酷',        category: BrandCategory.cnShopping),

  // ── 中国金融 ───────────────────────────────────────────────────
  BrandIconInfo(key: 'icbc',         label: '工商银行',    category: BrandCategory.cnFinance),
  BrandIconInfo(key: 'ccb',          label: '建设银行',    category: BrandCategory.cnFinance),
  BrandIconInfo(key: 'cmb',          label: '招商银行',    category: BrandCategory.cnFinance),
  BrandIconInfo(key: 'spdb',         label: '浦发银行',    category: BrandCategory.cnFinance),

  // ── 全球科技 ───────────────────────────────────────────────────
  BrandIconInfo(key: 'google',       label: 'Google',      category: BrandCategory.globalTech),
  BrandIconInfo(key: 'apple',        label: 'Apple',       category: BrandCategory.globalTech),
  BrandIconInfo(key: 'microsoft',    label: 'Microsoft',   category: BrandCategory.globalTech),
  BrandIconInfo(key: 'amazon',       label: 'Amazon',      category: BrandCategory.globalTech),
  BrandIconInfo(key: 'meta',         label: 'Meta',        category: BrandCategory.globalTech),
  BrandIconInfo(key: 'netflix',      label: 'Netflix',     category: BrandCategory.globalTech),
  BrandIconInfo(key: 'spotify',      label: 'Spotify',     category: BrandCategory.globalTech),
  BrandIconInfo(key: 'twitter',      label: 'Twitter',     category: BrandCategory.globalTech),
  BrandIconInfo(key: 'twitter_x',    label: 'X',           category: BrandCategory.globalTech),
  BrandIconInfo(key: 'instagram',    label: 'Instagram',   category: BrandCategory.globalTech),
  BrandIconInfo(key: 'youtube',      label: 'YouTube',     category: BrandCategory.globalTech),
  BrandIconInfo(key: 'linkedin',     label: 'LinkedIn',    category: BrandCategory.globalTech),
  BrandIconInfo(key: 'github',       label: 'GitHub',      category: BrandCategory.globalTech),
  BrandIconInfo(key: 'gitlab',       label: 'GitLab',      category: BrandCategory.globalTech),
  BrandIconInfo(key: 'discord',      label: 'Discord',     category: BrandCategory.globalTech),
  BrandIconInfo(key: 'slack',        label: 'Slack',       category: BrandCategory.globalTech),
  BrandIconInfo(key: 'zoom',         label: 'Zoom',        category: BrandCategory.globalTech),
  BrandIconInfo(key: 'dropbox',      label: 'Dropbox',     category: BrandCategory.globalTech),
  BrandIconInfo(key: 'notion',       label: 'Notion',      category: BrandCategory.globalTech),
  BrandIconInfo(key: 'figma',        label: 'Figma',       category: BrandCategory.globalTech),
  BrandIconInfo(key: 'adobe',        label: 'Adobe',       category: BrandCategory.globalTech),
  BrandIconInfo(key: 'canva',        label: 'Canva',       category: BrandCategory.globalTech),
  BrandIconInfo(key: 'trello',       label: 'Trello',      category: BrandCategory.globalTech),
  BrandIconInfo(key: 'atlassian',    label: 'Atlassian',   category: BrandCategory.globalTech),
  BrandIconInfo(key: 'jira',         label: 'Jira',        category: BrandCategory.globalTech),
  BrandIconInfo(key: 'airbnb',       label: 'Airbnb',      category: BrandCategory.globalTech),
  BrandIconInfo(key: 'uber',         label: 'Uber',        category: BrandCategory.globalTech),
  BrandIconInfo(key: 'lyft',         label: 'Lyft',        category: BrandCategory.globalTech),
  BrandIconInfo(key: 'ebay',         label: 'eBay',        category: BrandCategory.globalTech),
  BrandIconInfo(key: 'shopify',      label: 'Shopify',     category: BrandCategory.globalTech),
  BrandIconInfo(key: 'wordpress',    label: 'WordPress',   category: BrandCategory.globalTech),
  BrandIconInfo(key: 'openai',       label: 'OpenAI',      category: BrandCategory.globalTech),
  BrandIconInfo(key: 'anthropic',    label: 'Anthropic',   category: BrandCategory.globalTech),

  // ── 全球通讯 ───────────────────────────────────────────────────
  BrandIconInfo(key: 'whatsapp',     label: 'WhatsApp',    category: BrandCategory.globalSocial),
  BrandIconInfo(key: 'telegram',     label: 'Telegram',    category: BrandCategory.globalSocial),
  BrandIconInfo(key: 'signal',       label: 'Signal',      category: BrandCategory.globalSocial),
  BrandIconInfo(key: 'line',         label: 'LINE',        category: BrandCategory.globalSocial),
  BrandIconInfo(key: 'skype',        label: 'Skype',       category: BrandCategory.globalSocial),
  BrandIconInfo(key: 'facetime',     label: 'FaceTime',    category: BrandCategory.globalSocial),

  // ── 全球金融 ───────────────────────────────────────────────────
  BrandIconInfo(key: 'paypal',       label: 'PayPal',      category: BrandCategory.globalFinance),
  BrandIconInfo(key: 'visa',         label: 'Visa',        category: BrandCategory.globalFinance),
  BrandIconInfo(key: 'mastercard',   label: 'Mastercard',  category: BrandCategory.globalFinance),
  BrandIconInfo(key: 'stripe',       label: 'Stripe',      category: BrandCategory.globalFinance),
  BrandIconInfo(key: 'wise',         label: 'Wise',        category: BrandCategory.globalFinance),
  BrandIconInfo(key: 'revolut',      label: 'Revolut',     category: BrandCategory.globalFinance),

  // ── 云服务 ─────────────────────────────────────────────────────
  BrandIconInfo(key: 'aws',          label: 'AWS',         category: BrandCategory.cloud),
  BrandIconInfo(key: 'gcp',          label: 'Google Cloud',category: BrandCategory.cloud),
  BrandIconInfo(key: 'azure',        label: 'Azure',       category: BrandCategory.cloud),
  BrandIconInfo(key: 'cloudflare',   label: 'Cloudflare',  category: BrandCategory.cloud),
  BrandIconInfo(key: 'digitalocean', label: 'DigitalOcean',category: BrandCategory.cloud),
  BrandIconInfo(key: 'vercel',       label: 'Vercel',      category: BrandCategory.cloud),
  BrandIconInfo(key: 'heroku',       label: 'Heroku',      category: BrandCategory.cloud),
  BrandIconInfo(key: 'firebase',     label: 'Firebase',    category: BrandCategory.cloud),

  // ── 邮件 ───────────────────────────────────────────────────────
  BrandIconInfo(key: 'gmail',        label: 'Gmail',       category: BrandCategory.email),
  BrandIconInfo(key: 'outlook',      label: 'Outlook',     category: BrandCategory.email),
  BrandIconInfo(key: 'protonmail',   label: 'ProtonMail',  category: BrandCategory.email),
  BrandIconInfo(key: 'icloud',       label: 'iCloud',      category: BrandCategory.email),
  BrandIconInfo(key: 'yahoo',        label: 'Yahoo',       category: BrandCategory.email),

  // ── 游戏 ───────────────────────────────────────────────────────
  BrandIconInfo(key: 'steam',        label: 'Steam',       category: BrandCategory.gaming),
  BrandIconInfo(key: 'epic',         label: 'Epic Games',  category: BrandCategory.gaming),
  BrandIconInfo(key: 'blizzard',     label: 'Blizzard',    category: BrandCategory.gaming),
  BrandIconInfo(key: 'riot',         label: 'Riot Games',  category: BrandCategory.gaming),
  BrandIconInfo(key: 'nintendo',     label: 'Nintendo',    category: BrandCategory.gaming),
  BrandIconInfo(key: 'playstation',  label: 'PlayStation', category: BrandCategory.gaming),
  BrandIconInfo(key: 'xbox',         label: 'Xbox',        category: BrandCategory.gaming),

  // ── 安全/工具 ──────────────────────────────────────────────────
  BrandIconInfo(key: '1password',    label: '1Password',   category: BrandCategory.security),
  BrandIconInfo(key: 'bitwarden',    label: 'Bitwarden',   category: BrandCategory.security),
  BrandIconInfo(key: 'lastpass',     label: 'LastPass',    category: BrandCategory.security),
  BrandIconInfo(key: 'dashlane',     label: 'Dashlane',    category: BrandCategory.security),
  BrandIconInfo(key: 'nordvpn',      label: 'NordVPN',     category: BrandCategory.security),
  BrandIconInfo(key: 'surfshark',    label: 'Surfshark',   category: BrandCategory.security),
];
