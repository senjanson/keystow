#!/usr/bin/env python3
"""
为 assets/icons/brands 下的品牌图标拉取高清版本（512x512）。

策略：
1. 优先使用 Apple iTunes Search API —— 大多数消费类 App 在 App Store 都有 1024x1024 的真实素材。
2. 对没有 App Store 上架的品牌（如银行官网、云服务、信用卡组织），列入 OVERRIDES 走自定义 URL。
3. 全部统一为 512x512 PNG，写回原路径。

使用：
  python3 tool/upgrade_brand_icons.py            # 仅升级当前 < 256 的图标
  python3 tool/upgrade_brand_icons.py --all      # 强制重新拉取全部
  python3 tool/upgrade_brand_icons.py wechat qq  # 仅指定几个名字
"""

import json
import os
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUTPUT_DIR = os.path.join(ROOT, 'assets', 'icons', 'brands')
TARGET_SIZE = 512
MIN_OK_SIZE = 256  # 已经 >= 该值的图标默认跳过

# (key, search_term, country)
ITUNES_QUERIES = [
    # 中国互联网
    ('wechat',      '微信',           'cn'),
    ('qq',          'QQ',             'cn'),
    ('alipay',      '支付宝',         'cn'),
    ('taobao',      '淘宝',           'cn'),
    ('tmall',       '天猫',           'cn'),
    ('jd',          '京东',           'cn'),
    ('baidu',       '百度',           'cn'),
    ('weibo',       '微博',           'cn'),
    ('bilibili',    '哔哩哔哩',       'cn'),
    ('douyin',      '抖音',           'cn'),
    ('tiktok',      'TikTok',         'us'),
    ('meituan',     '美团',           'cn'),
    ('didi',        '滴滴出行',       'cn'),
    ('iqiyi',       '爱奇艺',         'cn'),
    ('youku',       '优酷',           'cn'),
    ('pinduoduo',   '拼多多',         'cn'),
    ('xiaohongshu', 'Xiaohongshu',    'cn'),
    ('zhihu',       'zhihu',          'cn'),
    ('dingding',    '钉钉',           'cn'),
    ('feishu',      '飞书',           'cn'),
    ('163mail',     '网易邮箱大师',   'cn'),
    ('netease',     '网易新闻',       'cn'),
    ('qqmail',      'QQ邮箱',         'cn'),
    ('jike',        '即刻',           'cn'),

    # 中国金融（多数有手机银行）
    ('icbc',        '中国工商银行',   'cn'),
    ('ccb',         '中国建设银行',   'cn'),
    ('cmb',         '招商银行',       'cn'),
    ('spdb',        '浦发银行',       'cn'),

    # 全球科技
    ('google',      'Google',         'us'),
    # apple 走 OVERRIDES（iTunes 搜出来的全是 Apple Store / Apple Music 等子品牌图标）
    ('openai',      'ChatGPT',        'us'),
    ('anthropic',   'Claude by Anthropic', 'us'),
    ('microsoft',   'Microsoft 365',  'us'),
    ('amazon',      'Amazon Shopping','us'),
    # meta 走 OVERRIDES（iTunes 给的是 Meta Horizon 黑底圆环图标，不是大众认知的蓝色 ∞ 标）
    ('netflix',     'Netflix',        'us'),
    ('spotify',     'Spotify Music',  'us'),
    ('twitter',     'Twitter',        'us'),
    ('twitter_x',   'X',              'us'),
    ('instagram',   'Instagram',      'us'),
    ('youtube',     'YouTube',        'us'),
    ('linkedin',    'LinkedIn',       'us'),
    ('github',      'GitHub',         'us'),
    ('gitlab',      'GitLab',         'us'),
    ('discord',     'Discord',        'us'),
    ('slack',       'Slack',          'us'),
    ('zoom',        'Zoom',           'us'),
    ('dropbox',     'Dropbox',        'us'),
    ('notion',      'Notion',         'us'),
    ('figma',       'Figma',          'us'),
    ('adobe',       'Adobe Creative Cloud', 'us'),
    ('canva',       'Canva',          'us'),
    ('trello',      'Trello',         'us'),
    ('jira',        'Jira',           'us'),

    # 全球金融
    ('paypal',      'PayPal',         'us'),
    ('stripe',      'Stripe Dashboard','us'),
    ('wise',        'Wise',           'us'),
    ('revolut',     'Revolut',        'us'),

    # 云服务
    ('aws',          'AWS Console',     'us'),
    ('gcp',          'Google Cloud',    'us'),
    ('azure',        'Microsoft Azure', 'us'),
    ('digitalocean', 'DigitalOcean Mobile', 'us'),
    ('cloudflare',   'Cloudflare One',  'us'),
    ('vercel',       'Vercel',          'us'),
    ('firebase',     'Firebase',        'us'),

    # 邮件
    ('gmail',       'Gmail',          'us'),
    ('outlook',     'Microsoft Outlook','us'),
    ('protonmail',  'Proton Mail',    'us'),
    ('icloud',      'iCloud Drive',   'us'),
    ('yahoo',       'Yahoo Mail',     'us'),

    # 游戏
    ('steam',       'Steam Mobile',   'us'),
    ('epic',        'Epic Games',     'us'),
    ('blizzard',    'Battle.net',     'us'),
    ('riot',        'Riot Mobile',    'us'),
    ('nintendo',    'Nintendo Switch Online','us'),
    ('playstation', 'PlayStation App','us'),
    ('xbox',        'Xbox',           'us'),

    # 电商 & 出行
    ('ebay',        'eBay',           'us'),
    ('shopify',     'Shopify',        'us'),
    ('airbnb',      'Airbnb',         'us'),
    ('uber',        'Uber Rider',     'us'),
    ('lyft',        'Lyft',           'us'),

    # 通讯
    ('whatsapp',    'WhatsApp',       'us'),
    ('telegram',    'Telegram Messenger','us'),
    ('signal',      'Signal Messenger','us'),
    ('line',        'LINE',           'jp'),
    ('skype',       'Skype',          'us'),
    ('facetime',    'FaceTime',       'us'),

    # 工具
    ('1password',   '1Password',      'us'),
    ('bitwarden',   'Bitwarden',      'us'),
    ('lastpass',    'LastPass',       'us'),
    ('dashlane',    'Dashlane',       'us'),
    ('nordvpn',     'NordVPN',        'us'),
    ('surfshark',   'Surfshark',      'us'),
    ('wordpress',   'WordPress',      'us'),
]

# 没有合适 App Store 条目的品牌：用 Wikipedia 的 Special:Redirect 拉矢量原图
# 格式：https://en.wikipedia.org/wiki/Special:Redirect/file/<FileName>?width=1024
# 这些通常是横向 wordmark，渲染到方形格子里时会上下留白，但比模糊的低分辨率好。
OVERRIDES = {
    'visa':       'https://en.wikipedia.org/wiki/Special:Redirect/file/Visa_Inc._logo.svg?width=1024',
    'mastercard': 'https://en.wikipedia.org/wiki/Special:Redirect/file/Mastercard-logo.svg?width=1024',
    'atlassian':  'https://en.wikipedia.org/wiki/Special:Redirect/file/Atlassian-logo.svg?width=1024',
    'heroku':     'https://en.wikipedia.org/wiki/Special:Redirect/file/Heroku_logo.svg?width=1024',
    # 苹果公司 logo —— iTunes 上没有合适的纯 Apple 图标，使用经典的剪影
    'apple':      'https://en.wikipedia.org/wiki/Special:Redirect/file/Apple_logo_black.svg?width=1024',
    # Meta 公司 logo —— iTunes "Meta" 搜出来的是 Meta Horizon（黑底圆环），不是大众认知的蓝色 ∞ 标
    'meta':       'https://en.wikipedia.org/wiki/Special:Redirect/file/Meta_Platforms_Inc._logo.svg?width=1024',
    # 这两个 iTunes search 总被风控，直接走 CDN 缩略图（URL 来自 lookup?bundleId 抓取）
    'gcp':        'https://is1-ssl.mzstatic.com/image/thumb/Purple221/v4/67/d4/d5/67d4d5a4-3e4f-0594-b802-c09d3ee6baa1/logo_google_cloud_color-0-0-1x_U007emarketing-0-0-0-7-0-0-0-85-220.png/512x512bb.png',
    'spotify':    'https://is1-ssl.mzstatic.com/image/thumb/Purple211/v4/fc/90/9b/fc909b97-ceca-3bff-1112-196bd8a09f65/AppIcon-0-0-1x_U007epad-0-1-0-0-sRGB-85-220.png/512x512bb.png',
}

# 把 wordmark / 异比例图自动加白底补成正方形（看起来更像 app 图标）
SQUARE_PAD_KEYS = {'visa', 'atlassian', 'heroku', 'apple', 'meta'}


def http_get(url: str, timeout: int = 15) -> bytes:
    req = urllib.request.Request(url, headers={
        'User-Agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36'
    })
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return resp.read()


def itunes_lookup(term: str, country: str, retries: int = 4) -> str | None:
    q = urllib.parse.urlencode({
        'term': term,
        'country': country,
        'entity': 'software',
        'limit': 1,
    })
    url = f'https://itunes.apple.com/search?{q}'
    backoff = 3
    for attempt in range(retries):
        try:
            data = json.loads(http_get(url, timeout=15))
            break
        except urllib.error.HTTPError as e:
            if e.code in (429, 403) and attempt < retries - 1:
                wait = backoff * (2 ** attempt)
                print(f'    iTunes {e.code}，等待 {wait}s 后重试…')
                time.sleep(wait)
                continue
            print(f'    iTunes 查询失败: {e}')
            return None
        except Exception as e:
            if attempt < retries - 1:
                time.sleep(backoff)
                continue
            print(f'    iTunes 查询失败: {e}')
            return None
    else:
        return None
    if not data.get('results'):
        return None
    art = data['results'][0].get('artworkUrl100')
    if not art:
        return None
    # 把 100x100bb.jpg / 100x100bb.png 替换成 512x512bb.png
    base = art.rsplit('/', 1)[0]
    return f'{base}/{TARGET_SIZE}x{TARGET_SIZE}bb.png'


def png_dimensions(path: str) -> tuple[int, int] | None:
    try:
        out = subprocess.check_output(['file', path], text=True)
    except Exception:
        return None
    import re
    m = re.search(r'(\d+)\s*x\s*(\d+)', out)
    if not m:
        return None
    return int(m.group(1)), int(m.group(2))


def normalize_to_png(src: str, dst: str, square_pad: bool = False) -> bool:
    """把任意图片转成 PNG，必要时 resize 到 TARGET_SIZE。"""
    # sips 在 macOS 自带，可同时处理 jpg / png / svg(via rsvg) / ico
    try:
        subprocess.run(
            ['sips', '-s', 'format', 'png', '-Z', str(TARGET_SIZE), src, '--out', dst],
            check=True, capture_output=True,
        )
    except subprocess.CalledProcessError as e:
        print(f'    sips 转换失败: {e.stderr.decode(errors="ignore").strip()}')
        return False
    if square_pad:
        dim = png_dimensions(dst)
        if dim and dim[0] != dim[1]:
            try:
                subprocess.run(
                    ['sips', '-p', str(TARGET_SIZE), str(TARGET_SIZE),
                     '--padColor', 'FFFFFF', dst, '--out', dst],
                    check=True, capture_output=True,
                )
            except subprocess.CalledProcessError as e:
                print(f'    sips padding 失败: {e.stderr.decode(errors="ignore").strip()}')
    return True


def fetch_one(name: str, url: str) -> bool:
    out_path = os.path.join(OUTPUT_DIR, f'{name}.png')
    tmp_raw = f'/tmp/icon_raw_{name}'
    try:
        data = http_get(url, timeout=20)
    except Exception as e:
        print(f'  [err] {name}: 下载失败 {e}')
        return False
    if len(data) < 500:
        print(f'  [err] {name}: 数据太小 ({len(data)} bytes)')
        return False
    with open(tmp_raw, 'wb') as f:
        f.write(data)
    if not normalize_to_png(tmp_raw, out_path, square_pad=name in SQUARE_PAD_KEYS):
        return False
    dim = png_dimensions(out_path)
    print(f'  [ok]  {name}  ->  {dim[0]}x{dim[1]}  ({os.path.getsize(out_path)//1024}KB)')
    try:
        os.remove(tmp_raw)
    except OSError:
        pass
    return True


def needs_upgrade(name: str) -> bool:
    path = os.path.join(OUTPUT_DIR, f'{name}.png')
    if not os.path.exists(path):
        return True
    dim = png_dimensions(path)
    if dim is None:
        return True
    return min(dim) < MIN_OK_SIZE


def main():
    args = sys.argv[1:]
    force_all = '--all' in args
    args = [a for a in args if not a.startswith('--')]
    only = set(args)

    queries = {name: (term, country) for name, term, country in ITUNES_QUERIES}
    all_keys = set(queries.keys()) | set(OVERRIDES.keys())

    if only:
        keys = [k for k in all_keys if k in only]
        missing = only - set(keys)
        if missing:
            print(f'未配置的 key（将被忽略）: {sorted(missing)}')
    else:
        keys = sorted(all_keys)

    todo = []
    for k in keys:
        if force_all or needs_upgrade(k):
            todo.append(k)
        else:
            print(f'  [skip] {k}（已是高清）')

    print(f'\n准备升级 {len(todo)} 个图标 -> {TARGET_SIZE}x{TARGET_SIZE}\n')

    ok = fail = 0
    for i, k in enumerate(todo, 1):
        sys.stdout.write(f'[{i:3}/{len(todo)}] {k:14}\n')
        sys.stdout.flush()

        if k in OVERRIDES:
            url = OVERRIDES[k]
        else:
            term, country = queries[k]
            url = itunes_lookup(term, country)
            if not url:
                print(f'  [err] {k}: iTunes 查不到，跳过')
                fail += 1
                time.sleep(1.0)
                continue
            time.sleep(1.0)  # 限流：保持低 QPS 防 429

        if fetch_one(k, url):
            ok += 1
        else:
            fail += 1

    print(f'\n完成：成功 {ok}，失败 {fail}，共 {len(todo)}')


if __name__ == '__main__':
    main()
