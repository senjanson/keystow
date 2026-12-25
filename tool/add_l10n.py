#!/usr/bin/env python3
"""往 14 种语言的 ARB 里加文案，然后重新生成代码。几个人同时加也不会互相覆盖。

用法：python3 tool/add_l10n.py 文案.json

    {
      "syncTitle": {"zh": "设备与同步", "en": "Devices & sync"},
      "syncCount": {"zh": "{n} 个条目", "en": "{n, plural, =1{1 item} other{{n} items}}",
                    "placeholders": {"n": {"type": "int"}}}
    }

其他语言先填英文，键名记进 dev/active/desktop-lan-sync/l10n_pending.txt，上线前统一翻译。
已有的键会更新中文和英文；英文没变时保留已有译文。值为 null 表示删掉这个键。

写译文：python3 tool/add_l10n.py --lang de 译文.json，内容是 {"键": "译文"}。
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


def translate(lang, items):
    arb = ARB / f"app_{lang}.arb"
    text = arb.read_text()
    have = json.loads(text)
    for key, value in items.items():
        if key not in have:
            sys.exit(f"没有这个键：{key}")
        k = re.escape(json.dumps(key))
        line = entry(key, value)
        text, n = re.subn(rf"^  {k}: \"(?:[^\"\\]|\\.)*\"", lambda _: line, text, flags=re.M)
        assert n == 1, key
    json.loads(text)
    tmp = arb.with_suffix(".tmp")
    tmp.write_text(text)
    os.replace(tmp, arb)


def generate():
    subprocess.run(["fvm", "flutter", "gen-l10n"], cwd=ROOT, check=True, stdout=subprocess.DEVNULL)
    subprocess.run([sys.executable, "tool/gen_line_break_l10n.py"], cwd=ROOT, check=True)


def main():
    if sys.argv[1] == "--lang":
        with open(ROOT / ".dart_tool/add_l10n.lock", "w") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            translate(sys.argv[2], json.loads(Path(sys.argv[3]).read_text()))
            generate()
        return
    items = json.loads(Path(sys.argv[1]).read_text())
    with open(ROOT / ".dart_tool/add_l10n.lock", "w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        en = json.loads((ARB / "app_en.arb").read_text())
        same = {k for k, v in items.items() if v and en.get(k) == v["en"]}
        for arb in sorted(ARB.glob("app_*.arb")):
            lang = arb.stem[4:]
            text = arb.read_text()
            before = json.loads(text)
            lines = []
            for key, v in items.items():
                text = drop(text, key)
                if v is None:
                    continue
                kept = before.get(key) if key in same else None
                lines.append(entry(key, v.get(lang) or kept or v["en"]))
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
        old = (old | {k for k, v in items.items() if v and k not in same}) - {k for k, v in items.items() if not v}
        PENDING.write_text("\n".join(sorted(old)) + "\n")
        generate()


main()
