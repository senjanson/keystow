#!/usr/bin/env python3
"""下载常用品牌彩色图标（PNG 128x128）via Google Favicon API"""

import subprocess
import os
import time
import sys

OUTPUT_DIR = os.path.join(os.path.dirname(__file__), '..', 'assets', 'icons', 'brands')

# (文件名, 域名)
BRANDS = [
    # ── 中国互联网 ─────────────────────────────────────────────────
    ('wechat',      'weixin.qq.com'),
    ('qq',          'qq.com'),
    ('alipay',      'alipay.com'),
    ('taobao',      'taobao.com'),
    ('tmall',       'tmall.com'),
    ('jd',          'jd.com'),
    ('baidu',       'baidu.com'),
    ('weibo',       'weibo.com'),
    ('bilibili',    'bilibili.com'),
    ('tiktok',      'tiktok.com'),
    ('douyin',      'douyin.com'),
    ('meituan',     'meituan.com'),
    ('didi',        'didiglobal.com'),
    ('netease',     'netease.com'),
    ('iqiyi',       'iqiyi.com'),
    ('youku',       'youku.com'),
    ('pinduoduo',   'pinduoduo.com'),
    ('xiaohongshu', 'xiaohongshu.com'),
    ('zhihu',       'zhihu.com'),
    ('dingding',    'dingtalk.com'),
    ('feishu',      'feishu.cn'),
    ('163mail',     '163.com'),
    ('qqmail',      'mail.qq.com'),
    ('jike',        'okjike.com'),

    # ── 中国金融 ───────────────────────────────────────────────────
    ('icbc',        'icbc.com.cn'),
    ('ccb',         'ccb.com'),
    ('abc',         'abchina.com'),
    ('boc',         'bank-of-china.com'),
    ('cmb',         'cmbchina.com'),
    ('spdb',        'spdb.com.cn'),
    ('citic',       'citicbank.com'),

    # ── 全球科技 ───────────────────────────────────────────────────
    ('google',      'google.com'),
    ('apple',       'apple.com'),
    ('microsoft',   'microsoft.com'),
    ('amazon',      'amazon.com'),
    ('meta',        'meta.com'),
    ('netflix',     'netflix.com'),
    ('spotify',     'spotify.com'),
    ('twitter',     'twitter.com'),
    ('instagram',   'instagram.com'),
    ('youtube',     'youtube.com'),
    ('linkedin',    'linkedin.com'),
    ('github',      'github.com'),
    ('gitlab',      'gitlab.com'),
    ('discord',     'discord.com'),
    ('slack',       'slack.com'),
    ('zoom',        'zoom.us'),
    ('dropbox',     'dropbox.com'),
    ('notion',      'notion.so'),
    ('figma',       'figma.com'),
    ('adobe',       'adobe.com'),
    ('canva',       'canva.com'),
    ('trello',      'trello.com'),
    ('atlassian',   'atlassian.com'),
    ('jira',        'atlassian.com'),

    # ── 全球金融 ───────────────────────────────────────────────────
    ('paypal',      'paypal.com'),
    ('visa',        'visa.com'),
    ('mastercard',  'mastercard.com'),
    ('stripe',      'stripe.com'),
    ('wise',        'wise.com'),
    ('revolut',     'revolut.com'),

    # ── 云服务 ─────────────────────────────────────────────────────
    ('aws',         'aws.amazon.com'),
    ('gcp',         'cloud.google.com'),
    ('azure',       'azure.microsoft.com'),
    ('cloudflare',  'cloudflare.com'),
    ('digitalocean','digitalocean.com'),
    ('vercel',      'vercel.com'),
    ('heroku',      'heroku.com'),
    ('firebase',    'firebase.google.com'),

    # ── 邮件 ───────────────────────────────────────────────────────
    ('gmail',       'gmail.com'),
    ('outlook',     'outlook.com'),
    ('protonmail',  'proton.me'),
    ('icloud',      'icloud.com'),
    ('yahoo',       'yahoo.com'),

    # ── 游戏 ───────────────────────────────────────────────────────
    ('steam',       'store.steampowered.com'),
    ('epic',        'epicgames.com'),
    ('blizzard',    'blizzard.com'),
    ('riot',        'riotgames.com'),
    ('nintendo',    'nintendo.com'),
    ('playstation', 'playstation.com'),
    ('xbox',        'xbox.com'),

    # ── 电商 & 出行 ────────────────────────────────────────────────
    ('ebay',        'ebay.com'),
    ('shopify',     'shopify.com'),
    ('airbnb',      'airbnb.com'),
    ('uber',        'uber.com'),
    ('lyft',        'lyft.com'),

    # ── 通讯 ───────────────────────────────────────────────────────
    ('whatsapp',    'whatsapp.com'),
    ('telegram',    'telegram.org'),
    ('signal',      'signal.org'),
    ('line',        'line.me'),
    ('skype',       'skype.com'),
    ('facetime',    'apple.com'),

    # ── 工具 ───────────────────────────────────────────────────────
    ('1password',   '1password.com'),
    ('bitwarden',   'bitwarden.com'),
    ('lastpass',    'lastpass.com'),
    ('dashlane',    'dashlane.com'),
    ('nordvpn',     'nordvpn.com'),
    ('surfshark',   'surfshark.com'),
    ('wordpress',   'wordpress.com'),
    ('twitter_x',   'x.com'),
]

def download(name: str, domain: str) -> bool:
    url = f'https://t3.gstatic.com/faviconV2?client=SOCIAL&type=FAVICON&fallback_opts=TYPE,SIZE,URL&url=https://{domain}&size=128'
    path = os.path.join(OUTPUT_DIR, f'{name}.png')

    if os.path.exists(path) and os.path.getsize(path) > 200:
        print(f'  [skip] {name}')
        return True

    try:
        result = subprocess.run(
            ['curl', '-sL', '--max-time', '10', '-o', path, url],
            capture_output=True, timeout=15,
        )
        if result.returncode != 0 or not os.path.exists(path) or os.path.getsize(path) < 200:
            if os.path.exists(path):
                os.remove(path)
            print(f'  [err] {name} ({domain})')
            return False
        print(f'  [ok] {name}')
        return True
    except Exception as e:
        print(f'  [err] {name} ({domain}) -> {e}')
        return False

def main():
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    ok = fail = 0
    total = len(BRANDS)
    for i, (name, domain) in enumerate(BRANDS, 1):
        sys.stdout.write(f'\r[{i:3}/{total}] ')
        sys.stdout.flush()
        if download(name, domain):
            ok += 1
        else:
            fail += 1
        time.sleep(0.15)   # 避免请求过快

    print(f'\n完成：成功 {ok}，失败 {fail}，共 {total}')

if __name__ == '__main__':
    main()
