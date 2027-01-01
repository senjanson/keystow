import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:password_vault/features/sync/domain/sync_models.dart';
import 'package:password_vault/features/sync/providers/sync_providers.dart';

/// 假的同步服务：状态直接赋值，方法调用按顺序记在 [calls] 里。
///
/// ```dart
/// final sync = FakeSyncService(state: FakeSync.twoPeers());
/// ProviderScope(overrides: sync.overrides, child: …);
/// sync.pairing.value = FakeSync.preview();
/// expect(sync.calls, ['startPairing', 'cancelPairing']);
/// ```
class FakeSyncService implements SyncService {
  FakeSyncService({
    SyncState? state,
    PairingState pairing = const PairingIdle(),
    ClipboardSyncState clipboard = const ClipboardSyncState(),
    List<ItemConflict> conflicts = const [],
  })  : state = ValueNotifier(
          state ?? FakeSync.unpaired(conflicts: conflicts.length),
        ),
        pairing = ValueNotifier(pairing),
        clipboard = ValueNotifier(clipboard),
        conflictList = [...conflicts];

  @override
  final ValueNotifier<SyncState> state;
  @override
  final ValueNotifier<PairingState> pairing;
  @override
  final ValueNotifier<ClipboardSyncState> clipboard;

  /// [conflicts] 返回的内容；[resolveConflict] 会从里面去掉一条
  final List<ItemConflict> conflictList;

  /// 调用记录，形如 `renamePeer(mac, 书房)`；没有参数时只有方法名
  final List<String> calls = [];

  /// 各方法的返回值，测试里直接改
  bool syncResult = true;
  bool connectResult = true;
  SendResult sendResult = SendResult.sent;

  /// 发给某一台时的结果，没写的用 [sendResult]
  final Map<String, SendResult> sendResults = {};

  /// 调用 [startPairing] 后显示的状态；null 时不变
  PairingState? onStartPairing;

  /// 每次开始配对各显示什么，用完后按 [onStartPairing]
  final List<PairingState> startQueue = [];

  /// 不为 null 时，[resumeAfterRestore] 等它完成
  Completer<void>? resumeGate;

  /// 不为 null 时，下一次方法调用抛出它（只抛一次）
  Object? nextError;

  List<Override> get overrides => [syncServiceProvider.overrideWithValue(this)];

  void _log(String name, [List<Object?> args = const []]) {
    calls.add(args.isEmpty ? name : '$name(${args.join(', ')})');
    final e = nextError;
    if (e != null) {
      nextError = null;
      throw e;
    }
  }

  void _updatePeer(String id, PeerDevice Function(PeerDevice) f) {
    state.value = state.value.copyWith(
      peers: [for (final p in state.value.peers) p.id == id ? f(p) : p],
    );
  }

  @override
  Future<bool> syncNow([String? peerId]) async {
    _log('syncNow', [if (peerId != null) peerId]);
    return syncResult;
  }

  @override
  Future<bool> connectTo(String peerId, String address) async {
    _log('connectTo', [peerId, address]);
    return connectResult;
  }

  @override
  Future<void> renameSelf(String name) async {
    _log('renameSelf', [name]);
    state.value = state.value.copyWith(selfName: name);
  }

  @override
  Future<void> renamePeer(String peerId, String name) async {
    _log('renamePeer', [peerId, name]);
    _updatePeer(peerId, (p) => p.copyWith(name: name));
  }

  @override
  Future<void> removePeer(String peerId) async {
    _log('removePeer', [peerId]);
    state.value = state.value.copyWith(
      peers: [
        for (final p in state.value.peers)
          if (p.id != peerId) p,
      ],
    );
  }

  @override
  Future<void> setSyncVault(String peerId, bool value) async {
    _log('setSyncVault', [peerId, value]);
    _updatePeer(peerId, (p) => p.copyWith(syncVault: value));
  }

  @override
  Future<void> setSyncClipboard(String peerId, bool value) async {
    _log('setSyncClipboard', [peerId, value]);
    _updatePeer(peerId, (p) => p.copyWith(syncClipboard: value));
  }

  @override
  Future<void> startPairing() async {
    _log('startPairing');
    final next = startQueue.isEmpty ? onStartPairing : startQueue.removeAt(0);
    if (next != null) pairing.value = next;
  }

  @override
  Future<void> pairWithCode(String payload) async =>
      _log('pairWithCode', [payload]);

  @override
  Future<void> pairWithNearby(String nearbyId) async =>
      _log('pairWithNearby', [nearbyId]);

  @override
  Future<void> confirmPairing() async => _log('confirmPairing');

  @override
  Future<void> confirmMerge({Set<String> delete = const {}}) async =>
      _log('confirmMerge', [...delete]);

  @override
  Future<void> cancelPairing() async {
    _log('cancelPairing');
    pairing.value = const PairingIdle();
  }

  @override
  Future<void> undoFirstMerge() async {
    _log('undoFirstMerge');
    state.value = state.value.copyWith(clearUndo: true, peers: const []);
  }

  @override
  Future<void> resumeAfterRestore({required bool pushToOthers}) async {
    _log('resumeAfterRestore', [pushToOthers]);
    await resumeGate?.future;
    state.value = state.value.copyWith(
      paused: false,
      peers: pushToOthers ? null : const [],
    );
  }

  @override
  Future<List<ItemConflict>> conflicts() async => [...conflictList];

  @override
  Future<bool> resolveConflict(
    ItemConflict conflict,
    ConflictChoice choice,
  ) async {
    _log('resolveConflict', [conflict.id, choice.name]);
    final now = conflictList.where((c) => c.id == conflict.id).firstOrNull;
    if (now != null && now.revision != conflict.revision) return false;
    conflictList.removeWhere((c) => c.id == conflict.id);
    state.value = state.value.copyWith(conflicts: conflictList.length);
    return true;
  }

  @override
  Future<void> setClipboardEnabled(bool value) async {
    _log('setClipboardEnabled', [value]);
    clipboard.value = clipboard.value.copyWith(enabled: value);
  }

  @override
  Future<void> setSkipConcealed(bool value) async {
    _log('setSkipConcealed', [value]);
    clipboard.value = clipboard.value.copyWith(skipConcealed: value);
  }

  @override
  void clearClipboardHistory() {
    _log('clearClipboardHistory');
    clipboard.value = clipboard.value.copyWith(recent: const []);
  }

  @override
  Future<SendResult> sendText(
    String text, {
    String? peerId,
    bool sensitive = false,
  }) async {
    _log('sendText', [text, peerId, sensitive]);
    return sendResults[peerId] ?? sendResult;
  }
}

/// 现成数据。时间都相对 [now]，不传就是当前时间。
abstract final class FakeSync {
  // ── 设备 ──

  static SyncState unpaired({
    DevicePlatform self = DevicePlatform.macos,
    bool nearby = false,
    int conflicts = 0,
    SyncProblem? problem,
  }) =>
      SyncState(
        selfName: self.isDesktop ? 'MacBook' : 'iPhone',
        selfPlatform: self,
        nearby: nearby ? const [nearbyMac] : const [],
        conflicts: conflicts,
        problem: problem,
      );

  /// 一台在线、一台离线
  static SyncState twoPeers({
    DevicePlatform self = DevicePlatform.macos,
    bool nearby = false,
    int conflicts = 0,
    SyncProblem? problem,
    DateTime? undoUntil,
    bool paused = false,
    DateTime? now,
  }) =>
      SyncState(
        enabled: true,
        selfName: self.isDesktop ? 'MacBook' : 'iPhone',
        selfPlatform: self,
        peers: [
          self.isDesktop ? phone(now: now) : macbook(now: now),
          offlinePc(now: now),
        ],
        nearby: nearby ? const [nearbyMac] : const [],
        conflicts: conflicts,
        problem: problem,
        undoUntil: undoUntil,
        paused: paused,
      );

  static const nearbyMac = NearbyDevice(
    id: 'nearby-mini',
    name: 'Mac mini',
    platform: DevicePlatform.macos,
  );

  static PeerDevice phone({
    PeerLink link = PeerLink.connected,
    bool syncing = false,
    DateTime? now,
  }) =>
      PeerDevice(
        id: 'phone',
        name: 'iPhone',
        platform: DevicePlatform.ios,
        pairedAt: _ago(now, const Duration(days: 12)),
        link: link,
        syncing: syncing,
        lastSyncAt: _ago(now, const Duration(minutes: 2)),
        lastReceived: 3,
        lastSent: 1,
        syncClipboard: true,
      );

  static PeerDevice macbook({
    PeerLink link = PeerLink.connected,
    bool syncing = false,
    DateTime? now,
  }) =>
      PeerDevice(
        id: 'mac',
        name: 'MacBook',
        platform: DevicePlatform.macos,
        pairedAt: _ago(now, const Duration(days: 12)),
        link: link,
        syncing: syncing,
        lastSyncAt: _ago(now, const Duration(minutes: 2)),
        lastReceived: 3,
        lastSent: 1,
        syncClipboard: true,
      );

  static PeerDevice offlinePc({DateTime? now}) => PeerDevice(
        id: 'pc',
        name: 'ThinkPad',
        platform: DevicePlatform.windows,
        pairedAt: _ago(now, const Duration(days: 30)),
        lastSyncAt: _ago(now, const Duration(days: 1)),
        lastReceived: 0,
        lastSent: 5,
      );

  // ── 配对各阶段 ──

  static const payload =
      'keystow://pair?v=1&k=3q2-7wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
      '&s=AAECAwQFBgcICQoLDA0ODw&a=192.168.1.8:51234';

  static PairingShowCode showCode({
    Duration left = const Duration(seconds: 107),
    DateTime? now,
  }) =>
      PairingShowCode(
        payload: payload,
        expiresAt: (now ?? DateTime.now()).add(left),
      );

  static const connecting = PairingConnecting(peerName: 'Mac mini');
  static const confirmScan = PairingConfirmScan(
    peerName: 'MacBook',
    platform: DevicePlatform.macos,
    code: '482913',
  );
  static const confirmCode = PairingConfirmCode(
    peerName: 'Mac mini',
    platform: DevicePlatform.macos,
    code: '482913',
  );
  static const confirmCodeWaiting = PairingConfirmCode(
    peerName: 'Mac mini',
    platform: DevicePlatform.macos,
    code: '482913',
    waitingForPeer: true,
  );
  static const waiting = PairingWaiting(peerName: 'iPhone');
  static const waitingCode = PairingWaiting(peerName: 'iPhone', code: '482913');
  static const merging = PairingMerging(peerName: 'iPhone');
  static const done = PairingDone(peerId: 'phone', peerName: 'iPhone');

  /// 一边删过、另一边还在用的：一条在这台删的，一条在对方那里删的
  static const removed = [
    RemovedItem(
      id: 'bank',
      title: '招商银行',
      subtitle: 'asen@example.com',
      here: false,
    ),
    RemovedItem(id: 'forum', title: 'Old Forum', subtitle: 'asen', here: true),
  ];

  static PairingPreview preview({
    String peerName = 'iPhone',
    List<RemovedItem> removed = const [],
  }) =>
      PairingPreview(
        peerName: peerName,
        preview: MergePreview(
          removed: removed,
          localTotal: 86,
          remoteTotal: 112,
          onlyLocal: 14,
          onlyRemote: 40,
          same: 72,
          similar: const [
            SimilarItem(
              localId: 'gh',
              title: 'GitHub',
              subtitle: 'asen',
              diff: SimilarDiff.password,
            ),
            SimilarItem(
              localId: 'nf',
              title: 'Netflix',
              subtitle: 'family@example.com',
              diff: SimilarDiff.website,
            ),
            SimilarItem(
              localId: 'st',
              title: 'Steam',
              subtitle: 'asen',
              diff: SimilarDiff.other,
            ),
          ],
        ),
      );

  // ── 两边都改过 ──

  static List<ItemConflict> conflicts({DateTime? now}) => [
        ItemConflict(
          id: 'c1',
          revision: 'r1',
          itemId: 'gh',
          title: 'GitHub',
          current: ConflictVersion(
            deviceName: 'iPhone',
            isSelf: false,
            platform: DevicePlatform.ios,
            updatedAt: _ago(now, const Duration(minutes: 5)),
            fields: const [
              ConflictField('password', 'Vq7!mZ2p@Lk9xT4c'),
              ConflictField('notes', '换了新密码'),
            ],
          ),
          other: ConflictVersion(
            deviceName: 'MacBook',
            isSelf: true,
            platform: DevicePlatform.macos,
            updatedAt: _ago(now, const Duration(minutes: 26)),
            fields: const [
              ConflictField('password', 'hT3#wR8n\$Yd5sB1f'),
              ConflictField('notes', ''),
            ],
          ),
        ),
        ItemConflict(
          id: 'c2',
          revision: 'r1',
          itemId: 'wifi',
          title: '家里的 Wi-Fi',
          current: ConflictVersion(
            deviceName: 'MacBook',
            isSelf: true,
            platform: DevicePlatform.macos,
            updatedAt: _ago(now, const Duration(hours: 3)),
            fields: const [ConflictField('username', 'home-5G')],
          ),
          other: ConflictVersion(
            deviceName: 'iPhone',
            isSelf: false,
            platform: DevicePlatform.ios,
            updatedAt: _ago(now, const Duration(hours: 4)),
            fields: const [ConflictField('username', 'home')],
          ),
        ),
      ];

  // ── 剪贴板 ──

  static ClipboardSyncState clips({
    bool enabled = true,
    bool blockedBySystem = false,
    DateTime? now,
  }) =>
      ClipboardSyncState(
        enabled: enabled,
        blockedBySystem: blockedBySystem,
        recent: [
          ClipEntry(
            text: '下午三点在二楼会议室碰一下，带上合同。',
            deviceName: 'iPhone',
            isSelf: false,
            platform: DevicePlatform.ios,
            at: _ago(now, const Duration(minutes: 1)),
          ),
          ClipEntry(
            text: 'https://docs.flutter.dev/platform-integration/macos',
            deviceName: 'MacBook',
            isSelf: true,
            platform: DevicePlatform.macos,
            at: _ago(now, const Duration(minutes: 18)),
          ),
          ClipEntry(
            text: 'SF1390284756120',
            deviceName: 'iPhone',
            isSelf: false,
            platform: DevicePlatform.ios,
            at: _ago(now, const Duration(hours: 2)),
          ),
        ],
      );

  static DateTime _ago(DateTime? now, Duration d) =>
      (now ?? DateTime.now()).subtract(d);
}

extension FakeSyncStateCopy on SyncState {
  SyncState copyWith({
    bool? enabled,
    String? selfName,
    List<PeerDevice>? peers,
    List<NearbyDevice>? nearby,
    SyncProblem? problem,
    int? conflicts,
    String? conflictsRevision,
    bool clearUndo = false,
    bool? paused,
  }) =>
      SyncState(
        enabled: enabled ?? this.enabled,
        selfName: selfName ?? this.selfName,
        selfPlatform: selfPlatform,
        peers: peers ?? this.peers,
        nearby: nearby ?? this.nearby,
        problem: problem ?? this.problem,
        conflicts: conflicts ?? this.conflicts,
        conflictsRevision: conflictsRevision ?? this.conflictsRevision,
        undoUntil: clearUndo ? null : undoUntil,
        paused: paused ?? this.paused,
      );
}

extension FakePeerCopy on PeerDevice {
  PeerDevice copyWith({
    String? id,
    String? name,
    DateTime? pairedAt,
    PeerLink? link,
    bool? syncing,
    bool? syncVault,
    bool? peerSyncVault,
    bool? syncClipboard,
  }) =>
      PeerDevice(
        id: id ?? this.id,
        name: name ?? this.name,
        platform: platform,
        pairedAt: pairedAt ?? this.pairedAt,
        link: link ?? this.link,
        syncing: syncing ?? this.syncing,
        lastSyncAt: lastSyncAt,
        lastReceived: lastReceived,
        lastSent: lastSent,
        syncVault: syncVault ?? this.syncVault,
        peerSyncVault: peerSyncVault ?? this.peerSyncVault,
        syncClipboard: syncClipboard ?? this.syncClipboard,
      );
}

extension FakeClipCopy on ClipboardSyncState {
  ClipboardSyncState copyWith({
    bool? enabled,
    bool? skipConcealed,
    List<ClipEntry>? recent,
    bool? blockedBySystem,
  }) =>
      ClipboardSyncState(
        enabled: enabled ?? this.enabled,
        skipConcealed: skipConcealed ?? this.skipConcealed,
        recent: recent ?? this.recent,
        blockedBySystem: blockedBySystem ?? this.blockedBySystem,
      );
}
