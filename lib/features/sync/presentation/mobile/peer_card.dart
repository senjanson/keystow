import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/glass.dart';
import '../../../../core/theme/keys/key_art.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/sync_models.dart';
import '../../providers/sync_providers.dart';
import '../sync_strings.dart';
import 'sync_trouble_screen.dart';
import 'sync_widgets.dart';

/// 设备大卡片：名字、状态、一把钥匙、“立即同步”。
class PeerCard extends ConsumerStatefulWidget {
  final PeerDevice peer;
  final VoidCallback? onTap;

  /// 恢复备份后暂停时不能同步
  final bool canSync;

  const PeerCard({
    super.key,
    required this.peer,
    this.onTap,
    this.canSync = true,
  });

  @override
  ConsumerState<PeerCard> createState() => _PeerCardState();
}

class _PeerCardState extends ConsumerState<PeerCard> {
  bool _busy = false;

  Future<void> _sync() async {
    final peer = widget.peer;
    final loc = AppLocalizations.of(context);
    setState(() => _busy = true);
    var ok = false;
    final ran = await guardSync(context, 'sync now', () async {
      ok = await ref.read(syncServiceProvider).syncNow(peer.id);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ran) return;
    if (ok) {
      showSyncSnack(context, loc.syncNowDone);
      return;
    }
    // 还在线、只是没同步成的提示一句；找不到的才去看怎么排查
    final now = ref
        .read(syncStateProvider)
        .peers
        .where((p) => p.id == peer.id)
        .firstOrNull;
    if (now?.online ?? false) {
      showSyncSnack(context, peerHintText(loc, now!) ?? loc.syncNowFailed);
    } else {
      await SyncTroubleScreen.open(context, peer.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final peer = widget.peer;
    final look = DeviceLook.of(peer.platform);
    final ink = look.palette.ink;
    final hint = peer.link == PeerLink.offline ? null : peerHintText(loc, peer);
    final connecting = peer.link == PeerLink.connecting;
    // 对方锁着、版本不对时点了也没用，只说明原因
    final showButton = widget.canSync && hint == null;
    return LayoutBuilder(
      builder: (context, c) {
        final width = c.maxWidth - kHPadding * 2;
        return SyncTile(
          color: look.groundOf(context.skin),
          minHeight: 168,
          onTap: widget.onTap,
          art: [
            TileKey(
              look: look,
              canvas: const Size(362, 168),
              pose: const KeyPose(286, 58, 50, .78),
            ),
          ],
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  // 长设备名折行，不压在钥匙上
                  constraints: BoxConstraints(
                    maxWidth: (width - 137).clamp(120, 400),
                    minHeight: 68,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FitTitle(
                        peer.name,
                        style: context.userTitle(24, color: ink, height: 1.25),
                      ),
                      Text(
                        peerNote(
                          context,
                          peer,
                          ref.watch(syncStateProvider.select((s) => s.peers)),
                          hint ?? peerStatusText(context, peer),
                        ),
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.43,
                          fontWeight: FontWeight.w600,
                          color: ink,
                        ),
                      ),
                    ],
                  ),
                ),
                if (showButton) ...[
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: (width - 160).clamp(120, 400),
                    ),
                    child: SyncSmallButton(
                      label: _busy || peer.syncing
                          ? loc.syncLinkSyncing
                          : connecting
                              ? loc.syncLinkConnecting
                              : peer.online
                                  ? loc.syncNow
                                  : loc.syncConnect,
                      icon: Icons.refresh_rounded,
                      fill: ink,
                      foreground: Colors.white,
                      busy: _busy || peer.syncing || connecting,
                      onTap: _sync,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
