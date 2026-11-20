"""生成 lib/features/settings/data/gb18030_table.dart。

码表来自 Python 自带的 gb18030 编解码器（GB18030-2000 的映射），再按 GB18030-2005
改掉唯一的差别：A8BC 对应 U+1E3F，四字节的 8135F437 对应 U+E7C7（2000 版里两者对调）。

用法：python3 tool/gen_gb18030_table.py > lib/features/settings/data/gb18030_table.dart
"""

TRAILS = list(range(0x40, 0x7F)) + list(range(0x80, 0xFF))


def two_byte(lead, trail):
    if (lead, trail) == (0xA8, 0xBC):
        return 0x1E3F
    return ord(bytes([lead, trail]).decode("gb18030"))


def four_byte(linear):
    b4 = linear % 10
    b3 = linear // 10 % 126
    b2 = linear // 1260 % 10
    b1 = linear // 12600
    raw = bytes([0x81 + b1, 0x30 + b2, 0x81 + b3, 0x30 + b4])
    if raw == b"\x81\x35\xf4\x37":
        return 0xE7C7
    try:
        s = raw.decode("gb18030")
    except UnicodeDecodeError:
        return None
    return ord(s)


def literal(cp):
    ch = chr(cp)
    # 汉字原样写，便于核对；其余（符号、私用区、控制字符、引号、反斜杠）一律转义
    if 0x4E00 <= cp <= 0x9FFF or 0x3400 <= cp <= 0x4DBF:
        return ch
    return "\\u%04X" % cp


def main():
    out = []
    out.append("// 由 tool/gen_gb18030_table.py 生成，不要手改。")
    out.append("// ignore_for_file: lines_longer_than_80_chars")
    out.append("")
    out.append("/// 双字节区：首字节 0x81–0xFE，每个首字节 190 个尾字节（0x40–0x7E、0x80–0xFE），")
    out.append("/// 按顺序排列，第 (首字节 - 0x81) * 190 + 尾字节序号 个字符就是对应的 Unicode。")
    out.append("const gb18030TwoByteTable =")
    for lead in range(0x81, 0xFF):
        line = "".join(literal(two_byte(lead, t)) for t in TRAILS)
        assert len([1 for t in TRAILS]) == 190
        out.append("    '%s'" % line)
    out[-1] += ";"
    out.append("")

    # 四字节 BMP 区：按线性序号连续、码位也连续的段合并
    ranges = []
    prev = None
    for linear in range(0, 39420):
        cp = four_byte(linear)
        assert cp is not None, linear
        if prev is not None and cp == prev[1] + (linear - prev[0]):
            continue
        ranges.append((linear, cp))
        prev = (linear, cp)
    out.append("/// 四字节区里 BMP 部分（线性序号 0–39419）的分段：每段是（起始线性序号, 起始码位），")
    out.append("/// 段内序号和码位一起加一。")
    out.append("const gb18030FourByteRanges = <int>[")
    for i in range(0, len(ranges), 6):
        out.append("  " + " ".join("0x%04X, 0x%04X," % r for r in ranges[i:i + 6]))
    out.append("];")
    print("\n".join(out))


if __name__ == "__main__":
    main()
