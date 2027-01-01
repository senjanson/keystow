import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/glass.dart';
import '../../../../core/theme/keys/key_art.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/sync_models.dart';
import '../../providers/sync_providers.dart';
import '../sync_strings.dart';
import '../sync_text_prompt.dart';
import 'sync_widgets.dart';

/// 连不上时的三步检查、再找一次、手动输入地址。
class SyncTroubleScreen extends ConsumerStatefulWidget {
  final String peerId;
  const SyncTroubleScreen({super.key, required this.peerId});

  static Future<void> open(BuildContext context, String peerId) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => SyncTroubleScreen(peerId: peerId),
        ),
      );

  @override
  ConsumerState<SyncTroubleScreen> createState() => _SyncTroubleScreenState();
}

class _SyncTroubleScreenState extends ConsumerState<SyncTroubleScreen> {
  bool _busy = false;
  PeerDevice? _last;

  PeerDevice? _find(SyncState s) =>
      s.peers.where((p) => p.id == widget.peerId).firstOrNull;

  Future<void> _retry(PeerDevice peer) async {
    final loc = AppLocalizations.of(context);
    setState(() => _busy = true);
    var found = false;
    final ran = await guardSync(context, 'find peer', () async {
      found = await ref.read(syncServiceProvider).syncNow(peer.id);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ran) return;
    if (found) {
      _connected(peer);
    } else {
      showSyncSnack(context, loc.syncTroubleStillNot(peer.name));
    }
  }

  Future<void> _manual(PeerDevice peer) async {
    final loc = AppLocalizations.of(context);
    final service = ref.read(syncServiceProvider);
    var connected = false;
    await showSyncTextPrompt(
      context,
      icon: Icons.lan_outlined,
      title: peer.platform.isDesktop
          ? loc.syncTroubleManualComputer
          : loc.syncTroubleManualPhone,
      label: loc.syncAddressLabel,
      hint: loc.syncAddressHint,
      note: loc.syncAddressBody,
      confirmLabel: loc.syncConnect,
      // 数字键盘上没有冒号，地址后面可能要写端口
      keyboardType: TextInputType.url,
      onSubmit: (text) => promptError(loc, 'connect to address', () async {
        final address = parseSyncAddress(text);
        if (address == null) return loc.syncAddressInvalid;
        connected = await service.connectTo(peer.id, address);
        return connected ? null : loc.syncAddressFailed;
      }),
    );
    if (connected && mounted) _connected(peer);
  }

  void _connected(PeerDevice peer) {
    showSyncSnack(
      context,
      AppLocalizations.of(context).syncTroubleFound(peer.name),
    );
    closeRoute(context);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    ref.listen(syncStateProvider.select(_find), (_, peer) {
      if (peer == null) closeRoute(context);
    });
    final peer = _last = ref.watch(syncStateProvider.select(_find)) ?? _last;
    if (peer == null) {
      return const Scaffold(body: GlassBackground(child: SizedBox.expand()));
    }
    final computer = peer.platform.isDesktop;
    // Android 没有“本地网络”这个权限
    final permission = ref.watch(
      syncStateProvider.select((s) => s.selfPlatform != DevicePlatform.android),
    );
    return SyncPage(
      title: computer ? loc.syncTroubleComputer : loc.syncTroublePhone,
      look: DeviceLook.of(peer.platform),
      footer: [
        KeyButton(
          label: loc.syncTroubleRetry,
          busy: _busy,
          onPressed: () => _retry(peer),
        ),
        SyncTextButton(
          label: computer
              ? loc.syncTroubleManualComputer
              : loc.syncTroubleManualPhone,
          onTap: _busy ? null : () => _manual(peer),
        ),
      ],
      children: [
        SyncArt(
          color: skin.fillSubtle,
          art: [
            PositionedDirectional(
              start: 0,
              top: 0,
              child: KeyArt(
                shape: _offKey,
                palette: KeyPalette.faded(skin.brightness),
                pose: const KeyPose(120, 70, -50, .8),
                size: const Size(362, 176),
                shadowOpacity: .1,
              ),
            ),
          ],
        ),
        SyncHeadline(
          title: loc.syncTroubleNotFound(peer.name),
          body: loc.syncTroubleSteps,
          userTitle: true,
        ),
        for (final (i, (title, body)) in [
          (loc.syncTroubleWifi, loc.syncTroubleWifiBody),
          computer
              ? (loc.syncTroubleOpenComputer, loc.syncTroubleOpenComputerBody)
              : (loc.syncTroubleOpenPhone, loc.syncTroubleOpenPhoneBody),
          if (permission)
            (loc.syncTroublePermission, loc.syncTroublePermissionBody),
        ].indexed)
          SyncRow(
            leading: StepNumber(i + 1),
            title: title,
            titleSize: 16.5,
            subtitle: body,
            divider: i > 0,
            trailing: i == 2
                ? SyncSmallButton(
                    label: loc.syncOpenSettings,
                    onTap: () => openSyncSettings(context),
                  )
                : null,
          ),
      ],
    );
  }

  static final _offKey = KeyShape.build(KeyBow.ring, 'offring');
}
