import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/theme/keys/key_palette.dart';
import 'package:password_vault/core/theme/keys/key_shape.dart';
import 'package:password_vault/features/vault/data/brand_icons.dart';

/// iOS 自动填充扩展用 Swift 重新实现了钥匙的形状和配色（KeyShape.swift、KeyPalette.swift），
/// 同一个条目在两边必须是同一把。这里保证数据和 Dart 的实现一致，扩展的测试读同一个文件。
///
/// 这里失败说明钥匙的算法变了，用户的钥匙会跟着变，要同时改扩展。确认要改时重新生成：
/// `UPDATE_AUTOFILL_VECTORS=1 fvm flutter test test/core/theme/keys/key_vectors_test.dart`
const _path = 'test/fixtures/autofill/key_vectors.json';

/// 编号本来都是 uuid；中文、emoji 等用来卡住 UTF-16 长度和码点两种口径。
const _ids = [
  '3f2b8c1e-7a44-4d0e-9b6a-0c5d1e2f3a4b',
  '00000000-0000-0000-0000-000000000000',
  'ffffffff-ffff-ffff-ffff-ffffffffffff',
  'a1b2c3d4-e5f6-4789-8abc-def012345678',
  '9d3c5a70-12ef-4b8a-b1c4-77e0a9f6d254',
  'c56a4180-65aa-42ec-a945-5fd21dec0538',
  'e4eaaaf2-d142-11e1-b3e4-080027620cdd',
  '6ba7b810-9dad-11d1-80b4-00c04fd430c8',
  'F47AC10B-58CC-4372-A567-0E02B2C3D479',
  '1b9d6bcd-bbfd-4b2d-9b5d-ab8dfbbd4bed',
  '',
  'a',
  '1',
  'item-1',
  'item-2',
  'item-3',
  'item-7',
  'item-12',
  'item-25',
  'item-99',
  'item-16',
  'item-6',
  '钥匙',
  '招商银行-001',
  '中文 id 带空格',
  '日本語のキー',
  'مفتاح',
  '🔑',
  'key-🔑-🗝️',
  '👨‍👩‍👧‍👦',
  '𠮷野家',
  'e\u0301 和 \u00e9',
  'line\nbreak\ttab',
  'a-very-long-identifier-that-goes-on-and-on-and-on-0123456789',
];

const _paletteNames = [
  'violet', 'coral', 'forest', 'yellow', 'blue', 'pink', //
  'mint', 'peach', 'aqua', 'navy', 'sand', 'slate',
];

/// 量边缘位置的几行：三道齿、两道可有可无的横档、往左伸的小齿。
const _rows = [52.5, 65.0, 133.0, 150.5, 166.0, 182.5];

void main() {
  test('自动填充扩展的钥匙数据和当前实现一致', () async {
    final file = File(_path);
    if (Platform.environment['UPDATE_AUTOFILL_VECTORS'] == '1') {
      await file.writeAsString(
        '${const JsonEncoder.withIndent('  ').convert(_generate())}\n',
      );
    }
    final saved = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    // 过一遍 JSON，数字类型才和读出来的一样
    final now = jsonDecode(jsonEncode(_generate())) as Map<String, dynamic>;

    expect(saved['palettes'], now['palettes']);
    expect(saved['brands'], now['brands']);
    final savedKeys = saved['keys'] as List;
    final nowKeys = now['keys'] as List;
    expect(savedKeys.length, nowKeys.length);
    for (final (i, key) in savedKeys.indexed) {
      expect(key, nowKeys[i], reason: '编号 ${jsonEncode(_ids[i])}');
    }
  });

  test('数据覆盖全部柄和全部颜色', () {
    final all = [for (final id in _ids) KeyShape.bowForId(id)];
    expect(all.toSet(), KeyBow.values.toSet());
    expect(_ids.map(KeyPalette.forId).toSet(), KeyPalette.values.toSet());
  });
}

Map<String, Object> _generate() => {
      'palettes': [
        for (final p in KeyPalette.values)
          {
            'name': _name(p),
            'ground': _hex(p.ground),
            'key': _hex(p.key),
            'keyShade': _hex(p.keyShade),
            'ink': _hex(p.ink),
            'isDark': p.isDark,
          },
      ],
      'brands': {
        for (final icon in kBrandIcons)
          icon.key:
              _name(KeyPalette.of(itemId: _ids.first, brandKey: icon.key)),
      },
      'keys': [for (final id in _ids) _key(id)],
    };

Map<String, Object> _key(String id) {
  final shape = KeyShape.build(KeyShape.bowForId(id), id);
  return {
    'id': id,
    'bow': shape.bow.name,
    'palette': _name(KeyPalette.forId(id)),
    // 32 位随机数的原始值，三个种子各取几个
    'random': {
      for (final seed in ['bow$id', id, 'color$id']) seed: _randoms(seed),
    },
    'right': [for (final y in _rows) _edge(shape.body, y, 1)],
    'left': [for (final y in _rows) _edge(shape.body, y, -1)],
    'grid': _grid(shape.body),
  };
}

String _name(KeyPalette p) => _paletteNames[KeyPalette.values.indexOf(p)];

String _hex(Color c) =>
    (c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase();

List<int> _randoms(String seed) {
  final r = KeyRandom(seed);
  return [for (var i = 0; i < 6; i++) (r.next() * 4294967296).round()];
}

/// 从中线往左或往右走，走到哪里出了钥匙。二分，精确到 0.01。
double _edge(Path body, double y, int direction) {
  var inside = 0.0, outside = 60.0;
  while (outside - inside > .001) {
    final middle = (inside + outside) / 2;
    if (body.contains(Offset(middle * direction, y))) {
      inside = middle;
    } else {
      outside = middle;
    }
  }
  return double.parse((inside * direction).toStringAsFixed(2));
}

/// 每隔 8 看一个点在不在钥匙上：`#` 在，`.` 不在，`?` 太靠近边缘，两边的曲线近似
/// 误差可能不同，不比。
List<String> _grid(Path body) => [
      for (var y = -56.0; y <= 200; y += 8)
        [
          for (var x = -52.0; x <= 52; x += 8)
            _cell(body, Offset(x + .3, y + .3)),
        ].join(),
    ];

String _cell(Path body, Offset p) {
  final hit = body.contains(p);
  for (final d in const [
    Offset(.4, 0),
    Offset(-.4, 0),
    Offset(0, .4),
    Offset(0, -.4)
  ]) {
    if (body.contains(p + d) != hit) return '?';
  }
  return hit ? '#' : '.';
}
