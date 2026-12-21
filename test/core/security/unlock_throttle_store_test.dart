import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import 'package:password_vault/core/security/unlock_throttle_store.dart';

/// 删除旧值时平台报错，模拟搬到一半（文件已写好、旧值还没删）被打断。
class _FailingRemoveStore extends InMemorySharedPreferencesStore {
  _FailingRemoveStore(super.data) : super.withData();

  bool failRemove = true;

  @override
  Future<bool> remove(String key) {
    if (failRemove) throw PlatformException(code: 'remove_failed');
    return super.remove(key);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const pathChannel = MethodChannel('plugins.flutter.io/path_provider');

  late Directory dir;

  File throttleFile() => File(p.join(dir.path, 'vault.db.throttle'));
  File tmpFile() => File(p.join(dir.path, 'vault.db.throttle.tmp'));

  Future<Map<String, dynamic>> savedJson() async =>
      jsonDecode(await throttleFile().readAsString()) as Map<String, dynamic>;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('pv_throttle_test');
    messenger.setMockMethodCallHandler(pathChannel, (_) async => dir.path);
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    messenger.setMockMethodCallHandler(pathChannel, null);
    await dir.delete(recursive: true);
  });

  group('全新安装', () {
    test('没有文件也没有旧值：没输错过，读取不会建文件', () async {
      expect(await readUnlockThrottle(), UnlockThrottleState.none);
      expect(await throttleFile().exists(), isFalse);
    });

    test('写入后能读回，不留临时文件，也不写 SharedPreferences', () async {
      const state = UnlockThrottleState(failures: 6, blockedUntilMs: 1234567);
      await writeUnlockThrottle(state);

      expect(await readUnlockThrottle(), state);
      expect(await savedJson(), {'failures': 6, 'blockedUntil': 1234567});
      expect(await tmpFile().exists(), isFalse);
      expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
    });

    test('不用等时不写 blockedUntil', () async {
      await writeUnlockThrottle(const UnlockThrottleState(failures: 2));

      expect(await savedJson(), {'failures': 2});
      expect(
        await readUnlockThrottle(),
        const UnlockThrottleState(failures: 2),
      );
    });

    test('清零后文件删除，再清一次也不报错', () async {
      await writeUnlockThrottle(const UnlockThrottleState(failures: 3));

      await clearUnlockThrottle();
      await clearUnlockThrottle();

      expect(await throttleFile().exists(), isFalse);
      expect(await readUnlockThrottle(), UnlockThrottleState.none);
    });
  });

  group('旧数据搬迁', () {
    test('SharedPreferences 里的次数和截止时间搬进文件，旧值删除', () async {
      SharedPreferences.setMockInitialValues({
        'vault_unlock_failures': 7,
        'vault_unlock_blocked_until': 99999,
        'unrelated': 'keep',
      });

      const expected = UnlockThrottleState(failures: 7, blockedUntilMs: 99999);
      expect(await readUnlockThrottle(), expected);

      expect(await savedJson(), {'failures': 7, 'blockedUntil': 99999});
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys(), {'unrelated'});
      // 再读一次结果不变
      expect(await readUnlockThrottle(), expected);
    });

    test('只有次数、没有截止时间（输错不到 5 次）也搬', () async {
      SharedPreferences.setMockInitialValues({'vault_unlock_failures': 3});

      expect(
        await readUnlockThrottle(),
        const UnlockThrottleState(failures: 3),
      );
      expect(await savedJson(), {'failures': 3});
      expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
    });

    test('搬迁前就解锁成功：清零时旧值一起删，不会之后又被搬回来', () async {
      SharedPreferences.setMockInitialValues({
        'vault_unlock_failures': 7,
        'vault_unlock_blocked_until': 99999,
      });

      await clearUnlockThrottle();

      expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
      expect(await readUnlockThrottle(), UnlockThrottleState.none);
      expect(await throttleFile().exists(), isFalse);
    });
  });

  group('搬到一半被打断', () {
    test('文件还没写（只留下写了一半的临时文件）：旧值还在，下次接着搬', () async {
      SharedPreferences.setMockInitialValues({
        'vault_unlock_failures': 6,
        'vault_unlock_blocked_until': 88888,
      });
      await tmpFile().writeAsString('{"failures":');

      const expected = UnlockThrottleState(failures: 6, blockedUntilMs: 88888);
      expect(await readUnlockThrottle(), expected);

      expect(await savedJson(), {'failures': 6, 'blockedUntil': 88888});
      expect(await tmpFile().exists(), isFalse);
      expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
    });

    test('文件写好了、旧值没删掉：结果照样返回，下次读以文件为准并把旧值删掉', () async {
      final store = _FailingRemoveStore({
        'flutter.vault_unlock_failures': 6,
        'flutter.vault_unlock_blocked_until': 88888,
      });
      SharedPreferencesStorePlatform.instance = store;
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.resetStatic();

      const migrated = UnlockThrottleState(failures: 6, blockedUntilMs: 88888);
      expect(await readUnlockThrottle(), migrated);
      expect(await savedJson(), {'failures': 6, 'blockedUntil': 88888});

      // 之后主 App 又输错一次，文件里的次数比旧值新。进程重启，旧值还留在平台存储里
      const newer = UnlockThrottleState(failures: 7, blockedUntilMs: 99999);
      await writeUnlockThrottle(newer);
      store.failRemove = false;
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.resetStatic();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('vault_unlock_failures'), 6);

      expect(await readUnlockThrottle(), newer);
      expect(prefs.getKeys(), isEmpty);
      expect(await savedJson(), {'failures': 7, 'blockedUntil': 99999});
    });

    test('文件写不进去：退回旧值，不当成没输错过，旧值也不删', () async {
      SharedPreferences.setMockInitialValues({
        'vault_unlock_failures': 6,
        'vault_unlock_blocked_until': 88888,
      });
      // 文件的位置被一个目录占着，rename 会失败
      await Directory(throttleFile().path).create();

      expect(
        await readUnlockThrottle(),
        const UnlockThrottleState(failures: 6, blockedUntilMs: 88888),
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('vault_unlock_failures'), 6);
      expect(prefs.getInt('vault_unlock_blocked_until'), 88888);
    });
  });

  group('文件内容异常', () {
    test('内容坏了不抛异常，当成没输错过，之后还能正常写入', () async {
      for (final raw in ['', 'not json', '[1,2]', '"text"']) {
        await throttleFile().writeAsString(raw);
        expect(
          await readUnlockThrottle(),
          UnlockThrottleState.none,
          reason: raw,
        );
      }

      await writeUnlockThrottle(const UnlockThrottleState(failures: 1));
      expect(
        await readUnlockThrottle(),
        const UnlockThrottleState(failures: 1),
      );
    });

    test('字段类型不对或是负数时按没有处理；带小数点的数字也认', () async {
      await throttleFile().writeAsString(
        jsonEncode({'failures': 'six', 'blockedUntil': null}),
      );
      expect(await readUnlockThrottle(), UnlockThrottleState.none);

      await throttleFile().writeAsString(jsonEncode({'failures': -3}));
      expect(await readUnlockThrottle(), UnlockThrottleState.none);

      // Swift 的 JSON 编码可能把数字写成浮点
      await throttleFile().writeAsString(
        '{"failures": 6.0, "blockedUntil": 1765432100000.0}',
      );
      expect(
        await readUnlockThrottle(),
        const UnlockThrottleState(
          failures: 6,
          blockedUntilMs: 1765432100000,
        ),
      );
    });

    test('密码库目录拿不到时不抛异常', () async {
      messenger.setMockMethodCallHandler(pathChannel, null);

      expect(await readUnlockThrottle(), UnlockThrottleState.none);
    });
  });
}
