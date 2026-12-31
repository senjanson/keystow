import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../settings/presentation/backup_format.dart' show dateLocaleTag;
import '../domain/sync_models.dart';

/// 同步界面共用的文案换算，手机和电脑都用。

/// “刚刚”“5 分钟前”“今天 14:20”“昨天 18:20”“12月3日 09:05”，跨年写完整日期。
String syncTimeText(BuildContext context, DateTime time, {DateTime? now}) {
  final loc = AppLocalizations.of(context);
  final at = time.toLocal();
  final current = (now ?? DateTime.now()).toLocal();
  final minutes = current.difference(at).inMinutes;
  // 对方的时钟可能快一点，算出来在未来的也当刚刚
  if (minutes < 1) return loc.vaultDetailTimeJustNow;
  if (minutes < 60) return loc.vaultDetailTimeMinutesAgo(minutes);
  final clock = _format(context, at, (tag) => DateFormat.Hm(tag));
  bool sameDay(DateTime d) =>
      d.year == at.year && d.month == at.month && d.day == at.day;
  if (sameDay(current)) return loc.syncTimeToday(clock);
  if (sameDay(DateTime(current.year, current.month, current.day - 1))) {
    return loc.syncTimeYesterday(clock);
  }
  return at.year == current.year
      ? _format(context, at, (tag) => DateFormat.MMMd(tag).add_Hm())
      : syncDateText(context, at);
}

/// 只有日期，例如“2027年3月2日”。
String syncDateText(BuildContext context, DateTime time) =>
    _format(context, time.toLocal(), DateFormat.yMMMd);

String _format(
  BuildContext context,
  DateTime at,
  DateFormat Function(String tag) format,
) {
  try {
    return (format(dateLocaleTag(Localizations.localeOf(context)))
          ..useNativeDigits = false)
        .format(at);
  } catch (_) {
    // 没有这个语言的日期数据
    return format('en').format(at);
  }
}

/// 只说连接状态：“已连接”“不在这个网络”。
String peerLinkText(AppLocalizations loc, PeerLink link) => switch (link) {
      PeerLink.offline => loc.syncLinkOffline,
      PeerLink.connecting => loc.syncLinkConnecting,
      PeerLink.connected => loc.syncLinkConnected,
      PeerLink.peerLocked => loc.syncLinkPeerLocked,
      PeerLink.peerTooOld => loc.syncLinkPeerTooOld,
      PeerLink.selfTooOld => loc.syncLinkSelfTooOld,
    };

/// 连接状态加最近一次同步：“已连接，刚刚同步”“不在这个网络，昨天 18:20 同步过”。
String peerStatusText(BuildContext context, PeerDevice peer, {DateTime? now}) {
  final loc = AppLocalizations.of(context);
  if (peer.syncing) return loc.syncLinkSyncing;
  final link = peerLinkText(loc, peer.link);
  final last = peer.lastSyncAt;
  // 状态本身就要用户处理的，不再接一句时间
  if (last == null ||
      peer.link == PeerLink.peerTooOld ||
      peer.link == PeerLink.selfTooOld) {
    return link;
  }
  final minutes = (now ?? DateTime.now()).difference(last).inMinutes;
  final time = syncTimeText(context, last, now: now);
  return loc.syncJoin(
    link,
    minutes < 1
        ? loc.syncedJustNow
        : minutes < 60
            ? loc.syncedAgo(time)
            : loc.syncedAt(time),
  );
}

/// 不能同步时说明原因和下一步，能同步时是 null。
String? peerHintText(AppLocalizations loc, PeerDevice peer) =>
    switch (peer.link) {
      PeerLink.connected || PeerLink.connecting => null,
      PeerLink.offline => loc.syncHintOffline(peer.name),
      PeerLink.peerLocked => loc.syncHintPeerLocked(peer.name),
      PeerLink.peerTooOld => loc.syncHintPeerTooOld(peer.name),
      PeerLink.selfTooOld => loc.syncHintSelfTooOld,
    };

/// 配对失败的标题和下一步。
({String title, String body}) pairingErrorText(
  AppLocalizations loc,
  PairingFailed failed,
) {
  final name = failed.peerName ?? loc.syncUnnamedDevice;
  return switch (failed.error) {
    PairingError.badCode => (
        title: loc.syncErrBadCodeTitle,
        body: loc.syncErrBadCodeBody,
      ),
    PairingError.expired => (
        title: loc.syncErrExpiredTitle,
        body: loc.syncErrExpiredBody,
      ),
    PairingError.unreachable => (
        title: loc.syncErrUnreachableTitle(name),
        body: loc.syncErrUnreachableBody,
      ),
    PairingError.rejected => (
        title: loc.syncErrRejectedTitle,
        body: loc.syncErrRejectedBody(name),
      ),
    PairingError.peerTooOld => (
        title: loc.syncErrPeerTooOldTitle,
        body: loc.syncHintPeerTooOld(name),
      ),
    PairingError.selfTooOld => (
        title: loc.syncErrSelfTooOldTitle,
        body: loc.syncHintSelfTooOld,
      ),
    PairingError.noPermission => (
        title: loc.syncErrNoPermissionTitle,
        body: loc.syncErrNoPermissionBody,
      ),
    PairingError.keyring => (
        title: loc.syncErrKeyringTitle,
        body: loc.syncErrKeyringBody,
      ),
    PairingError.failed => (
        title: loc.syncErrFailedTitle,
        body: loc.syncErrFailedBody,
      ),
  };
}

/// 发送失败的说明；发出去了是 null，由界面自己写发给了谁。
String? sendErrorText(AppLocalizations loc, SendResult result, String name) =>
    switch (result) {
      SendResult.sent => null,
      SendResult.tooLong => loc.syncSendTooLong,
      SendResult.empty => loc.syncSendEmpty,
      SendResult.offline => loc.syncSendOffline,
      SendResult.clipboardOffHere =>
        loc.syncSendOffHere(name, loc.syncClipboardSwitch),
      SendResult.clipboardOffThere =>
        loc.syncSendOffThere(name, loc.syncClipboardSwitch),
      SendResult.peerLocked => loc.syncSendPeerLocked(name),
    };

/// 几个设备名连成一句：“MacBook、办公室 PC”。
String deviceNames(AppLocalizations loc, Iterable<PeerDevice> peers) =>
    peers.map((p) => p.name).join(loc.syncNameSeparator);

/// 手动输入的地址：`192.168.1.8` 或 `192.168.1.8:51234`。返回去掉空格、标点换成半角的
/// 写法，格式不对时返回 null。
String? parseSyncAddress(String input) {
  final text = input
      .replaceAll(RegExp(r'\s'), '')
      .replaceAll('：', ':')
      .replaceAll('。', '.');
  final m = RegExp(
    r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})(?::(\d{1,5}))?$',
  ).firstMatch(text);
  if (m == null) return null;
  final parts = [for (var i = 1; i <= 4; i++) int.parse(m.group(i)!)];
  if (parts.first == 0 || parts.any((n) => n > 255)) return null;
  final port = int.parse(m.group(5) ?? '1');
  return port >= 1 && port <= 65535 ? text : null;
}
