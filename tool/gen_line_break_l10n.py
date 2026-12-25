#!/usr/bin/env python3
"""生成 lib/l10n/app_localizations_line_break.g.dart。

韩文、日文的换行处理（见 lib/l10n/line_break.dart）要包住 AppLocalizations 的每一条
文案。Dart 没有反射，只能逐条写转发，所以从 gen-l10n 的产物
lib/l10n/generated/app_localizations.dart 读出全部 getter 和方法签名生成。

什么时候要重跑：ARB 增删了键、改了占位符（参数个数或类型）之后，先
`fvm flutter gen-l10n` 再跑本脚本。忘了跑会编译失败（缺实现或签名不符），不会悄悄漏掉。
只改译文不用重跑。

用法（项目根目录）：
    python3 tool/gen_line_break_l10n.py
"""

import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "lib/l10n/generated/app_localizations.dart"
OUT = ROOT / "lib/l10n/app_localizations_line_break.g.dart"

# 不是给人在 App 里看的文案（会进分享邮件主题等），保持原文不插字符
RAW_KEYS = {
    "settingsExportSubject",
    "settingsExportJsonSubject",
    "settingsExportShareSubject",
}

GETTER = re.compile(r"^\s*String\s+get\s+(\w+)\s*;", re.M)
METHOD = re.compile(r"^\s*String\s+(\w+)\s*\(([^)]*)\)\s*;", re.M)


def main() -> int:
    text = SRC.read_text(encoding="utf-8")
    start = text.index("abstract class AppLocalizations")
    end = text.index("class _AppLocalizationsDelegate")
    body = text[start:end]

    out = [
        "// 由 tool/gen_line_break_l10n.py 生成，不要手改。",
        "// ARB 增删键或改占位符后：先 fvm flutter gen-l10n，再跑这个脚本。",
        "// ignore_for_file: type=lint",
        "",
        "import 'generated/app_localizations.dart';",
        "import 'line_break.dart';",
        "",
        "/// 包住某个语言的 [AppLocalizations]，给每条文案插入断行控制字符。",
        "class LineBreakAppLocalizations extends AppLocalizations {",
        "  LineBreakAppLocalizations(this.base, this._f) : super(base.localeName);",
        "",
        "  /// 未处理的原始文案",
        "  final AppLocalizations base;",
        "  final LineBreakFixer _f;",
        "",
        "  static String _a(int i) => String.fromCharCode(lineBreakArgBase + i);",
    ]

    getters = GETTER.findall(body)
    methods = METHOD.findall(body)
    if not getters:
        print("没找到 getter，gen-l10n 产物格式变了？", file=sys.stderr)
        return 1

    for name in getters:
        out.append("")
        out.append("  @override")
        if name in RAW_KEYS:
            out.append(f"  String get {name} => base.{name};")
        else:
            out.append(f"  String get {name} => _f(base.{name});")

    for name, params in methods:
        parts = [p.strip() for p in params.replace("\n", " ").split(",") if p.strip()]
        sig, call, str_args = [], [], []
        for p in parts:
            m = re.fullmatch(r"(\w+\??)\s+(\w+)", p)
            if not m:
                print(f"{name} 的参数看不懂：{p!r}", file=sys.stderr)
                return 1
            typ, var = m.groups()
            sig.append(f"{typ} {var}")
            if typ == "String" and name not in RAW_KEYS:
                call.append(f"_a({len(str_args)})")
                str_args.append(var)
            else:
                call.append(var)
        out.append("")
        out.append("  @override")
        head = f"  String {name}({', '.join(sig)})"
        inner = f"base.{name}({', '.join(call)})"
        if name in RAW_KEYS:
            out.append(f"{head} => {inner};")
        elif str_args:
            out.append(f"{head} =>")
            out.append(f"      _f.withArgs({inner}, [{', '.join(str_args)}]);")
        else:
            out.append(f"{head} => _f({inner});")

    out.append("}")
    OUT.write_text("\n".join(out) + "\n", encoding="utf-8")
    # 和 dart format 的结果保持一致，免得每次重跑都出格式差异
    cmd = ["fvm", "dart"] if shutil.which("fvm") else ["dart"]
    subprocess.run([*cmd, "format", str(OUT)], cwd=ROOT, check=True,
                   stdout=subprocess.DEVNULL)
    print(f"写入 {OUT.relative_to(ROOT)}：{len(getters)} 个 getter，{len(methods)} 个方法")
    return 0


if __name__ == "__main__":
    sys.exit(main())
