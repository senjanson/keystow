import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../storage/vault_data_directory.dart';

const _accessibility = KeychainAccessibility.first_unlock_this_device;
const _androidOptions = AndroidOptions(encryptedSharedPreferences: true);

/// 数据保护钥匙串要有描述文件才能用。Mac 的开发包没有描述文件，改用登录钥匙串，
/// 否则读写都报 -34018。
const _macOptions = MacOsOptions(
  accessibility: _accessibility,
  useDataProtectionKeyChain: kReleaseMode,
);

/// 生物识别解锁用的密钥存储（iOS Keychain / Android Keystore）。
///
/// iOS 上数据在 App Group 里时（见 [vaultDataLocation]），密钥写进以 App Group ID
/// 为名的钥匙串访问组。默认访问组带 Team ID 前缀，Team ID 变了就读不到；App Group
/// 访问组不受影响，自动填充扩展也能读到。
///
/// 旧版本写在默认访问组里的密钥，第一次访问时搬过去。
class BiometricKeyStorage {
  BiometricKeyStorage({
    required List<String> keys,
    FlutterSecureStorage? legacy,
    FlutterSecureStorage? grouped,
    Future<bool> Function()? useAppGroup,
  })  : _keys = keys,
        _legacy = legacy ??
            const FlutterSecureStorage(
              aOptions: _androidOptions,
              iOptions: IOSOptions(accessibility: _accessibility),
              mOptions: _macOptions,
            ),
        _grouped = grouped ??
            const FlutterSecureStorage(
              aOptions: _androidOptions,
              iOptions: IOSOptions(
                groupId: iosAppGroupId,
                accessibility: _accessibility,
              ),
            ),
        _useAppGroup =
            useAppGroup ?? (() async => (await vaultDataLocation()).inAppGroup);

  /// 要搬迁的全部 key。
  final List<String> _keys;

  /// 不指定访问组。读和删会匹配 App 能访问的所有访问组，写进默认访问组。
  final FlutterSecureStorage _legacy;

  /// 指定 App Group 访问组。
  final FlutterSecureStorage _grouped;

  final Future<bool> Function() _useAppGroup;

  Future<FlutterSecureStorage>? _ready;

  Future<String?> read(String key) async => (await _storage()).read(key: key);

  Future<void> write(String key, String value) async =>
      (await _storage()).write(key: key, value: value);

  /// 不指定访问组删除，所有访问组里的副本一起删掉。
  Future<void> delete(String key) async {
    await _storage();
    await _legacy.delete(key: key);
  }

  Future<FlutterSecureStorage> _storage() {
    final pending = _ready ??= _resolve();
    return pending.catchError((Object e) {
      if (identical(_ready, pending)) _ready = null;
      throw e;
    });
  }

  Future<FlutterSecureStorage> _resolve() async {
    final bool inAppGroup;
    try {
      inAppGroup = await _useAppGroup();
    } catch (e, st) {
      // 数据目录不可用时数据库也打不开，那边会报错。这里退回默认访问组，
      // 不让锁屏、设置页读开关状态时抛异常；不缓存，下次再试
      debugPrint('Resolving keychain group failed: $e\n$st');
      _ready = null;
      return _legacy;
    }
    if (!inAppGroup) return _legacy;
    try {
      for (final key in _keys) {
        await _migrate(key);
      }
      return _grouped;
    } catch (e, st) {
      // App Group 访问组写不进去（比如签名的描述文件没带上 App Group），继续用默认访问组
      debugPrint('Moving biometric keys to App Group failed: $e\n$st');
      return _legacy;
    }
  }

  /// 把默认访问组里的 [key] 搬到 App Group 访问组。
  ///
  /// 不指定访问组的删除会连 App Group 里的副本一起删，所以只能先删后写；写失败时
  /// 写回默认访问组。两步之间崩溃会丢掉这个 key，只影响生物识别：设置里的开关显示
  /// 关闭，用主密码解锁后重新开启即可，密码库本身不受影响。
  Future<void> _migrate(String key) async {
    if (await _grouped.read(key: key) != null) return;
    // App Group 里没有，不指定访问组读到的就是默认访问组里的
    final value = await _legacy.read(key: key);
    if (value == null) return;
    await _legacy.delete(key: key);
    try {
      await _grouped.write(key: key, value: value);
    } catch (_) {
      await _legacy.write(key: key, value: value);
      rethrow;
    }
  }
}
