import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/layout/book_tile.dart';
import '../../../../core/layout/duo_layout.dart';
import '../../../../core/theme/glass.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/sync_models.dart';
import '../../providers/sync_providers.dart';
import '../confirm_identity.dart';
import '../mobile/sync_widgets.dart';
import '../pairing_qr.dart';
import '../removed_items.dart';
import '../sync_strings.dart';
import 'desktop_sync_widgets.dart';

const _inset = EdgeInsets.symmetric(horizontal: kDesktopCardInset);

/// 添加设备：显示二维码等手机扫，或者和附近的电脑核对数字，直到合并完成。
///
/// 只要这一页在，附近的电脑就看得见这台；离开时取消配对。
class PairingPage extends ConsumerStatefulWidget {
  /// 配好了，参数是新设备的 id；没配成就离开时是 null
  final ValueChanged<String?> onDone;

  /// 不再和附近那台电脑配对，左页取消选中
  final VoidCallback onNearbyReset;

  const PairingPage({
    super.key,
    required this.onDone,
    required this.onNearbyReset,
  });

  @override
  ConsumerState<PairingPage> createState() => PairingPageState();
}

class PairingPageState extends ConsumerState<PairingPage> {
  late final SyncService _service = ref.read(syncServiceProvider);
  Future<void>? _starting;

  /// 刚打开、还没去生成二维码时先转圈，不显示“已失效”
  bool _everStarted = false;

  /// 正在验证身份或等服务回应，按钮不能再点
  bool _busy = false;

  /// 一边删过的条目里，用户选了删除的
  final _delete = <String>{};

  @override
  void initState() {
    super.initState();
    // 合并做到一半时用户可能离开又回来，接着看，不能重新开始
    if (_service.pairing.value is! PairingMerging) {
      // 启动会马上改状态，不能在建页面的过程中改
      scheduleMicrotask(() {
        if (mounted) _start();
      });
    }
  }

  @override
  void dispose() {
    final service = _service;
    // 树正在拆，状态变化要等这一帧结束再通知
    scheduleMicrotask(() async {
      if (service.pairing.value is PairingMerging) return;
      try {
        await service.cancelPairing();
      } catch (e) {
        debugPrint('Cancel pairing failed: ${e.runtimeType}');
      }
    });
    super.dispose();
  }

  Future<void> _start() {
    final run = guardSync(context, 'start pairing', _service.startPairing);
    setState(() {
      _starting = run;
      _everStarted = true;
    });
    return run.whenComplete(() {
      if (mounted) setState(() => _starting = null);
    });
  }

  /// 左页选了附近的一台电脑。
  Future<void> pairNearby(String id) async {
    // 要先开始配对，对方才看得见这台
    await Future<void>.value();
    await _starting;
    if (!mounted) return;
    await guardSync(
      context,
      'pair with nearby',
      () => _service.pairWithNearby(id),
    );
  }

  Future<void> _restart() async {
    widget.onNearbyReset();
    await guardSync(context, 'cancel pairing', _service.cancelPairing);
    if (mounted) await _start();
  }

  Future<void> _finish(String? peerId) async {
    await guardSync(context, 'finish pairing', _service.cancelPairing);
    if (!mounted) return;
    widget.onDone(peerId);
    // 没有别的设备时还停在这一页，重新给一个二维码
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _service.pairing.value is PairingIdle) _start();
    });
  }

  Future<void> _confirm(PairingState asked, String peerName) async {
    if (_busy) return;
    final loc = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final ok = await confirmIdentity(
        context,
        ref,
        reason: loc.syncPairReason(peerName),
      );
      if (!mounted) return;
      if (!ok) {
        showSyncSnack(context, loc.syncPairNotVerified);
        return;
      }
      // 验证身份要几秒，这期间可能已经换成另一次配对，不能把同意用到别的设备上
      if (!identical(_service.pairing.value, asked)) return;
      await guardSync(context, 'confirm pairing', _service.confirmPairing);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _merge() async {
    if (_busy) return;
    setState(() => _busy = true);
    await guardSync(
      context,
      'confirm merge',
      () => _service.confirmMerge(delete: {..._delete}),
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    const look = DeviceLook.add;
    final state = ref.watch(pairingStateProvider);
    // 换成另一次配对后，上次的选择不能带过去
    ref.listen(pairingStateProvider, (_, next) {
      if (next is! PairingPreview) _delete.clear();
    });

    final expired =
        state is PairingFailed && state.error == PairingError.expired;
    final (String title, String subtitle, bool named, Widget body) =
        switch (state) {
      PairingShowCode() => (
          loc.syncDesktopAddPhone,
          loc.syncDesktopAddPhoneSub,
          false,
          _QrBody(code: state, busy: _starting != null, onRenew: _start),
        ),
      PairingFailed() when !expired => () {
          final text = pairingErrorText(loc, state);
          return (
            text.title,
            '',
            state.peerName != null,
            _FailedBody(
              error: state.error,
              text: text.body,
              onRetry: _restart,
            ),
          );
        }(),
      PairingIdle() || PairingFailed() => (
          loc.syncDesktopAddPhone,
          loc.syncDesktopAddPhoneSub,
          false,
          _QrBody(
            code: null,
            busy: _starting != null || state is PairingIdle && !_everStarted,
            onRenew: _start,
          ),
        ),
      PairingConfirmCode() => (
          loc.syncDesktopPairWith(state.peerName),
          loc.syncDesktopPairWithSub,
          true,
          _CodeBody(
            state: state,
            busy: _busy,
            onSame: () => _confirm(state, state.peerName),
            onDifferent: _restart,
          ),
        ),
      PairingConnecting(:final peerName) => (
          peerName == null
              ? loc.syncPairConnecting
              : loc.syncPairConnectingTo(peerName),
          '',
          peerName != null,
          _WaitBody(text: loc.syncPairKeepOpen, onCancel: _restart),
        ),
      PairingWaiting(:final peerName, :final code) => (
          loc.syncPairWaiting(peerName),
          '',
          true,
          _WaitBody(
            text: loc.syncPairWaitingBody,
            code: code,
            onCancel: _restart,
          ),
        ),
      // 电脑不扫码，到这里都是别的设备扫了这台的二维码
      PairingConfirmScan(:final peerName, :final code) => (
          loc.syncDesktopPairWith(peerName),
          loc.syncDesktopScannedSub,
          true,
          _ScannedBody(
            peerName: peerName,
            code: code,
            busy: _busy,
            onConfirm: () => _confirm(state, peerName),
            onCancel: _restart,
          ),
        ),
      PairingPreview(:final peerName, :final preview) => (
          loc.syncMergeTitle,
          loc.syncDesktopPairWith(peerName),
          false,
          _PreviewBody(
            peerName: peerName,
            preview: preview,
            delete: _delete,
            onDelete: (id, {required delete}) => setState(
              () => delete ? _delete.add(id) : _delete.remove(id),
            ),
            busy: _busy,
            onMerge: _merge,
            onLater: () => _finish(null),
          ),
        ),
      PairingMerging(:final peerName) => (
          loc.syncMerging,
          '',
          false,
          _WaitBody(text: loc.syncMergingBody(peerName)),
        ),
      PairingDone(:final peerId, :final peerName) => (
          loc.syncDoneTitle(peerName),
          '',
          true,
          _DoneBody(onDone: () => _finish(peerId)),
        ),
    };

    return BookTile(
      title: title,
      subtitle: subtitle,
      userText: named,
      userSubtitle: false,
      shape: look.shape,
      palette: look.palette,
      ground: look.groundOf(context.skin),
      child: body,
    );
  }
}

/// 二维码和三步说明。[code] 为 null 是还没生成或者已经失效。
class _QrBody extends StatefulWidget {
  final PairingShowCode? code;
  final bool busy;
  final VoidCallback onRenew;
  const _QrBody({
    required this.code,
    required this.busy,
    required this.onRenew,
  });

  @override
  State<_QrBody> createState() => _QrBodyState();
}

class _QrBodyState extends State<_QrBody> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    const look = DeviceLook.add;
    final code = widget.code;
    final left = code == null
        ? 0
        : (code.expiresAt.difference(DateTime.now()).inMilliseconds / 1000)
            .ceil();
    final live = code != null && left > 0;
    final time = '${left ~/ 60}:${'${left % 60}'.padLeft(2, '0')}';
    final faint = TextStyle(
      fontSize: 14.5,
      height: 1.45,
      fontWeight: FontWeight.w600,
      color: skin.textTertiary,
    );

    return LayoutBuilder(builder: (context, c) {
      final width = c.maxWidth - kDesktopCardInset * 2;
      final wide = width >= 440;
      final size = wide ? (width * .54).clamp(230.0, 327.0) : width * .5;
      final qr = SizedBox.square(
        dimension: size,
        child: live
            ? PairingQr(
                data: code.payload,
                size: size,
                label: loc.syncShowCodeA11y,
              )
            : _QrPlaceholder(busy: widget.busy),
      );
      final steps = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, text) in [
            loc.syncDesktopStep1,
            loc.syncDesktopStep2,
            loc.syncDesktopStep3,
          ].indexed)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 14),
              child: DesktopStep(i + 1, text, look: look),
            ),
        ],
      );
      final note = live
          ? Text(loc.syncDesktopCodeLeft(time), style: faint)
          : widget.busy
              ? const SizedBox.shrink()
              : Text(loc.syncDesktopCodeExpired, style: faint);
      final renew = SyncSmallButton(
        icon: Icons.refresh_rounded,
        label: loc.syncDesktopNewCode,
        busy: widget.busy,
        onTap: widget.onRenew,
      );
      final line = Container(
        height: 1,
        margin: const EdgeInsets.symmetric(vertical: 14),
        color: skin.divider,
      );

      return Container(
        // 卡片高的时候放在中间：窗口高减去标题区、卡下边和卡里的上下边距
        constraints: BoxConstraints(
          minHeight: math.max(
            0,
            DuoLayout.of(context).size.height - 222 - 22 - 46,
          ),
        ),
        alignment: Alignment.center,
        padding: _inset,
        child: wide
            ? Row(
                children: [
                  qr,
                  const SizedBox(width: 30),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        steps,
                        line,
                        note,
                        const SizedBox(height: 10),
                        renew,
                      ],
                    ),
                  ),
                ],
              )
            // 窄窗口：倒计时和按钮放到下面一行，不用滚动就能看到
            : Column(
                children: [
                  Row(
                    children: [
                      qr,
                      const SizedBox(width: 18),
                      Expanded(child: steps),
                    ],
                  ),
                  line,
                  Row(
                    children: [
                      Expanded(child: note),
                      const SizedBox(width: 12),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 170),
                        child: renew,
                      ),
                    ],
                  ),
                ],
              ),
      );
    });
  }
}

/// 没有可用的二维码时占住同样大的地方：正在生成时转圈，失效了画个图标。
class _QrPlaceholder extends StatelessWidget {
  final bool busy;
  const _QrPlaceholder({required this.busy});

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: skin.fillSubtle,
        borderRadius: BorderRadius.circular(25),
      ),
      child: busy
          ? const CircularProgressIndicator(strokeWidth: 3)
          : ExcludeSemantics(
              child: Icon(
                Icons.timer_off_outlined,
                size: 44,
                color: skin.textTertiary,
              ),
            ),
    );
  }
}

/// 6 位数字，两台设备对着看。
class _Digits extends StatelessWidget {
  final String code;
  const _Digits(this.code);

  @override
  Widget build(BuildContext context) {
    const look = DeviceLook.add;
    Widget digit(String d) => Container(
          width: 75,
          height: 100,
          margin: const EdgeInsets.symmetric(horizontal: 4.5),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: look.groundOf(context.skin),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            d,
            textScaler: TextScaler.noScaling,
            style: context
                .userTitle(52, color: look.palette.ink)
                .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        );
    return Semantics(
      label: code.split('').join(' '),
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          // 数字在从右往左的语言里也从左往右念
          textDirection: TextDirection.ltr,
          children: [
            for (final (i, d) in code.split('').indexed) ...[
              if (i == code.length ~/ 2) const SizedBox(width: 18),
              digit(d),
            ],
          ],
        ),
      ),
    );
  }
}

/// 数字下面的一句：另一台上的要一样。
class _SameCode extends StatelessWidget {
  const _SameCode();

  @override
  Widget build(BuildContext context) => Text(
        AppLocalizations.of(context).syncPairSameCode,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 16,
          height: 1.5,
          fontWeight: FontWeight.w700,
          color: context.skin.textPrimary,
        ),
      );
}

/// 两台电脑核对 6 位数字。
class _CodeBody extends ConsumerWidget {
  final PairingConfirmCode state;
  final bool busy;
  final VoidCallback onSame;
  final VoidCallback onDifferent;
  const _CodeBody({
    required this.state,
    required this.busy,
    required this.onSame,
    required this.onDifferent,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final waiting = state.waitingForPeer;
    final same = switch (ref.watch(confirmIdentityMethodProvider).valueOrNull) {
      IdentityMethod.touchId => loc.syncDesktopSameTouch,
      IdentityMethod.password => loc.syncDesktopSamePassword,
      _ => loc.syncPairCodeSame,
    };

    return Padding(
      padding: _inset,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          _Digits(state.code),
          const SizedBox(height: 28),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Text(
                loc.syncDesktopPairCheck(
                  state.peerName,
                  loc.syncPairCodeDifferent,
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.6,
                  fontWeight: FontWeight.w600,
                  color: skin.textTertiary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          _TwoButtons(
            quiet: loc.syncPairCodeDifferent,
            onQuiet: onDifferent,
            strong: waiting ? loc.syncPairWaiting(state.peerName) : same,
            busy: waiting || busy,
            onStrong: onSame,
          ),
          const SizedBox(height: 18),
          Text(
            loc.syncDesktopPairAfter,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5,
              height: 1.45,
              fontWeight: FontWeight.w500,
              color: skin.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

/// 有设备扫了这台电脑的二维码，问是不是自己的。
class _ScannedBody extends ConsumerWidget {
  final String peerName;
  final String code;
  final bool busy;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  const _ScannedBody({
    required this.peerName,
    required this.code,
    required this.busy,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return Padding(
      padding: _inset,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          _Digits(code),
          const SizedBox(height: 14),
          const _SameCode(),
          const SizedBox(height: 18),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Text(
                loc.syncDesktopScannedBody(peerName),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.6,
                  fontWeight: FontWeight.w600,
                  color: skin.textTertiary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          _TwoButtons(
            quiet: loc.commonCancel,
            onQuiet: onCancel,
            strong: switch (
                ref.watch(confirmIdentityMethodProvider).valueOrNull) {
              IdentityMethod.touchId => loc.syncPairConfirmTouch,
              IdentityMethod.password => loc.syncPairConfirmPassword,
              _ => loc.syncPairConfirmBiometric,
            },
            busy: busy,
            onStrong: onConfirm,
          ),
          const SizedBox(height: 18),
          Text(
            loc.syncDesktopPairAfter,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5,
              height: 1.45,
              fontWeight: FontWeight.w500,
              color: skin.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

/// 一主一次两个按钮。并排放不下时上下排，主要的在上面。
class _TwoButtons extends StatelessWidget {
  final String quiet;
  final VoidCallback? onQuiet;
  final String strong;
  final bool busy;
  final VoidCallback onStrong;
  const _TwoButtons({
    required this.quiet,
    required this.onQuiet,
    required this.strong,
    required this.busy,
    required this.onStrong,
  });

  @override
  Widget build(BuildContext context) {
    final no = KeyButton(
      label: quiet,
      style: KeyButtonStyle.quiet,
      onPressed: onQuiet,
    );
    final yes = KeyButton(label: strong, busy: busy, onPressed: onStrong);
    return LayoutBuilder(
      builder: (context, c) =>
          c.maxWidth < MediaQuery.textScalerOf(context).scale(440)
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [yes, const SizedBox(height: 8), no],
                )
              : Row(
                  children: [
                    Expanded(flex: 5, child: no),
                    const SizedBox(width: 10),
                    Expanded(flex: 9, child: yes),
                  ],
                ),
    );
  }
}

/// 转圈和一句话。不能取消的时候（正在合并）没有按钮。
class _WaitBody extends StatelessWidget {
  final String text;
  final String? code;
  final VoidCallback? onCancel;
  const _WaitBody({required this.text, this.code, this.onCancel});

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Padding(
      padding: _inset,
      child: Column(
        children: [
          if (code case final code?) ...[
            const SizedBox(height: 24),
            _Digits(code),
            const SizedBox(height: 14),
            const _SameCode(),
            const SizedBox(height: 28),
          ] else
            const SizedBox(height: 60),
          SizedBox.square(
            dimension: 46,
            child: CircularProgressIndicator(
              strokeWidth: 4,
              color: skin.textPrimary,
            ),
          ),
          const SizedBox(height: 26),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              height: 1.55,
              fontWeight: FontWeight.w600,
              color: skin.textTertiary,
            ),
          ),
          if (onCancel != null) ...[
            const SizedBox(height: 26),
            SizedBox(
              width: 200,
              child: KeyButton(
                label: AppLocalizations.of(context).commonCancel,
                style: KeyButtonStyle.quiet,
                minHeight: 50,
                onPressed: onCancel,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 第一次合并的预览。
class _PreviewBody extends StatelessWidget {
  final String peerName;
  final MergePreview preview;

  /// 一边删过的条目里，选了删除的
  final Set<String> delete;
  final void Function(String id, {required bool delete}) onDelete;
  final bool busy;
  final VoidCallback onMerge;
  final VoidCallback onLater;
  const _PreviewBody({
    required this.peerName,
    required this.preview,
    required this.delete,
    required this.onDelete,
    required this.busy,
    required this.onMerge,
    required this.onLater,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;

    Widget count(int n, String label, Color fill, Color ink) => Expanded(
          child: Container(
            constraints: const BoxConstraints(minHeight: 100),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('$n', style: context.userTitle(34, color: ink)),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
              ],
            ),
          ),
        );
    final counts = preview.counts(delete);
    final mine = DeviceLook.of(DevicePlatform.macos);
    final theirs = DeviceLook.of(DevicePlatform.ios);

    return Padding(
      padding: _inset,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            loc.syncDesktopMergeSummary(
              preview.localTotal,
              peerName,
              preview.remoteTotal,
              counts.total,
            ),
            style: TextStyle(
              fontSize: 16,
              height: 1.55,
              fontWeight: FontWeight.w600,
              color: skin.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                count(
                  counts.gainLocal,
                  loc.syncDesktopMergeGainSelf,
                  mine.groundOf(skin),
                  mine.palette.ink,
                ),
                const SizedBox(width: 8),
                count(
                  counts.gainRemote,
                  loc.syncMergeGainPeer,
                  theirs.groundOf(skin),
                  theirs.palette.ink,
                ),
                const SizedBox(width: 8),
                count(
                  preview.same,
                  loc.syncMergeSame,
                  skin.fillSubtle,
                  skin.textPrimary,
                ),
              ],
            ),
          ),
          DesktopNotice(
            icon: Icons.history_rounded,
            text: loc.syncMergeSnapshot,
            margin: const EdgeInsets.only(top: 12),
          ),
          const SizedBox(height: 14),
          _TwoButtons(
            quiet: loc.syncMergeLater,
            onQuiet: busy ? null : onLater,
            strong: loc.syncMergeStart,
            busy: busy,
            onStrong: onMerge,
          ),
          if (preview.removed.isNotEmpty) ...[
            DesktopSectionTitle(
              loc.syncMergeRemoved,
              note: loc.syncDesktopItems(preview.removed.length),
              padding: const EdgeInsets.only(top: 22, bottom: 4),
            ),
            RemovedItems(
              items: preview.removed,
              peerName: peerName,
              delete: delete,
              onChanged: busy ? null : onDelete,
              inset: 0,
            ),
          ],
          if (preview.similar.isNotEmpty) ...[
            DesktopSectionTitle(
              loc.syncMergeSimilar,
              note: loc.syncMergeSimilarCount(preview.similar.length),
              padding: const EdgeInsets.only(top: 22, bottom: 4),
            ),
            for (final (i, item) in preview.similar.indexed)
              SyncRow(
                inset: 0,
                divider: i > 0,
                minHeight: 58,
                maxTitleLines: 1,
                leading: Icon(
                  Icons.key_rounded,
                  size: 22,
                  color: skin.textPrimary,
                ),
                title: item.title,
                subtitle: _similarText(loc, item),
              ),
          ],
        ],
      ),
    );
  }

  static String _similarText(AppLocalizations loc, SimilarItem item) {
    final diff = switch (item.diff) {
      SimilarDiff.password => loc.syncMergeDiffPassword,
      SimilarDiff.website => loc.syncMergeDiffWebsite,
      SimilarDiff.username => loc.syncMergeDiffUsername,
      SimilarDiff.other => loc.syncMergeDiffOther,
    };
    final name = item.subtitle;
    return name == null || name.isEmpty ? diff : loc.syncJoin(name, diff);
  }
}

class _DoneBody extends StatelessWidget {
  final VoidCallback onDone;
  const _DoneBody({required this.onDone});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return Padding(
      padding: _inset,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 6),
          Text(
            loc.syncDesktopDoneBody,
            style: TextStyle(
              fontSize: 16,
              height: 1.6,
              fontWeight: FontWeight.w600,
              color: skin.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          KeyButton(label: loc.commonDone, onPressed: onDone),
        ],
      ),
    );
  }
}

class _FailedBody extends StatelessWidget {
  final PairingError error;
  final String text;
  final VoidCallback onRetry;
  const _FailedBody({
    required this.error,
    required this.text,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return Padding(
      padding: _inset,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 16,
              height: 1.6,
              fontWeight: FontWeight.w600,
              color: skin.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          if (error == PairingError.noPermission) ...[
            KeyButton(
              label: loc.syncDesktopOpenSettings,
              onPressed: () => openMacPrivacy(context, MacPrivacy.localNetwork),
            ),
            const SizedBox(height: 10),
          ],
          KeyButton(
            label: loc.syncDesktopRetry,
            style: error == PairingError.noPermission
                ? KeyButtonStyle.quiet
                : KeyButtonStyle.strong,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
