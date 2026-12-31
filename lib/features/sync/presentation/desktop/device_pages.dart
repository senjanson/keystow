import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/layout/book_tile.dart';
import '../../../../core/platform/clipboard_bridge_provider.dart';
import '../../../../core/theme/glass.dart';
import '../../../../core/theme/glass_dialog.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../settings/presentation/settings_widgets.dart';
import '../../../vault/providers/vault_providers.dart';
import '../../domain/sync_models.dart';
import '../../providers/sync_providers.dart';
import '../mobile/sync_widgets.dart';
import '../sync_strings.dart';
import '../sync_text_prompt.dart';
import 'desktop_sync_widgets.dart';

const _inset = EdgeInsets.symmetric(horizontal: kDesktopCardInset);

/// 已配对的一台设备。
class PeerPage extends ConsumerStatefulWidget {
  final PeerDevice peer;
  final VoidCallback onRemoved;
  const PeerPage({super.key, required this.peer, required this.onRemoved});

  @override
  ConsumerState<PeerPage> createState() => _PeerPageState();
}

class _PeerPageState extends ConsumerState<PeerPage> {
  bool _busy = false;

  /// 展开了“连不上怎么办”。手机不打开 App 就是离线，不能一离线就摆出来
  bool _trouble = false;

  PeerDevice get _peer => widget.peer;
  SyncService get _service => ref.read(syncServiceProvider);

  Future<void> _sync() async {
    if (_busy) return;
    final loc = AppLocalizations.of(context);
    setState(() => _busy = true);
    var ok = false;
    final ran = await guardSync(
      context,
      'sync now',
      () async => ok = await _service.syncNow(_peer.id),
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ran && !ok && !_peer.online) _trouble = true;
    });
    if (!ran) return;
    showSyncSnack(
      context,
      ok
          ? loc.syncNowDone
          : _peer.online
              ? loc.syncNowFailed
              : loc.syncTroubleStillNot(_peer.name),
    );
  }

  Future<void> _rename() {
    final loc = AppLocalizations.of(context);
    return showSyncTextPrompt(
      context,
      icon: Icons.edit_outlined,
      title: loc.syncRenameTitle,
      note: loc.syncRenameNote,
      label: loc.syncRename,
      initial: _peer.name,
      confirmLabel: loc.commonSave,
      maxLength: 40,
      onSubmit: (name) => promptError(loc, 'rename device', () async {
        await _service.renamePeer(_peer.id, name);
        return null;
      }),
    );
  }

  Future<void> _connect() {
    final loc = AppLocalizations.of(context);
    return showSyncTextPrompt(
      context,
      icon: Icons.lan_outlined,
      title: _peer.platform.isDesktop
          ? loc.syncTroubleManualComputer
          : loc.syncTroubleManualPhone,
      note: loc.syncAddressBody,
      label: loc.syncAddressLabel,
      hint: loc.syncAddressHint,
      confirmLabel: loc.syncConnect,
      onSubmit: (input) => promptError(loc, 'connect to address', () async {
        final address = parseSyncAddress(input);
        if (address == null) return loc.syncAddressInvalid;
        if (!await _service.connectTo(_peer.id, address)) {
          return loc.syncAddressFailed;
        }
        if (mounted) {
          setState(() => _trouble = false);
          showSyncSnack(context, loc.syncTroubleFound(_peer.name));
        }
        return null;
      }),
    );
  }

  Future<void> _remove() async {
    final loc = AppLocalizations.of(context);
    final ok = await showGlassConfirm(
      context: context,
      title: loc.syncRemoveTitle(_peer.name),
      content: loc.syncRemoveNote,
      cancelLabel: loc.commonCancel,
      confirmLabel: loc.syncRemoveConfirm,
      destructive: true,
    );
    if (!ok || !mounted) return;
    final done = await guardSync(
      context,
      'remove device',
      () => _service.removePeer(_peer.id),
    );
    if (done && mounted) widget.onRemoved();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final look = DeviceLook.of(_peer.platform);
    final clipboardOn =
        ref.watch(clipboardSyncProvider.select((c) => c.enabled));
    final hint =
        _peer.link == PeerLink.offline ? null : peerHintText(loc, _peer);
    final last = _peer.lastSyncAt;

    return BookTile(
      title: _peer.name,
      // 离线时左页那一行和下面的“最近一次同步”都写了时间
      subtitle: _peer.link == PeerLink.offline
          ? peerLinkText(loc, _peer.link)
          : peerStatusText(context, _peer),
      userSubtitle: false,
      shape: look.shape,
      palette: look.palette,
      ground: look.groundOf(skin),
      footer: DesktopFooter(
        text: loc.syncRemoveNote,
        actionLabel: loc.syncRemove,
        actionColor: skin.accentText,
        onAction: _remove,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: _inset,
            child: Row(
              children: [
                Expanded(
                  flex: 7,
                  child: KeyButton(
                    label: _busy || _peer.syncing
                        ? loc.syncLinkSyncing
                        : loc.syncNow,
                    leading: const Icon(Icons.refresh_rounded),
                    minHeight: 52,
                    busy: _busy || _peer.syncing,
                    onPressed: _sync,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  flex: 2,
                  child: KeyButton(
                    label: loc.syncRenameTitle,
                    style: KeyButtonStyle.quiet,
                    minHeight: 52,
                    onPressed: _rename,
                  ),
                ),
              ],
            ),
          ),
          if (hint != null)
            DesktopNotice(
              icon: Icons.info_outline_rounded,
              text: hint,
              margin: const EdgeInsets.fromLTRB(
                kDesktopCardInset,
                12,
                kDesktopCardInset,
                0,
              ),
            ),
          if (_peer.link == PeerLink.offline) ...[
            if (_trouble)
              _Trouble(peer: _peer, onManual: _connect)
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  kDesktopCardInset,
                  4,
                  kDesktopCardInset,
                  0,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: DesktopTextButton(
                    label: loc.syncTroubleLink,
                    onTap: () => setState(() => _trouble = true),
                  ),
                ),
              ),
          ],
          const SizedBox(height: 6),
          SettingsRows(
            inset: kDesktopCardInset,
            children: [
              SettingsRow(
                label: loc.syncVaultSwitch,
                subtitle: loc.syncVaultSwitchBody,
                inset: kDesktopCardInset,
                switchValue: _peer.syncVault,
                onSwitch: (v) => guardSync(
                  context,
                  'toggle vault sync',
                  () => _service.setSyncVault(_peer.id, v),
                ),
              ),
              SettingsRow(
                label: loc.syncClipboardSwitch,
                subtitle: _peer.syncClipboard && !clipboardOn
                    ? loc.syncDesktopClipNeedsMain
                    : !_peer.platform.isDesktop
                        ? loc.syncDesktopClipHintPhone
                        : ref.watch(clipboardNeedsFocusProvider)
                            ? loc.syncDesktopClipWaylandHint
                            : loc.syncDesktopClipHintComputer,
                inset: kDesktopCardInset,
                switchValue: _peer.syncClipboard,
                onSwitch: (v) => guardSync(
                  context,
                  'toggle clipboard sync',
                  () => _service.setSyncClipboard(_peer.id, v),
                ),
              ),
              SettingsRow(
                label: loc.syncLastSync,
                subtitle: last == null
                    ? loc.syncLastSyncNever
                    : loc.syncLastSyncCounts(
                        _peer.lastReceived,
                        _peer.lastSent,
                      ),
                detail: last == null ? null : syncTimeText(context, last),
                inset: kDesktopCardInset,
              ),
              SettingsRow(
                label: loc.syncPairedAt,
                subtitle: loc.syncPairedAtBody,
                detail: syncDateText(context, _peer.pairedAt),
                inset: kDesktopCardInset,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 连不上时按顺序检查什么。
class _Trouble extends StatelessWidget {
  final PeerDevice peer;
  final VoidCallback onManual;
  const _Trouble({required this.peer, required this.onManual});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final computer = peer.platform.isDesktop;
    final mac = defaultTargetPlatform == TargetPlatform.macOS;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        kDesktopCardInset,
        20,
        kDesktopCardInset,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            loc.syncTroubleNotFound(peer.name),
            style: context.userTitle(20, color: context.skin.textPrimary),
          ),
          const SizedBox(height: 2),
          Text(
            loc.syncTroubleSteps,
            style: TextStyle(
              fontSize: 14.5,
              height: 1.5,
              fontWeight: FontWeight.w500,
              color: context.skin.textTertiary,
            ),
          ),
          SyncRow(
            inset: 0,
            leading: const StepNumber(1),
            title: loc.syncTroubleWifi,
            subtitle: loc.syncTroubleWifiBody,
          ),
          SyncRow(
            inset: 0,
            divider: true,
            leading: const StepNumber(2),
            title: computer
                ? loc.syncDesktopTroubleComputer
                : loc.syncDesktopTroublePhone,
            subtitle: computer
                ? loc.syncTroubleOpenComputerBody
                : loc.syncTroubleOpenPhoneBody,
          ),
          SyncRow(
            inset: 0,
            divider: true,
            leading: const StepNumber(3),
            // 只有 Mac 要给“本地网络”权限，Windows、Linux 上拦住连接的是防火墙
            title: mac ? loc.syncTroublePermission : loc.syncTroubleFirewall,
            subtitle: mac
                ? loc.syncTroublePermissionBody
                : loc.syncTroubleFirewallBody,
            trailing: mac
                ? ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 140),
                    child: SyncSmallButton(
                      label: loc.syncOpenSettings,
                      onTap: () =>
                          openMacPrivacy(context, MacPrivacy.localNetwork),
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 6),
          KeyButton(
            label: computer
                ? loc.syncTroubleManualComputer
                : loc.syncTroubleManualPhone,
            style: KeyButtonStyle.quiet,
            minHeight: 50,
            onPressed: onManual,
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

/// 这台电脑：名字、条目数、怎么同步的。
class ThisComputerPage extends ConsumerWidget {
  const ThisComputerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final (name, platform) = ref.watch(
      syncStateProvider.select((s) => (s.selfName, s.selfPlatform)),
    );
    final count = ref.watch(vaultListProvider).valueOrNull?.length;
    final look = DeviceLook.of(platform);

    Future<void> rename() => showSyncTextPrompt(
          context,
          icon: Icons.edit_outlined,
          title: loc.syncRenameTitle,
          note: loc.syncDesktopSelfNameNote,
          label: loc.syncRename,
          initial: name,
          confirmLabel: loc.commonSave,
          maxLength: 40,
          onSubmit: (value) => promptError(loc, 'rename self', () async {
            await ref.read(syncServiceProvider).renameSelf(value);
            return null;
          }),
        );

    return BookTile(
      title: name,
      subtitle: loc.syncDesktopThisComputer,
      userSubtitle: false,
      shape: look.shape,
      palette: look.palette,
      ground: look.groundOf(skin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingsRows(
            inset: kDesktopCardInset,
            children: [
              SettingsRow(
                label: name,
                subtitle: loc.syncDesktopSelfNameNote,
                inset: kDesktopCardInset,
                trailing: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 160),
                  child: SyncSmallButton(
                    label: loc.syncRenameTitle,
                    onTap: rename,
                  ),
                ),
              ),
              SettingsRow(
                label: loc.navVault,
                detail: count == null ? null : loc.syncDesktopItems(count),
                inset: kDesktopCardInset,
              ),
            ],
          ),
          DesktopSectionTitle(
            loc.syncHowTitle,
            padding: const EdgeInsets.fromLTRB(
              kDesktopCardInset,
              22,
              kDesktopCardInset,
              2,
            ),
          ),
          Padding(
            padding: _inset,
            child: Text(
              loc.syncHowBody,
              style: TextStyle(
                fontSize: 14.5,
                height: 1.55,
                fontWeight: FontWeight.w500,
                color: skin.textTertiary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          for (final (icon, title, body) in [
            (
              Icons.swap_vert_rounded,
              loc.syncPairMergeTitle,
              loc.syncPairMergeBody
            ),
            (
              Icons.lock_outline_rounded,
              loc.syncPairMasterTitle,
              loc.syncPairMasterBody
            ),
          ])
            SyncRow(
              inset: kDesktopCardInset,
              leading: Icon(icon, size: 22, color: skin.textPrimary),
              title: title,
              subtitle: body,
            ),
        ],
      ),
    );
  }
}

/// 从备份恢复后，选用哪边的。
class PausedPage extends ConsumerWidget {
  const PausedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final look = DeviceLook.of(
      ref.watch(syncStateProvider.select((s) => s.selfPlatform)),
    );

    Future<void> resume({required bool push}) async {
      final ok = await showGlassConfirm(
        context: context,
        title: push ? loc.syncPausedPush : loc.syncPausedOnlyHere,
        content: push ? loc.syncPausedPushBody : loc.syncPausedOnlyHereBody,
        cancelLabel: loc.commonCancel,
        confirmLabel:
            push ? loc.syncPausedPushConfirm : loc.syncPausedOnlyHereConfirm,
        destructive: true,
      );
      if (!ok || !context.mounted) return;
      await guardSync(
        context,
        'resume after restore',
        () => ref
            .read(syncServiceProvider)
            .resumeAfterRestore(pushToOthers: push),
      );
    }

    Widget option(String title, String body, {required bool push}) => Padding(
          padding: const EdgeInsets.fromLTRB(
            kDesktopCardInset,
            14,
            kDesktopCardInset,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KeyButton(
                label: title,
                style: push ? KeyButtonStyle.strong : KeyButtonStyle.quiet,
                minHeight: 52,
                onPressed: () => resume(push: push),
              ),
              const SizedBox(height: 7),
              Text(
                body,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                  color: skin.textTertiary,
                ),
              ),
            ],
          ),
        );

    return BookTile(
      title: loc.syncPausedTitle,
      subtitle: '',
      userText: false,
      shape: look.shape,
      palette: look.palette,
      ground: look.groundOf(skin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: _inset,
            child: Text(
              loc.syncPausedBody,
              style: TextStyle(
                fontSize: 16,
                height: 1.55,
                fontWeight: FontWeight.w600,
                color: skin.textPrimary,
              ),
            ),
          ),
          option(loc.syncPausedPush, loc.syncPausedPushBody, push: true),
          option(
            loc.syncPausedOnlyHere,
            loc.syncPausedOnlyHereBody,
            push: false,
          ),
        ],
      ),
    );
  }
}
