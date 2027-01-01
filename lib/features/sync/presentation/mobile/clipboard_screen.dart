import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/clipboard_bridge_provider.dart';
import '../../../../core/theme/glass.dart';
import '../../../../core/theme/keys/key_art.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../settings/presentation/settings_widgets.dart';
import '../../domain/sync_models.dart';
import '../../providers/sync_providers.dart';
import '../sync_strings.dart';
import 'sync_widgets.dart';

/// 剪贴板（`/sync/clipboard`）：把手机上的文字发到电脑，看最近收发的。
class ClipboardScreen extends ConsumerWidget {
  const ClipboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final clip = ref.watch(clipboardSyncProvider);
    final peers = ref.watch(syncStateProvider.select((s) => s.peers));
    final service = ref.read(syncServiceProvider);
    final targets = [
      for (final p in peers)
        if (p.syncClipboard) p,
    ];
    final on = clip.enabled;

    final mainSwitch = SettingsRow(
      label: loc.syncClipSwitch,
      switchValue: on,
      onSwitch: peers.isEmpty && !on
          ? null
          : (v) => guardSync(
                context,
                'clipboard switch',
                () => service.setClipboardEnabled(v),
              ),
    );

    return SyncPage(
      title: loc.syncClipboard,
      look: DeviceLook.clipboard,
      action: on && clip.recent.isNotEmpty
          ? (
              icon: Icons.delete_outline_rounded,
              label: loc.syncClipClear,
              onTap: service.clearClipboardHistory,
            )
          : null,
      children: on
          ? [
              if (targets.isEmpty)
                _ChooseDevices(peers)
              else
                _SendCard(targets),
              _Recent(clip.recent),
              SyncBodyText(loc.syncClipLimit, top: 18),
              const SizedBox(height: 10),
              mainSwitch,
            ]
          : [
              SyncArt(
                color: DeviceLook.clipboard.groundOf(context.skin),
                art: const [
                  TileKey(
                    look: DeviceLook.clipboard,
                    canvas: Size(362, 176),
                    pose: KeyPose(262, 62, 48, .8),
                  ),
                ],
              ),
              SyncHeadline(
                title: loc.syncClipOffTitle,
                body: loc.syncClipOffBody,
              ),
              const SizedBox(height: 10),
              mainSwitch,
              if (peers.isEmpty) SyncBodyText(loc.syncClipNoPeer),
              SyncBodyText(loc.syncClipOffPrivacy, top: 10),
            ],
    );
  }
}

/// 总开关开了，但还没有一台设备打开剪贴板。
class _ChooseDevices extends ConsumerWidget {
  final List<PeerDevice> peers;
  const _ChooseDevices(this.peers);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    if (peers.isEmpty) return SyncBodyText(loc.syncClipNoPeer);
    final service = ref.read(syncServiceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassSectionTitle(label: loc.syncClipChoose),
        for (final (i, p) in peers.indexed)
          MergeSemantics(
            child: SyncRow(
              leading: DeviceChip(DeviceLook.of(p.platform)),
              title: p.name,
              maxTitleLines: 2,
              subtitle: peerNote(context, p, peers, peerLinkText(loc, p.link)),
              divider: i > 0,
              trailing: Semantics(
                toggled: false,
                child: GlassSwitch(
                  value: false,
                  onChanged: (_) => guardSync(
                    context,
                    'clipboard peer switch',
                    () => service.setSyncClipboard(p.id, true),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// 黄色大卡片：选发给哪台，粘贴并发送。
class _SendCard extends ConsumerStatefulWidget {
  final List<PeerDevice> targets;
  const _SendCard(this.targets);

  @override
  ConsumerState<_SendCard> createState() => _SendCardState();
}

class _SendCardState extends ConsumerState<_SendCard> {
  static const _all = '';

  /// 用户选的设备，null 是还没选过，用第一台在线的
  String? _picked;
  bool _busy = false;

  List<PeerDevice> get _online => [
        for (final p in widget.targets)
          if (p.online) p,
      ];

  bool get _toAll => _picked == _all && _online.length > 1;

  PeerDevice get _target =>
      widget.targets.where((p) => p.id == _picked).firstOrNull ??
      _online.firstOrNull ??
      widget.targets.first;

  Future<void> _send() async {
    final toAll = _toAll;
    final target = _target;
    final targets = toAll ? _online : [target];
    setState(() => _busy = true);
    var results = [SendResult.empty];
    final ran = await guardSync(context, 'paste and send', () async {
      final text = await ref.read(clipboardBridgeProvider).read();
      if (text == null || text.trim().isEmpty) return;
      final service = ref.read(syncServiceProvider);
      // 认不出是不是从别的密码管理器复制的密码，一律当敏感内容：不进记录，30 秒后
      // 清掉。另一部手机也因此会直接写进剪贴板，不用去最近记录里点复制
      results = await Future.wait([
        for (final p in targets)
          service.sendText(text, peerId: p.id, sensitive: true),
      ]);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ran) {
      showSyncSnack(context, _resultText(context, targets, results));
    }
  }

  String _resultText(
    BuildContext context,
    List<PeerDevice> targets,
    List<SendResult> results,
  ) {
    final loc = AppLocalizations.of(context);
    final all = ref.read(syncStateProvider).peers;
    final failed = [
      for (final (i, r) in results.indexed)
        if (r != SendResult.sent) targets[i],
    ];
    if (failed.isEmpty) {
      return loc.syncSendDone(deviceNames(context, targets, all));
    }
    final first = results.firstWhere((r) => r != SendResult.sent);
    // 空的、太长的和设备无关
    if (targets.length == 1 ||
        first == SendResult.empty ||
        first == SendResult.tooLong) {
      return sendErrorText(
        loc,
        first,
        peerLabel(context, failed.first, all),
      )!;
    }
    return loc.syncSendPartly(
      deviceNames(context, failed, all),
      loc.syncClipboardSwitch,
    );
  }

  void _pick() {
    final loc = AppLocalizations.of(context);
    final all = ref.read(syncStateProvider).peers;
    String label(PeerDevice p) => peerLabel(context, p, all);
    showSettingsChoiceSheet<String>(
      context: context,
      title: loc.syncClipPick,
      options: [
        for (final p in widget.targets)
          (
            p.id,
            p.online
                ? label(p)
                : loc.syncJoin(label(p), peerLinkText(loc, p.link)),
          ),
        if (_online.length > 1) (_all, loc.syncClipAllDevices),
      ],
      current: _toAll ? _all : _target.id,
      onSelected: (v) => setState(() => _picked = v),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    const look = DeviceLook.clipboard;
    final ink = look.palette.ink;
    final target = _target;
    final toAll = _toAll;
    final canSend = toAll || target.online;
    final computer = target.platform.isDesktop;
    final style = TextStyle(
      fontSize: 14,
      height: 1.43,
      fontWeight: FontWeight.w600,
      color: ink,
    );
    return LayoutBuilder(
      builder: (context, c) {
        final textWidth =
            (c.maxWidth - kHPadding * 2 - 142).clamp(150.0, 420.0);
        return SyncTile(
          color: look.groundOf(context.skin),
          minHeight: 206,
          art: const [
            TileKey(
              look: look,
              canvas: Size(362, 206),
              pose: KeyPose(300, 62, 48, .72),
            ),
          ],
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 20, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6),
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: textWidth),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: FitTitle(
                              toAll
                                  ? loc.syncClipToDevices
                                  : computer
                                      ? loc.syncClipToComputer
                                      : loc.syncClipToPhone,
                              maxLines: 3,
                              style: context.appTitle(
                                24,
                                color: ink,
                                height: 1.25,
                              ),
                            ),
                          ),
                          Text(
                            !canSend
                                ? peerLinkText(loc, target.link)
                                : computer && !toAll
                                    ? loc.syncClipToComputerHint
                                    : loc.syncClipToHint,
                            style: style,
                          ),
                          _TargetPill(
                            label: toAll
                                ? loc.syncClipAllDevices
                                : peerLabel(
                                    context,
                                    target,
                                    ref.watch(syncStateProvider).peers,
                                  ),
                            hint: loc.syncClipPick,
                            onTap: widget.targets.length > 1 ? _pick : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                KeyButton(
                  label: loc.syncClipPasteSend,
                  leading: const Icon(Icons.content_paste_go_rounded),
                  minHeight: 54,
                  fill: canSend ? ink : ink.withValues(alpha: .12),
                  foreground: canSend ? Colors.white : ink,
                  busy: _busy,
                  onPressed: canSend ? _send : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 发给哪台：只有一台时只显示名字。
class _TargetPill extends StatelessWidget {
  final String label;
  final String hint;
  final VoidCallback? onTap;
  const _TargetPill({
    required this.label,
    required this.hint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ink = DeviceLook.clipboard.palette.ink;
    return Semantics(
      container: true,
      button: onTap == null ? null : true,
      hint: onTap == null ? null : hint,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        // 药丸 34 高，上下留白也能点
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 10, 0, 6),
          child: Container(
            constraints: const BoxConstraints(minHeight: 34),
            padding: const EdgeInsetsDirectional.fromSTEB(14, 5, 10, 5),
            decoration: BoxDecoration(
              color: const Color(0x80FFFFFF),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                if (onTap != null)
                  Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Recent extends ConsumerWidget {
  final List<ClipEntry> entries;
  const _Recent(this.entries);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassSectionTitle(
          label: loc.syncClipRecent,
          trailing: entries.isEmpty ? null : loc.syncClipRecentNote,
          wrapTrailing: true,
        ),
        if (entries.isEmpty) SyncBodyText(loc.syncClipRecentEmpty),
        for (final (i, e) in entries.indexed)
          SyncRow(
            leading: DeviceChip(DeviceLook.of(e.platform), size: 42),
            title: _preview(e.text),
            titleSize: 16,
            maxTitleLines: 1,
            minHeight: 72,
            subtitle: loc.syncJoin(
              e.isSelf ? loc.syncClipThisPhone : e.deviceName,
              syncTimeText(context, e.at),
            ),
            divider: i > 0,
            trailing: Icon(
              Icons.content_copy_rounded,
              size: 20,
              color: context.skin.textTertiary,
              semanticLabel: loc.commonCopy,
            ),
            onTap: () async {
              final ok = await guardSync(
                context,
                'copy clip',
                () => ref.read(clipboardBridgeProvider).write(e.text),
              );
              if (ok && context.mounted) {
                showSyncSnack(context, loc.syncClipCopied);
              }
            },
          ),
      ],
    );
  }

  /// 一条最多 100 KB，只拿开头一段排版，换行并成空格
  static String _preview(String text) =>
      (text.length > 200 ? text.substring(0, 200) : text)
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
}
