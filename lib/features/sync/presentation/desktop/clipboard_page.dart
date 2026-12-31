import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/layout/book_tile.dart';
import '../../../../core/platform/clipboard_bridge_provider.dart';
import '../../../../core/theme/glass.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../settings/presentation/settings_widgets.dart';
import '../../providers/sync_providers.dart';
import '../mobile/sync_widgets.dart';
import '../sync_strings.dart';
import 'desktop_sync_widgets.dart';

/// 剪贴板同步的开关和最近记录。
class ClipboardPage extends ConsumerWidget {
  const ClipboardPage({super.key});

  /// 自己写进剪贴板的内容不会再被当成新复制的发出去
  Future<void> _copy(BuildContext context, WidgetRef ref, String text) async {
    final copied = AppLocalizations.of(context).syncClipCopied;
    final ok = await guardSync(
      context,
      'copy clipboard entry',
      () => ref.read(clipboardBridgeProvider).write(text),
    );
    if (ok && context.mounted) showSyncSnack(context, copied);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final clipboard = ref.watch(clipboardSyncProvider);
    final hasDevice = ref.watch(
      syncStateProvider.select((s) => s.peers.any((p) => p.syncClipboard)),
    );
    final service = ref.read(syncServiceProvider);
    const look = DeviceLook.clipboard;
    const margin = EdgeInsets.fromLTRB(
      kDesktopCardInset,
      4,
      kDesktopCardInset,
      8,
    );

    return BookTile(
      title: loc.syncClipboard,
      subtitle: loc.syncDesktopClipSub,
      userText: false,
      shape: look.shape,
      palette: look.palette,
      ground: look.groundOf(skin),
      footer: DesktopFooter(
        text: loc.syncDesktopClipFooter,
        actionLabel: loc.syncClipClear,
        onAction:
            clipboard.recent.isEmpty ? null : service.clearClipboardHistory,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (clipboard.blockedBySystem)
            DesktopNotice(
              icon: Icons.block_rounded,
              title: loc.syncDesktopClipBlocked,
              text: loc.syncDesktopClipBlockedBody,
              onTap: () => openMacPrivacy(context, MacPrivacy.pasteboard),
              margin: margin,
            )
          else if (clipboard.enabled && !hasDevice)
            DesktopNotice(
              icon: Icons.info_outline_rounded,
              text: loc.syncDesktopClipNoDevice(loc.syncClipboardSwitch),
              margin: margin,
            ),
          SettingsRows(
            inset: kDesktopCardInset,
            children: [
              SettingsRow(
                label: loc.syncClipboardSwitch,
                subtitle: ref.watch(clipboardNeedsFocusProvider)
                    ? loc.syncDesktopClipWaylandHint
                    : loc.syncDesktopClipMainHint,
                inset: kDesktopCardInset,
                switchValue: clipboard.enabled,
                onSwitch: (v) => guardSync(
                  context,
                  'toggle clipboard',
                  () => service.setClipboardEnabled(v),
                ),
              ),
              SettingsRow(
                label: loc.syncDesktopClipSkip,
                subtitle: loc.syncDesktopClipSkipHint,
                inset: kDesktopCardInset,
                switchValue: clipboard.skipConcealed,
                onSwitch: (v) => guardSync(
                  context,
                  'toggle skip concealed',
                  () => service.setSkipConcealed(v),
                ),
              ),
            ],
          ),
          DesktopSectionTitle(
            loc.syncClipRecent,
            note: loc.syncClipRecentNote,
            padding: const EdgeInsets.fromLTRB(
              kDesktopCardInset,
              18,
              kDesktopCardInset,
              5,
            ),
          ),
          if (clipboard.recent.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: kDesktopCardInset,
                vertical: 14,
              ),
              child: Text(
                loc.syncClipRecentEmpty,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: skin.textTertiary,
                ),
              ),
            ),
          for (final entry in clipboard.recent)
            SyncRow(
              inset: kDesktopCardInset,
              divider: true,
              titleSize: 16.5,
              maxTitleLines: 1,
              leading: DeviceChip(DeviceLook.of(entry.platform), size: 38),
              // 多行文字压成一行，行尾省略
              title: entry.text.replaceAll(RegExp(r'\s+'), ' ').trim(),
              subtitle: loc.syncJoin(
                entry.isSelf ? loc.syncDesktopThisComputer : entry.deviceName,
                syncTimeText(context, entry.at),
              ),
              trailing: GlassTapTarget(
                label: loc.commonCopy,
                onTap: () => _copy(context, ref, entry.text),
                child: SizedBox.square(
                  dimension: kMinTapTarget,
                  child: Icon(
                    Icons.content_copy_rounded,
                    size: 20,
                    color: skin.textTertiary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
