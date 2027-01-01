import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/layout/duo_cover.dart';
import '../../../../core/layout/duo_layout.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/fit_label.dart';
import '../../../../core/theme/glass.dart';
import '../../../../core/theme/keys/key_art.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../vault/domain/vault_item_model.dart';
import '../../../vault/presentation/widgets/vault_home_extras.dart'
    show vaultKeyPalette;
import '../../../vault/presentation/widgets/vault_item_icon.dart';
import '../../../vault/providers/vault_providers.dart';
import '../../domain/sync_models.dart';
import '../../providers/sync_providers.dart';
import '../confirm_identity.dart';
import '../pairing_qr.dart';
import '../removed_items.dart';
import '../sync_strings.dart';
import 'pair_scan_screen.dart';
import 'sync_widgets.dart';

/// 配对的每一步，跟着 [pairingStateProvider] 换内容。关掉页面就取消配对。
class PairingFlowScreen extends ConsumerStatefulWidget {
  /// 在这部手机上显示二维码，等另一部手机扫
  final bool showCode;
  const PairingFlowScreen({super.key, this.showCode = false});

  static Route<void> route({bool showCode = false}) => MaterialPageRoute<void>(
        builder: (_) => PairingFlowScreen(showCode: showCode),
      );

  static Future<void> open(BuildContext context, {bool showCode = false}) =>
      Navigator.of(context).push(route(showCode: showCode));

  @override
  ConsumerState<PairingFlowScreen> createState() => _PairingFlowScreenState();
}

class _PairingFlowScreenState extends ConsumerState<PairingFlowScreen> {
  // dispose 里不能再用 ref，先取好
  late final SyncService _service;

  /// 退场动画期间服务已经回到空闲，照最后一步的样子画
  PairingState? _shown;

  /// 对方是什么设备，只有确认那一步带着，后面几步也要用
  DevicePlatform? _platform;
  bool _ended = false;
  bool _busy = false;
  bool _notVerified = false;

  /// 一边删过的条目里，用户选了删除的
  final _delete = <String>{};

  @override
  void initState() {
    super.initState();
    _service = ref.read(syncServiceProvider);
    _track(ref.read(pairingStateProvider));
    if (widget.showCode) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _newCode());
    }
  }

  @override
  void dispose() {
    // 密码库自动锁定时整页直接被移除，不经过返回
    if (!_ended && _shown is! PairingMerging) {
      scheduleMicrotask(() => _service.cancelPairing().ignore());
    }
    super.dispose();
  }

  void _track(PairingState state) {
    if (state is PairingIdle) return;
    _shown = state;
    _platform = switch (state) {
      PairingConfirmScan(:final platform) => platform,
      PairingConfirmCode(:final platform) => platform,
      _ => _platform,
    };
  }

  void _onPairing(PairingState state) {
    if (_ended) return;
    if (state is PairingIdle) {
      // 不是自己取消的：服务那边已经结束了，没有可以继续的
      if (_shown != null) {
        _ended = true;
        closeRoute(context);
      }
      return;
    }
    setState(() {
      if (state.runtimeType != _shown.runtimeType) _notVerified = false;
      // 换成另一次配对后，上次的选择不能带过去
      if (state is! PairingPreview) _delete.clear();
      _track(state);
    });
  }

  /// 不管停在哪一步，离开时都让服务回到空闲
  void _end() {
    if (_ended) return;
    _ended = true;
    _service.cancelPairing().ignore();
  }

  void _close() => Navigator.of(context).maybePop();

  Future<void> _newCode() async {
    if (!mounted) return;
    await guardSync(context, 'start pairing', _service.startPairing);
  }

  void _rescan() {
    _end();
    Navigator.of(context).pushReplacement(PairScanScreen.route());
  }

  /// 恢复备份后还没选其他设备要不要跟着改：先选，选完再配对
  Future<void> _resume({required bool push}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await resumeAfterRestore(context, _service, push: push);
    if (!mounted) return;
    setState(() => _busy = false);
    // 等的时候用户可能已经关掉这一页
    if (!ok || _ended) return;
    widget.showCode ? await _newCode() : _rescan();
  }

  Future<void> _confirm(String peerName) async {
    if (_busy) return;
    final loc = AppLocalizations.of(context);
    final asked = _shown;
    setState(() {
      _busy = true;
      _notVerified = false;
    });
    var ok = false;
    try {
      ok = await confirmIdentity(
        context,
        ref,
        reason: loc.syncPairReason(peerName),
      );
      if (!mounted || _ended) return;
      // 验证身份时对方可能已经取消，或者换成了别的设备，只确认用户看到的那一次
      if (ok && identical(_service.pairing.value, asked)) {
        await guardSync(context, 'confirm pairing', _service.confirmPairing);
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _notVerified = !ok;
        });
      }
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
    ref.listen(pairingStateProvider, (_, state) => _onPairing(state));
    final state = _shown;
    return PopScope(
      // 正在合并时不让离开，界面走了用户也不知道合没合完
      canPop: state is! PairingMerging,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _end();
      },
      child: switch (state) {
        null || PairingIdle() || PairingConnecting() => _connecting(state),
        PairingShowCode() => _ShowCodeView(
            state: state,
            onBack: _close,
            onRenew: _newCode,
          ),
        PairingConfirmScan(:final peerName, :final platform, :final code) =>
          _ConfirmView(
            peerName: peerName,
            platform: platform,
            code: code,
            busy: _busy,
            notVerified: _notVerified,
            onCancel: _close,
            onConfirm: () => _confirm(peerName),
          ),
        PairingConfirmCode() => _confirmCode(state),
        PairingWaiting(:final peerName, :final code) => _progress(
            title: (loc) => loc.syncPairWaiting(peerName),
            body: (loc) => loc.syncPairWaitingBody,
            code: code,
          ),
        PairingPreview(:final peerName, :final preview) => _PreviewView(
            peerName: peerName,
            peerPlatform: _platform,
            preview: preview,
            delete: _delete,
            onDelete: (id, {required delete}) => setState(
              () => delete ? _delete.add(id) : _delete.remove(id),
            ),
            busy: _busy,
            onStart: _merge,
            onLater: _close,
          ),
        PairingMerging(:final peerName) => _progress(
            title: (loc) => loc.syncMerging,
            body: (loc) => loc.syncMergingBody(peerName),
            canLeave: false,
          ),
        PairingDone(:final peerName) => _done(peerName),
        PairingFailed() => _failed(state),
      },
    );
  }

  DeviceLook get _look =>
      _platform == null ? DeviceLook.add : DeviceLook.of(_platform!);

  Widget _connecting(PairingState? state) {
    final name = state is PairingConnecting ? state.peerName : null;
    return _progress(
      title: (loc) => name == null
          ? loc.syncPairConnecting
          : loc.syncPairConnectingTo(name),
      body: (loc) => loc.syncPairKeepOpen,
    );
  }

  /// 只有进度、没有要用户决定的几步
  Widget _progress({
    required String Function(AppLocalizations) title,
    required String Function(AppLocalizations) body,
    String? code,
    bool canLeave = true,
  }) {
    final loc = AppLocalizations.of(context);
    return SyncPage(
      title: loc.syncPairTitle,
      look: _look,
      onBack: canLeave ? _close : null,
      showBack: canLeave,
      footer: [
        if (canLeave)
          KeyButton(
            label: loc.commonCancel,
            style: KeyButtonStyle.quiet,
            onPressed: _close,
          ),
      ],
      children: [
        _art(),
        SyncHeadline(title: title(loc), body: body(loc), userTitle: true),
        Padding(
          padding: const EdgeInsets.fromLTRB(kHPadding, 22, kHPadding, 0),
          child: LinearProgressIndicator(
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
            color: context.skin.strongFill,
            backgroundColor: context.skin.fillSubtle,
          ),
        ),
        if (code != null) ...[
          const SizedBox(height: 22),
          _CodeTile(code: code, look: _look, height: 104),
          SyncBodyText(loc.syncPairSameCode, top: 10),
        ],
      ],
    );
  }

  Widget _art({bool faded = false}) => SyncArt(
        color: faded ? context.skin.fillSubtle : _look.groundOf(context.skin),
        art: [
          TileKey(
            look: _look,
            palette: faded ? KeyPalette.faded(context.skin.brightness) : null,
            canvas: const Size(362, 176),
            pose: const KeyPose(256, 66, 50, .8),
            shadowOpacity: faded ? .1 : .16,
          ),
        ],
      );

  Widget _confirmCode(PairingConfirmCode state) {
    final loc = AppLocalizations.of(context);
    if (state.waitingForPeer) {
      return _progress(
        title: (loc) => loc.syncPairWaiting(state.peerName),
        body: (loc) => loc.syncPairWaitingBody,
      );
    }
    return SyncPage(
      title: loc.syncPairTitle,
      look: _look,
      onBack: _close,
      footer: [
        if (_notVerified) _NotVerified(),
        KeyButton(
          label: loc.syncPairCodeSame,
          busy: _busy,
          onPressed: () => _confirm(state.peerName),
        ),
        SyncTextButton(label: loc.syncPairCodeDifferent, onTap: _close),
      ],
      children: [
        SyncHeadline(
          title: loc.syncPairCodeTitle,
          body: loc.syncPairCodeBody(state.peerName),
        ),
        const SizedBox(height: 20),
        _CodeTile(code: state.code, look: _look),
      ],
    );
  }

  Widget _done(String peerName) {
    final loc = AppLocalizations.of(context);
    return SyncPage(
      title: loc.syncPairTitle,
      look: _look,
      onBack: _close,
      footer: [KeyButton(label: loc.commonDone, onPressed: _close)],
      children: [
        _art(),
        SyncHeadline(
          title: loc.syncDoneTitle(peerName),
          body: loc.syncDoneBody,
          userTitle: true,
        ),
      ],
    );
  }

  Widget _failed(PairingFailed state) {
    final loc = AppLocalizations.of(context);
    final text = pairingErrorText(loc, state);
    final permission = state.error == PairingError.noPermission;
    final paused = state.error == PairingError.paused;
    // 版本不对时再扫也没用，要先更新；暂停时要先选
    final canRetry = !paused &&
        state.error != PairingError.peerTooOld &&
        state.error != PairingError.selfTooOld;
    return SyncPage(
      title: loc.syncPairTitle,
      look: _look,
      onBack: _close,
      footer: [
        if (permission)
          KeyButton(
            label: loc.syncOpenSettings,
            onPressed: () => openSyncSettings(context),
          ),
        if (paused) ...[
          KeyButton(
            label: loc.syncPausedPush,
            onPressed: _busy ? null : () => _resume(push: true),
          ),
          KeyButton(
            label: loc.syncPausedOnlyHere,
            style: KeyButtonStyle.quiet,
            onPressed: _busy ? null : () => _resume(push: false),
          ),
        ],
        if (canRetry)
          KeyButton(
            label: widget.showCode ? loc.syncPairNewCode : loc.syncPairRescan,
            style: permission ? KeyButtonStyle.quiet : KeyButtonStyle.strong,
            onPressed: widget.showCode ? _newCode : _rescan,
          ),
        SyncTextButton(label: loc.syncClose, onTap: _close),
      ],
      children: [
        _art(faded: true),
        SyncHeadline(title: text.title, body: text.body, userTitle: true),
      ],
    );
  }
}

/// 6 位数字，两台设备对着看。
class _CodeTile extends StatelessWidget {
  final String code;
  final DeviceLook look;
  final double height;
  final double inset;
  const _CodeTile({
    required this.code,
    required this.look,
    this.height = 130,
    this.inset = kHPadding,
  });

  @override
  Widget build(BuildContext context) {
    final half = code.length ~/ 2;
    return Container(
      height: height,
      margin: EdgeInsets.symmetric(horizontal: inset),
      padding: const EdgeInsets.all(16),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: look.groundOf(context.skin),
        borderRadius: BorderRadius.circular(26),
      ),
      // 大小已经够看，放大字号时只缩到装得下
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '${code.substring(0, half)} ${code.substring(half)}',
          semanticsLabel: code.split('').join(' '),
          textDirection: TextDirection.ltr,
          style: TextStyle(
            fontFamily: kMonoFamily,
            fontSize: 46,
            fontWeight: FontWeight.w700,
            color: look.palette.ink,
          ),
        ),
      ),
    );
  }
}

class _NotVerified extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Semantics(
          liveRegion: true,
          child: Text(
            AppLocalizations.of(context).syncPairNotVerified,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: context.skin.danger,
            ),
          ),
        ),
      );
}

// ── 显示二维码 ───────────────────────────────────────────────────────

class _ShowCodeView extends StatefulWidget {
  final PairingShowCode state;
  final VoidCallback onBack;
  final VoidCallback onRenew;
  const _ShowCodeView({
    required this.state,
    required this.onBack,
    required this.onRenew,
  });

  @override
  State<_ShowCodeView> createState() => _ShowCodeViewState();
}

class _ShowCodeViewState extends State<_ShowCodeView> {
  late final Timer _timer = Timer.periodic(
    const Duration(seconds: 1),
    (_) => setState(() {}),
  );

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final left = widget.state.expiresAt.difference(DateTime.now()).inSeconds;
    final expired = left <= 0;
    final time = '${left ~/ 60}:${(left % 60).toString().padLeft(2, '0')}';
    return SyncPage(
      title: loc.syncPairTitle,
      look: DeviceLook.add,
      onBack: widget.onBack,
      footer: [
        if (expired)
          KeyButton(label: loc.syncPairNewCode, onPressed: widget.onRenew),
        SyncTextButton(label: loc.commonCancel, onTap: widget.onBack),
      ],
      children: [
        LayoutBuilder(
          builder: (context, c) {
            // 矮屏上二维码小一点，下面的说明不用滚动也看得到
            final size = math
                .min(c.maxWidth - 48, MediaQuery.sizeOf(context).height * .34)
                .clamp(180.0, 300.0);
            return SyncTile(
              color: DeviceLook.add.groundOf(skin),
              minHeight: size + 48,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: expired
                      ? SizedBox(
                          height: size,
                          child: Icon(
                            Icons.timer_off_outlined,
                            size: 64,
                            color: DeviceLook.add.palette.ink,
                          ),
                        )
                      : PairingQr(
                          data: widget.state.payload,
                          size: size,
                          label: loc.syncShowCodeA11y,
                        ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 22),
        SyncHeadline(
          title: expired ? loc.syncErrExpiredTitle : loc.syncShowCodeTitle,
          body: expired ? null : loc.syncShowCodeBody,
        ),
        if (!expired) SyncBodyText(loc.syncShowCodeLeft(time), top: 10),
      ],
    );
  }
}

// ── 扫码后确认 ───────────────────────────────────────────────────────

class _ConfirmView extends ConsumerWidget {
  final String peerName;
  final DevicePlatform platform;
  final String code;
  final bool busy;
  final bool notVerified;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  const _ConfirmView({
    required this.peerName,
    required this.platform,
    required this.code,
    required this.busy,
    required this.notVerified,
    required this.onCancel,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final duo = DuoLayout.of(context);
    final look = DeviceLook.of(platform);
    final ink = look.palette.ink;
    final ground = look.groundOf(skin);
    final target = platform.isDesktop
        ? loc.syncPairTargetComputer
        : loc.syncPairTargetPhone;
    final content = _content(context, ref);

    final cancel = GlassPill(
      onTap: onCancel,
      color: tileButtonFill(ink),
      child: Text(
        loc.commonCancel,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
      ),
    );
    // 这一步要核对是不是那台设备，名字长就用小字号，尽量显示全
    final long = peerName.length > 14;
    Widget heading(double size) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              target,
              style: TextStyle(
                fontSize: 15,
                height: 1.4,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
            const SizedBox(height: 2),
            Semantics(
              header: true,
              child: FitTitle(
                peerName,
                shrink: 1,
                maxLines: long ? 5 : 3,
                style: context.userTitle(
                  long ? size * .62 : size,
                  color: ink,
                  height: 42 / 36,
                  letterSpacing: long ? -.4 : -1,
                ),
              ),
            ),
          ],
        );
    final art = DuoCoverArt.single(shape: look.shape, palette: look.palette);

    if (duo.isBook || duo.form == DuoForm.closedWide) {
      final cover = SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              cancel,
              const SizedBox(height: 18),
              heading(duo.isBook ? 44 : 30),
              Expanded(child: SizedBox(width: double.infinity, child: art)),
            ],
          ),
        ),
      );
      final page = ColoredBox(
        color: skin.bg,
        child: SafeArea(bottom: false, child: content),
      );
      return Scaffold(
        body: duo.isBook
            ? DuoCoverSpread(ground: ground, cover: cover, content: page)
            : ColoredBox(
                color: ground,
                child: DuoSideBySide(
                  start: cover,
                  end: page,
                  startFlex: 4,
                  endFlex: 6,
                ),
              ),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // 色块是浅的，深色界面里状态栏也要用深色图标
      value: AppTheme.overlayStyleFor(skin).copyWith(
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: ground,
        body: LayoutBuilder(
          builder: (context, c) {
            // 界面稿 874 高时色块占 352
            final top = math.min(352.0, c.maxHeight * .403);
            final k = top / 352;
            final safe = MediaQuery.paddingOf(context);
            return Stack(
              children: [
                PositionedDirectional(
                  end: 0,
                  top: 0,
                  child: KeyArt(
                    shape: look.shape,
                    palette: look.palette,
                    pose: KeyPose(402 - 140 * k, 190 * k, 48, 1.45 * k),
                    size: Size(402, 400 * k),
                    shadowOffset: const Offset(10, 14),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(minHeight: top),
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          22 + safe.left,
                          safe.top,
                          // 名字折行，不压在钥匙上
                          math.max(24, 212 * k) + safe.right,
                          16,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Transform.translate(
                              offset: const Offset(-2, 0),
                              child: cancel,
                            ),
                            const SizedBox(height: 16),
                            // 色块高度不跟着字号变，字太大会压到钥匙
                            MediaQuery.withClampedTextScaling(
                              maxScaleFactor: long ? 1 : 1.15,
                              child: heading(36),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Material(
                        color: skin.bg,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(34),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: MediaQuery.removePadding(
                          context: context,
                          removeTop: true,
                          child: SafeArea(bottom: false, child: content),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _content(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final method = ref.watch(confirmIdentityMethodProvider).valueOrNull ??
        IdentityMethod.password;
    final (icon, label) = switch (method) {
      IdentityMethod.faceId => (Icons.face_outlined, loc.syncPairConfirmFace),
      IdentityMethod.touchId => (Icons.fingerprint, loc.syncPairConfirmTouch),
      IdentityMethod.biometric => (
          Icons.fingerprint,
          loc.syncPairConfirmBiometric,
        ),
      IdentityMethod.password => (
          Icons.lock_outline_rounded,
          loc.syncPairConfirmPassword,
        ),
    };
    final wide = DuoLayout.of(context).form == DuoForm.closedWide;
    final footer = Padding(
      // 横放时按钮跟在列表里，列表自己有边距
      padding: EdgeInsets.fromLTRB(
        wide ? 0 : kHPadding,
        wide ? 20 : 8,
        wide ? 0 : kHPadding,
        math.max(MediaQuery.paddingOf(context).bottom + 6, 24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (notVerified) _NotVerified(),
          KeyButton(
            label: label,
            leading: Icon(icon),
            busy: busy,
            onPressed: onConfirm,
          ),
        ],
      ),
    );
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 12),
            children: [
              _CodeTile(
                code: code,
                look: DeviceLook.of(platform),
                height: 92,
                inset: 0,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 20),
                child: Text(
                  loc.syncPairSameCode,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: skin.textPrimary,
                  ),
                ),
              ),
              Semantics(
                header: true,
                child: Text(
                  loc.syncPairAfter,
                  style: context.appTitle(
                    19,
                    color: skin.textPrimary,
                    height: 26 / 19,
                  ),
                ),
              ),
              for (final (icon, title, body) in [
                (
                  Icons.swap_vert_rounded,
                  loc.syncPairMergeTitle,
                  loc.syncPairMergeBody,
                ),
                (
                  Icons.lock_outline_rounded,
                  loc.syncPairMasterTitle,
                  loc.syncPairMasterBody,
                ),
                (
                  Icons.gpp_good_outlined,
                  loc.syncPairSecureTitle,
                  loc.syncPairSecureBody,
                ),
              ])
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: MergeSemantics(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: skin.fillSubtle,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(icon, size: 22, color: skin.textPrimary),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  fontSize: 16,
                                  height: 22 / 16,
                                  fontWeight: FontWeight.w700,
                                  color: skin.textPrimary,
                                ),
                              ),
                              Text(
                                body,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  height: 1.4,
                                  fontWeight: FontWeight.w500,
                                  color: skin.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (wide) footer,
            ],
          ),
        ),
        if (!wide) footer,
      ],
    );
  }
}

// ── 合并预览 ─────────────────────────────────────────────────────────

class _PreviewView extends ConsumerWidget {
  final String peerName;
  final DevicePlatform? peerPlatform;
  final MergePreview preview;

  /// 一边删过的条目里，选了删除的
  final Set<String> delete;
  final void Function(String id, {required bool delete}) onDelete;
  final bool busy;
  final VoidCallback onStart;
  final VoidCallback onLater;

  const _PreviewView({
    required this.peerName,
    required this.peerPlatform,
    required this.preview,
    required this.delete,
    required this.onDelete,
    required this.busy,
    required this.onStart,
    required this.onLater,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final items = {
      for (final i in ref.watch(vaultListProvider).valueOrNull ?? const [])
        i.id: i,
    };
    final counts = preview.counts(delete);
    final phone = DeviceLook.of(DevicePlatform.ios);
    final peer = DeviceLook.of(peerPlatform ?? DevicePlatform.macos);
    Widget stat(int n, String label, Color ground, Color ink) => Expanded(
          child: MergeSemantics(
            child: Container(
              constraints: const BoxConstraints(minHeight: 104),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ground,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$n',
                      style: context.userTitle(34, color: ink, height: 40 / 34),
                    ),
                  ),
                  const SizedBox(height: 4),
                  FitLabel(
                    label,
                    maxLines: 3,
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.33,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

    return SyncPage(
      title: loc.syncMergeTitle,
      look: peer,
      onBack: onLater,
      footer: [
        KeyButton(label: loc.syncMergeStart, busy: busy, onPressed: onStart),
        SyncTextButton(
          label: loc.syncMergeLater,
          onTap: busy ? null : onLater,
        ),
      ],
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: kHPadding),
          child: Text(
            loc.syncMergeSummary(
              preview.localTotal,
              peerName,
              preview.remoteTotal,
              counts.total,
            ),
            style: TextStyle(
              fontSize: 16,
              height: 1.56,
              fontWeight: FontWeight.w600,
              color: skin.textPrimary,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(kHPadding, 18, kHPadding, 0),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                stat(
                  counts.gainLocal,
                  loc.syncMergeGainPhone,
                  phone.groundOf(skin),
                  phone.palette.ink,
                ),
                const SizedBox(width: 8),
                stat(
                  counts.gainRemote,
                  peerPlatform?.isDesktop ?? false
                      ? loc.syncMergeGainComputer
                      : loc.syncMergeGainPeer,
                  peer.palette == phone.palette
                      ? DeviceLook.of(DevicePlatform.macos).groundOf(skin)
                      : peer.groundOf(skin),
                  peer.palette == phone.palette
                      ? KeyPalette.violet.ink
                      : peer.palette.ink,
                ),
                const SizedBox(width: 8),
                stat(
                  preview.same,
                  loc.syncMergeSame,
                  skin.fillSubtle,
                  skin.textPrimary,
                ),
              ],
            ),
          ),
        ),
        if (preview.removed.isNotEmpty) ...[
          GlassSectionTitle(
            label: loc.syncMergeRemoved,
            trailing: loc.syncDesktopItems(preview.removed.length),
          ),
          RemovedItems(
            items: preview.removed,
            peerName: peerName,
            delete: delete,
            onChanged: busy ? null : onDelete,
          ),
        ],
        if (preview.similar.isNotEmpty) ...[
          GlassSectionTitle(
            label: loc.syncMergeSimilar,
            trailing: loc.syncMergeSimilarCount(preview.similar.length),
          ),
          for (final (i, s) in preview.similar.indexed)
            _similar(context, s, items[s.localId], divider: i > 0),
        ],
        const SizedBox(height: 22),
        SyncNotice(icon: Icons.history_rounded, text: loc.syncMergeSnapshot),
      ],
    );
  }

  Widget _similar(
    BuildContext context,
    SimilarItem s,
    VaultItemModel? item, {
    required bool divider,
  }) {
    final loc = AppLocalizations.of(context);
    final diff = switch (s.diff) {
      SimilarDiff.password => loc.syncMergeDiffPassword,
      SimilarDiff.website => loc.syncMergeDiffWebsite,
      SimilarDiff.username => loc.syncMergeDiffUsername,
      SimilarDiff.other => loc.syncMergeDiffOther,
    };
    final subtitle = s.subtitle ?? '';
    return SyncRow(
      leading: VaultItemIcon(
        iconType: item?.iconType ?? VaultIconType.auto,
        iconValue: item?.iconValue,
        itemType: item?.type ?? VaultItemType.login,
        size: 46,
        palette: item == null ? null : vaultKeyPalette(item),
      ),
      title: s.title,
      maxTitleLines: 2,
      subtitle: subtitle.isEmpty ? diff : loc.syncJoin(subtitle, diff),
      divider: divider,
      trailing: item == null ? null : SyncRow.chevron(context),
      onTap: item == null ? null : () => context.push('/vault/${item.id}'),
    );
  }
}
