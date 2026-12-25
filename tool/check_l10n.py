#!/usr/bin/env python3
"""检查译文：ARB 的键、占位符、复数和 select，以及原生、商店文案的条数和长度。

用法（项目根目录）：
    python3 tool/check_l10n.py              # 检查全部语言
    python3 tool/check_l10n.py de ja zh-Hant
    python3 tool/check_l10n.py --native dev/active/i18n-14-languages/agent/out de

错误（ERROR）必须改；提醒（WARN）逐条看一眼，确实没问题可以不改。有 ERROR 时退出码为 1。
"""

import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
L10N = ROOT / "lib/l10n"
SOURCE = ROOT / "dev/active/i18n-14-languages/agent/source.json"

# 语言代码 → ARB 文件名里的写法
ARB_NAME = {"zh-Hant": "zh_Hant", "pt-BR": "pt"}
LANGS = ["zh-Hant", "ja", "ko", "de", "fr", "es", "it", "pt-BR", "tr", "ru", "vi", "ar"]

# 这些语言的 one 类别不只是 1（法、葡含 0；俄含 21、31…），one 分支必须写出数字
ONE_NEEDS_NUMBER = {"fr", "pt-BR", "ru"}
REQUIRED_PLURAL = {
    "ru": [{"one", "=1"}, {"few"}, {"many"}, {"other"}],
    "ar": [{"zero", "=0"}, {"one", "=1"}, {"two", "=2"}, {"few"}, {"many"}, {"other"}],
}
# 与英文相同也正常的值
SAME_OK = {"TOTP", "URL", "CVV", "PIN", "OK", "Face ID", "Touch ID", "iCloud", "Google Drive",
           "Keystow", "Email", "Gen", "Notion", "Figma", "GitHub", "0000 0000 0000 0000", "•••",
           "MM", "YYYY", "Visa / Mastercard…", "{setting}. {result}", "{current} / {total} items"}
CJK = {"zh-Hant", "ja", "ko"}
NAV_KEYS = {"navVault", "navGenerator", "navSettings"}


class IcuError(Exception):
    pass


def parse(s, i=0, top=True):
    """把 ICU 消息解析成节点列表：('t', 文本) / ('a', 名字) / (kind, 名字, {分支: 节点})"""
    nodes, buf = [], []
    while i < len(s):
        c = s[i]
        if c == "{":
            if buf:
                nodes.append(("t", "".join(buf)))
                buf = []
            j = s.find("}", i)
            k = s.find(",", i)
            if j < 0:
                raise IcuError(f"第 {i} 个字符的 {{ 没有闭合")
            if k < 0 or k > j:
                name = s[i + 1:j].strip()
                if not re.fullmatch(r"\w+", name):
                    raise IcuError(f"占位符名不对：{{{name}}}")
                nodes.append(("a", name))
                i = j + 1
                continue
            name = s[i + 1:k].strip()
            m = re.match(r"\s*(plural|select)\s*,", s[k + 1:])
            if not m:
                raise IcuError(f"{{{name}, …}} 不是 plural 或 select")
            kind = m.group(1)
            i = k + 1 + m.end()
            cases = {}
            while True:
                m = re.match(r"\s*([=\w]+)\s*\{", s[i:])
                if not m:
                    break
                key = m.group(1)
                if key in cases:
                    raise IcuError(f"{name} 的分支 {key} 重复")
                sub, i = parse(s, i + m.end(), top=False)
                cases[key] = sub
            m = re.match(r"\s*\}", s[i:])
            if not m:
                raise IcuError(f"{name} 的 {kind} 没有正确结束")
            i += m.end()
            nodes.append((kind, name, cases))
        elif c == "}":
            if top:
                raise IcuError(f"第 {i} 个字符多了一个 }}")
            if buf:
                nodes.append(("t", "".join(buf)))
            return nodes, i + 1
        else:
            buf.append(c)
            i += 1
    if not top:
        raise IcuError("分支没有闭合")
    if buf:
        nodes.append(("t", "".join(buf)))
    return nodes, i


def names(nodes):
    out = set()
    for n in nodes:
        if n[0] == "a":
            out.add(n[1])
        elif n[0] in ("plural", "select"):
            out.add(n[1])
            for sub in n[2].values():
                out |= names(sub)
    return out


def blocks(nodes):
    for n in nodes:
        if n[0] in ("plural", "select"):
            yield n
            for sub in n[2].values():
                yield from blocks(sub)


def load_arb(lang):
    name = "en" if lang == "en" else ARB_NAME.get(lang, lang)
    p = L10N / f"app_{name}.arb"
    return p, json.loads(p.read_text(encoding="utf-8"))


def check_arb(lang, errors, warns):
    _, en = load_arb("en")
    try:
        path, tr = load_arb(lang)
    except FileNotFoundError:
        errors.append(f"缺少 ARB 文件")
        return
    except json.JSONDecodeError as e:
        errors.append(f"ARB 不是合法 JSON：{e}")
        return
    want_locale = ARB_NAME.get(lang, lang)
    if tr.get("@@locale") != want_locale:
        errors.append(f"@@locale 应为 {want_locale}，现在是 {tr.get('@@locale')}")
    ek = [k for k in en if not k.startswith("@")]
    tk = [k for k in tr if not k.startswith("@")]
    for k in sorted(set(ek) - set(tk)):
        errors.append(f"{k}: 缺少")
    for k in sorted(set(tk) - set(ek)):
        errors.append(f"{k}: 英文里没有这个键")
    for k in ek:
        if k not in tr:
            continue
        ev, tv = en[k], tr[k]
        if not isinstance(tv, str) or not tv.strip():
            errors.append(f"{k}: 为空")
            continue
        try:
            en_nodes, _ = parse(ev)
            tr_nodes, _ = parse(tv)
        except IcuError as e:
            errors.append(f"{k}: ICU 语法错误：{e}")
            continue
        if names(en_nodes) != names(tr_nodes):
            errors.append(f"{k}: 占位符不一致，英文 {sorted(names(en_nodes))}，译文 {sorted(names(tr_nodes))}")
        eb = {b[1]: b for b in blocks(en_nodes)}
        for b in blocks(tr_nodes):
            kind, var, cases = b
            if var not in eb or eb[var][0] != kind:
                errors.append(f"{k}: {var} 在英文里不是 {kind}")
                continue
            if "other" not in cases:
                errors.append(f"{k}: {var} 缺少 other 分支")
            if kind == "select":
                if set(cases) != set(eb[var][2]):
                    errors.append(f"{k}: select 分支应为 {sorted(eb[var][2])}，现在是 {sorted(cases)}")
                continue
            for need in REQUIRED_PLURAL.get(lang, []):
                if not need & set(cases):
                    errors.append(f"{k}: {var} 缺少复数分支 {'/'.join(sorted(need))}")
            for key, sub in cases.items():
                if key in ("few", "many", "other") or (key in ("one", "=1") and lang in ONE_NEEDS_NUMBER):
                    if var not in names(sub):
                        errors.append(f"{k}: {var} 的 {key} 分支要写出 {{{var}}}（这个类别不只对应一个数）")
        if tv == ev and ev not in SAME_OK and len(ev) > 3:
            warns.append(f"{k}: 和英文一模一样：{ev}")
        if ev.count("\n") != tv.count("\n"):
            warns.append(f"{k}: 换行数和英文不同（英 {ev.count(chr(10))}，译 {tv.count(chr(10))}）")
        if lang not in CJK and (ev[:1] == " ") != (tv[:1] == " "):
            warns.append(f"{k}: 开头空格和英文不同")
        if k in NAV_KEYS and len(tv) > (6 if lang in CJK else 12):
            warns.append(f"{k}: 底部导航文字偏长（{len(tv)} 字符）：{tv}")
        if re.search(r" [,.!?]$|[ \t]{2,}", tv) and lang != "fr":
            warns.append(f"{k}: 多余空格：{tv!r}")
    return path


FORMAT_RE = re.compile(r"%(?:\d+\$)?[@sd]")
STORE_LIMITS = {"名称": 30, "副标题": 30, "宣传文本": 170, "描述": 4000, "更新说明": 4000}


def check_native(lang, out_dir, errors, warns):
    src = json.loads(SOURCE.read_text(encoding="utf-8"))
    p = Path(out_dir) / f"{lang}.json"
    try:
        tr = json.loads(p.read_text(encoding="utf-8"))
    except FileNotFoundError:
        errors.append(f"缺少 {p}")
        return
    except json.JSONDecodeError as e:
        errors.append(f"{p} 不是合法 JSON：{e}")
        return
    for section, items in src.items():
        got = tr.get(section)
        if not isinstance(got, dict):
            errors.append(f"{section}: 缺少这一节")
            continue
        for k in sorted(set(items) - set(got)):
            errors.append(f"{section}.{k}: 缺少")
        for k in sorted(set(got) - set(items)):
            errors.append(f"{section}.{k}: 原文里没有")
        for k, v in got.items():
            if k not in items:
                continue
            en = items[k]["en"]
            if isinstance(en, list):
                if not isinstance(v, list) or not v or len(v) > 2:
                    errors.append(f"{section}.{k}: 应为 1～2 行的数组")
                    continue
                longest = max(len(x) for x in v)
                if longest > (9 if lang in CJK else 20):
                    warns.append(f"{section}.{k}: 一行 {longest} 字符，截图上可能放不下：{v}")
                continue
            if not isinstance(v, str) or not v.strip():
                errors.append(f"{section}.{k}: 为空")
                continue
            if sorted(FORMAT_RE.findall(en)) != sorted(FORMAT_RE.findall(v)):
                errors.append(f"{section}.{k}: 格式占位符不一致（英 {FORMAT_RE.findall(en)}，译 {FORMAT_RE.findall(v)}）")
            if section.startswith("ios") and re.search(r'(?<!\\)"', v):
                errors.append(f"{section}.{k}: iOS 文案里的英文双引号要写成 \\\" 或换成当地引号")
            if section == "store":
                if k in STORE_LIMITS and len(v) > STORE_LIMITS[k]:
                    errors.append(f"store.{k}: {len(v)} 字符，超过 {STORE_LIMITS[k]}")
                if k == "关键词":
                    size = len(v.encode("utf-8"))
                    if size > 100:
                        errors.append(f"store.关键词: {size} 字节，超过 100")
                    if ", " in v:
                        warns.append("store.关键词: 逗号后不要空格，空格也占字节")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("langs", nargs="*")
    ap.add_argument("--native", metavar="目录", help="同时检查 <目录>/<语言>.json 里的原生和商店文案")
    a = ap.parse_args()
    langs = a.langs or LANGS
    bad = False
    for lang in langs:
        errors, warns = [], []
        check_arb(lang, errors, warns)
        if a.native:
            check_native(lang, a.native, errors, warns)
        status = "通过" if not errors else f"{len(errors)} 个错误"
        print(f"== {lang}: {status}，{len(warns)} 个提醒")
        for e in errors:
            print(f"  ERROR {e}")
        for w in warns:
            print(f"  WARN  {w}")
        bad |= bool(errors)
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
