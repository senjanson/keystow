import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/security/biometric_key_storage.dart';

const _defaultGroup = 'TEAMID.com.asen.password';
const _appGroup = 'group.com.asen.password';

/// 模拟 iOS 钥匙串：访问组是主键的一部分；不指定访问组时读和删匹配所有访问组，
/// 写入默认访问组。
class _FakeKeychain {
  final items = <(String, String), String>{};
  bool failAppGroupWrites = false;
}

class _FakeStorage implements FlutterSecureStorage {
  _FakeStorage(this.keychain, this.group);

  final _FakeKeychain keychain;
  final String? group;

  Iterable<(String, String)> _matches(String key) => keychain.items.keys
      .where((k) => k.$2 == key && (group == null || k.$1 == group));

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    final match = _matches(key).firstOrNull;
    return match == null ? null : keychain.items[match];
  }

  @override
  Future<void> write({
    required String key,
    required String? value,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (group == _appGroup && keychain.failAppGroupWrites) {
      throw PlatformException(code: '-34018');
    }
    final existing = _matches(key).toList();
    if (existing.isNotEmpty) {
      for (final k in existing) {
        keychain.items[k] = value!;
      }
    } else {
      keychain.items[(group ?? _defaultGroup, key)] = value!;
    }
  }

  @override
  Future<void> delete({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    for (final k in _matches(key).toList()) {
      keychain.items.remove(k);
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakeKeychain keychain;

  setUp(() => keychain = _FakeKeychain());

  BiometricKeyStorage storage({bool inAppGroup = true}) => BiometricKeyStorage(
        keys: const ['k.field', 'k.db'],
        legacy: _FakeStorage(keychain, null),
        grouped: _FakeStorage(keychain, _appGroup),
        useAppGroup: () async => inAppGroup,
      );

  test('默认访问组里的旧密钥第一次访问时搬到 App Group', () async {
    keychain.items[(_defaultGroup, 'k.field')] = 'field';
    keychain.items[(_defaultGroup, 'k.db')] = 'db';

    final s = storage();
    expect(await s.read('k.field'), 'field');

    expect(keychain.items, {
      (_appGroup, 'k.field'): 'field',
      (_appGroup, 'k.db'): 'db',
    });
  });

  test('新写入的密钥进 App Group，删除时清掉所有副本', () async {
    final s = storage();
    await s.write('k.field', 'v');
    expect(keychain.items, {(_appGroup, 'k.field'): 'v'});

    // 假设残留了一份旧副本
    keychain.items[(_defaultGroup, 'k.field')] = 'stale';
    await s.delete('k.field');
    expect(keychain.items, isEmpty);
  });

  test('App Group 写不进去时写回默认访问组，继续可用', () async {
    keychain.items[(_defaultGroup, 'k.field')] = 'field';
    keychain.failAppGroupWrites = true;

    final s = storage();
    expect(await s.read('k.field'), 'field');
    await s.write('k.db', 'db');

    expect(keychain.items, {
      (_defaultGroup, 'k.field'): 'field',
      (_defaultGroup, 'k.db'): 'db',
    });
  });

  test('数据不在 App Group 时不动钥匙串', () async {
    keychain.items[(_defaultGroup, 'k.field')] = 'field';

    final s = storage(inAppGroup: false);
    expect(await s.read('k.field'), 'field');
    await s.write('k.db', 'db');

    expect(keychain.items, {
      (_defaultGroup, 'k.field'): 'field',
      (_defaultGroup, 'k.db'): 'db',
    });
  });

  test('转移后只剩 App Group 里的密钥，照常读到', () async {
    keychain.items[(_appGroup, 'k.field')] = 'field';
    expect(await storage().read('k.field'), 'field');
  });

  test('判断数据位置出错时退回默认访问组，不抛异常', () async {
    keychain.items[(_defaultGroup, 'k.field')] = 'field';
    var calls = 0;
    final s = BiometricKeyStorage(
      keys: const ['k.field'],
      legacy: _FakeStorage(keychain, null),
      grouped: _FakeStorage(keychain, _appGroup),
      useAppGroup: () async {
        calls++;
        if (calls == 1) throw StateError('container unavailable');
        return true;
      },
    );

    expect(await s.read('k.field'), 'field');
    expect(keychain.items, {(_defaultGroup, 'k.field'): 'field'});
    // 不缓存失败结果，下次再试
    expect(await s.read('k.field'), 'field');
    expect(keychain.items, {(_appGroup, 'k.field'): 'field'});
  });
}
