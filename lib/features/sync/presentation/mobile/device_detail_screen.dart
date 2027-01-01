import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/glass.dart';
import '../../../../core/theme/glass_dialog.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../settings/presentation/settings_widgets.dart';
import '../../domain/sync_models.dart';
import '../../providers/sync_providers.dart';
import '../sync_strings.dart';
import '../sync_text_prompt.dart';
import 'peer_card.dart';
import 'sync_trouble_screen.dart';
import 'sync_widgets.dart';

/// 一台已配对设备的开关、同步情况、改名和移除。
class DeviceDetailScreen extends ConsumerStatefulWidget {
  final String peerId;
  const DeviceDetailScreen({super.key, required this.peerId});

  static Future<void> open(BuildContext context, String peerId) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DeviceDetailScreen(peerId: peerId),
        ),
      );

  @override
  ConsumerState<DeviceDetailScreen> createState() => _DeviceDetailScreenState();
}

class _DeviceDetailScreenState extends ConsumerState<DeviceDetailScreen> {
  PeerDevice? _find(SyncState s) =>
      s.peers.where((p) => p.id == widget.peerId).firstOrNull;

  /// 退场动画期间设备已经不在状态里了，照最后的样子画
  PeerDevice? _last;

  Future<void> _rename(PeerDevice peer) {
    final loc = AppLocalizations.of(context);
    final service = ref.read(syncServiceProvider);
    return showSyncTextPrompt(
      context,
      icon: Icons.edit_outlined,
      title: loc.syncRenameTitle,
      label: loc.syncRename,
      note: loc.syncRenameNote,
      initial: peer.name,
      confirmLabel: loc.commonConfirm,
      maxLength: 40,
      onSubmit: (name) => promptError(loc, 'rename peer', () async {
        if (name != peer.name) await service.renamePeer(peer.id, name);
        return null;
      }),
    );
  }

  Future<void> _remove(PeerDevice peer) async {
    final loc = AppLocalizations.of(context);
    final service = ref.read(syncServiceProvider);
    final yes = await showGlassConfirm(
      context: context,
      title: loc.syncRemove,
      subtitle: peerLabel(context, peer, ref.read(syncStateProvider).peers),
      content: loc.syncRemoveNote,
      cancelLabel: loc.commonCancel,
      confirmLabel: loc.syncRemoveConfirm,
      destructive: true,
    );
    if (!yes || !mounted) return;
    // 移除后设备从状态里消失，build 里的 listen 负责关掉本页
    await guardSync(context, 'remove peer', () => service.removePeer(peer.id));
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    // 在这里或别处被移除，或者对方解除了配对
    ref.listen(syncStateProvider.select(_find), (_, peer) {
      if (peer == null) closeRoute(context);
    });
    final state = ref.watch(syncStateProvider);
    final peer = _last = _find(state) ?? _last;
    if (peer == null) {
      return const Scaffold(body: GlassBackground(child: SizedBox.expand()));
    }

    final service = ref.read(syncServiceProvider);
    final clipboardOn = ref.watch(clipboardSyncProvider).enabled;
    final last = peer.lastSyncAt;

    return SyncPage(
      title: loc.syncDeviceTitle,
      coverSubtitle: peer.name,
      look: DeviceLook.of(peer.platform),
      children: [
        PeerCard(peer: peer, canSync: !state.paused),
        const SizedBox(height: 14),
        SettingsRows(
          children: [
            if (!peer.online)
              SettingsRow(
                label: loc.syncTroubleLink,
                showChevron: true,
                onTap: () => SyncTroubleScreen.open(context, peer.id),
              ),
            SettingsRow(
              label: loc.syncRename,
              detail: peer.name,
              showChevron: true,
              onTap: () => _rename(peer),
            ),
            SettingsRow(
              label: loc.syncVaultSwitch,
              subtitle: loc.syncVaultSwitchBody,
              switchValue: peer.syncVault,
              onSwitch: (v) => guardSync(
                context,
                'sync vault switch',
                () => service.setSyncVault(peer.id, v),
              ),
            ),
            SettingsRow(
              label: loc.syncClipboardSwitch,
              subtitle: loc.syncClipboardSwitchBody,
              switchValue: peer.syncClipboard && clipboardOn,
              onSwitch: (v) =>
                  guardSync(context, 'sync clipboard switch', () async {
                // 总开关还关着时一起打开，不然开了也不会同步
                if (v && !clipboardOn) await service.setClipboardEnabled(true);
                if (v != peer.syncClipboard) {
                  await service.setSyncClipboard(peer.id, v);
                }
              }),
            ),
            SettingsRow(
              label: loc.syncLastSync,
              subtitle: last == null
                  ? null
                  : loc.syncLastSyncCounts(peer.lastReceived, peer.lastSent),
              detail: last == null
                  ? loc.syncLastSyncNever
                  : syncTimeText(context, last),
            ),
            SettingsRow(
              label: loc.syncPairedAt,
              subtitle: loc.syncPairedAtBody,
              detail: syncDateText(context, peer.pairedAt),
            ),
          ],
        ),
        SyncBodyText(loc.syncRemoveNote, top: 16),
        Padding(
          padding: const EdgeInsets.fromLTRB(kHPadding, 14, kHPadding, 0),
          child: KeyButton(
            label: loc.syncRemove,
            style: KeyButtonStyle.quiet,
            foreground: context.skin.accentText,
            onPressed: () => _remove(peer),
          ),
        ),
      ],
    );
  }
}
