import 'dart:convert';

import 'package:cryptography/cryptography.dart' show Sha256;
import 'package:flutter/foundation.dart';

import '../../../core/security/biometric_key_storage.dart';
import '../domain/sync_models.dart';
import '../transport/noise.dart';

/// 系统安全存储（钥匙串 / Keystore）
///
/// 读写都不会弹窗问用户；锁着时抛 [SecretStoreLocked]，系统没有时抛
/// [SecretStoreUnavailable]。
abstract class SecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);

  /// 有没有配对过的设备。没有时不用去读
  Future<void> setInUse(bool value) async {}

  /// 锁着就请用户解锁，只在密码库开着时调用。只有 Linux 的钥匙环会单独锁上。
  ///
  /// [setup]：用户正要配对，一定要能写进去，不行就抛异常。不是的话只在有配对过的
  /// 设备时问，而且每次运行只问一次。
  Future<void> unlock({required bool setup}) async {}
}

/// 系统安全存储锁着，用户没有解锁
class SecretStoreLocked implements Exception {
  const SecretStoreLocked();
}

/// 系统里没有安全存储的服务
class SecretStoreUnavailable implements Exception {
  const SecretStoreUnavailable();
}

/// 和生物识别密钥用同一套访问组和平台选项，Team ID 变了也读得到
class KeychainSecretStore extends SecretStore {
  final _storage = BiometricKeyStorage(keys: const []);

  @override
  Future<String?> read(String key) => _storage.read(key);

  @override
  Future<void> write(String key, String value) => _storage.write(key, value);

  @override
  Future<void> delete(String key) => _storage.delete(key);
}

/// 设备 ID：公钥哈希的前 16 位十六进制
Future<String> deviceIdOf(Uint8List publicKey) async =>
    hex((await Sha256().hash(publicKey)).bytes.take(8));

String hex(Iterable<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

/// 一台配对过的设备
class PeerRecord {
  PeerRecord({
    required this.id,
    required this.publicKey,
    required this.name,
    required this.platform,
    required this.pairedAt,
    this.alias,
    this.lastSyncAt,
    this.lastReceived = 0,
    this.lastSent = 0,
    this.address,
    this.syncVault = true,
    this.syncClipboard = false,
  });

  static PeerRecord fromJson(Map<String, dynamic> j) => PeerRecord(
        id: j['id'] as String,
        publicKey: base64Decode(j['key'] as String),
        name: j['name'] as String,
        platform: DevicePlatform.parse(j['os'] as String),
        pairedAt: j['paired'] as int,
        alias: j['alias'] as String?,
        lastSyncAt: j['synced'] as int?,
        lastReceived: j['in'] as int? ?? 0,
        lastSent: j['out'] as int? ?? 0,
        address: j['addr'] as String?,
        syncVault: j['vault'] as bool? ?? true,
        syncClipboard: j['clip'] as bool? ?? false,
      );

  final String id;
  final Uint8List publicKey;

  /// 对方自己报的名字
  String name;

  /// 用户在这台设备上给它改的名字
  String? alias;
  DevicePlatform platform;
  final int pairedAt;
  int? lastSyncAt;
  int lastReceived;
  int lastSent;

  /// 上次连上时的 `地址:端口`
  String? address;
  bool syncVault;
  bool syncClipboard;

  String get displayName => alias ?? name;

  Map<String, Object?> toJson() => {
        'id': id,
        'key': base64Encode(publicKey),
        'name': name,
        'os': platform.name,
        'paired': pairedAt,
        if (alias != null) 'alias': alias,
        if (lastSyncAt != null) 'synced': lastSyncAt,
        'in': lastReceived,
        'out': lastSent,
        if (address != null) 'addr': address,
        'vault': syncVault,
        'clip': syncClipboard,
      };
}

/// 这台设备在一个密码库里的身份和配对关系。
///
/// 整份放在系统安全存储里，不进数据库：密码库锁着时数据库打不开，而剪贴板还要继续
/// 同步。名字、配对关系也因此不会以明文留在磁盘上。
class SyncProfile {
  SyncProfile(this.vaultId);

  final String vaultId;

  /// 第一次配对时才生成
  NoiseKeyPair? keys;
  String deviceId = '';
  String? name;
  bool clipboard = false;
  bool skipConcealed = true;
  final Map<String, PeerRecord> peers = {};

  Future<void> createIdentity() async {
    final pair = await NoiseKeyPair.generate();
    deviceId = await deviceIdOf(pair.publicKey);
    keys = pair;
  }
}

/// [SyncProfile] 的读写。键名带密码库 ID，新建密码库就是新身份；另有一个固定的键记着
/// 当前是哪个密码库，锁定时靠它找到配对关系。
class SyncProfileStore {
  SyncProfileStore(this._store);

  final SecretStore _store;

  static const _currentKey = 'lan_sync.current';
  static String _keyOf(String vaultId) => 'lan_sync.$vaultId';

  /// 写入排队，后写的不会被先写的盖掉
  Future<void> _tail = Future.value();

  Future<T> _queued<T>(Future<T> Function() body) {
    final result = _tail.then((_) => body());
    _tail = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// 见 [SecretStore.unlock]
  Future<void> unlock({required bool setup}) =>
      _queued(() => _store.unlock(setup: setup));

  /// 上次用的密码库的
  Future<SyncProfile?> loadCurrent() => _queued(() async {
        final id = await _store.read(_currentKey);
        return id == null ? null : _read(id);
      });

  /// 解锁后按密码库 ID 取。换了密码库的话，旧的身份和配对一起删掉
  Future<SyncProfile> load(String vaultId) => _queued(() async {
        final previous = await _store.read(_currentKey);
        if (previous != null && previous != vaultId) {
          await _store.delete(_keyOf(previous));
          await _store.delete(_currentKey);
          await _store.setInUse(false);
        }
        return await _read(vaultId) ?? SyncProfile(vaultId);
      });

  Future<SyncProfile?> _read(String vaultId) async {
    final raw = await _store.read(_keyOf(vaultId));
    if (raw == null) return null;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final profile = SyncProfile(vaultId)
        ..name = j['name'] as String?
        ..clipboard = j['clipboard'] as bool? ?? false
        ..skipConcealed = j['skipConcealed'] as bool? ?? true;
      if (j['key'] case final String key) {
        profile.keys = await NoiseKeyPair.fromPrivate(base64Decode(key));
        profile.deviceId = await deviceIdOf(profile.keys!.publicKey);
        for (final p in j['peers'] as List) {
          final peer = PeerRecord.fromJson(p as Map<String, dynamic>);
          profile.peers[peer.id] = peer;
        }
      }
      return profile;
      // 解析出错什么类型都可能抛，内容里有私钥，只记类型
      // ignore: avoid_catches_without_on_clauses
    } catch (e) {
      debugPrint('Sync profile unreadable: ${e.runtimeType}');
      return null;
    }
  }

  Future<void> save(SyncProfile p) {
    final json = jsonEncode({
      if (p.keys != null) 'key': base64Encode(p.keys!.privateKey),
      if (p.name != null) 'name': p.name,
      'clipboard': p.clipboard,
      'skipConcealed': p.skipConcealed,
      'peers': [for (final peer in p.peers.values) peer.toJson()],
    });
    return _queued(() async {
      await _store.write(_keyOf(p.vaultId), json);
      if (await _store.read(_currentKey) != p.vaultId) {
        await _store.write(_currentKey, p.vaultId);
      }
      await _store.setInUse(p.peers.isNotEmpty);
    });
  }
}
