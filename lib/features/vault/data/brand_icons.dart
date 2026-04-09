/// 内置品牌图标目录
class BrandIconInfo {
  final String key;      // 与 assets/icons/brands/{key}.png 对应
  final String label;    // 展示名称
  final String category; // 分组

  const BrandIconInfo({
    required this.key,
    required this.label,
    required this.category,
  });

  String get assetPath => 'assets/icons/brands/$key.png';
}

const kBrandIconCategories = [
  '热门',
  '中国社交/通讯',
  '中国购物/生活',
  '中国金融',
  '全球科技',
  '全球通讯',
  '全球金融',
  '云服务',
  '邮件',
  '游戏',
  '安全/工具',
];

const kBrandIcons = <BrandIconInfo>[
  // ── 热门 ──────────────────────────────────────────────────────
  BrandIconInfo(key: 'wechat',       label: '微信',        category: '热门'),
  BrandIconInfo(key: 'alipay',       label: '支付宝',      category: '热门'),
  BrandIconInfo(key: 'apple',        label: 'Apple',       category: '热门'),
  BrandIconInfo(key: 'google',       label: 'Google',      category: '热门'),
  BrandIconInfo(key: 'github',       label: 'GitHub',      category: '热门'),
  BrandIconInfo(key: 'qq',           label: 'QQ',          category: '热门'),
  BrandIconInfo(key: 'weibo',        label: '微博',        category: '热门'),
  BrandIconInfo(key: 'taobao',       label: '淘宝',        category: '热门'),
  BrandIconInfo(key: 'twitter_x',    label: 'X',           category: '热门'),
  BrandIconInfo(key: 'microsoft',    label: 'Microsoft',   category: '热门'),

  // ── 中国社交/通讯 ──────────────────────────────────────────────
  BrandIconInfo(key: 'wechat',       label: '微信',        category: '中国社交/通讯'),
  BrandIconInfo(key: 'qq',           label: 'QQ',          category: '中国社交/通讯'),
  BrandIconInfo(key: 'weibo',        label: '微博',        category: '中国社交/通讯'),
  BrandIconInfo(key: 'bilibili',     label: 'B站',         category: '中国社交/通讯'),
  BrandIconInfo(key: 'douyin',       label: '抖音',        category: '中国社交/通讯'),
  BrandIconInfo(key: 'tiktok',       label: 'TikTok',      category: '中国社交/通讯'),
  BrandIconInfo(key: 'xiaohongshu',  label: '小红书',      category: '中国社交/通讯'),
  BrandIconInfo(key: 'zhihu',        label: '知乎',        category: '中国社交/通讯'),
  BrandIconInfo(key: 'jike',         label: '即刻',        category: '中国社交/通讯'),
  BrandIconInfo(key: 'dingding',     label: '钉钉',        category: '中国社交/通讯'),
  BrandIconInfo(key: 'feishu',       label: '飞书',        category: '中国社交/通讯'),
  BrandIconInfo(key: '163mail',      label: '网易邮箱',    category: '中国社交/通讯'),
  BrandIconInfo(key: 'qqmail',       label: 'QQ邮箱',      category: '中国社交/通讯'),

  // ── 中国购物/生活 ──────────────────────────────────────────────
  BrandIconInfo(key: 'alipay',       label: '支付宝',      category: '中国购物/生活'),
  BrandIconInfo(key: 'taobao',       label: '淘宝',        category: '中国购物/生活'),
  BrandIconInfo(key: 'tmall',        label: '天猫',        category: '中国购物/生活'),
  BrandIconInfo(key: 'jd',           label: '京东',        category: '中国购物/生活'),
  BrandIconInfo(key: 'pinduoduo',    label: '拼多多',      category: '中国购物/生活'),
  BrandIconInfo(key: 'meituan',      label: '美团',        category: '中国购物/生活'),
  BrandIconInfo(key: 'didi',         label: '滴滴',        category: '中国购物/生活'),
  BrandIconInfo(key: 'baidu',        label: '百度',        category: '中国购物/生活'),
  BrandIconInfo(key: 'netease',      label: '网易',        category: '中国购物/生活'),
  BrandIconInfo(key: 'iqiyi',        label: '爱奇艺',      category: '中国购物/生活'),
  BrandIconInfo(key: 'youku',        label: '优酷',        category: '中国购物/生活'),

  // ── 中国金融 ───────────────────────────────────────────────────
  BrandIconInfo(key: 'icbc',         label: '工商银行',    category: '中国金融'),
  BrandIconInfo(key: 'ccb',          label: '建设银行',    category: '中国金融'),
  BrandIconInfo(key: 'cmb',          label: '招商银行',    category: '中国金融'),
  BrandIconInfo(key: 'spdb',         label: '浦发银行',    category: '中国金融'),

  // ── 全球科技 ───────────────────────────────────────────────────
  BrandIconInfo(key: 'google',       label: 'Google',      category: '全球科技'),
  BrandIconInfo(key: 'apple',        label: 'Apple',       category: '全球科技'),
  BrandIconInfo(key: 'microsoft',    label: 'Microsoft',   category: '全球科技'),
  BrandIconInfo(key: 'amazon',       label: 'Amazon',      category: '全球科技'),
  BrandIconInfo(key: 'meta',         label: 'Meta',        category: '全球科技'),
  BrandIconInfo(key: 'netflix',      label: 'Netflix',     category: '全球科技'),
  BrandIconInfo(key: 'spotify',      label: 'Spotify',     category: '全球科技'),
  BrandIconInfo(key: 'twitter',      label: 'Twitter',     category: '全球科技'),
  BrandIconInfo(key: 'twitter_x',    label: 'X',           category: '全球科技'),
  BrandIconInfo(key: 'instagram',    label: 'Instagram',   category: '全球科技'),
  BrandIconInfo(key: 'youtube',      label: 'YouTube',     category: '全球科技'),
  BrandIconInfo(key: 'linkedin',     label: 'LinkedIn',    category: '全球科技'),
  BrandIconInfo(key: 'github',       label: 'GitHub',      category: '全球科技'),
  BrandIconInfo(key: 'gitlab',       label: 'GitLab',      category: '全球科技'),
  BrandIconInfo(key: 'discord',      label: 'Discord',     category: '全球科技'),
  BrandIconInfo(key: 'slack',        label: 'Slack',       category: '全球科技'),
  BrandIconInfo(key: 'zoom',         label: 'Zoom',        category: '全球科技'),
  BrandIconInfo(key: 'dropbox',      label: 'Dropbox',     category: '全球科技'),
  BrandIconInfo(key: 'notion',       label: 'Notion',      category: '全球科技'),
  BrandIconInfo(key: 'figma',        label: 'Figma',       category: '全球科技'),
  BrandIconInfo(key: 'adobe',        label: 'Adobe',       category: '全球科技'),
  BrandIconInfo(key: 'canva',        label: 'Canva',       category: '全球科技'),
  BrandIconInfo(key: 'trello',       label: 'Trello',      category: '全球科技'),
  BrandIconInfo(key: 'atlassian',    label: 'Atlassian',   category: '全球科技'),
  BrandIconInfo(key: 'jira',         label: 'Jira',        category: '全球科技'),
  BrandIconInfo(key: 'airbnb',       label: 'Airbnb',      category: '全球科技'),
  BrandIconInfo(key: 'uber',         label: 'Uber',        category: '全球科技'),
  BrandIconInfo(key: 'lyft',         label: 'Lyft',        category: '全球科技'),
  BrandIconInfo(key: 'ebay',         label: 'eBay',        category: '全球科技'),
  BrandIconInfo(key: 'shopify',      label: 'Shopify',     category: '全球科技'),
  BrandIconInfo(key: 'wordpress',    label: 'WordPress',   category: '全球科技'),

  // ── 全球通讯 ───────────────────────────────────────────────────
  BrandIconInfo(key: 'whatsapp',     label: 'WhatsApp',    category: '全球通讯'),
  BrandIconInfo(key: 'telegram',     label: 'Telegram',    category: '全球通讯'),
  BrandIconInfo(key: 'signal',       label: 'Signal',      category: '全球通讯'),
  BrandIconInfo(key: 'line',         label: 'LINE',        category: '全球通讯'),
  BrandIconInfo(key: 'skype',        label: 'Skype',       category: '全球通讯'),
  BrandIconInfo(key: 'facetime',     label: 'FaceTime',    category: '全球通讯'),

  // ── 全球金融 ───────────────────────────────────────────────────
  BrandIconInfo(key: 'paypal',       label: 'PayPal',      category: '全球金融'),
  BrandIconInfo(key: 'visa',         label: 'Visa',        category: '全球金融'),
  BrandIconInfo(key: 'mastercard',   label: 'Mastercard',  category: '全球金融'),
  BrandIconInfo(key: 'stripe',       label: 'Stripe',      category: '全球金融'),
  BrandIconInfo(key: 'wise',         label: 'Wise',        category: '全球金融'),
  BrandIconInfo(key: 'revolut',      label: 'Revolut',     category: '全球金融'),

  // ── 云服务 ─────────────────────────────────────────────────────
  BrandIconInfo(key: 'aws',          label: 'AWS',         category: '云服务'),
  BrandIconInfo(key: 'gcp',          label: 'Google Cloud',category: '云服务'),
  BrandIconInfo(key: 'azure',        label: 'Azure',       category: '云服务'),
  BrandIconInfo(key: 'cloudflare',   label: 'Cloudflare',  category: '云服务'),
  BrandIconInfo(key: 'digitalocean', label: 'DigitalOcean',category: '云服务'),
  BrandIconInfo(key: 'vercel',       label: 'Vercel',      category: '云服务'),
  BrandIconInfo(key: 'heroku',       label: 'Heroku',      category: '云服务'),
  BrandIconInfo(key: 'firebase',     label: 'Firebase',    category: '云服务'),

  // ── 邮件 ───────────────────────────────────────────────────────
  BrandIconInfo(key: 'gmail',        label: 'Gmail',       category: '邮件'),
  BrandIconInfo(key: 'outlook',      label: 'Outlook',     category: '邮件'),
  BrandIconInfo(key: 'protonmail',   label: 'ProtonMail',  category: '邮件'),
  BrandIconInfo(key: 'icloud',       label: 'iCloud',      category: '邮件'),
  BrandIconInfo(key: 'yahoo',        label: 'Yahoo',       category: '邮件'),

  // ── 游戏 ───────────────────────────────────────────────────────
  BrandIconInfo(key: 'steam',        label: 'Steam',       category: '游戏'),
  BrandIconInfo(key: 'epic',         label: 'Epic Games',  category: '游戏'),
  BrandIconInfo(key: 'blizzard',     label: 'Blizzard',    category: '游戏'),
  BrandIconInfo(key: 'riot',         label: 'Riot Games',  category: '游戏'),
  BrandIconInfo(key: 'nintendo',     label: 'Nintendo',    category: '游戏'),
  BrandIconInfo(key: 'playstation',  label: 'PlayStation', category: '游戏'),
  BrandIconInfo(key: 'xbox',         label: 'Xbox',        category: '游戏'),

  // ── 安全/工具 ──────────────────────────────────────────────────
  BrandIconInfo(key: '1password',    label: '1Password',   category: '安全/工具'),
  BrandIconInfo(key: 'bitwarden',    label: 'Bitwarden',   category: '安全/工具'),
  BrandIconInfo(key: 'lastpass',     label: 'LastPass',    category: '安全/工具'),
  BrandIconInfo(key: 'dashlane',     label: 'Dashlane',    category: '安全/工具'),
  BrandIconInfo(key: 'nordvpn',      label: 'NordVPN',     category: '安全/工具'),
  BrandIconInfo(key: 'surfshark',    label: 'Surfshark',   category: '安全/工具'),
];
