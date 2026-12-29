import 'dart:async';

import 'package:dbus/dbus.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sync_profile.dart';

const _bus = 'org.freedesktop.secrets';
const _serviceInterface = 'org.freedesktop.Secret.Service';
const _collectionInterface = 'org.freedesktop.Secret.Collection';
const _promptInterface = 'org.freedesktop.Secret.Prompt';

/// Linux 的系统钥匙环（GNOME 钥匙环、KWallet）。
///
/// 钥匙环锁着时，插件一读系统就弹窗要密码，而且在弹窗关掉之前一直占着界面线程：
/// 锁定密码库后锁定页画不出来，明文密码留在屏幕上。所以先用 D-Bus 看它锁没锁，
/// 锁着就抛 [SecretStoreLocked]，确认开着才交给插件。要用户解锁只能调用 [unlock]，
/// 等待时界面照常能用。
///
/// 没有配对过设备时完全不碰钥匙环，见 [setInUse]。
class LinuxSecretStore extends SecretStore {
  LinuxSecretStore(
    this._plugin, {
    DBusClient Function()? connect,
    Duration promptTimeout = const Duration(minutes: 2),
  })  : _connect = connect ?? DBusClient.session,
        _promptTimeout = promptTimeout;

  final SecretStore _plugin;
  final DBusClient Function() _connect;
  final Duration _promptTimeout;

  /// 有没有配对过的设备，不是秘密。放在钥匙环外面，才能不碰钥匙环就知道
  static const _inUseKey = 'lan_sync.in_use';

  /// 这次运行里用户打开过配对页，钥匙环已经准备好
  bool _ready = false;

  /// 每次运行最多主动问一次，用户取消了就不再打扰
  bool _asked = false;

  Future<bool> _inUse() async =>
      _ready ||
      ((await SharedPreferences.getInstance()).getBool(_inUseKey) ?? false);

  @override
  Future<void> setInUse(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    if ((prefs.getBool(_inUseKey) ?? false) == value) return;
    await prefs.setBool(_inUseKey, value);
  }

  @override
  Future<String?> read(String key) async {
    if (!await _inUse() || !await _checkOpen()) return null;
    return _plugin.read(key);
  }

  @override
  Future<void> write(String key, String value) async {
    // 没有钥匙环时插件会弹窗要用户新建，同样会卡住
    if (!await _checkOpen()) throw const SecretStoreLocked();
    await _plugin.write(key, value);
  }

  @override
  Future<void> delete(String key) async {
    if (!await _inUse() || !await _checkOpen()) return;
    await _plugin.delete(key);
  }

  /// 有没有默认钥匙环。锁着时抛 [SecretStoreLocked]
  Future<bool> _checkOpen() => _withClient((client) async {
        final collection = await _defaultCollection(client);
        if (collection == null) return false;
        if (await _isLocked(client, collection)) {
          throw const SecretStoreLocked();
        }
        return true;
      });

  @override
  Future<void> unlock({required bool setup}) async {
    if (!setup) {
      if (_asked || !await _inUse()) return;
      _asked = true;
    }
    await _withClient((client) async {
      final collection = await _defaultCollection(client);
      if (collection == null) {
        // 从没用过钥匙环的系统。用户取消时下面再查一次就知道
        if (!setup) return;
        final reply = await _service(client).callMethod(
          _serviceInterface,
          'CreateCollection',
          [
            DBusDict.stringVariant({
              '$_collectionInterface.Label': const DBusString('Login'),
            }),
            const DBusString('default'),
          ],
          replySignature: DBusSignature('oo'),
        );
        await _prompt(client, reply.returnValues[1].asObjectPath());
      } else if (await _isLocked(client, collection)) {
        final reply = await _service(client).callMethod(
          _serviceInterface,
          'Unlock',
          [
            DBusArray.objectPath([collection]),
          ],
          replySignature: DBusSignature('aoo'),
        );
        await _prompt(client, reply.returnValues[1].asObjectPath());
      }
    });
    if (!await _checkOpen()) {
      if (setup) throw const SecretStoreLocked();
      return;
    }
    if (setup) _ready = true;
  }

  /// 等用户在系统的密码框里输完或者取消
  Future<void> _prompt(DBusClient client, DBusObjectPath path) async {
    // “/” 表示不用问
    if (path == DBusObjectPath.root) return;
    final prompt = DBusRemoteObject(client, name: _bus, path: path);
    final done = Completer<void>();
    final completed = DBusSignalStream(
      client,
      interface: _promptInterface,
      name: 'Completed',
      path: path,
    ).listen((_) {
      if (!done.isCompleted) done.complete();
    });
    try {
      await prompt.callMethod(
        _promptInterface,
        'Prompt',
        [const DBusString('')],
        replySignature: DBusSignature(''),
      );
      await done.future.timeout(
        _promptTimeout,
        onTimeout: () async {
          await prompt.callMethod(_promptInterface, 'Dismiss', []);
        },
      );
    } finally {
      await completed.cancel();
    }
  }

  static DBusRemoteObject _service(DBusClient client) => DBusRemoteObject(
        client,
        name: _bus,
        path: DBusObjectPath('/org/freedesktop/secrets'),
      );

  static Future<DBusObjectPath?> _defaultCollection(DBusClient client) async {
    final reply = await _service(client).callMethod(
      _serviceInterface,
      'ReadAlias',
      [const DBusString('default')],
      replySignature: DBusSignature('o'),
    );
    final path = reply.returnValues.single.asObjectPath();
    return path == DBusObjectPath.root ? null : path;
  }

  static Future<bool> _isLocked(DBusClient client, DBusObjectPath path) async =>
      (await DBusRemoteObject(client, name: _bus, path: path).getProperty(
        _collectionInterface,
        'Locked',
        signature: DBusSignature('b'),
      ))
          .asBoolean();

  /// 每次新开一个连接：调用很少，钥匙环服务重启后也不会留下断掉的连接
  Future<T> _withClient<T>(Future<T> Function(DBusClient) body) async {
    DBusClient? client;
    try {
      client = _connect();
      return await body(client);
    } on SecretStoreLocked {
      rethrow;
      // 没有会话总线、没装钥匙环服务，抛的类型各不相同
      // ignore: avoid_catches_without_on_clauses
    } catch (e) {
      debugPrint('Keyring unavailable: ${e.runtimeType}');
      throw const SecretStoreUnavailable();
    } finally {
      await client?.close();
    }
  }
}
