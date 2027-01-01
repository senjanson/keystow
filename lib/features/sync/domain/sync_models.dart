import 'package:flutter/foundation.dart';

/// 界面和同步服务之间的接口。界面只用这里的类型，不直接碰网络和数据库。

enum DevicePlatform {
  macos,
  ios,
  android,
  windows,
  linux;

  bool get isDesktop => this == macos || this == windows || this == linux;

  static DevicePlatform parse(String s) =>
      values.firstWhere((p) => p.name == s, orElse: () => linux);
}

enum PeerLink {
  /// 不在这个网络，或者对方没打开
  offline,
  connecting,
  connected,

  /// 连上了，但对方的密码库锁着，只能传剪贴板
  peerLocked,

  /// 对方版本太旧，要更新对方
  peerTooOld,

  /// 自己版本太旧
  selfTooOld,
}

/// 已配对的设备
@immutable
class PeerDevice {
  const PeerDevice({
    required this.id,
    required this.name,
    required this.platform,
    required this.pairedAt,
    this.link = PeerLink.offline,
    this.syncing = false,
    this.lastSyncAt,
    this.lastReceived = 0,
    this.lastSent = 0,
    this.syncVault = true,
    this.peerSyncVault = true,
    this.syncClipboard = false,
  });

  final String id;
  final String name;
  final DevicePlatform platform;
  final DateTime pairedAt;
  final PeerLink link;
  final bool syncing;
  final DateTime? lastSyncAt;

  /// 最近一次有内容的同步，收到、发出几条改动
  final int lastReceived;
  final int lastSent;

  /// 这台设备上的两个开关
  final bool syncVault;
  final bool syncClipboard;

  /// 对方愿不愿意同步密码库。没连上、对方锁着时不知道，按愿意算
  final bool peerSyncVault;

  /// 两边都开着密码库同步。有一边关了，改动就不会传过去，不能说“已同步”
  bool get sharesVault => syncVault && peerSyncVault;

  bool get online => link == PeerLink.connected || link == PeerLink.peerLocked;
}

/// 附近还没配对的电脑，正停在“添加设备”页时才会广播自己的名字
@immutable
class NearbyDevice {
  const NearbyDevice({
    required this.id,
    required this.name,
    required this.platform,
  });

  final String id;
  final String name;
  final DevicePlatform platform;
}

enum SyncProblem {
  /// 系统没给“本地网络”权限
  noPermission,

  /// 端口打不开、系统的发现服务出错
  unavailable,
}

@immutable
class SyncState {
  const SyncState({
    this.enabled = false,
    this.selfName = '',
    this.selfPlatform = DevicePlatform.macos,
    this.peers = const [],
    this.nearby = const [],
    this.problem,
    this.conflicts = 0,
    this.conflictsRevision = '',
    this.undoUntil,
    this.paused = false,
  });

  /// 有已配对的设备，或者正在配对。都没有时不监听、不广播
  final bool enabled;
  final String selfName;
  final DevicePlatform selfPlatform;
  final List<PeerDevice> peers;
  final List<NearbyDevice> nearby;
  final SyncProblem? problem;

  /// 两边都改过、还没选的条目数
  final int conflicts;

  /// 冲突的内容变了它就变，条数没变时靠它知道要重新读
  final String conflictsRevision;

  /// 第一次合并可以撤销到什么时候；没有可撤销的是 null
  final DateTime? undoUntil;

  /// 从备份恢复后暂停，等用户选用哪边的
  final bool paused;
}

// ── 配对 ─────────────────────────────────────────────────────────

sealed class PairingState {
  const PairingState();
}

class PairingIdle extends PairingState {
  const PairingIdle();
}

/// 电脑：显示二维码，等手机扫
class PairingShowCode extends PairingState {
  const PairingShowCode({required this.payload, required this.expiresAt});

  /// 二维码内容
  final String payload;
  final DateTime expiresAt;
}

class PairingConnecting extends PairingState {
  const PairingConnecting({this.peerName});
  final String? peerName;
}

/// 扫码后确认，扫的一方和显示二维码的一方都要。确认前要重新验证身份
class PairingConfirmScan extends PairingState {
  const PairingConfirmScan({
    required this.peerName,
    required this.platform,
    required this.code,
  });
  final String peerName;
  final DevicePlatform platform;

  /// 两边显示的同一个 6 位数字，设备同名时用来认
  final String code;
}

/// 电脑和电脑：核对数字
class PairingConfirmCode extends PairingState {
  const PairingConfirmCode({
    required this.peerName,
    required this.platform,
    required this.code,
    this.waitingForPeer = false,
  });
  final String peerName;
  final DevicePlatform platform;

  /// 6 位数字
  final String code;

  /// 自己点过“一样”了，等对方点
  final bool waitingForPeer;
}

/// 自己确认过了，等对方确认，或者等对方选要不要合并
class PairingWaiting extends PairingState {
  const PairingWaiting({required this.peerName, this.code});
  final String peerName;

  /// 扫码配对时接着显示，对方确认时要对着看；没有就是不用核对
  final String? code;
}

/// 合并前的预览
class PairingPreview extends PairingState {
  const PairingPreview({required this.peerName, required this.preview});
  final String peerName;
  final MergePreview preview;
}

class PairingMerging extends PairingState {
  const PairingMerging({required this.peerName});
  final String peerName;
}

class PairingDone extends PairingState {
  const PairingDone({required this.peerId, required this.peerName});
  final String peerId;
  final String peerName;
}

enum PairingError {
  /// 二维码不是 Keystow 的
  badCode,

  /// 二维码过期或用过了
  expired,

  /// 连不上：不在同一个网络，或者路由器把设备隔开了
  unreachable,

  /// 数字不一样、对方取消、身份验证没过。这时还没传过数据
  rejected,

  /// 两边都确认过，合并前对方取消或者断开了。数据传过去做了预览，没有保存
  notMerged,

  /// 恢复备份后还没选其他设备要不要跟着改
  paused,
  peerTooOld,
  selfTooOld,
  noPermission,

  /// Linux 的系统钥匙环锁着或者没有，存不了配对用的密钥
  keyring,
  failed,
}

class PairingFailed extends PairingState {
  const PairingFailed(this.error, {this.peerName});
  final PairingError error;
  final String? peerName;
}

@immutable
class MergePreview {
  const MergePreview({
    required this.localTotal,
    required this.remoteTotal,
    required this.onlyLocal,
    required this.onlyRemote,
    required this.same,
    this.similar = const [],
    this.removed = const [],
  });

  final int localTotal;
  final int remoteTotal;

  /// 只有一边有的。不含 [removed]
  final int onlyLocal;
  final int onlyRemote;

  /// 标题、网址、用户名、密码全相同，合成一条
  final int same;

  /// 不完全相同，两条都会留下
  final List<SimilarItem> similar;

  /// 一边删过、另一边还在用的，合并前让用户选
  final List<RemovedItem> removed;

  /// [delete] 是选了删除的那些，其余都保留
  MergeCounts counts([Set<String> delete = const {}]) {
    final kept = [
      for (final r in removed)
        if (!delete.contains(r.id)) r,
    ];
    final back = kept.where((r) => r.here).length;
    return (
      gainLocal: onlyRemote + back,
      gainRemote: onlyLocal + kept.length - back,
      total: same + onlyLocal + onlyRemote + kept.length,
    );
  }
}

/// 合并后这台、对方各新增几条，一共几条
typedef MergeCounts = ({int gainLocal, int gainRemote, int total});

/// 一边删过（移进废纸篓或者彻底删除）、另一边还在用的条目
@immutable
class RemovedItem {
  const RemovedItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.here,
  });
  final String id;
  final String title;
  final String? subtitle;

  /// 在这台设备上删的；否则是在对方那边删的
  final bool here;
}

enum SimilarDiff {
  password,
  website,
  username,

  /// 这几项都相同，备注、验证码密钥之类的不同
  other,
}

@immutable
class SimilarItem {
  const SimilarItem({
    required this.localId,
    required this.title,
    required this.subtitle,
    required this.diff,
  });
  final String localId;
  final String title;
  final String? subtitle;
  final SimilarDiff diff;
}

// ── 两边都改过 ───────────────────────────────────────────────────

@immutable
class ConflictField {
  const ConflictField(this.key, this.value);

  /// 字段名：title / username / password / urls / notes / totp / 自定义字段用
  /// `custom:名称`。界面负责翻译
  final String key;
  final String value;
}

@immutable
class ConflictVersion {
  const ConflictVersion({
    required this.deviceName,
    required this.isSelf,
    required this.platform,
    required this.updatedAt,
    required this.fields,
  });
  final String? deviceName;
  final bool isSelf;
  final DevicePlatform? platform;
  final DateTime updatedAt;

  /// 只有和另一份不一样的字段
  final List<ConflictField> fields;
}

@immutable
class ItemConflict {
  const ItemConflict({
    required this.id,
    required this.itemId,
    required this.title,
    required this.current,
    required this.other,
    required this.revision,
  });
  final String id;
  final String itemId;
  final String title;

  /// 条目现在内容的指纹。选的时候内容又变了就对不上
  final String revision;

  /// 现在用的
  final ConflictVersion current;

  /// 没被采用的
  final ConflictVersion other;
}

enum ConflictChoice { keepCurrent, useOther, keepBoth }

// ── 剪贴板 ───────────────────────────────────────────────────────

@immutable
class ClipEntry {
  const ClipEntry({
    required this.text,
    required this.deviceName,
    required this.isSelf,
    required this.platform,
    required this.at,
  });
  final String text;
  final String deviceName;
  final bool isSelf;
  final DevicePlatform platform;
  final DateTime at;
}

/// 对方剪贴板最多多大
const maxClipBytes = 100 * 1024;

@immutable
class ClipboardSyncState {
  const ClipboardSyncState({
    this.enabled = false,
    this.skipConcealed = true,
    this.recent = const [],
    this.blockedBySystem = false,
  });

  final bool enabled;

  /// 跳过其他密码管理器标记为隐藏的内容
  final bool skipConcealed;

  /// 最新的在前，最多 20 条，只在内存里
  final List<ClipEntry> recent;

  /// 系统不让后台读剪贴板
  final bool blockedBySystem;
}

enum SendResult {
  sent,
  tooLong,
  empty,
  offline,

  /// 这台设备没开和对方的剪贴板同步
  clipboardOffHere,

  /// 对方没开，或者电脑锁着屏幕
  clipboardOffThere,

  /// 对方是手机，密码库锁着
  peerLocked,
}

// ── 服务 ─────────────────────────────────────────────────────────

abstract interface class SyncService {
  ValueListenable<SyncState> get state;
  ValueListenable<PairingState> get pairing;
  ValueListenable<ClipboardSyncState> get clipboard;

  /// 立即同步；离线时重新找一次。返回时已经同步完，连不上返回 false
  Future<bool> syncNow([String? peerId]);

  /// 自动发现找不到时，用户手动输入 `192.168.1.8` 或 `192.168.1.8:51234`
  Future<bool> connectTo(String peerId, String address);

  Future<void> renameSelf(String name);
  Future<void> renamePeer(String peerId, String name);
  Future<void> removePeer(String peerId);
  Future<void> setSyncVault(String peerId, bool value);
  Future<void> setSyncClipboard(String peerId, bool value);

  /// 电脑：进入“添加设备”页时调用，显示二维码并让附近的电脑看见自己
  Future<void> startPairing();

  /// 手机：扫到二维码
  Future<void> pairWithCode(String payload);

  /// 电脑：选了附近的一台
  Future<void> pairWithNearby(String nearbyId);

  /// 确认配对（扫码确认、数字一样）。调用前界面已经验证过主密码或指纹
  Future<void> confirmPairing();

  /// 预览之后开始合并。[delete] 是 [MergePreview.removed] 里选了删除的，放进两边的
  /// 废纸篓；没选的都保留
  Future<void> confirmMerge({Set<String> delete = const {}});

  /// 取消、数字不一样、关掉页面
  Future<void> cancelPairing();

  /// 撤销第一次合并：恢复快照并解除配对
  Future<void> undoFirstMerge();

  /// 恢复备份后：true 用恢复的内容更新其他设备，false 只恢复这台（解除全部配对）
  Future<void> resumeAfterRestore({required bool pushToOthers});

  Future<List<ItemConflict>> conflicts();

  /// 返回 false 表示条目在 [conflict] 读出来之后又变了，什么都没改，要让用户重新选
  Future<bool> resolveConflict(ItemConflict conflict, ConflictChoice choice);

  Future<void> setClipboardEnabled(bool value);
  Future<void> setSkipConcealed(bool value);
  void clearClipboardHistory();

  /// 手机的“粘贴并发送”、从条目发送。[sensitive] 时对方 30 秒后清除，不进最近记录。
  /// [peerId] 为空时发给所有在线并开了剪贴板的设备
  Future<SendResult> sendText(
    String text, {
    String? peerId,
    bool sensitive = false,
  });
}
