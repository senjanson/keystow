import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/crypto/field_encryptor.dart';

void main() {
  Uint8List key() => Uint8List.fromList(List<int>.generate(32, (i) => i + 1));

  test('加密后能用同一个 key 解回原文', () async {
    final encrypted = await FieldEncryptor.encrypt('{"p":"密码"}', key());
    expect(await FieldEncryptor.decrypt(encrypted, key()), '{"p":"密码"}');
  });

  test('key 已被清零时拒绝加密', () async {
    await expectLater(
      FieldEncryptor.encrypt('secret', Uint8List(32)),
      throwsStateError,
    );
  });

  test('加密途中 key 被清零，密文仍用原来的 key', () async {
    final shared = key();
    final pending = FieldEncryptor.encrypt('secret', shared);
    shared.fillRange(0, shared.length, 0);

    expect(await FieldEncryptor.decrypt(await pending, key()), 'secret');
  });

  test('加密不改动调用方的 key', () async {
    final shared = key();
    await FieldEncryptor.encrypt('secret', shared);
    expect(shared, key());
  });
}
