import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart' show Hmac, SecretKey;
import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/foundation.dart';
import 'package:lan_discovery/lan_discovery.dart';

import '../../../core/database/app_database.dart';
import '../../../core/security/session_manager.dart';
import '../../settings/data/vault_id.dart';
import '../../vault/domain/vault_item_model.dart';
import '../data/sync_merge.dart';
import '../data/sync_pause.dart';
import '../data/sync_store.dart';
import '../domain/clipboard_bridge.dart';
import '../domain/sync_models.dart';
import '../transport/noise.dart';
import '../transport/secure_channel.dart';
import 'first_merge.dart';
import 'icon_files.dart';
import 'lan_peer_discovery.dart';
import 'message_link.dart';
import 'pairing_code.dart';
import 'sync_conflict_service.dart';
import 'sync_profile.dart';
import 'vault_snapshot.dart';
import 'wire.dart';

part 'lan_sync_clipboard.dart';
part 'lan_sync_pairing.dart';
part 'lan_sync_session.dart';

/// 固定端口：用户手动输入地址时可以只写 IP，上次的地址重启后也还能用。被占用时换别的
const defaultSyncPort = 47653;

const _maxPeers = 20;

/// 密码库锁着、正在换密钥，或者恢复备份后暂停了，现在不能读写
class _VaultClosed implements Exception {
  const _VaultClosed();
  @override
  String toString() => 'vault closed';
}

/// 恢复备份后还没选其他设备要不要跟着改，先不能配对新的
class _SyncPaused implements Exception {
  const _SyncPaused();
  @override
  String toString() => 'sync paused';
}

/// 一次数据库操作里能用的东西，见 [LanSyncService._vault]
class _Vault {
  _Vault(this.db, this.fieldKey, this.store, this.icons);

  final AppDatabase db;
  final Uint8List fieldKey;
  final SyncStore store;
  final IconFiles icons;

  VaultSnapshots get snapshots =>
      VaultSnapshots(db: db, fieldKey: fieldKey, store: store, icons: icons);

  SyncConflictService get conflicts =>
      SyncConflictService(db: db, fieldKey: fieldKey, icons: icons);
}

/// 一台配对过的设备在运行时的状态
class _Peer {
  _Peer(this.record);

  final PeerRecord record;
  _PeerSession? session;

  /// 对方愿不愿意同步密码库。对方锁着时报的总是不同步，所以记住它上次解锁时说的，
  /// 重连了也算数；还没听到过就按愿意算
  bool sharesVault = true;
  Future<bool>? dialing;

  /// 用户看得到的“正在连接”，后台反复重试时不显示
  bool showConnecting = false;
  int failures = 0;
  Timer? timer;

  /// 版本对不上
  PeerLink? versionProblem;

  /// 上次连上时它在广播里的名字，换了说明它重启过
  String? serviceName;

  /// 正在做第一次合并，合并完之前不同步
  bool hold = false;

  /// 第一次合并后完整同步过一轮，或者连接断了
  Completer<void>? settled;

  final sessionWaiters = <Completer<void>>[];
}

class _Service {
  _Service(this.lan);
  final LanService lan;
  String? peerId;

  /// 自己以前广播的，系统还没来得及收回
  bool own = false;
}

/// 局域网同步：身份、发现、连接、配对、同步、剪贴板。
///
/// 所有依赖从外面传入，测试时同一进程里可以跑几台。
class LanSyncService implements SyncService {
  LanSyncService({
    required VaultSession session,
    required PeerDiscovery discovery,
    required ClipboardBridge clipboardBridge,
    required SecretStore secrets,
    required DevicePlatform platform,
    required String defaultName,
    IconFiles icons = const VaultIconFiles(),
    DateTime Function() now = DateTime.now,
    SyncTiming timing = const SyncTiming(),
    int port = defaultSyncPort,
    InternetAddress? bindAddress,
    Future<List<InternetAddress>> Function() localAddresses = lanAddresses,
    void Function()? onVaultChanged,
  })  : _session = session,
        _discovery = discovery,
        _bridge = clipboardBridge,
        _profiles = SyncProfileStore(secrets),
        _platform = platform,
        _defaultName = defaultName,
        _icons = icons,
        _now = now,
        _timing = timing,
        _port = port,
        _bindAddress = bindAddress,
        _localAddresses = localAddresses,
        _onVaultChanged = onVaultChanged {
    _state = ValueNotifier(
      SyncState(selfName: cleanName(defaultName), selfPlatform: platform),
    );
  }

  final VaultSession _session;
  final PeerDiscovery _discovery;
  final ClipboardBridge _bridge;
  final SyncProfileStore _profiles;
  final DevicePlatform _platform;
  final String _defaultName;
  final IconFiles _icons;
  final DateTime Function() _now;
  final SyncTiming _timing;
  final int _port;
  final InternetAddress? _bindAddress;
  final Future<List<InternetAddress>> Function() _localAddresses;

  /// 同步改了密码库里的数据
  final void Function()? _onVaultChanged;

  late final ValueNotifier<SyncState> _state;
  final _pairing = ValueNotifier<PairingState>(const PairingIdle());
  final _clipboard =
      ValueNotifier<ClipboardSyncState>(const ClipboardSyncState());

  @override
  ValueListenable<SyncState> get state => _state;
  @override
  ValueListenable<PairingState> get pairing => _pairing;
  @override
  ValueListenable<ClipboardSyncState> get clipboard => _clipboard;

  SyncProfile? _profile;
  final _peers = <String, _Peer>{};
  bool _disposed = false;
  bool _foreground = true;
  Timer? _backgroundTimer;

  /// 版本向量里用的标识：设备 ID 加一段随机数，每次启动都换。
  ///
  /// 整机恢复、换机迁移后，数据库会回到旧的样子，再用原来的标识计数，就会让两份不同的
  /// 内容用上同一个版本号，其中一份被当成“已经有了”而丢掉。每次启动换一个，恢复后的
  /// 改动总是和对方已有的并列，最多是问一次用哪份。
  String _replicaSuffix = _newSuffix();
  static String _newSuffix() => hex(randomBytes(4));
  String get _replicaId => '${_profile?.deviceId ?? ''}-$_replicaSuffix';

  bool get _isDesktop => _platform.isDesktop;
  String get _selfName => _profile?.name ?? cleanName(_defaultName);
  bool get _unlocked => _session.status == VaultStatus.unlocked;
  bool get _vaultReady => _unlocked && !_session.changingKey;

  // ── 启动、解锁和锁定 ──────────────────────────────────────────

  Future<void> start() async {
    _session.changes.addListener(_onSessionChanged);
    // 正在用旧密钥写的先写完，之后的 _vault 都会被拒绝，直到密钥换好
    _session.beforeKeyChange = () => _vaultTail;
    _lanEvents = _discovery.events.listen(_onLanEvent);
    _copied = _bridge.copied.listen(_onCopied);
    _bridge.blockedBySystem.addListener(_updateClipboard);
    _onSessionChanged();
    await _sessionWork;
  }

  Future<void> _sessionWork = Future.value();

  void _onSessionChanged() {
    if (!_vaultReady) {
      _stopWatchingVault();
      if (!_unlocked) {
        _clearRecent();
        _abortPairing(PairingError.failed);
      }
      _broadcast();
    }
    _sessionWork = _sessionWork.then((_) => _applySession());
  }

  Future<void> _applySession() async {
    if (_disposed) return;
    try {
      final db = _session.database;
      if (_session.status == VaultStatus.uninitialized) {
        // 身份不在这里删：会话还没初始化好时也是这个状态。新建密码库后，旧的会在
        // SyncProfileStore.load 里删掉
        _setProfile(null);
      } else if (_vaultReady && db != null) {
        final id = await db.getSetting(vaultIdSettingKey);
        if (id != null) {
          if (_profile?.vaultId != id) {
            _setProfile(null);
            await _profiles.unlock(setup: false);
            _setProfile(await _profiles.load(id));
          }
          await _refreshVaultState();
          _watchVault(db);
        }
      } else if (_profile == null) {
        _setProfile(await _profiles.loadCurrent());
      }
      // 解锁后马上又锁定时数据库会关掉，下一次通知会再来一遍
      // ignore: avoid_catches_without_on_clauses
    } catch (e) {
      _log('session change', e);
    }
    await _applyNetwork();
    _broadcast();
    _emit();
  }

  void _setProfile(SyncProfile? profile) {
    for (final p in _peers.values) {
      p.timer?.cancel();
      p.session?.link.close();
    }
    _peers.clear();
    _profile = profile;
    if (profile == null) return;
    for (final r in profile.peers.values) {
      _peers[r.id] = _Peer(r);
    }
    _matchServices();
  }

  Future<void> _saveProfile() async {
    _saveTimer?.cancel();
    _saveTimer = null;
    final p = _profile;
    if (p != null) await _profiles.save(p);
  }

  /// 同步时间、地址这类丢了也没关系的，攒几秒一起写
  void _saveSoon() => _saveTimer ??= Timer(const Duration(seconds: 5), () {
        _saveTimer = null;
        _run('save profile', _saveProfile);
      });
  Timer? _saveTimer;

  Future<void> _run(String what, Future<void> Function() body) async {
    try {
      await body();
    } on _VaultClosed {
      // 锁定了，解锁后会重来
      // ignore: avoid_catches_without_on_clauses
    } catch (e) {
      _log(what, e);
    }
  }

  // 只记类型：数据库和 JSON 的异常文本会带上内容
  void _log(String what, Object e) =>
      debugPrint('Sync: $what failed: ${e.runtimeType}');

  Future<void> dispose() async {
    _disposed = true;
    _session.changes.removeListener(_onSessionChanged);
    _session.beforeKeyChange = null;
    _abortPairing(null);
    _backgroundTimer?.cancel();
    _stopWatchingVault();
    await _lanEvents?.cancel();
    await _copied?.cancel();
    await _applyNetwork();
    if (_saveTimer != null) await _run('save profile', _saveProfile);
    _bridge.blockedBySystem.removeListener(_updateClipboard);
    if (_watching) await _bridge.stopWatching();
    await _vaultTail;
  }

  // ── 数据库 ────────────────────────────────────────────────────

  Future<void> _vaultTail = Future.value();

  /// 所有数据库操作都从这里走，一次一个。锁定、修改主密码期间拒绝。
  ///
  /// [sync]：和其他设备交换数据的操作，恢复备份后暂停时也拒绝。
  ///
  /// [body] 里不能等网络，也不能再调用这个方法。
  Future<T> _vault<T>(
    Future<T> Function(_Vault v) body, {
    bool sync = false,
  }) {
    final result = _vaultTail.then((_) async {
      final db = _session.database;
      final key = _session.fieldKey;
      if (!_vaultReady || db == null || key == null || _profile == null) {
        throw const _VaultClosed();
      }
      _Vault open() => _Vault(
            db,
            key,
            SyncStore(db: db, fieldKey: key, deviceId: _replicaId),
            _icons,
          );
      if (!sync) return body(open());
      // 恢复备份和这里可能前后脚，标记要在同一个事务里看
      return db.transaction(() async {
        if (await isSyncPaused(db)) throw const _VaultClosed();
        return body(open());
      });
    });
    _vaultTail = result.then((_) {}, onError: (_) {});
    return result;
  }

  bool _paused = false;
  int _conflictCount = 0;
  String _conflictsRevision = '';
  DateTime? _undoUntil;
  StreamSubscription<void>? _vaultWatch;
  Timer? _pushTimer;
  Future<void>? _refreshRun;
  bool _refreshAgain = false;

  void _watchVault(AppDatabase db) {
    _stopWatchingVault();
    _vaultWatch = db
        .tableUpdates(
      TableUpdateQuery.onAllTables(
        [db.vaultItems, db.categories, db.syncConflicts, db.appSettings],
      ),
    )
        .listen((_) {
      _run('refresh', _refreshVaultState);
      // 不重新计时：一直在改的话也要每隔一会儿同步一次
      _pushTimer ??= Timer(_timing.push, () {
        _pushTimer = null;
        for (final p in _peers.values) {
          p.session?.push();
        }
      });
    });
    // 上次锁定前可能还有没推出去的
    for (final p in _peers.values) {
      p.session?.push();
    }
  }

  void _stopWatchingVault() {
    _vaultWatch?.cancel();
    _vaultWatch = null;
    _pushTimer?.cancel();
    _pushTimer = null;
  }

  /// 返回时状态已经是调用之后的
  Future<void> _refreshVaultState() {
    _refreshAgain = true;
    return _refreshRun ??= _readVaultState();
  }

  Future<void> _readVaultState() async {
    try {
      while (_refreshAgain) {
        _refreshAgain = false;
        final wasPaused = _paused;
        await _vault((v) async {
          var paused = await isSyncPaused(v.db);
          // 没有配对的设备，不用停下来问。但恢复出来的旧内容不能算成最新的改动，否则
          // 以后再配对，会把对方后来改的盖掉
          if (paused && _peers.isEmpty) {
            await _restoredOnlyHere(v);
            paused = false;
          }
          _paused = paused;
          _undoUntil = await v.snapshots.undoUntil(_now());
          final conflicts = await v.conflicts.list(_device);
          _conflictCount = conflicts.length;
          _conflictsRevision =
              conflicts.map((c) => '${c.id}:${c.revision}').join(' ');
        });
        if (_paused != wasPaused) _broadcast();
      }
    } finally {
      _refreshRun = null;
    }
    _emit();
  }

  /// 版本向量、修改者里的标识对应哪台设备
  ({String? name, bool isSelf, DevicePlatform? platform}) _device(
    String? replica,
  ) {
    final id = replica?.split('-').first;
    if (id == 'self' || (id != null && id == _profile?.deviceId)) {
      return (name: _selfName, isSelf: true, platform: _platform);
    }
    final peer = _profile?.peers[id];
    return (
      name: peer?.displayName,
      isSelf: false,
      platform: peer?.platform,
    );
  }

  /// 把对方的数据写进来之后
  Future<void> _afterApply(ApplyResult result) async {
    if (result.orphanedIcons.isNotEmpty) {
      await _deleteUnusedIcons(result.orphanedIcons);
    }
    // 没选的那份也在备份里，只有它变了也要重新备份
    if (result.changed > 0 || result.conflictsChanged) _onVaultChanged?.call();
  }

  Future<void> _deleteUnusedIcons(Set<String> names) async {
    final unused = await _vault((v) async {
      final used = {
        for (final i in await v.db.select(v.db.vaultItems).get())
          if (i.iconType == VaultIconType.custom.dbValue) i.iconValue,
        ...await v.conflicts.referencedIcons(),
      };
      return names.difference(used);
    });
    for (final name in unused) {
      if (!isIconName(name)) continue;
      await _run('delete icon', () => _icons.delete(name));
    }
  }

  // ── 状态 ──────────────────────────────────────────────────────

  SyncProblem? _problem;

  void _emit() {
    if (_disposed) return;
    _state.value = SyncState(
      enabled: _wantNetwork,
      selfName: _selfName,
      selfPlatform: _platform,
      peers: [
        for (final p in _peers.values)
          PeerDevice(
            id: p.record.id,
            name: p.record.displayName,
            platform: p.record.platform,
            pairedAt: DateTime.fromMillisecondsSinceEpoch(p.record.pairedAt),
            link: _linkOf(p),
            syncing: p.session?.syncing ?? false,
            lastSyncAt: p.record.lastSyncAt == null
                ? null
                : DateTime.fromMillisecondsSinceEpoch(p.record.lastSyncAt!),
            lastReceived: p.record.lastReceived,
            lastSent: p.record.lastSent,
            syncVault: p.record.syncVault,
            peerSyncVault: p.sharesVault,
            syncClipboard: p.record.syncClipboard,
          ),
      ]..sort((a, b) => a.pairedAt.compareTo(b.pairedAt)),
      nearby: _nearby(),
      // 查找、广播出了错，但靠上次的地址已经连上了，就不说不能同步；断开后再说
      problem: _problem == SyncProblem.unavailable &&
              _peers.values.any((p) => p.session != null)
          ? null
          : _problem,
      conflicts: _unlocked ? _conflictCount : 0,
      conflictsRevision: _unlocked ? _conflictsRevision : '',
      undoUntil: _unlocked ? _undoUntil : null,
      paused: _paused && _peers.isNotEmpty,
    );
    _updateClipboard();
  }

  PeerLink _linkOf(_Peer p) {
    final session = p.session;
    if (session != null) {
      return session.remoteUnlocked
          ? PeerLink.connected
          : session.heardState
              ? PeerLink.peerLocked
              : PeerLink.connecting;
    }
    return p.versionProblem ??
        (p.showConnecting ? PeerLink.connecting : PeerLink.offline);
  }

  bool _vaultActive(_Peer p) =>
      _vaultReady && !_paused && !p.hold && p.record.syncVault;

  /// 告诉每台设备：本机解锁了没有、愿不愿意同步密码库和剪贴板
  void _broadcast() {
    for (final p in _peers.values.toList()) {
      p.session?.sendState();
    }
  }

  // ── 网络：监听和发现 ──────────────────────────────────────────

  ServerSocket? _server;
  StreamSubscription<LanEvent>? _lanEvents;
  final _services = <String, _Service>{};
  String? _ownServiceName;
  bool _online = false;

  /// 现在广播的内容里带不带设备名
  bool? _advertisedName;
  Future<void> _networkWork = Future.value();

  bool get _wantNetwork =>
      !_disposed &&
      _foreground &&
      _profile?.keys != null &&
      (_peers.isNotEmpty || _page || _attempt != null);

  /// 手机进后台时断开，回前台重连。电脑不用调。
  void setForeground(bool value) {
    _backgroundTimer?.cancel();
    if (!value && _attempt != null) {
      // 验证身份时可能要跳到系统页面输锁屏密码，这时断开就永远配不上
      _backgroundTimer = Timer(_timing.background, () {
        _abortPairing(PairingError.failed);
        _setForeground(false);
      });
      return;
    }
    _setForeground(value);
  }

  void _setForeground(bool value) {
    if (_foreground == value) return;
    _foreground = value;
    _run('network', _applyNetwork);
  }

  /// 回到前台时调。用户可能刚在系统设置里开了“本地网络”权限，系统不会通知，
  /// 之前失败的查找也不会自己恢复，要重新来一次。
  void recheckPermission() {
    if (_problem != SyncProblem.noPermission) return;
    _run('network', () {
      return _networkWork = _networkWork.then((_) async {
        if (!_online || _problem != SyncProblem.noPermission) return;
        // 提示先留着，查到东西才撤，免得没开权限时每次切回来都闪一下
        await _advertise();
        await _browse();
        for (final p in _peers.values) {
          if (p.session == null) _dialLater(p, Duration.zero);
        }
      }).then((_) {}, onError: (Object e) => _log('network', e));
    });
  }

  Future<void> _applyNetwork() {
    return _networkWork = _networkWork.then((_) async {
      final want = _wantNetwork;
      if (want && !_online) {
        await _goOnline();
      } else if (!want && _online) {
        await _goOffline();
      }
      if (_online && _advertisedName != _page) await _advertise();
      _emit();
      // 一步失败不能挡住以后的
    }).then((_) {}, onError: (Object e) => _log('network', e));
  }

  Future<void> _goOnline() async {
    _online = true;
    _problem = null;
    _advertisedName = null;
    _server = await _listen();
    if (_server == null) {
      _problem = SyncProblem.unavailable;
    } else {
      _server!.listen(_onSocket, onError: (_) {});
    }
    await _browse();
    for (final p in _peers.values) {
      p.failures = 0;
      _dialLater(p, _dialsFirst(p) ? Duration.zero : _timing.yieldTo);
    }
  }

  Future<ServerSocket?> _listen() async {
    final addresses = _bindAddress != null
        ? [_bindAddress]
        // 关掉了 IPv6 的系统上只能用 IPv4
        : [InternetAddress.anyIPv6, InternetAddress.anyIPv4];
    for (final address in addresses) {
      for (final port in {_port, 0}) {
        try {
          return await ServerSocket.bind(address, port);
        } on SocketException {
          continue;
        }
      }
    }
    return null;
  }

  Future<void> _browse() async {
    try {
      await _discovery.browse();
      // ignore: avoid_catches_without_on_clauses
    } catch (e) {
      _log('browse', e);
      _problem ??= SyncProblem.unavailable;
    }
  }

  Future<void> _goOffline() async {
    _online = false;
    _services.clear();
    for (final p in _peers.values.toList()) {
      p.timer?.cancel();
      p.session?.link.close();
    }
    final server = _server;
    _server = null;
    await server?.close();
    _ownServiceName = null;
    try {
      await _discovery.stopAdvertising();
      await _discovery.stopBrowsing();
      // ignore: avoid_catches_without_on_clauses
    } catch (e) {
      _log('stop discovery', e);
    }
  }

  /// 广播里只有随机名字和一个标签，配对过的设备拿公钥算一遍才认得出，别人看不出是
  /// 谁，也没法跟踪。停在“添加设备”页时才带上设备名。
  Future<void> _advertise() async {
    final server = _server;
    final keys = _profile?.keys;
    if (server == null || keys == null) return;
    final showName = _page;
    final nonce = hex(randomBytes(8));
    final name = hex(randomBytes(6));
    _ownServiceName = name;
    _advertisedName = showName;
    try {
      await _discovery.stopAdvertising();
      await _discovery.advertise(
        name: name,
        port: server.port,
        txt: {
          'nonce': nonce,
          'tag': await _tag(keys.publicKey, nonce),
          if (showName) 'name': truncateUtf8(_selfName, 120),
          if (showName) 'os': _platform.name,
        },
      );
      // ignore: avoid_catches_without_on_clauses
    } catch (e) {
      _log('advertise', e);
      _problem ??= SyncProblem.unavailable;
    }
  }

  static Future<String> _tag(Uint8List publicKey, String nonce) async => hex(
        (await Hmac.sha256().calculateMac(
          utf8.encode(nonce),
          secretKey: SecretKey(publicKey),
        ))
            .bytes
            .take(16),
      );

  void _onLanEvent(LanEvent event) {
    if (!_online) return;
    switch (event) {
      case LanFound(:final service):
        // 能查到东西（包括自己的广播），说明有权限了
        if (_problem == SyncProblem.noPermission) {
          _problem = null;
          _emit();
        }
        if (service.name == _ownServiceName) return;
        if (service.port <= 0 || service.port > 65535) return;
        final known = _services[service.name];
        // 任何人都能广播，不能无限记
        if (known == null && _services.length >= 200) return;
        final addresses = {
          // 同一台设备在每个网卡上各报一次
          if (known != null && known.lan.port == service.port)
            ...known.lan.addresses,
          ...service.addresses,
        };
        _services[service.name] = _Service(
          LanService(
            name: service.name,
            addresses: addresses.take(16).toList(),
            port: service.port,
            txt: service.txt,
          ),
        )..peerId = known?.peerId;
        _run('match service', () => _match(_services[service.name]!));
      case LanLost(:final name):
        if (_services.remove(name) != null) _emit();
      case LanFailed():
        _problem = event.noPermission
            ? SyncProblem.noPermission
            : _problem ?? SyncProblem.unavailable;
        _emit();
    }
  }

  void _matchServices() {
    for (final s in _services.values.toList()) {
      _run('match service', () => _match(s));
    }
  }

  Future<void> _match(_Service s) async {
    final nonce = s.lan.txt['nonce'];
    final tag = s.lan.txt['tag'];
    if (nonce == null || tag == null || nonce.length > 64) return;
    Future<bool> matches(Uint8List? key) async =>
        key != null &&
        constantTimeEquals(
          utf8.encode(await _tag(key, nonce)),
          utf8.encode(tag),
        );
    s.own = await matches(_profile?.keys?.publicKey);
    s.peerId = null;
    for (final p in _peers.values.toList()) {
      if (await matches(p.record.publicKey)) {
        s.peerId = p.record.id;
        break;
      }
    }
    if (!identical(_services[s.lan.name], s)) return;
    _emit();
    final peer = _peers[s.peerId];
    if (peer == null) return;
    final session = peer.session;
    if (session != null) {
      // 换了名字，说明它重启过或者换了网络，手上这条连接多半已经断了
      if (peer.serviceName != null && peer.serviceName != s.lan.name) {
        session.link.probe();
      }
      peer.serviceName = s.lan.name;
      return;
    }
    peer
      ..serviceName = s.lan.name
      ..failures = 0;
    _dialLater(peer, _dialsFirst(peer) ? Duration.zero : _timing.yieldTo);
  }

  List<NearbyDevice> _nearby() => [
        if (_page)
          for (final s in _services.values)
            if (!s.own && s.peerId == null && s.lan.txt['name'] != null)
              NearbyDevice(
                id: s.lan.name,
                name: cleanName(s.lan.txt['name']!),
                platform: DevicePlatform.parse(s.lan.txt['os'] ?? ''),
              ),
      ];

  // ── 网络：连接 ────────────────────────────────────────────────

  /// 两边都找到对方时只由一方发起：设备 ID 小的
  bool _dialsFirst(_Peer p) => _profile!.deviceId.compareTo(p.record.id) < 0;

  void _dialLater(_Peer p, Duration after) {
    p.timer?.cancel();
    if (!_online || p.session != null) return;
    p.timer = Timer(after, () => _dial(p));
  }

  void _retry(_Peer p) {
    if (!_online || !identical(_peers[p.record.id], p)) return;
    final steps = _timing.retry;
    final wait = steps[p.failures.clamp(0, steps.length - 1)];
    p.failures++;
    // 版本不对的，过一会儿再看它更新了没有
    _dialLater(p, p.versionProblem != null ? steps.last : wait);
  }

  /// 依次试发现到的地址、上次的地址、上次地址的默认端口
  Future<bool> _dial(_Peer p, {bool visible = false}) {
    if (p.session != null) return Future.value(true);
    if (visible) p.showConnecting = true;
    final running = p.dialing;
    if (running != null) return running;
    p.timer?.cancel();
    final found = [
      for (final s in _services.values)
        if (s.peerId == p.record.id)
          for (final a in s.lan.addresses) (a, s.lan.port),
    ];
    if (found.isNotEmpty) p.showConnecting = true;
    final last = parseHostPort(p.record.address ?? '');
    final targets = {
      ...found,
      if (last != null) ...{
        (last.$1, last.$2 ?? _port),
        // 对方上次可能是默认端口被占才换的，重启后又换回来了
        (last.$1, _port),
      },
    };
    final result = () async {
      for (final (host, port) in targets) {
        if (await _connect(p, host, port)) return true;
        if (!_online || p.session != null || p.versionProblem != null) break;
      }
      return p.session != null;
    }();
    p.dialing = result;
    if (p.showConnecting) _emit();
    return result.whenComplete(() {
      p
        ..dialing = null
        ..showConnecting = false;
      if (p.session == null) _retry(p);
      _emit();
    });
  }

  Future<bool> _connect(_Peer p, String host, int port) async {
    final keys = _profile?.keys;
    if (!_online || keys == null) return false;
    try {
      final socket = await Socket.connect(host, port, timeout: _timing.connect);
      final channel = await SecureChannel.connect(
        socket,
        pattern: NoisePattern.ik,
        staticKey: keys,
        remoteStatic: p.record.publicKey,
      );
      return await _welcome(p, channel, initiator: true, address: (host, port));
      // 连不上的原因很多，都只是换下一个地址
      // ignore: avoid_catches_without_on_clauses
    } catch (_) {
      return false;
    }
  }

  // ── 网络：接受连接 ────────────────────────────────────────────

  int _handshakes = 0;
  final _recentSockets = <String, List<Duration>>{};

  /// 限速用。系统时间会被调回去，用它的话可能一直误拦
  final _uptime = Stopwatch()..start();

  /// 握手要做公钥运算，不能让陌生设备靠不停连接占满处理器
  bool _admit(Socket socket) {
    if (_handshakes >= 8) return false;
    final now = _uptime.elapsed;
    final cutoff = now - const Duration(seconds: 10);
    _recentSockets.removeWhere((_, times) => times.last < cutoff);
    final times = _recentSockets[socket.remoteAddress.address] ??= [];
    times.add(now);
    if (times.length > 20) times.removeAt(0);
    return times.length < 20 || times.first < cutoff;
  }

  Future<void> _onSocket(Socket socket) async {
    socket.done.ignore();
    final keys = _profile?.keys;
    if (!_online || keys == null || !_admit(socket)) {
      socket.destroy();
      return;
    }
    _handshakes++;
    try {
      final channel = await SecureChannel.accept(
        socket,
        staticKey: keys,
        allowPattern: (pattern) => switch (pattern) {
          NoisePattern.ik => _peers.isNotEmpty,
          NoisePattern.xkPsk3 => _canScan,
          NoisePattern.xx => _canCompare,
        },
        pskFor: () => _code?.psk,
        allow: (key) async => await _peerByKey(key) != null,
      );
      if (channel.pattern != NoisePattern.ik) {
        await _acceptPairing(channel);
        return;
      }
      final peer = await _peerByKey(channel.remoteStatic);
      if (peer == null) {
        await channel.close();
        return;
      }
      await _welcome(peer, channel, initiator: false);
      // 陌生设备、扫描器、半路断开，都不用管
      // ignore: avoid_catches_without_on_clauses
    } catch (_) {
      socket.destroy();
    } finally {
      _handshakes--;
    }
  }

  Future<_Peer?> _peerByKey(Uint8List key) async {
    final peer = _peers[await deviceIdOf(key)];
    return peer != null && constantTimeEquals(peer.record.publicKey, key)
        ? peer
        : null;
  }

  // ── 网络：握手之后 ────────────────────────────────────────────

  Future<Hello> _exchangeHello(SecureChannel channel) async {
    unawaited(
      channel
          .send(
            encodeMessage(
              Hello(
                version: debugProtocolVersion ?? protocolVersion,
                minVersion: debugProtocolVersion ?? minProtocolVersion,
                name: _selfName,
                platform: _platform.name,
                port: _server?.port ?? 0,
              ).toJson(),
            ),
          )
          .then((_) {}, onError: (_) {}),
    );
    return Hello.parse(
      decodeMessage(await channel.receive(timeout: _timing.reply)),
    );
  }

  /// 测试用：装成别的版本
  @visibleForTesting
  int? debugProtocolVersion;

  PeerLink? _versionProblem(Hello h) {
    if (h.version < (debugProtocolVersion ?? minProtocolVersion)) {
      return PeerLink.peerTooOld;
    }
    if ((debugProtocolVersion ?? protocolVersion) < h.minVersion) {
      return PeerLink.selfTooOld;
    }
    return null;
  }

  Future<bool> _welcome(
    _Peer p,
    SecureChannel channel, {
    required bool initiator,
    (String, int)? address,
  }) async {
    final Hello hello;
    try {
      hello = await _exchangeHello(channel);
      // ignore: avoid_catches_without_on_clauses
    } catch (_) {
      await channel.close();
      return false;
    }
    if (!_online || !identical(_peers[p.record.id], p)) {
      await channel.close();
      return false;
    }
    p.versionProblem = _versionProblem(hello);
    if (p.versionProblem != null) {
      _emit();
      await _linger(channel);
      return false;
    }
    p.record
      ..name = hello.name
      ..platform = DevicePlatform.parse(hello.platform)
      ..address = address != null
          ? formatHostPort(address.$1, address.$2)
          : hello.port > 0
              ? formatHostPort(channel.remoteAddress.address, hello.port)
              : p.record.address;
    _saveSoon();
    final link = MessageLink(channel, initiator: initiator, timing: _timing);
    return _register(p, link);
  }

  /// 对方也要读到这边的版本才知道原因，等它先断开
  Future<void> _linger(SecureChannel channel) async {
    await channel.receive(timeout: _timing.probe).then((_) {}, onError: (_) {});
    await channel.close();
  }

  /// 两条连接同时建好时，两边都留设备 ID 小的一方发起的那条；同一方发起的留新的。
  bool _register(_Peer p, MessageLink link) {
    bool preferred(MessageLink l) => l.initiator == _dialsFirst(p);
    final old = p.session;
    final session = _PeerSession(this, p, link);
    if (old != null && preferred(old.link) && !preferred(link)) {
      // 手上那条也可能早就断了，确认一下；真断了的话对方会再连
      link
        ..start(onMessage: (_) {}, onClosed: () {})
        ..close();
      old.link.probe();
      return true;
    }
    p.session = session;
    old?.link.close();
    p
      ..failures = 0
      ..timer?.cancel();
    session.start();
    for (final w in p.sessionWaiters) {
      w.complete();
    }
    p.sessionWaiters.clear();
    _emit();
    return true;
  }

  void _onSessionClosed(_PeerSession s) {
    if (!identical(s.peer.session, s)) return;
    s.peer.session = null;
    if (!(s.peer.settled?.isCompleted ?? true)) s.peer.settled!.complete();
    if (_online && identical(_peers[s.peer.record.id], s.peer)) {
      // 刚断开时先重连一次，由平时发起的一方来
      final delay = _dialsFirst(s.peer)
          ? _timing.retry.first
          : _timing.retry.first + _timing.yieldTo;
      _dialLater(s.peer, delay);
    }
    _emit();
  }

  // ── 设备操作 ──────────────────────────────────────────────────

  @override
  Future<bool> syncNow([String? peerId]) async {
    final targets = [
      for (final p in _peers.values)
        if (peerId == null || p.record.id == peerId) p,
    ];
    if (targets.any((p) => p.session == null) && _online) {
      // 用户可能刚开了权限、换了网络
      _problem = null;
      await _browse();
    }
    final results = await Future.wait(targets.map(_syncPeer));
    return results.any((ok) => ok);
  }

  Future<bool> _syncPeer(_Peer p) async {
    if (!_online) return false;
    if (!await _dial(p, visible: true)) {
      p.showConnecting = true;
      _emit();
      final waiter = Completer<void>();
      p.sessionWaiters.add(waiter);
      await waiter.future.timeout(_timing.find, onTimeout: () {});
      p
        ..sessionWaiters.remove(waiter)
        ..showConnecting = false;
      _emit();
    }
    return await p.session?.syncRound() ?? false;
  }

  @override
  Future<bool> connectTo(String peerId, String address) async {
    final p = _peers[peerId];
    final target = parseHostPort(address);
    if (p == null || target == null || !_online) return false;
    final last = parseHostPort(p.record.address ?? '')?.$2;
    p.showConnecting = true;
    _emit();
    try {
      for (final port in {
        if (target.$2 != null) target.$2! else ...{last ?? _port, _port},
      }) {
        if (await _connect(p, target.$1, port)) return true;
      }
      return p.session != null;
    } finally {
      p.showConnecting = false;
      _emit();
    }
  }

  @override
  Future<void> renameSelf(String name) async {
    final profile = _profile;
    if (profile == null || name.trim().isEmpty) return;
    profile.name = cleanName(name);
    await _saveProfile();
    if (_page) _advertisedName = null;
    await _applyNetwork();
    _broadcast();
  }

  @override
  Future<void> renamePeer(String peerId, String name) async {
    final p = _peers[peerId];
    if (p == null) return;
    // 清空就是改回对方自己的名字
    p.record.alias = name.trim().isEmpty ? null : cleanName(name);
    await _saveProfile();
    _emit();
  }

  @override
  Future<void> removePeer(String peerId) async {
    final p = _peers[peerId];
    if (p == null) return;
    await _forget([p]);
  }

  /// 解除配对：先存盘，再断开并通知对方。存不下来就当没发生，免得重启后又连上。
  Future<void> _forget(List<_Peer> peers) async {
    final profile = _profile!;
    for (final p in peers) {
      profile.peers.remove(p.record.id);
    }
    try {
      await _saveProfile();
    } catch (_) {
      for (final p in peers) {
        profile.peers[p.record.id] = p.record;
      }
      rethrow;
    }
    final goodbyes = <Future<void>>[];
    for (final p in peers) {
      _peers.remove(p.record.id);
      p.timer?.cancel();
      final session = p.session;
      if (session != null) {
        session.stop();
        goodbyes.add(session.link.farewell(const {'t': 'bye'}));
      }
    }
    _matchServices();
    _emit();
    await Future.wait(goodbyes);
    await _applyNetwork();
  }

  /// 对方把这台设备移除了
  void _onBye(_PeerSession s) {
    final p = s.peer;
    if (!identical(_peers[p.record.id], p)) return;
    _peers.remove(p.record.id);
    _profile?.peers.remove(p.record.id);
    p.timer?.cancel();
    s.link.close();
    _onPeerGone(p);
    _run('save profile', _saveProfile);
    _matchServices();
    _run('network', _applyNetwork);
  }

  @override
  Future<void> setSyncVault(String peerId, bool value) async {
    final p = _peers[peerId];
    if (p == null) return;
    final old = p.record.syncVault;
    p.record.syncVault = value;
    await _saveSwitch(() => p.record.syncVault = old);
  }

  @override
  Future<void> setSyncClipboard(String peerId, bool value) async {
    final p = _peers[peerId];
    if (p == null) return;
    final old = p.record.syncClipboard;
    p.record.syncClipboard = value;
    await _saveSwitch(() => p.record.syncClipboard = old);
  }

  /// 开关改完后存盘。存不下来就改回去，不能显示已关、实际上还在传。
  Future<void> _saveSwitch(void Function() revert) async {
    try {
      await _saveProfile();
    } catch (_) {
      revert();
      rethrow;
    } finally {
      _broadcast();
      _emit();
    }
  }

  // ── 撤销合并、恢复备份之后 ────────────────────────────────────

  /// 所有设备都解除配对，不只是那一台：还连着的设备会把合并进来的条目又传回来。
  @override
  Future<void> undoFirstMerge() async {
    if (!_vaultReady) return;
    // 过了 7 天的在这里删掉
    await _refreshVaultState();
    if (_undoUntil == null) return;
    await _forget(_peers.values.toList());
    final orphans = await _vault((v) async {
      final icons =
          await v.snapshots.restore(selfId: _profile!.deviceId, now: _now());
      _replicaSuffix = _newSuffix();
      return icons;
    });
    await _deleteUnusedIcons(orphans);
    _onVaultChanged?.call();
    await _refreshVaultState();
  }

  @override
  Future<void> resumeAfterRestore({required bool pushToOthers}) async {
    if (!_vaultReady) return;
    if (!pushToOthers) await _forget(_peers.values.toList());
    await _vault(
      (v) => pushToOthers ? clearSyncPause(v.db) : _restoredOnlyHere(v),
    );
    await _refreshVaultState();
  }

  /// 恢复的内容只用在这台：忘掉版本，和以前的设备再配对时不一样的两份都留
  Future<void> _restoredOnlyHere(_Vault v) async {
    await v.db.transaction(() async {
      await v.snapshots.clear();
      await v.store.resetHistory();
      await clearSyncPause(v.db);
    });
    _replicaSuffix = _newSuffix();
  }

  // ── 两边都改过 ────────────────────────────────────────────────

  @override
  Future<List<ItemConflict>> conflicts() async {
    try {
      return await _vault((v) => v.conflicts.list(_device));
    } on _VaultClosed {
      return const [];
    }
  }

  @override
  Future<bool> resolveConflict(
    ItemConflict conflict,
    ConflictChoice choice,
  ) async {
    final (done, icons) = await _vault((v) async {
      final icons = await v.conflicts.iconsOf(conflict.id);
      return (
        await v.conflicts
            .resolve(conflict.id, conflict.revision, choice, _now()),
        icons,
      );
    });
    if (done) {
      _onVaultChanged?.call();
      await _run('delete icons', () => _deleteUnusedIcons(icons));
    }
    await _refreshVaultState();
    return done;
  }

  // ── 配对（lan_sync_pairing.dart） ─────────────────────────────

  _ShownCode? _code;
  _Pairing? _attempt;

  /// 停在“添加设备”页，等别的设备来连
  bool _page = false;
  int _strangers = 0;
  int _pairingRun = 0;

  @override
  Future<void> startPairing() => _startPairing();
  @override
  Future<void> pairWithCode(String payload) => _pairWithCode(payload);
  @override
  Future<void> pairWithNearby(String nearbyId) => _pairWithNearby(nearbyId);
  @override
  Future<void> confirmPairing() => _confirmPairing();
  @override
  Future<void> confirmMerge({Set<String> delete = const {}}) =>
      _confirmMerge(delete);
  @override
  Future<void> cancelPairing() => _cancelPairing();

  // ── 剪贴板（lan_sync_clipboard.dart） ─────────────────────────

  StreamSubscription<CopiedText>? _copied;
  final _recent = <ClipEntry>[];
  bool _watching = false;
  bool _screenLocked = false;

  /// 最近收发的那一段文字的长度和哈希，和当时的 [_uptime]。可能是密码，不留原文
  (int, int, Duration)? _lastShared;

  @override
  Future<void> setClipboardEnabled(bool value) => _setClipboardEnabled(value);
  @override
  Future<void> setSkipConcealed(bool value) => _setSkipConcealed(value);
  @override
  void clearClipboardHistory() => _clearRecent();
  @override
  Future<SendResult> sendText(
    String text, {
    String? peerId,
    bool sensitive = false,
  }) =>
      _sendText(text, peerId: peerId, sensitive: sensitive);

  /// 电脑系统锁屏时停止收发剪贴板，密码库自己锁定时不停
  void setScreenLocked(bool value) {
    if (_screenLocked == value) return;
    _screenLocked = value;
    _broadcast();
    _emit();
    if (value || !_online) return;
    // 多半刚睡醒：手上的连接可能早断了，没连上的也不用等到下次重试
    for (final p in _peers.values) {
      p.session?.link.probe();
      p.failures = 0;
      _dialLater(p, Duration.zero);
    }
  }
}

// ── 地址 ─────────────────────────────────────────────────────────

/// `192.168.1.8`、`192.168.1.8:51234`、`fe80::1%en0`、`[fe80::1]:51234`
(String, int?)? parseHostPort(String text) {
  final s = text.trim();
  if (s.isEmpty || s.length > 255 || s.contains(RegExp(r'[\s/@]'))) return null;
  int? port(String raw) {
    final p = int.tryParse(raw);
    return p != null && p > 0 && p < 65536 ? p : null;
  }

  if (s.startsWith('[')) {
    final end = s.indexOf(']');
    if (end < 2) return null;
    final host = s.substring(1, end);
    final rest = s.substring(end + 1);
    if (rest.isEmpty) return (host, null);
    final p = rest.startsWith(':') ? port(rest.substring(1)) : null;
    return p == null ? null : (host, p);
  }
  final colons = ':'.allMatches(s).length;
  if (colons != 1) return (s, null);
  final at = s.indexOf(':');
  final p = port(s.substring(at + 1));
  return at == 0 || p == null ? null : (s.substring(0, at), p);
}

String formatHostPort(String host, int port) {
  // 监听 IPv6 时，IPv4 的来源会写成 ::ffff:192.168.1.8
  final h = host.startsWith('::ffff:') && host.contains('.')
      ? host.substring(7)
      : host;
  return h.contains(':') ? '[$h]:$port' : '$h:$port';
}

/// 写进二维码的本机地址：Wi-Fi、网线在前，VPN 之类的在后
Future<List<InternetAddress>> lanAddresses() async {
  final interfaces = await NetworkInterface.list(
    type: InternetAddressType.IPv4,
  );
  int rank(NetworkInterface i) =>
      RegExp('^(en|eth|wlan|wl|Wi-Fi|Ethernet)').hasMatch(i.name) ? 0 : 1;
  final sorted = interfaces..sort((a, b) => rank(a).compareTo(rank(b)));
  return [for (final i in sorted) ...i.addresses];
}
