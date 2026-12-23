#!/usr/bin/env python3
"""把下载好的品牌图标接进 App：去掉商店图自带的玻璃亮边、缩到 288px，按主色配钥匙颜色，写进图标列表和两份配色表。

用法：python3 tool/add_brand_icons.py <meta.json> <原图目录> [--dry]
meta.json：{key: {"cat": 分类, "label": 显示名}}；原图目录里是 <key>.png。
已经在列表里的 key 会跳过。之后要更新测试向量：
  UPDATE_AUTOFILL_VECTORS=1 flutter test test/core/theme/keys/key_vectors_test.dart
"""
import colorsys, json, re, sys
from collections import defaultdict
from pathlib import Path

import numpy as np
from PIL import Image

from brand_icon_deglass import deglass

ROOT = Path(__file__).resolve().parent.parent
ICONS = ROOT / 'assets/icons/brands'
LIST = ROOT / 'lib/features/vault/data/brand_icons.dart'
DART = ROOT / 'lib/core/theme/keys/key_palette.dart'
SWIFT = ROOT / 'ios/AutofillExtension/KeyPalette.swift'
SIZE = 288
CATS = {
    'tech': 'globalTech', 'telecom': 'globalTech', 'social': 'globalSocial',
    'finance': 'globalFinance', 'shopping': 'globalShopping', 'media': 'globalMedia',
    'travel': 'travel', 'food': 'food', 'cloud': 'cloud', 'email': 'email',
    'gaming': 'gaming', 'security': 'security',
}
# 主色色相（度）→ 颜色；黑白灰的标志按 NEUTRAL 轮流分
HUES = [(12, 'coral'), (38, 'peach'), (66, 'yellow'), (165, 'mint'), (192, 'aqua'),
        (226, 'blue'), (262, 'navy'), (292, 'violet'), (342, 'pink'), (361, 'coral')]
NEUTRAL = ['sand', 'slate', 'violet', 'yellow', 'forest', 'peach']


def save_icon(img, out):
    """去亮边，裁掉最外圈的杂线，缩到 SIZE；渐变图存全彩，256 色会出现色带"""
    img, _ = deglass(img)
    t = max(1, round(img.width * 4 / 1024))
    img = img.crop((t, t, img.width - t, img.height - t)).resize((SIZE, SIZE), Image.LANCZOS)
    small = img.quantize(256, method=Image.Quantize.MEDIANCUT, dither=0)
    diff = np.abs(np.asarray(small.convert('RGB')).astype(int) - np.asarray(img).astype(int))
    (small if diff.max() <= 6 else img).save(out, optimize=True)


def main_hue(img):
    """面积加权的主色相；彩色像素不到 6% 就算黑白标志"""
    bins, total = defaultdict(float), 0
    for r, g, b in img.convert('RGB').resize((48, 48)).getdata():
        h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
        total += 1
        if s > .35 and v > .25:
            bins[int(h * 36)] += 1
    if sum(bins.values()) < total * .06:
        return None
    best = max(bins, key=lambda k: bins[k] + bins.get((k + 1) % 36, 0) * .5
               + bins.get((k - 1) % 36, 0) * .5)
    return best * 10 + 5


def add_to_map(path, entry, new):
    s = path.read_text()
    s_ = re.compile(entry, re.M)
    rows = {m[1]: m[0] for m in s_.finditer(s)}
    first, last = [m for m in s_.finditer(s)][0].start(), [m for m in s_.finditer(s)][-1].end()
    rows.update(new)
    path.write_text(s[:first] + '\n'.join(rows[k] for k in sorted(rows)) + s[last:])


def main():
    meta = json.loads(Path(sys.argv[1]).read_text())
    raw = Path(sys.argv[2])
    listing = LIST.read_text()
    have = set(re.findall(r"key: '([^']+)'", listing))
    colors, lines, neutral, size = {}, defaultdict(list), 0, 0
    for key, m in meta.items():
        if key in have:
            print('已有，跳过', key)
            continue
        img = Image.open(raw / f'{key}.png').convert('RGB')
        hue = main_hue(img)
        if hue is None:
            colors[key] = NEUTRAL[neutral % len(NEUTRAL)]
            neutral += 1
        else:
            colors[key] = next(c for top, c in HUES if hue < top)
        label = m['label'].replace("'", r"\'")
        lines[CATS[m['cat']]].append(
            f"  BrandIconInfo(key: '{key}', label: '{label}', category: BrandCategory.{CATS[m['cat']]}),\n")
        if '--dry' not in sys.argv:
            out = ICONS / f'{key}.png'
            save_icon(img, out)
            size += out.stat().st_size
    if '--dry' in sys.argv:
        print(json.dumps(colors))
        return
    for cat, rows in lines.items():
        found = list(re.finditer(rf"^  BrandIconInfo\(.*BrandCategory\.{cat}\),\n", listing, re.M))
        if found:
            at = found[-1].end()
            listing = listing[:at] + ''.join(rows) + listing[at:]
        else:
            at = listing.rindex('];')
            listing = listing[:at] + f'\n  // ── {cat} ──\n' + ''.join(rows) + listing[at:]
    LIST.write_text(listing)
    add_to_map(DART, r"^  '([^']+)': KeyPalette\.\w+,$", {k: f"  '{k}': KeyPalette.{c}," for k, c in colors.items()})
    add_to_map(SWIFT, r'^    "([^"]+)": \.\w+,$', {k: f'    "{k}": .{c},' for k, c in colors.items()})
    print(f'加了 {len(colors)} 个，共 {size / 1024:.0f} KB')


if __name__ == '__main__':
    main()
