import 'dart:io';

import 'package:dbus/dbus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/features/sync/domain/sync_models.dart';
import 'package:password_vault/features/sync/service/linux_secret_store.dart';
import 'package:password_vault/features/sync/service/sync_profile.dart';

import 'machines.dart';

const _name = 'org.freedesktop.secrets';
final _collection = DBusObjectPath('/org/freedesktop/secrets/collection/login');
final _promptPath = DBusObjectPath('/org/freedesktop/secrets/prompt/1');

/// 一条真的 D-Bus，上面跑一个假的钥匙环服务
class FakeKeyring {
  FakeKeyring(this._address);
  final DBusAddress _address;
  DBusClient? _bus;

  bool exists = true;
  bool locked = false;

  /// 弹了几次密码框
  int prompts = 0;
  bool dismissed = false;

  /// 用户怎么回应；null 是没人理
  bool? answer = true;

  DBusClient connect() =>
      DBusClient(_address, authClient: DBusAuthClient(uid: '1000'));

  Future<void> start() async {
    final bus = _bus = connect();
    for (final path in [
      DBusObjectPath('/org/freedesktop/secrets'),
      _collection,
      _promptPath,
    ]) {
      await bus.registerObject(_Handler(path, this));
    }
    await bus.requestName(_name);
  }

  Future<void> stop() async => _bus?.close();

  Future<void> respond(bool ok) async {
    if (ok) {
      exists = true;
      locked = false;
    }
    await _bus!.emitSignal(
      path: _promptPath,
      interface: 'org.freedesktop.Secret.Prompt',
      name: 'Completed',
      values: [DBusBoolean(!ok), DBusVariant(const DBusString(''))],
    );
  }

  Future<DBusMethodResponse> _handle(DBusMethodCall call) async {
    switch (call.name) {
      case 'ReadAlias':
        return DBusMethodSuccessResponse(
          [exists ? _collection : DBusObjectPath.root],
        );
      case 'Unlock':
        return DBusMethodSuccessResponse(
          [DBusArray.objectPath([]), _promptPath],
        );
      case 'CreateCollection':
        return DBusMethodSuccessResponse([DBusObjectPath.root, _promptPath]);
      case 'Prompt':
        prompts++;
        final a = answer;
        // 有的实现在“弹出来了”的回复之前就发结果
        if (a != null) await respond(a);
        return DBusMethodSuccessResponse();
      case 'Dismiss':
        dismissed = true;
        return DBusMethodSuccessResponse();
    }
    return DBusMethodErrorResponse.unknownMethod();
  }
}

class _Handler extends DBusObject {
  _Handler(super.path, this._keyring);
  final FakeKeyring _keyring;

  @override
  Future<DBusMethodResponse> handleMethodCall(DBusMethodCall call) =>
      _keyring._handle(call);

  @override
  Future<DBusMethodResponse> getProperty(String interface, String name) async =>
      DBusMethodSuccessResponse([DBusVariant(DBusBoolean(_keyring.locked))]);
}

/// 真的插件在钥匙环锁着、没有时一碰就弹窗并卡住界面，这里直接算错
class _Plugin extends MemorySecrets {
  _Plugin(this._keyring);
  final FakeKeyring _keyring;
  int calls = 0;

  void _touch() {
    calls++;
    if (_keyring.locked || !_keyring.exists) fail('插件会弹窗并卡住界面');
  }

  @override
  Future<String?> read(String key) {
    _touch();
    return super.read(key);
  }

  @override
  Future<void> write(String key, String value) {
    _touch();
    return super.write(key, value);
  }

  @override
  Future<void> delete(String key) {
    _touch();
    return super.delete(key);
  }
}

void main() {
  late Directory dir;
  late DBusServer server;
  late FakeKeyring keyring;
  late _Plugin plugin;
  late LinuxSecretStore store;

  LinuxSecretStore open({Duration timeout = const Duration(seconds: 20)}) =>
      LinuxSecretStore(
        plugin,
        connect: keyring.connect,
        promptTimeout: timeout,
      );

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    dir = await Directory('/tmp').createTemp('keyring');
    server = DBusServer();
    final address =
        await server.listenAddress(DBusAddress.unix(path: '${dir.path}/bus'));
    keyring = FakeKeyring(address);
    await keyring.start();
    plugin = _Plugin(keyring);
    store = open();
  });

  tearDown(() async {
    await keyring.stop();
    await server.close();
    await dir.delete(recursive: true);
  });

  final locked = throwsA(isA<SecretStoreLocked>());

  test('没配对过：不碰钥匙环，也不问', () async {
    keyring.locked = true;
    expect(await store.read('a'), isNull);
    await store.delete('a');
    await store.unlock(setup: false);
    expect(keyring.prompts, 0);
    expect(plugin.calls, 0);
  });

  test('锁着时读写直接报错，不弹窗', () async {
    await store.setInUse(true);
    keyring.locked = true;
    await expectLater(store.read('a'), locked);
    await expectLater(store.write('a', '1'), locked);
    await expectLater(store.delete('a'), locked);
    expect(keyring.prompts, 0);
  });

  test('开着时照常读写', () async {
    await store.setInUse(true);
    await store.write('a', '1');
    expect(await store.read('a'), '1');
    await store.delete('a');
    expect(await store.read('a'), isNull);
  });

  test('配对过：解锁密码库后问一次，取消了这次运行不再问', () async {
    await store.setInUse(true);
    keyring
      ..locked = true
      ..answer = false;
    await expectLater(store.unlock(setup: false), locked);
    await store.unlock(setup: false);
    expect(keyring.prompts, 1);

    // 用户自己去配对时再问
    keyring.answer = true;
    await store.unlock(setup: true);
    expect(keyring.prompts, 2);
    await store.write('a', '1');
  });

  test('没人理会密码框：到时间收掉，不一直等', () async {
    keyring
      ..locked = true
      ..answer = null;
    store = open(timeout: const Duration(milliseconds: 100));
    await expectLater(store.unlock(setup: true), locked);
    expect(keyring.dismissed, isTrue);
  });

  test('从没用过钥匙环的系统：配对时才请用户新建', () async {
    keyring.exists = false;
    await store.setInUse(true);
    expect(await store.read('a'), isNull);
    await store.unlock(setup: false);
    expect(keyring.prompts, 0);
    await store.unlock(setup: true);
    expect(keyring.prompts, 1);
    await store.write('a', '1');
    expect(await store.read('a'), '1');
  });

  test('没有钥匙环服务、没有会话总线', () async {
    await store.setInUse(true);
    await keyring.stop();
    final unavailable = throwsA(isA<SecretStoreUnavailable>());
    await expectLater(store.read('a'), unavailable);
    await expectLater(store.unlock(setup: true), unavailable);
    store = LinuxSecretStore(
      plugin,
      connect: () => DBusClient(DBusAddress.unix(path: '/nonexistent')),
    );
    await expectLater(store.unlock(setup: true), unavailable);
  });

  // ── 整个同步服务 ──

  lanTest('没配对过：建库、解锁、锁定、重开都不问；打开配对页才问', (w) async {
    keyring.locked = true;
    final pc = await w.machine('PC', platform: DevicePlatform.linux);
    await pc.shutDown();
    pc.secretStore = store;
    await pc.boot();
    pc.vault.lock();
    pc.vault.unlock();
    await pc.reboot();
    pc.vault.lock();
    pc.vault.unlock();
    await pumpEventQueue();
    expect(keyring.prompts, 0);
    expect(plugin.calls, 0);

    keyring.answer = false;
    await pc.service.startPairing();
    expect(
      pc.pairing,
      isA<PairingFailed>()
          .having((f) => f.error, 'error', PairingError.keyring),
    );
    expect(keyring.prompts, 1);
    keyring.answer = true;
    await pc.service.startPairing();
    expect(pc.pairing, isA<PairingShowCode>());
    expect(keyring.prompts, 2);
  });

  lanTest('配对过：锁着时重开、锁定都不问，解锁后问一次就接着同步', (w) async {
    final pc = await w.machine('PC', platform: DevicePlatform.linux);
    final ios = await w.machine('iPhone', platform: DevicePlatform.ios);
    await pc.shutDown();
    pc.secretStore = store;
    await pc.boot();
    await w.pairByScan(ios, pc);
    expect(keyring.prompts, 0);

    pc.vault.lock();
    await pc.shutDown();
    keyring.locked = true;
    pc.secretStore = open();
    await pc.boot();
    expect(keyring.prompts, 0);
    pc.vault.unlock();
    await until(() => pc.knows(ios), '读回配对过的手机');
    expect(keyring.prompts, 1);

    // 用着的时候钥匙环又锁上了：锁定密码库照样马上完成，不问
    keyring.locked = true;
    pc.vault.lock();
    await pumpEventQueue();
    expect(keyring.prompts, 1);
  });
}
