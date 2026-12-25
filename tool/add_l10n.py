#!/usr/bin/env python3
"""往 14 种语言的 ARB 里加文案，然后重新生成代码。几个人同时加也不会互相覆盖。

用法：python3 tool/add_l10n.py 文案.json

    {
      "syncTitle": {"zh": "设备与同步", "en": "Devices & sync"},
      "syncCount": {"zh": "{n} 个条目", "en": "{n, plural, =1{1 item} other{{n} items}}",
                    "placeholders": {"n": {"type": "int"}}}
    }

其他语言先填英文，键名记进 dev/active/desktop-lan-sync/l10n_pending.txt，上线前统一翻译。
已有的键会更新中文和英文。值为 null 表示删掉这个键。
"""
import fcntl, json, os, re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ARB = ROOT / "lib/l10n"
PENDING = ROOT / "dev/active/desktop-lan-sync/l10n_pending.txt"


def entry(key, value):
    return f"  {json.dumps(key)}: {json.dumps(value, ensure_ascii=False)}"


def drop(text, key):
    k = re.escape(json.dumps(key))
    text = re.sub(rf"^  {k}: \"(?:[^\"\\]|\\.)*\",?\n", "", text, flags=re.M)
    meta = re.search(rf"^  {re.escape(json.dumps('@' + key))}: ", text, flags=re.M)
    if meta:
        _, end = json.JSONDecoder().raw_decode(text, meta.end())
        while end < len(text) and text[end] in ",\n":
            end += 1
            if text[end - 1] == "\n":
                break
        text = text[: meta.start()] + text[end:]
    return text


def main():
    items = json.loads(Path(sys.argv[1]).read_text())
    with open(ROOT / ".dart_tool/add_l10n.lock", "w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        for arb in sorted(ARB.glob("app_*.arb")):
            lang = arb.stem[4:]
            text = arb.read_text()
            lines = []
            for key, v in items.items():
                text = drop(text, key)
                if v is None:
                    continue
                lines.append(entry(key, v.get(lang) or v["en"]))
                if lang == "en" and "placeholders" in v:
                    lines.append(entry("@" + key, {"placeholders": v["placeholders"]}))
            body = text.rstrip()
            assert body.endswith("}"), arb
            body = body[:-1].rstrip().rstrip(",")
            if lines:
                body += ",\n\n" + ",\n".join(lines)
            text = body + "\n}\n"
            json.loads(text)
            tmp = arb.with_suffix(".tmp")
            tmp.write_text(text)
            os.replace(tmp, arb)
        old = set(PENDING.read_text().split()) if PENDING.exists() else set()
        old = (old | {k for k, v in items.items() if v}) - {k for k, v in items.items() if not v}
        PENDING.write_text("\n".join(sorted(old)) + "\n")
        subprocess.run(["fvm", "flutter", "gen-l10n"], cwd=ROOT, check=True, stdout=subprocess.DEVNULL)
        subprocess.run([sys.executable, "tool/gen_line_break_l10n.py"], cwd=ROOT, check=True)


main()
