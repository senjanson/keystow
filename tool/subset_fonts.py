#!/usr/bin/env python3
"""生成 App 内置字体（assets/fonts/）。

用法：
    python3 tool/subset_fonts.py <源字体目录>

源字体目录放 Google Fonts 仓库（github.com/google/fonts 的 ofl/）里的原文件，
文件名见下面配置的 source 和 license。OFL 文本改名为 <字体名>-OFL.txt。

任何 ARB 改了文案都要重跑；test/core/l10n/title_font_coverage_test.dart 会提示缺字。
标题字体加语言：在 TITLE_FONTS 加一行，再在 pubspec.yaml 注册、在 app_text.dart 的
titleFamilyFor 里对应上。
依赖：fontTools（pip install fonttools）。
"""

import argparse
import json
import shutil
import sys
from dataclasses import dataclass
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

ROOT = Path(__file__).resolve().parent.parent
L10N = ROOT / "lib/l10n"
OUT = ROOT / "assets/fonts"

WEIGHT_NAMES = {
    500: "Medium", 600: "SemiBold", 700: "Bold", 800: "ExtraBold", 900: "Black",
}


@dataclass(frozen=True)
class TitleFont:
    """只含某个 ARB 用到的字的粗标题字体。

    ranges 里的码位不管 ARB 用没用到都保留（阿拉伯字母要连写，整块保留更稳）；
    features 是要保留的 OpenType 特性。
    """

    arb: str
    family: str
    source: str
    license: str
    weight: int = 900
    ranges: tuple = ()
    features: tuple = ("kern", "ccmp", "mark", "mkmk")


@dataclass(frozen=True)
class LatinFont:
    """按字重拆成静态文件的拉丁字体。ranges 为 None 时保留源字体全部字符。"""

    family: str
    source: str
    license: str
    weights: tuple
    ranges: tuple = None
    drop_features: tuple = ()
    axes: tuple = ()  # 除字重外要固定的可变轴，例如 (("CRSV", 0),)


# 阿拉伯文连写、合字、标音符号需要的特性
ARABIC_FEATURES = ("kern", "ccmp", "mark", "mkmk", "init", "medi", "fina", "isol",
                   "rlig", "liga", "calt", "curs")
ARABIC = ((0x600, 0x6FF), (0x750, 0x77F), (0xFB50, 0xFDFF), (0xFE70, 0xFEFF))

TITLE_FONTS = [
    TitleFont("app_zh.arb", "KeystowTitleSC", "NotoSansSC[wght].ttf", "NotoSansSC-OFL.txt"),
    TitleFont("app_zh_Hant.arb", "KeystowTitleTC", "NotoSansTC[wght].ttf", "NotoSansTC-OFL.txt"),
    TitleFont("app_ja.arb", "KeystowTitleJP", "NotoSansJP[wght].ttf", "NotoSansJP-OFL.txt"),
    TitleFont("app_ko.arb", "KeystowTitleKR", "NotoSansKR[wght].ttf", "NotoSansKR-OFL.txt"),
    TitleFont("app_ar.arb", "KeystowTitleAR", "Rubik[wght].ttf", "Rubik-OFL.txt",
              ranges=ARABIC, features=ARABIC_FEATURES),
]

# 设置页语言列表里的各语言名字，每个标题字体都带上自己有的那部分字
LANGUAGE_NAMES = ("English 简体中文 繁體中文 日本語 한국어 Deutsch Français Español Italiano "
                  "Português (Brasil) Türkçe Русский Tiếng Việt العربية")

# 基本拉丁、扩展拉丁、组合符号、标点、货币、字母式符号、箭头、数学符号、连字形
LATIN = (
    (0x20, 0x24F), (0x250, 0x36F), (0x1E00, 0x1EFF), (0x2000, 0x206F),
    (0x2070, 0x209F), (0x20A0, 0x20CF), (0x2100, 0x214F), (0x2190, 0x21FF),
    (0x2200, 0x22FF), (0xFFFD, 0xFFFD),
)

CYRILLIC = ((0x400, 0x4FF), (0x2116, 0x2116))

LATIN_FONTS = [
    LatinFont("Figtree", "Figtree[wght].ttf", "Figtree-OFL.txt", (500, 600, 700, 800, 900)),
    # 俄语、越南语界面的正文和标题：拉丁（含越南文）+ 西里尔
    LatinFont("Geologica", "Geologica[CRSV,SHRP,slnt,wght].ttf", "Geologica-OFL.txt",
              (500, 600, 700, 800, 900), LATIN + CYRILLIC,
              axes=(("CRSV", 0), ("SHRP", 0), ("slnt", 0))),
    # 密码要逐字符看清，不能连字
    LatinFont("JetBrainsMono", "JetBrainsMono[wght].ttf", "JetBrainsMono-OFL.txt",
              (500, 700), LATIN, ("calt", "liga", "clig", "dlig")),
]


def arb_chars(path):
    """ARB 文案里的非 ASCII 字符。ASCII 不收：英文和数字由 Figtree 显示。"""
    data = json.loads(path.read_text(encoding="utf-8"))
    text = "".join(v for k, v in data.items() if not k.startswith("@"))
    return {ord(c) for c in text if ord(c) > 0x7F}


def subset_font(font, codepoints, features):
    options = subset.Options()
    options.layout_features = features
    options.name_IDs = ["*"]
    options.hinting = False
    options.notdef_outline = True
    options.recalc_timestamp = False
    # 只横排，竖排度量用不到
    options.drop_tables += ["vhea", "vmtx", "VORG"]
    subsetter = subset.Subsetter(options)
    subsetter.populate(unicodes=codepoints)
    subsetter.subset(font)


# 方向控制符和零宽字符。字体里没有时 iOS 会去系统里找，最后落到显示方框的兜底字体上，
# 阿语文案里的 U+200E（让“.pvbak”的点留在左边）就显示成了方框。补一个零宽的空字形
INVISIBLE = (0x061C, 0x200B, 0x200C, 0x200D, 0x200E, 0x200F, 0x202A, 0x202B, 0x202C,
             0x202D, 0x202E, 0x2060, 0x2066, 0x2067, 0x2068, 0x2069, 0xFEFF)


def add_invisible(font):
    """把 INVISIBLE 里字体还没有的码位都映射到一个零宽空字形。"""
    from fontTools.ttLib.tables._g_l_y_f import Glyph

    cmap = font.getBestCmap()
    missing = [c for c in INVISIBLE if c not in cmap]
    if not missing:
        return
    name = "keystow.invisible"
    order = font.getGlyphOrder()
    if name not in order:
        font["glyf"].glyphs[name] = Glyph()
        font["hmtx"].metrics[name] = (0, 0)
        font.setGlyphOrder(order + [name])
        font["glyf"].glyphOrder = font.getGlyphOrder()
    for table in font["cmap"].tables:
        if table.isUnicode():
            for c in missing:
                if table.format != 4 or c <= 0xFFFF:
                    table.cmap[c] = name


# Figtree Black 的空格宽度（占字号的比例）
SPACE_ADVANCE = 0.23


def add_space(font):
    """标题字体不含英文，也就没有空格；补一个，宽度和正文字体一样。

    没有空格字形时，HarfBuzz 不是把控制符藏起来，而是删掉并和后面的字并成一组，
    “U+200E.pvbak”的点就找不到字形，画成方框。"""
    from fontTools.ttLib.tables._g_l_y_f import Glyph

    if 0x20 in font.getBestCmap():
        return
    name = "keystow.space"
    font["glyf"].glyphs[name] = Glyph()
    font["hmtx"].metrics[name] = (
        round(SPACE_ADVANCE * font["head"].unitsPerEm), 0)
    font.setGlyphOrder(font.getGlyphOrder() + [name])
    font["glyf"].glyphOrder = font.getGlyphOrder()
    for table in font["cmap"].tables:
        if table.isUnicode():
            table.cmap[0x20] = name


def set_names(font, family, weight):
    style = WEIGHT_NAMES[weight]
    name = font["name"]
    keep = {}
    for name_id in (0, 5, 13, 14):  # 版权、版本、许可
        value = name.getDebugName(name_id)
        if value:
            keep[name_id] = value
    name.names = []
    keep.update({
        1: f"{family} {style}", 2: "Regular", 3: f"{family}-{style}",
        4: f"{family} {style}", 6: f"{family}-{style}", 16: family, 17: style,
    })
    for name_id, value in sorted(keep.items()):
        name.setName(value, name_id, 3, 1, 0x409)
    font["OS/2"].usWeightClass = weight
    font["OS/2"].fsSelection = (font["OS/2"].fsSelection & ~0x21) | 0x40
    font["head"].macStyle = 0


def build(source, family, weight, codepoints, drop_features, title, axes=()):
    # 不更新 head.modified，重跑得到相同的文件
    font = TTFont(source, recalcTimestamp=False)
    if codepoints is None:
        codepoints = set(font.getBestCmap())
    if title:
        features = list(title)
    else:
        tags = {
            r.FeatureTag
            for t in ("GSUB", "GPOS") if t in font
            for r in font[t].table.FeatureList.FeatureRecord
        }
        features = sorted(tags - set(drop_features))
    subset_font(font, codepoints, features)
    font = instancer.instantiateVariableFont(font, {"wght": weight, **dict(axes)})
    if "STAT" in font:
        del font["STAT"]
    add_invisible(font)
    add_space(font)
    set_names(font, family, weight)
    out = OUT / f"{family}-{WEIGHT_NAMES[weight]}.ttf"
    font.save(out)
    print(f"{out.relative_to(ROOT)}  {out.stat().st_size / 1024:.1f} KB  "
          f"{len(font.getBestCmap())} 字符")
    return out


def main():
    parser = argparse.ArgumentParser(description="生成 App 内置字体")
    parser.add_argument("src", type=Path, help="源字体目录")
    src = parser.parse_args().src

    needed = {f for c in (*TITLE_FONTS, *LATIN_FONTS) for f in (c.source, c.license)}
    missing = sorted(f for f in needed if not (src / f).is_file())
    if missing:
        sys.exit(f"{src} 缺少：{', '.join(missing)}")

    licenses = OUT / "licenses"
    licenses.mkdir(parents=True, exist_ok=True)
    outputs = []
    names = {ord(ch) for ch in LANGUAGE_NAMES if ord(ch) > 0x7F}
    for c in TITLE_FONTS:
        chars = arb_chars(L10N / c.arb)
        cmap = set(TTFont(src / c.source, lazy=True).getBestCmap())
        lacking = chars - cmap - set(INVISIBLE)
        if lacking:
            print(f"注意：{c.source} 没有这些字符，会用系统字体："
                  f"{' '.join(f'{chr(x)}(U+{x:04X})' for x in sorted(lacking))}")
        extra = {x for lo, hi in c.ranges for x in range(lo, hi + 1)}
        chars = (chars | ((names | extra) & cmap))
        outputs.append(build(src / c.source, c.family, c.weight, chars, (), c.features))
    for c in LATIN_FONTS:
        chars = None if c.ranges is None else {
            x for lo, hi in c.ranges for x in range(lo, hi + 1)}
        for weight in c.weights:
            outputs.append(build(src / c.source, c.family, weight, chars,
                                 c.drop_features, False, c.axes))
    for c in (*TITLE_FONTS, *LATIN_FONTS):
        shutil.copyfile(src / c.license, licenses / c.license)
    print(f"共 {sum(p.stat().st_size for p in outputs) / 1024:.1f} KB")


if __name__ == "__main__":
    main()
