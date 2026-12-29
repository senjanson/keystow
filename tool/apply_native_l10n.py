#!/usr/bin/env python3
"""把各语言的原生文案写进 iOS 和 Android 工程。

用法（项目根目录）：
    python3 tool/apply_native_l10n.py <译文目录>

<译文目录>/<语言>.json 分四节：ios_runner_infoplist、ios_ext_infoplist、ios_ext_localizable、
android，每节是 {"键": "译文"}。
做的事：写 ios/Runner、ios/AutofillExtension 的 <语言>.lproj，登记到 project.pbxproj 的
knownRegions 和本地化分组，更新两个 Info.plist 的 CFBundleLocalizations；写 Android 的
values-*/strings.xml 和 res/xml/locales_config.xml。可以重复运行，结果相同。
"""

import hashlib
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PBX = ROOT / "ios/Runner.xcodeproj/project.pbxproj"
RES = ROOT / "android/app/src/main/res"

# 语言 → iOS 的 .lproj 名、Android 的 values 目录
LANGS = {
    "zh-Hant": ("zh-Hant", ["values-b+zh+Hant", "values-zh-rTW", "values-zh-rHK", "values-zh-rMO"]),
    "ja": ("ja", ["values-ja"]),
    "ko": ("ko", ["values-ko"]),
    "de": ("de", ["values-de"]),
    "fr": ("fr", ["values-fr"]),
    "es": ("es", ["values-es"]),
    "it": ("it", ["values-it"]),
    "pt-BR": ("pt-BR", ["values-pt"]),
    "tr": ("tr", ["values-tr"]),
    "ru": ("ru", ["values-ru"]),
    "vi": ("vi", ["values-vi"]),
    "ar": ("ar", ["values-ar"]),
}
# 安卓 13 起系统设置里能单独选的 App 语言
ANDROID_LOCALES = ["en", "zh-Hans", "zh-Hant", "ja", "ko", "de", "fr", "es", "it", "pt-BR",
                   "tr", "ru", "vi", "ar"]

# project.pbxproj 里的本地化分组：分组 id → (目录, 文件名, 是否 includeInIndex)
GROUPS = {
    "94400959C6400BD48842AD64": ("Runner", "InfoPlist.strings", False),
    "5F6161685992B9834569B17F": ("AutofillExtension", "InfoPlist.strings", True),
    "88B15EF74363024A1999762B": ("AutofillExtension", "Localizable.strings", True),
}


def strings_file(header, pairs):
    lines = [f"/* {header} */"]
    for k, v in pairs:
        lines.append(f'"{k}" = "{v}";')
    return "\n".join(lines) + "\n"


def android_file(pairs):
    lines = ['<?xml version="1.0" encoding="utf-8"?>', "<resources>",
             '    <string name="app_name">Keystow</string>']
    for k, v in pairs:
        lines.append(f'    <string name="{k}">{v}</string>')
    lines.append("</resources>")
    return "\n".join(lines) + "\n"


def file_id(group, lproj):
    return hashlib.md5(f"keystow-l10n-{group}-{lproj}".encode()).hexdigest()[:24].upper()


def register(pbx, lproj):
    for group, (_, name, indexed) in GROUPS.items():
        fid = file_id(group, lproj)
        if fid in pbx:
            continue
        quoted = f'"{lproj}"' if "-" in lproj else lproj
        index = "includeInIndex = 1; " if indexed else ""
        ref = (f"\t\t{fid} /* {lproj} */ = {{isa = PBXFileReference; {index}"
               f"lastKnownFileType = text.plist.strings; name = {quoted}; "
               f'path = "{lproj}.lproj/{name}"; sourceTree = "<group>"; }};\n')
        pbx = pbx.replace("/* End PBXFileReference section */",
                          ref + "/* End PBXFileReference section */", 1)
        m = re.search(rf"\t\t{group} /\* {re.escape(name)} \*/ = {{\n\t\t\tisa = PBXVariantGroup;\n"
                      r"\t\t\tchildren = \(\n(.*?)\t\t\t\);", pbx, re.S)
        assert m, f"找不到分组 {group}"
        pbx = pbx[:m.end(1)] + f"\t\t\t\t{fid} /* {lproj} */,\n" + pbx[m.end(1):]
    m = re.search(r"knownRegions = \(\n(.*?)\t\t\t\);", pbx, re.S)
    quoted = f'"{lproj}"' if "-" in lproj else lproj
    if f"\t\t\t\t{quoted},\n" not in m.group(1):
        pbx = pbx[:m.end(1)] + f"\t\t\t\t{quoted},\n" + pbx[m.end(1):]
    return pbx


def set_plist_localizations(path, lprojs):
    s = path.read_text(encoding="utf-8")
    items = "".join(f"\t\t<string>{x}</string>\n" for x in lprojs)
    s, n = re.subn(r"(<key>CFBundleLocalizations</key>\n\t<array>\n).*?(\t</array>)",
                   lambda m: m.group(1) + items + m.group(2), s, count=1, flags=re.S)
    assert n == 1, path
    path.write_text(s, encoding="utf-8")


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    src = Path(sys.argv[1])
    pbx = PBX.read_text(encoding="utf-8")
    done = []
    for lang, (lproj, android_dirs) in LANGS.items():
        p = src / f"{lang}.json"
        if not p.exists():
            print(f"跳过 {lang}：没有 {p}")
            continue
        t = json.loads(p.read_text(encoding="utf-8"))
        runner = [("CFBundleDisplayName", "Keystow"), *t["ios_runner_infoplist"].items()]
        out = {
            ROOT / f"ios/Runner/{lproj}.lproj/InfoPlist.strings":
                strings_file(f"{lang}：主 App 的名称和权限说明", runner),
            ROOT / f"ios/AutofillExtension/{lproj}.lproj/InfoPlist.strings":
                strings_file(f"{lang}：自动填充扩展的权限说明", t["ios_ext_infoplist"].items()),
            ROOT / f"ios/AutofillExtension/{lproj}.lproj/Localizable.strings":
                strings_file(f"{lang}：自动填充扩展的文案。键名和英文默认值在 AutofillStrings.swift。",
                             t["ios_ext_localizable"].items()),
        }
        for d in android_dirs:
            out[RES / d / "strings.xml"] = android_file(t["android"].items())
        for path, text in out.items():
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text, encoding="utf-8")
        pbx = register(pbx, lproj)
        done.append(lproj)
    PBX.write_text(pbx, encoding="utf-8")
    lprojs = ["en", "zh-Hans", *[LANGS[l][0] for l in LANGS
                                 if (ROOT / f"ios/Runner/{LANGS[l][0]}.lproj").exists()]]
    for plist in ("ios/Runner/Info.plist", "ios/AutofillExtension/Info.plist"):
        set_plist_localizations(ROOT / plist, lprojs)
    xml = RES / "xml/locales_config.xml"
    xml.parent.mkdir(parents=True, exist_ok=True)
    xml.write_text('<?xml version="1.0" encoding="utf-8"?>\n'
                   '<locale-config xmlns:android="http://schemas.android.com/apk/res/android">\n'
                   + "".join(f'    <locale android:name="{x}" />\n' for x in ANDROID_LOCALES)
                   + "</locale-config>\n", encoding="utf-8")
    print(f"已写入：{', '.join(done) or '无'}")


if __name__ == "__main__":
    main()
