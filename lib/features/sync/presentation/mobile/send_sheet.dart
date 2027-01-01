import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/crypto/totp.dart';
import '../../../../core/layout/duo_layout.dart';
import '../../../../core/locale/user_error.dart';
import '../../../../core/theme/glass.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../vault/domain/vault_item_model.dart';
import '../../domain/sync_models.dart';
import '../../providers/sync_providers.dart';
import '../sync_strings.dart';
import 'sync_widgets.dart';

/// 把条目的密码、验证码或用户名发到另一台设备。手机和电脑都用。
Future<void> showSendSheet(
  BuildContext context,
  WidgetRef ref, {
  required VaultItemDetail item,
}) async {
  final loc = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final sentTo = DuoLayout.of(context).isDesktop
      // 底部弹层在电脑上会靠到右页下面，这里要在窗口正中
      ? await showDialog<String>(
          context: context,
          barrierColor: context.skin.scrim,
          builder: (context) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Material(
                  color: context.skin.isDark
                      ? context.skin.surface
                      : context.skin.bg,
                  borderRadius: BorderRadius.circular(34),
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: _padding,
                    child: _SendSheet(item: item),
                  ),
                ),
              ),
            ),
          ),
        )
      : await showModalBottomSheet<String>(
          context: context,
          // 底部导航栏叠在页面上面，弹层要放到最外层才不会被它盖住
          useRootNavigator: true,
          backgroundColor: Colors.transparent,
          barrierColor: context.skin.scrim,
          elevation: 0,
          isScrollControlled: true,
          builder: (_) => KeySheet(
            padding: _padding,
            child: _SendSheet(item: item),
          ),
        );
  if (sentTo != null) {
    messenger.showSnackBar(SnackBar(content: Text(loc.syncSendDone(sentTo))));
  }
}

const _padding = EdgeInsets.fromLTRB(20, 24, 20, 20);

enum _Field { password, code, username }

class _SendSheet extends ConsumerStatefulWidget {
  final VaultItemDetail item;
  const _SendSheet({required this.item});

  @override
  ConsumerState<_SendSheet> createState() => _SendSheetState();
}

class _SendSheetState extends ConsumerState<_SendSheet> {
  /// 每一项发什么。验证码在点下去的那一刻才算，弹层开着跨过 30 秒也不会发出过期的
  late final Map<_Field, String Function()> _values = () {
    final login = widget.item.loginData;
    final password = login?.password ?? '';
    final username = login?.username ?? '';
    final totp = TotpConfig.tryParse(login?.totp ?? '');
    return {
      if (password.isNotEmpty) _Field.password: () => password,
      if (totp != null)
        _Field.code: () => totp.generate(DateTime.now().millisecondsSinceEpoch),
      if (username.isNotEmpty) _Field.username: () => username,
    };
  }();
  late _Field? _field = _values.keys.firstOrNull;

  String? _sendingTo;
  String? _error;

  Future<void> _send(PeerDevice peer) async {
    final value = _values[_field];
    if (value == null || _sendingTo != null) return;
    final loc = AppLocalizations.of(context);
    final name = peerLabel(context, peer, ref.read(syncStateProvider).peers);
    setState(() {
      _sendingTo = peer.id;
      _error = null;
    });
    String? error;
    try {
      error = sendErrorText(
        loc,
        await ref
            .read(syncServiceProvider)
            .sendText(value(), peerId: peer.id, sensitive: true),
        name,
      );
    } catch (e, st) {
      error = userErrorMessage(loc, e, st, 'send field');
    }
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(name);
      return;
    }
    setState(() {
      _sendingTo = null;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final all = ref.watch(syncStateProvider).peers;
    // 在线的排前面，其余保持原来的顺序
    final peers = [
      ...all.where((p) => p.online),
      ...all.where((p) => !p.online),
    ];
    final field = _field;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: FitTitle(
                    loc.syncSendTitle,
                    style: context.appTitle(
                      23,
                      color: skin.textPrimary,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  field == null ? loc.syncSendNothing : loc.syncSendBody,
                  style: TextStyle(
                    fontSize: 14.5,
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                    color: skin.textTertiary,
                  ),
                ),
                if (field != null) ...[
                  const SizedBox(height: 16),
                  KeySegmented<_Field>(
                    options: [
                      for (final f in _values.keys)
                        (
                          f,
                          switch (f) {
                            _Field.password => loc.syncSendPassword,
                            _Field.code => loc.syncSendCode,
                            _Field.username => loc.syncSendUsername,
                          },
                        ),
                    ],
                    value: field,
                    onChanged: (f) => setState(() {
                      _field = f;
                      _error = null;
                    }),
                  ),
                  const SizedBox(height: 8),
                  if (peers.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Text(
                        loc.syncSendNoPeer,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.45,
                          fontWeight: FontWeight.w600,
                          color: skin.textPrimary,
                        ),
                      ),
                    ),
                  for (final p in peers) _peerRow(loc, p, peers),
                  if (_error != null)
                    Semantics(
                      liveRegion: true,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          _error!,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.4,
                            fontWeight: FontWeight.w600,
                            color: skin.danger,
                          ),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        KeyButton(
          label: loc.syncClose,
          style: KeyButtonStyle.quiet,
          minHeight: 52,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _peerRow(AppLocalizations loc, PeerDevice p, List<PeerDevice> all) {
    final skin = context.skin;
    final row = SyncRow(
      leading: DeviceChip(DeviceLook.of(p.platform)),
      title: p.name,
      maxTitleLines: 2,
      subtitle: peerNote(context, p, all, peerLinkText(loc, p.link)),
      minHeight: 70,
      inset: 0,
      trailing: p.online
          ? Semantics(
              label: loc.syncSendTo(peerLabel(context, p, all)),
              child: SyncSmallButton(
                label: loc.syncSend,
                fill: skin.accent,
                foreground: skin.onAccent,
                busy: _sendingTo == p.id,
                onTap: () => _send(p),
              ),
            )
          : null,
    );
    return p.online ? row : Opacity(opacity: .5, child: row);
  }
}
