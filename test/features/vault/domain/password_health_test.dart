import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/crypto/password_generator.dart';
import 'package:password_vault/features/vault/domain/password_health.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

VaultItemModel _item(String id) => VaultItemModel(
      id: id,
      type: VaultItemType.login,
      title: id,
      isFavorite: false,
      createdAt: 1,
      updatedAt: 1,
      useCount: 0,
    );

void main() {
  const fair = 'kmzrvqtxB7';
  const strong = 'correct-Horse-battery-9-staple!';

  test('测试用的密码强度符合预期', () {
    expect(PasswordGenerator.evaluate('123'), PasswordStrength.weak);
    expect(PasswordGenerator.evaluate(fair), PasswordStrength.fair);
  });

  test('只有“弱”算弱密码，“一般”不算', () {
    final health = analyzePasswords([
      (_item('a'), '123'),
      (_item('b'), fair),
      (_item('c'), strong),
    ]);
    expect(health.weak.map((i) => i.id), ['a']);
    expect(health.reusedGroups, isEmpty);
  });

  test('人数多的重复组排在前面，组内保持传入顺序', () {
    final health = analyzePasswords([
      (_item('a'), fair),
      (_item('b'), strong),
      (_item('c'), strong),
      (_item('d'), fair),
      (_item('e'), strong),
    ]);
    expect(
      health.reusedGroups.map((g) => g.map((i) => i.id).toList()).toList(),
      [
        ['b', 'c', 'e'],
        ['a', 'd'],
      ],
    );
  });

  test('重复密码按密码分组，组和组内保持传入顺序', () {
    final health = analyzePasswords([
      (_item('a'), strong),
      (_item('b'), fair),
      (_item('c'), strong),
      (_item('d'), 'unique-Pass-word-42'),
      (_item('e'), fair),
      (_item('f'), strong),
    ]);
    expect(
      health.reusedGroups.map((g) => g.map((i) => i.id).toList()).toList(),
      [
        ['a', 'c', 'f'],
        ['b', 'e'],
      ],
    );
    expect(health.reused.map((i) => i.id), ['a', 'c', 'f', 'b', 'e']);
  });

  test('空密码不参与检查', () {
    final health = analyzePasswords([
      (_item('a'), null),
      (_item('b'), ''),
      (_item('c'), ''),
    ]);
    expect(health.weak, isEmpty);
    expect(health.reusedGroups, isEmpty);
  });
}
