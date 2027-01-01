import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/layout/book_bookmark.dart';
import '../../../../core/layout/duo_layout.dart';
import '../../../../core/theme/glass.dart';
import '../../../../core/theme/glass_dialog.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../vault/providers/vault_providers.dart';
import '../../domain/sync_models.dart';
import '../../providers/sync_providers.dart';
import '../mobile/sync_widgets.dart';
import '../sync_strings.dart';
import 'clipboard_page.dart';
import 'desktop_sync_widgets.dart';
import 'device_pages.dart';
import 'pairing_page.dart';

/// 左页选中了哪一项。
sealed class _Choice {
  const _Choice();
}

class _Self extends _Choice {
  const _Self();
}

class _Peer extends _Choice {
  final String id;
  const _Peer(this.id);
}

class _Add extends _Choice {
  const _Add();
}

class _Clipboard extends _Choice {
  const _Clipboard();
}

/// 从备份恢复后，先选用哪边的
class _Paused extends _Choice {
  const _Paused();
}

/// 电脑上的“设备”页：左页是设备列表，右页是选中的那一项。
class DevicesScreen extends ConsumerStatefulWidget {
  /// 直接打开“添加手机”
  final bool startPairing;
  const DevicesScreen({super.key, this.startPairing = false});

  @override
  ConsumerState<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends ConsumerState<DevicesScreen> {
  final _pairing = GlobalKey<PairingPageState>();

  /// 用户自己点的那一项；null 时由 [_current] 决定
  late _Choice? _chosen = widget.startPairing ? const _Add() : null;

  /// 正在和哪台附近的电脑配对
  String? _nearbyId;

  @override
  void didUpdateWidget(DevicesScreen old) {
    super.didUpdateWidget(old);
    if (widget.startPairing && !old.startPairing) _chosen = const _Add();
  }

  _Choice _current(SyncState sync, PairingState pairing) {
    final chosen = _chosen;
    // 恢复备份后还没选，这时配对一定失败，先带去选；选完自动回到添加
    if (chosen is _Add && sync.paused && pairing is! PairingMerging) {
      return const _Paused();
    }
    final gone = chosen is _Peer && !sync.peers.any((p) => p.id == chosen.id) ||
        chosen is _Paused && !sync.paused;
    if (chosen != null && !gone) return chosen;
    if (sync.paused) return const _Paused();
    // 配对做到一半时设备就会出现在列表里，要等用户看完结果再换页
    final busy = pairing is! PairingIdle && pairing is! PairingShowCode;
    if (sync.peers.isEmpty || busy) return const _Add();
    return _Peer(sync.peers.first.id);
  }

  void _choose(_Choice? choice) => setState(() {
        _chosen = choice;
        _nearbyId = null;
      });

  void _pairNearby(NearbyDevice device) {
    if (ref.read(syncStateProvider).paused) {
      _choose(const _Add());
      return;
    }
    setState(() {
      _chosen = const _Add();
      _nearbyId = device.id;
    });
    // 配对页可能这一帧才出现
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _pairing.currentState?.pairNearby(device.id),
    );
  }

  Future<void> _undoMerge() async {
    final loc = AppLocalizations.of(context);
    final ok = await showGlassConfirm(
      context: context,
      title: loc.syncUndoTitle,
      content: loc.syncUndoConfirmBody,
      cancelLabel: loc.commonCancel,
      confirmLabel: loc.syncUndoConfirm,
      destructive: true,
    );
    if (!ok || !mounted) return;
    final done = await guardSync(
      context,
      'undo first merge',
      ref.read(syncServiceProvider).undoFirstMerge,
    );
    if (done && mounted) showSyncSnack(context, loc.syncUndoDone);
  }

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final sync = ref.watch(syncStateProvider);
    final pairing = ref.watch(pairingStateProvider);
    final current = _current(sync, pairing);
    final selfLook = DeviceLook.of(sync.selfPlatform);

    final (Widget page, Color ground) = switch (current) {
      _Self() => (const ThisComputerPage(), selfLook.groundOf(skin)),
      _Peer(:final id) => () {
          final peer = sync.peers.firstWhere((p) => p.id == id);
          return (
            PeerPage(
              key: ValueKey(id),
              peer: peer,
              onRemoved: () => _choose(null),
            ),
            DeviceLook.of(peer.platform).groundOf(skin),
          );
        }(),
      _Add() => (
          PairingPage(
            key: _pairing,
            onDone: (id) => _choose(id == null ? null : _Peer(id)),
            onNearbyReset: () => setState(() => _nearbyId = null),
          ),
          DeviceLook.add.groundOf(skin),
        ),
      _Clipboard() => (
          const ClipboardPage(),
          DeviceLook.clipboard.groundOf(skin),
        ),
      _Paused() => (const PausedPage(), selfLook.groundOf(skin)),
    };

    return Scaffold(
      backgroundColor: skin.bg,
      body: BookPages(
        startColor: skin.bg,
        endColor: ground,
        start: _list(context, sync, current),
        end: page,
      ),
    );
  }

  Widget _list(BuildContext context, SyncState sync, _Choice current) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final clipboard = ref.watch(clipboardSyncProvider);
    final count = ref.watch(vaultListProvider).valueOrNull?.length;
    final sharing = sync.peers.where((p) => p.syncClipboard).length;
    final undoUntil = sync.undoUntil;
    // 导航占的那一边由外壳画，这里只让开
    final padding = MediaQuery.paddingOf(context);

    return SingleChildScrollView(
      primary: false,
      // 书签的反圆角画在行外面
      clipBehavior: Clip.none,
      padding: EdgeInsets.fromLTRB(
        padding.left,
        padding.top + 7,
        padding.right,
        padding.bottom + 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 16, end: 20),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: FitTitle(
                      loc.navDevices,
                      style: context.appTitle(32, color: skin.textPrimary),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                DesktopPill(
                  icon: Icons.add_rounded,
                  label: loc.syncDesktopAdd,
                  onTap: () => _choose(const _Add()),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 20, 0),
            child: Text(
              loc.syncDesktopIntro,
              style: TextStyle(
                fontSize: 14.5,
                height: 1.45,
                fontWeight: FontWeight.w500,
                color: skin.textTertiary,
              ),
            ),
          ),
          if (sync.paused)
            DesktopNotice(
              icon: Icons.pause_circle_outline_rounded,
              title: loc.syncPausedTitle,
              text: loc.syncPausedBody,
              onTap: () => _choose(const _Paused()),
            ),
          if (sync.problem case final problem?)
            DesktopNotice(
              icon: Icons.wifi_off_rounded,
              title: switch (problem) {
                SyncProblem.noPermission => loc.syncErrNoPermissionTitle,
                SyncProblem.unavailable => null,
              },
              text: switch (problem) {
                SyncProblem.noPermission => loc.syncErrNoPermissionBody,
                SyncProblem.unavailable => loc.syncProblemUnavailable,
              },
              onTap: problem == SyncProblem.noPermission
                  ? () => openMacPrivacy(context, MacPrivacy.localNetwork)
                  : null,
            ),
          if (undoUntil != null)
            DesktopNotice(
              icon: Icons.history_rounded,
              title: loc.syncUndoTitle,
              text: loc.syncUndoUntil(syncDateText(context, undoUntil)),
              onTap: _undoMerge,
            ),
          DesktopSectionTitle(loc.syncDesktopThisComputer),
          _DeviceRow(
            look: DeviceLook.of(sync.selfPlatform),
            title: sync.selfName,
            subtitle: count == null ? '' : loc.syncDesktopItems(count),
            selected: current is _Self,
            onTap: () => _choose(const _Self()),
          ),
          if (sync.peers.isNotEmpty) ...[
            DesktopSectionTitle(loc.syncDesktopPaired),
            for (final peer in sync.peers)
              _DeviceRow(
                key: ValueKey('peer-${peer.id}'),
                look: DeviceLook.of(peer.platform),
                title: peer.name,
                subtitle: peerNote(
                  context,
                  peer,
                  sync.peers,
                  peerStatusText(context, peer),
                ),
                selected: current is _Peer && current.id == peer.id,
                trailing: _LinkDot(peer.link),
                onTap: () => _choose(_Peer(peer.id)),
              ),
          ],
          if (sync.nearby.isNotEmpty) ...[
            DesktopSectionTitle(loc.syncDesktopNearby),
            for (final device in sync.nearby)
              _DeviceRow(
                key: ValueKey('nearby-${device.id}'),
                look: DeviceLook.of(device.platform),
                muted: true,
                selectedLook: DeviceLook.add,
                title: device.name,
                subtitle: loc.syncDesktopNotPaired,
                selected: current is _Add && _nearbyId == device.id,
                trailing: _PairBadge(
                  selected: current is _Add && _nearbyId == device.id,
                ),
                onTap: () => _pairNearby(device),
              ),
          ],
          DesktopSectionTitle(loc.syncClipboard),
          _DeviceRow(
            look: DeviceLook.clipboard,
            title: loc.syncClipSwitch,
            subtitle: !clipboard.enabled
                ? loc.syncClipboardOff
                : sharing == 0
                    ? loc.syncClipboardOnNone
                    : loc.syncDesktopClipOn(sharing),
            selected: current is _Clipboard,
            chevron: true,
            userTitle: false,
            onTap: () => _choose(const _Clipboard()),
          ),
        ],
      ),
    );
  }
}

/// 设备列表的一行。选中时底色和右页连成一片。
class _DeviceRow extends StatelessWidget {
  final DeviceLook look;

  /// 选中后跟哪种颜色走，默认和 [look] 一样
  final DeviceLook? selectedLook;

  /// 还没配对的用灰底图标
  final bool muted;
  final String title;
  final String subtitle;
  final bool selected;
  final Widget? trailing;
  final bool chevron;

  /// 设备名太长时省略；App 自己的文案折行
  final bool userTitle;
  final VoidCallback onTap;

  const _DeviceRow({
    super.key,
    required this.look,
    this.selectedLook,
    this.muted = false,
    required this.title,
    required this.subtitle,
    required this.selected,
    this.trailing,
    this.chevron = false,
    this.userTitle = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final page = selectedLook ?? look;
    final ink = selected ? page.palette.ink : skin.textPrimary;
    final faint = selected ? ink.withValues(alpha: .8) : skin.textTertiary;
    return GlassTapTarget(
      label: '$title\n$subtitle',
      selected: selected,
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: BookBookmark(
          color: selected ? page.groundOf(skin) : null,
          inset: 6,
          radius: 20,
          child: Container(
            constraints: const BoxConstraints(minHeight: 66),
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 20, 8),
            child: Row(
              children: [
                if (muted)
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: skin.fillSubtle,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(look.icon, size: 24, color: skin.textPrimary),
                  )
                else
                  DeviceChip(look),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: userTitle ? 1 : null,
                        overflow: userTitle ? TextOverflow.ellipsis : null,
                        style: TextStyle(
                          fontSize: 17,
                          height: 1.35,
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                      if (subtitle.isNotEmpty)
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.35,
                            fontWeight: FontWeight.w500,
                            color: faint,
                          ),
                        ),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 10),
                  trailing!,
                ],
                if (chevron) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right_rounded, size: 22, color: ink),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 在线是绿点，要用户处理的是黄点，其余灰点。文字已经写了状态，读屏跳过。
class _LinkDot extends StatelessWidget {
  final PeerLink link;
  const _LinkDot(this.link);

  @override
  Widget build(BuildContext context) => Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: switch (link) {
            PeerLink.connected => const Color(0xFF2EB872),
            PeerLink.peerLocked ||
            PeerLink.peerTooOld ||
            PeerLink.selfTooOld =>
              const Color(0xFFF0B84A),
            PeerLink.offline ||
            PeerLink.connecting =>
              context.skin.textDisabled,
          },
        ),
      );
}

/// 附近的电脑行尾的“配对”。整行都能点，它只是样子。
class _PairBadge extends StatelessWidget {
  final bool selected;
  const _PairBadge({required this.selected});

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final ink = selected ? DeviceLook.add.palette.ink : skin.textPrimary;
    return Container(
      constraints: const BoxConstraints(minHeight: 38),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? tileButtonFill(ink) : skin.fillSubtle,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          AppLocalizations.of(context).syncPairTitle,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            color: ink,
          ),
        ),
      ),
    );
  }
}
