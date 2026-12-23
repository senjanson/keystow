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

# 启动页底色：和锁屏、后台遮挡一致（privacy_shield.dart 的 lockGround），首帧接上时不闪
LAUNCH_BG_LIGHT = '#F2482B'
LAUNCH_BG_DARK = '#15131D'

# 钥匙的几何，和 lib/core/theme/keys/key_shape.dart 的
# KeyShape.build(KeyBow.ring, 'icon7', length: 138, chunky: true) 相同
BODY = ('<path d="M-6 40h12a7 7 0 0 1 7 7v84a7 7 0 0 1 -7 7h-12a7 7 0 0 1 -7 -7v-84a7 7 0 0 1 7 -7Z"/>'
        '<path d="M-18 50h36a4 4 0 0 1 4 4v5a4 4 0 0 1 -4 4h-36a4 4 0 0 1 -4 -4v-5a4 4 0 0 1 4 -4Z"/>'
        '<path d="M4 88h36a4 4 0 0 1 4 4v11a4 4 0 0 1 -4 4h-36a4 4 0 0 1 -4 -4v-11a4 4 0 0 1 4 -4Z"/>'
        '<path d="M4 114h26a4 4 0 0 1 4 4v10a4 4 0 0 1 -4 4h-26a4 4 0 0 1 -4 -4v-10a4 4 0 0 1 4 -4Z"/>'
        '<path d="M-46 0a46 46 0 1 0 92 0a46 46 0 1 0 -92 0Z"/>')
HOLE = 'M-24 0a24 24 0 1 0 48 0a24 24 0 1 0 -48 0Z'
# 钥匙在 200×200 图标画布上的位置
PLACE = 'translate(70 70) rotate(-45) scale(0.86)'

DEFS = ('<mask id="hole" maskUnits="userSpaceOnUse" x="-90" y="-90" width="200" height="340">'
        '<rect x="-90" y="-90" width="200" height="340" fill="#fff"/>'
        f'<path d="{HOLE}" fill="#000"/></mask>'
        # 不用 clipPath：rsvg 会把圆环和杆重叠的地方当成镂空
        '<mask id="body" maskUnits="userSpaceOnUse" x="-90" y="-90" width="200" height="340">'
        f'<g fill="#fff">{BODY}</g></mask>')

# 底色、钥匙亮面、钥匙暗面、投影浓度
LIGHT = ('#F2482B', '#2A1512', '#120605', .2)
DARK = ('#17141F', '#FF6A4C', '#D43A1E', .5)
# iOS 单色图标：只看明暗，颜色由系统染
TINTED = ('#1B1B1F', '#F1F1F4', '#B4B4BC', .5)


def ground(color):
    # 画得比画布大，换 viewBox 时四周不露白
    return f'<rect x="-500" y="-500" width="1200" height="1200" fill="{color}"/>'


def key(style):
    _, face, shade, shadow = style
    return (f'<g transform="{PLACE}">'
            f'<g transform="translate(1 14)" fill="#000" opacity="{shadow}" mask="url(#hole)">{BODY}</g>'
            f'<g mask="url(#hole)"><g fill="{face}">{BODY}</g>'
            f'<g mask="url(#body)"><path d="M0 -90H110V260H0Z" fill="{shade}"/>'
            '<path d="M-1.4 -90H0V260H-1.4Z" fill="#fff" opacity="0.45"/></g></g>'
            f'<path d="{HOLE}" fill="none" stroke="{shade}" stroke-width="1.6" opacity=".55"/></g>')


def svg(body, side=200):
    """画布以图标中心为中心，边长 side；side 越大钥匙越小。"""
    edge = 100 - side / 2
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{edge} {edge} {side} {side}">'
            f'<defs>{DEFS}</defs>{body}</svg>')


def render(svg_text, out, size):
    path = os.path.join(ROOT, out)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with tempfile.NamedTemporaryFile('w', suffix='.svg', delete=False) as f:
        f.write(svg_text)
    try:
        subprocess.run(['rsvg-convert', '-w', str(size), '-h', str(size), f.name, '-o', path], check=True)
    finally:
        os.unlink(f.name)


def main():
    out = 'tool/logo/out'

    # ── 图标源图（flutter_launcher_icons.yaml 引用）──
    # 整张铺满，圆角由系统裁
    render(svg(ground(LIGHT[0]) + key(LIGHT)), 'assets/icon/app_icon.png', 1024)
    render(svg(ground(DARK[0]) + key(DARK)), f'{out}/app_icon_ios_dark.png', 1024)
    render(svg(ground(TINTED[0]) + key(TINTED)), f'{out}/app_icon_ios_tinted.png', 1024)

    # Android 自适应图标：背景层、前景层、单色层（Android 13 主题图标）。
    # 桌面只露出中间 72/108；前景会再被缩进 16%，两者相抵后钥匙和 iOS 一样大
    adaptive = 200 * 108 / 72 * .68
    render(svg(ground(LIGHT[0])), f'{out}/app_icon_bg.png', 1024)
    render(svg(key(LIGHT), adaptive), 'assets/icon/app_icon_fg.png', 1024)
    mono = f'<g transform="{PLACE}"><g fill="#fff" mask="url(#hole)">{BODY}</g></g>'
    render(svg(mono, adaptive), f'{out}/app_icon_mono.png', 1024)

    # macOS：图标自带圆角和留白，不由系统裁。1024 画布里图标占 824
    mac = ('<defs><clipPath id="mac"><rect width="200" height="200" rx="45"/></clipPath>'
           '<filter id="soft" x="-20%" y="-20%" width="140%" height="140%">'
           '<feGaussianBlur stdDeviation="3.4"/></filter></defs>'
           '<rect y="3" width="200" height="200" rx="45" fill="#000" opacity="0.3" filter="url(#soft)"/>'
           f'<g clip-path="url(#mac)">{ground(LIGHT[0])}{key(LIGHT)}</g>')
    render(svg(mac, 200 * 1024 / 824), f'{out}/app_icon_macos.png', 1024)

    # ── 启动页：底色上只放钥匙，浅色 / 深色各一套 ──
    # 后台遮挡把 200 的画布画成 132，这里 144 的图取同样的比例，两处钥匙一样大
    unit = 200 / 132
    ios = 'ios/Runner/Assets.xcassets/LaunchImage.imageset'
    res = 'android/app/src/main/res'
    for mode, style in (('light', LIGHT), ('dark', DARK)):
        suffix = '' if mode == 'light' else 'Dark'
        # iOS：144pt
        for scale in (1, 2, 3):
            name = f'LaunchImage{suffix}' + ('' if scale == 1 else f'@{scale}x') + '.png'
            render(svg(key(style), 144 * unit), f'{ios}/{name}', 144 * scale)
        # Android 11 及以下：144dp 的位图，叠在 launch_background 上
        night = '' if mode == 'light' else '-night'
        for dpi, px in (('mdpi', 144), ('hdpi', 216), ('xhdpi', 288), ('xxhdpi', 432), ('xxxhdpi', 576)):
            render(svg(key(style), 144 * unit), f'{res}/drawable{night}-{dpi}/launch_image.png', px)
        # Android 12 起：288dp 画布，内容要在中间 2/3 的圆内。只出一档密度，系统自己缩放
        render(svg(key(style), 288 * unit), f'{res}/drawable{night}-xxhdpi/launch_splash_icon.png', 864)

    print('图片已生成。下一步：fvm dart run flutter_launcher_icons')


if __name__ == '__main__':
    main()
