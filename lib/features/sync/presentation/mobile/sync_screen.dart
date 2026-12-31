import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/glass.dart';
import '../../../../core/theme/glass_dialog.dart';
import '../../../../core/theme/keys/key_art.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/sync_models.dart';
import '../../providers/sync_providers.dart';
import '../sync_strings.dart';
import 'device_detail_screen.dart';
import 'pair_scan_screen.dart';
import 'pairing_flow_screen.dart';
import 'peer_card.dart';
import 'sync_widgets.dart';

/// 设备与同步（`/sync`）。
class SyncScreen extends ConsumerWidget {
  const SyncScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final state = ref.watch(syncStateProvider);
    final paired = state.peers.isNotEmpty;
    final online = [
      for (final p in state.peers)
        if (p.online) p,
    ];
    final others = [
      for (final p in state.peers)
        if (!p.online) p,
    ];
    final first = online.firstOrNull ?? others.firstOrNull;
    final undoUntil = state.undoUntil;
    // 移除最后一台设备之后也还能撤销
    final undo = [
      if (undoUntil != null && undoUntil.isAfter(DateTime.now()))
        SyncRow(
          leading: const _PlainChip(Icons.history_rounded),
          title: loc.syncUndoTitle,
          subtitle: loc.syncUndoUntil(syncDateText(context, undoUntil)),
          trailing: SyncRow.chevron(context),
          onTap: () => _undo(context, ref),
        ),
    ];
    void openDevice(PeerDevice p) => DeviceDetailScreen.open(context, p.id);

    return SyncPage(
      title: loc.syncTitle,
      look: DeviceLook.of(first?.platform ?? DevicePlatform.macos),
      footer: [
        KeyButton(
          label: loc.syncScanToPair,
          leading: const Icon(Icons.qr_code_scanner_rounded),
          onPressed: () => PairScanScreen.open(context),
        ),
        if (!paired)
          SyncTextButton(
            label: loc.syncShowMyCode,
            onTap: () => PairingFlowScreen.open(context, showCode: true),
          ),
      ],
      children: [
        if (state.problem case final problem?) _ProblemNotice(problem),
        if (state.paused) const _PausedNotice(),
        if (state.conflicts > 0)
          SyncNotice(
            icon: Icons.error_outline_rounded,
            text: loc.syncConflictsBanner(state.conflicts),
            onTap: () => context.push('/conflicts'),
          ),
        if (!paired) ...[
          const _Intro(),
          ...undo,
        ] else ...[
          for (final (i, p) in online.indexed)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
              child: PeerCard(
                key: ValueKey(p.id),
                peer: p,
                canSync: !state.paused,
                onTap: () => openDevice(p),
              ),
            ),
          if (others.isNotEmpty) ...[
            GlassSectionTitle(
              label:
                  online.isEmpty ? loc.syncPairedDevices : loc.syncOtherDevices,
            ),
            for (final (i, p) in others.indexed)
              SyncRow(
                leading: DeviceChip(DeviceLook.of(p.platform)),
                title: p.name,
                maxTitleLines: 2,
                subtitle: peerStatusText(context, p),
                divider: i > 0,
                trailing: SyncRow.chevron(context),
                onTap: () => openDevice(p),
              ),
          ],
          GlassSectionTitle(label: loc.syncClipboard),
          SyncRow(
            leading: const DeviceChip(DeviceLook.clipboard),
            title: loc.syncClipboard,
            subtitle: _clipboardText(loc, state, ref),
            trailing: SyncRow.chevron(context),
            onTap: () => context.push('/sync/clipboard'),
          ),
          ...undo,
          GlassSectionTitle(label: loc.syncHowTitle),
          SyncBodyText(loc.syncHowBody),
        ],
      ],
    );
  }

  static String _clipboardText(
    AppLocalizations loc,
    SyncState state,
    WidgetRef ref,
  ) {
    if (!ref.watch(clipboardSyncProvider).enabled) return loc.syncClipboardOff;
    final peers = state.peers.where((p) => p.syncClipboard);
    return peers.isEmpty
        ? loc.syncClipboardOnNone
        : loc.syncClipboardOnWith(deviceNames(loc, peers));
  }

  static Future<void> _undo(BuildContext context, WidgetRef ref) async {
    final loc = AppLocalizations.of(context);
    final service = ref.read(syncServiceProvider);
    final yes = await showGlassConfirm(
      context: context,
      title: loc.syncUndoTitle,
      content: loc.syncUndoConfirmBody,
      cancelLabel: loc.commonCancel,
      confirmLabel: loc.syncUndoConfirm,
      destructive: true,
    );
    if (!yes || !context.mounted) return;
    final ok = await guardSync(context, 'undo merge', service.undoFirstMerge);
    if (ok && context.mounted) showSyncSnack(context, loc.syncUndoDone);
  }
}

/// 不是设备的行，开头用中性色块。
class _PlainChip extends StatelessWidget {
  final IconData icon;
  const _PlainChip(this.icon);

  @override
  Widget build(BuildContext context) => Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: context.skin.fillSubtle,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 24, color: context.skin.textPrimary),
      );
}

class _ProblemNotice extends StatelessWidget {
  final SyncProblem problem;
  const _ProblemNotice(this.problem);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return switch (problem) {
      SyncProblem.noPermission => SyncNotice(
          icon: Icons.wifi_off_rounded,
          title: loc.syncErrNoPermissionTitle,
          text: loc.syncErrNoPermissionBody,
          actions: [
            KeyButton(
              label: loc.syncOpenSettings,
              minHeight: 48,
              onPressed: () => openSyncSettings(context),
            ),
          ],
        ),
      SyncProblem.unavailable => SyncNotice(
          icon: Icons.sync_problem_rounded,
          text: loc.syncProblemUnavailable,
        ),
    };
  }
}

/// 从备份恢复后，等用户选用哪边的内容。
class _PausedNotice extends ConsumerWidget {
  const _PausedNotice();

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref, {
    required bool push,
  }) async {
    final loc = AppLocalizations.of(context);
    final service = ref.read(syncServiceProvider);
    final yes = await showGlassConfirm(
      context: context,
      title: push ? loc.syncPausedPush : loc.syncPausedOnlyHere,
      content: push ? loc.syncPausedPushBody : loc.syncPausedOnlyHereBody,
      cancelLabel: loc.commonCancel,
      confirmLabel:
          push ? loc.syncPausedPushConfirm : loc.syncPausedOnlyHereConfirm,
      destructive: true,
    );
    if (!yes || !context.mounted) return;
    await guardSync(
      context,
      'resume after restore',
      () => service.resumeAfterRestore(pushToOthers: push),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final ink = context.skin.onNoticeFill;
    return SyncNotice(
      icon: Icons.pause_circle_outline_rounded,
      title: loc.syncPausedTitle,
      text: loc.syncPausedBody,
      actions: [
        KeyButton(
          label: loc.syncPausedPush,
          minHeight: 48,
          onPressed: () => _choose(context, ref, push: true),
        ),
        KeyButton(
          label: loc.syncPausedOnlyHere,
          minHeight: 48,
          fill: ink.withValues(alpha: .1),
          foreground: ink,
          onPressed: () => _choose(context, ref, push: false),
        ),
      ],
    );
  }
}

/// 还没配对过：这是什么，电脑上怎么打开。
class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final mac = DeviceLook.of(DevicePlatform.macos);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SyncArt(
          color: mac.groundOf(context.skin),
          art: [
            TileKey(
              look: mac,
              canvas: const Size(362, 176),
              pose: const KeyPose(262, 66, 50, .8),
            ),
            TileKey(
              look: DeviceLook.of(DevicePlatform.ios),
              canvas: const Size(362, 176),
              pose: const KeyPose(86, 58, -38, .62),
            ),
          ],
        ),
        SyncHeadline(title: loc.syncEmptyTitle, body: loc.syncEmptyBody),
        const SizedBox(height: 8),
        for (final (i, (title, body)) in [
          (loc.syncEmptyStep1, loc.syncEmptyStep1Body),
          (loc.syncEmptyStep2, loc.syncEmptyStep2Body),
          (loc.syncEmptyStep3, loc.syncEmptyStep3Body),
        ].indexed)
          SyncRow(
            leading: StepNumber(i + 1),
            title: title,
            titleSize: 16.5,
            subtitle: body,
            divider: i > 0,
          ),
      ],
    );
  }
}
