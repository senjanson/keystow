#!/usr/bin/env python3
"""生成应用图标和启动页用到的全部图片。

依赖 rsvg-convert（brew install librsvg）。在项目根目录运行：

    python3 tool/logo/gen_logo.py
    fvm dart run flutter_launcher_icons

第一步写出图标源图和 iOS / Android 的启动页图片，第二步按
flutter_launcher_icons.yaml 把图标源图切成各平台需要的尺寸。
"""
import os
import subprocess
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

# 启动页底色：和默认皮肤（极光玻璃）的浅色 / 深色背景一致，首帧接上时不闪
LAUNCH_BG_LIGHT = '#F3F4FA'
LAUNCH_BG_DARK = '#0B1020'

SHIELD = ('M512,170 C600,236 704,262 786,268 L786,520 C786,696 660,804 512,858 '
          'C364,804 238,696 238,520 L238,268 C320,262 424,236 512,170 Z')
# 盾牌外接框的中心和高度，裁切画布时用
SHIELD_CX, SHIELD_CY, SHIELD_H = 512, 514, 688


def keyhole_path(cx=512, cy=468, r=78, w1=36, w2=66, yb=668):
    top = cy + r * 0.55
    return (f'M{cx - r},{cy} A{r},{r} 0 1 1 {cx + r},{cy} A{r},{r} 0 1 1 {cx - r},{cy} Z '
            f'M{cx - w1},{top} L{cx + w1},{top} L{cx + w2},{yb - 22} Q{cx + w2 + 4},{yb} {cx + w2 - 22},{yb} '
            f'L{cx - w2 + 22},{yb} Q{cx - w2 - 4},{yb} {cx - w2},{yb - 22} Z')


def background():
    defs = '''
<linearGradient id="bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#1B2350"/><stop offset="1" stop-color="#0A0E1F"/></linearGradient>
<radialGradient id="glow" cx="0.5" cy="0.25" r="0.7"><stop offset="0" stop-color="#6366F1" stop-opacity="0.55"/><stop offset="1" stop-color="#6366F1" stop-opacity="0"/></radialGradient>'''
    body = '<rect width="1024" height="1024" fill="url(#bg)"/><rect width="1024" height="1024" fill="url(#glow)"/>'
    return defs, body


def shield(stops, keyhole_fill, facet_opacity=0.16):
    """盾牌 + 钥匙孔。stops 是从上到下的渐变色。"""
    grad = ''.join(f'<stop offset="{o}" stop-color="{c}"/>' for o, c in stops)
    defs = f'''
<linearGradient id="shield" x1="0" y1="0" x2="0" y2="1">{grad}</linearGradient>
<clipPath id="half"><rect x="0" y="0" width="512" height="1024"/></clipPath>'''
    body = f'''
<path d="{SHIELD}" fill="url(#shield)"/>
<path d="{SHIELD}" fill="#FFFFFF" opacity="{facet_opacity}" clip-path="url(#half)"/>
<path d="{keyhole_path()}" fill="{keyhole_fill}"/>'''
    return defs, body


# 图标和深色启动页用的盾牌：上浅下深，在深底上亮
SHIELD_ON_DARK = [(0, '#C7D2FE'), (0.45, '#818CF8'), (1, '#4F46E5')]
# 浅色启动页用的盾牌：整体压深一档，在浅底上边缘才清楚
SHIELD_ON_LIGHT = [(0, '#8189FF'), (0.5, '#5B55EA'), (1, '#4338CA')]


def svg(defs, body, view_box='0 0 1024 1024'):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{view_box}">'
            f'<defs>{defs}</defs>{body}</svg>')


def render(svg_text, out, size):
    path = os.path.join(ROOT, out)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with tempfile.NamedTemporaryFile('w', suffix='.svg', delete=False) as f:
        f.write(svg_text)
    try:
        subprocess.run(['rsvg-convert', '-w', str(size), '-h', str(size), f.name, '-o', path], check=True)
    finally:
        os.unlink(f.name)


def centered_box(side):
    """以盾牌中心为中心、边长 side 的正方形 viewBox。"""
    return f'{SHIELD_CX - side / 2} {SHIELD_CY - side / 2} {side} {side}'


def scaled(body, k):
    """绕盾牌中心放大 k 倍。"""
    return (f'<g transform="translate({SHIELD_CX},{SHIELD_CY}) scale({k}) '
            f'translate({-SHIELD_CX},{-SHIELD_CY})">{body}</g>')


def main():
    bg_defs, bg_body = background()
    sd_defs, sd_body = shield(SHIELD_ON_DARK, '#0F1433')

    # ── 图标源图（flutter_launcher_icons.yaml 引用）──
    # iOS / Android 旧版图标：整张铺满，圆角由系统裁
    render(svg(bg_defs + sd_defs, bg_body + sd_body), 'assets/icon/app_icon.png', 1024)
    # Android 自适应图标：背景层、前景层、单色层（Android 13 主题图标）。
    # 前景会再被缩进 16%，放大 1.2 倍后盾牌仍在安全区内
    render(svg(bg_defs, bg_body), 'tool/logo/out/app_icon_bg.png', 1024)
    render(svg(sd_defs, scaled(sd_body, 1.2)), 'assets/icon/app_icon_fg.png', 1024)
    mono_defs = (f'<mask id="cut"><path d="{SHIELD}" fill="#FFFFFF"/>'
                 f'<path d="{keyhole_path()}" fill="#000000"/></mask>')
    mono = '<rect width="1024" height="1024" fill="#FFFFFF" mask="url(#cut)"/>'
    render(svg(mono_defs, scaled(mono, 1.2)), 'tool/logo/out/app_icon_mono.png', 1024)
    # macOS：图标自带圆角和留白，不由系统裁
    mac_defs = ('<clipPath id="mac"><rect x="100" y="100" width="824" height="824" rx="185"/></clipPath>'
                '<filter id="macsh" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="14"/></filter>')
    mac_body = ('<rect x="100" y="112" width="824" height="824" rx="185" fill="#000000" opacity="0.30" filter="url(#macsh)"/>'
                f'<g clip-path="url(#mac)"><g transform="translate(100,100) scale({824 / 1024})">{bg_body}{sd_body}</g></g>')
    render(svg(bg_defs + sd_defs + mac_defs, mac_body), 'tool/logo/out/app_icon_macos.png', 1024)

    # ── 启动页：底色上只放盾牌，浅色 / 深色各一套 ──
    variants = {
        'light': shield(SHIELD_ON_LIGHT, LAUNCH_BG_LIGHT, facet_opacity=0.14),
        'dark': shield(SHIELD_ON_DARK, LAUNCH_BG_DARK),
    }
    # 盾牌占画布高度的 92%
    tight = centered_box(SHIELD_H / 0.92)
    # Android 12 起的系统启动画面：图标要落在画布中间 2/3 的圆内
    padded = centered_box(1150)

    ios = 'ios/Runner/Assets.xcassets/LaunchImage.imageset'
    res = 'android/app/src/main/res'
    for mode, (defs, body) in variants.items():
        # iOS：144pt
        suffix = '' if mode == 'light' else 'Dark'
        for scale in (1, 2, 3):
            name = f'LaunchImage{suffix}' + ('' if scale == 1 else f'@{scale}x') + '.png'
            render(svg(defs, body, tight), f'{ios}/{name}', 144 * scale)
        # Android 11 及以下：144dp 的位图，叠在 launch_background 上
        night = '' if mode == 'light' else '-night'
        for dpi, px in (('mdpi', 144), ('hdpi', 216), ('xhdpi', 288), ('xxhdpi', 432), ('xxxhdpi', 576)):
            render(svg(defs, body, tight), f'{res}/drawable{night}-{dpi}/launch_image.png', px)
        # Android 12 起：288dp 画布，只出一档密度，系统自己缩放
        render(svg(defs, body, padded), f'{res}/drawable{night}-xxhdpi/launch_splash_icon.png', 864)

    print('图片已生成。下一步：fvm dart run flutter_launcher_icons')


if __name__ == '__main__':
    main()
