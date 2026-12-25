import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderStack;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/layout/duo_cover.dart';
import '../../../../core/layout/duo_layout.dart';
import '../../../../core/theme/glass.dart';
import '../../../../core/theme/keys/key_art.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/sync_models.dart';
import '../../providers/sync_providers.dart';
import 'pairing_flow_screen.dart';
import 'sync_widgets.dart';

/// 盖在相机画面上的颜色，不随皮肤变，和动态码扫码页一样。
abstract final class _ScanColors {
  static const background = Color(0xFF15131B);
  static const mask = Color(0x9E0B0A0F);
  static const text = Colors.white;
  static const textMuted = Color(0xFFD8D5E0);
  static const pill = Color(0x26FFFFFF);
  static const accent = Color(0xFFF2482B);
  static const onAccent = Color(0xFF1A0A06);
}

const _hintStyle = TextStyle(
  fontSize: 16,
  height: 1.5,
  fontWeight: FontWeight.w500,
  color: _ScanColors.textMuted,
);

/// 扫另一台设备上的配对二维码。扫到后换成 [PairingFlowScreen]；不是 Keystow 的码
/// 留在这里提示。
class PairScanScreen extends ConsumerStatefulWidget {
  const PairScanScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const PairScanScreen());

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(route());

  @override
  ConsumerState<PairScanScreen> createState() => PairScanScreenState();
}

class PairScanScreenState extends ConsumerState<PairScanScreen> {
  // 只识别二维码，商品条形码不该触发提示
  final _camera = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );

  /// 换形态时画面整个搬过去，不重建相机
  final _previewKey = GlobalKey();
  final _frameKey = GlobalKey();
  // dispose 里不能再用 ref，先取好
  late final SyncService _service;

  /// 最近交给服务的码。相机每帧都会回调同一个码，只交一次
  String? _submitted;
  bool _waiting = false;
  bool _rejected = false;
  bool _left = false;

  DuoForm? _form;
  Timer? _reorient;

  @override
  void initState() {
    super.initState();
    _service = ref.read(syncServiceProvider);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final form = DuoLayout.of(context).form;
    if (_form != null && _form != form) {
      // 等转屏动画走完，系统报的界面方向才是新的
      _reorient?.cancel();
      _reorient = Timer(const Duration(milliseconds: 500), _restartCamera);
    }
    _form = form;
  }

  /// 折叠、展开时手机可能没转，插件不会更新画面方向，重开一次相机才对。
  Future<void> _restartCamera() async {
    if (!mounted || _left || !_camera.value.isRunning) return;
    try {
      await _camera.stop();
      if (mounted) await _camera.start();
    } on MobileScannerException catch (e) {
      debugPrint('Restart scanner failed: ${e.errorCode}');
    }
  }

  @override
  void dispose() {
    _reorient?.cancel();
    _camera.dispose();
    // 码已经交出去、还没等到结果就退出了
    if (_waiting && !_left) {
      scheduleMicrotask(() => _service.cancelPairing().ignore());
    }
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    for (final code in capture.barcodes) {
      final raw = code.rawValue;
      if (raw != null) {
        submit(raw);
        return;
      }
    }
  }

  /// 把扫到的内容交给服务。是不是配对码由服务判断，结果从配对状态里来。
  @visibleForTesting
  Future<void> submit(String raw) async {
    // 退场动画期间相机还在识别
    if (_left || _waiting || raw == _submitted) return;
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    _submitted = raw;
    _waiting = true;
    final ok = await guardSync(
      context,
      'pair with code',
      () => _service.pairWithCode(raw),
    );
    if (!ok && mounted) {
      _waiting = false;
      _submitted = null;
    }
  }

  void _onPairing(PairingState state) {
    if (_left || !_waiting) return;
    switch (state) {
      case PairingIdle() || PairingShowCode():
        return;
      case PairingFailed(error: PairingError.badCode):
        setState(() {
          _waiting = false;
          _rejected = true;
        });
        _service.cancelPairing().ignore();
      default:
        _left = true;
        Navigator.of(context).pushReplacement(PairingFlowScreen.route());
    }
  }

  void _showMyCode() {
    _left = true;
    if (_waiting) _service.cancelPairing().ignore();
    Navigator.of(context)
        .pushReplacement(PairingFlowScreen.route(showCode: true));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(pairingStateProvider, (_, state) => _onPairing(state));
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: _ScanColors.background,
        body: MediaQuery.withClampedTextScaling(
          // 字再大就会把取景框挤没
          maxScaleFactor: 1.3,
          child: Builder(builder: _buildBody),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final duo = DuoLayout.of(context);
    if (duo.isBook) {
      return DuoCoverSpread(
        ground: _ScanColors.accent,
        contentColor: _ScanColors.background,
        cover: _cover(context),
        content: _viewfinder(const _Frame()),
      );
    }
    if (duo.isLaptop) {
      return LaptopPages(
        top: _viewfinder(const _Frame()),
        bottom: ColoredBox(color: _ScanColors.accent, child: _cover(context)),
      );
    }
    final bar = Row(
      children: [_cancelButton(context), const Spacer(), _torchButton()],
    );
    final text = _hideOnError(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: FitTitle(
              AppLocalizations.of(context).syncScanTitle,
              shrink: 1,
              style: context.appTitle(
                40,
                color: _ScanColors.text,
                height: 46 / 40,
              ),
            ),
          ),
          const SizedBox(height: 6),
          _hint(context, _ScanColors.textMuted, _ScanColors.text),
        ],
      ),
    );
    if (duo.form == DuoForm.closedWide) {
      return _viewfinder(
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: kHPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    bar,
                    const SizedBox(height: 16),
                    Expanded(child: SingleChildScrollView(child: text)),
                    const SizedBox(height: 12),
                    _codeButton(context),
                  ],
                ),
              ),
            ),
            const Expanded(flex: 6, child: _Frame()),
          ],
        ),
      );
    }
    return _viewfinder(
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: kHPadding),
                child: bar,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: text,
              ),
              const Expanded(child: _Frame()),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
                child: _codeButton(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 相机画面、压暗的遮罩，再盖上 [overlay]，里面要有一个 [_Frame]。
  Widget _viewfinder(Widget overlay) => Builder(
        builder: (context) {
          final safe = MediaQuery.paddingOf(context);
          return Stack(
            fit: StackFit.expand,
            children: [
              MobileScanner(
                key: _previewKey,
                controller: _camera,
                onDetect: _onDetect,
                errorBuilder: (context, error) => _CameraError(error),
              ),
              _hideOnError(
                IgnorePointer(
                  child: CustomPaint(painter: _MaskPainter(_frameKey)),
                ),
              ),
              Padding(
                padding: safe.copyWith(
                  top: math.max(safe.top, 10),
                  bottom: math.max(safe.bottom + 6, 24),
                ),
                child: _FrameScope(frameKey: _frameKey, child: overlay),
              ),
            ],
          );
        },
      );

  Widget _cover(BuildContext context) => DuoCover(
        ink: _ScanColors.onAccent,
        title: AppLocalizations.of(context).syncScanTitle,
        onBack: () => Navigator.of(context).maybePop(),
        actions: [
          _torchButton(
            fill: tileButtonFill(_ScanColors.onAccent),
            color: _ScanColors.onAccent,
          ),
        ],
        summary: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: _hint(context, _ScanColors.onAccent, _ScanColors.onAccent),
        ),
        art: DuoCoverArt.single(
          shape: DeviceLook.of(DevicePlatform.macos).shape,
          palette: KeyPalette.violet,
        ),
        footer: _codeButton(context),
      );

  /// 相机出错时不显示，免得像是还在扫
  Widget _hideOnError(Widget child) => ValueListenableBuilder(
        valueListenable: _camera,
        builder: (context, state, child) =>
            state.error == null ? child! : const SizedBox.shrink(),
        child: child,
      );

  Widget _hint(BuildContext context, Color color, Color rejectedColor) {
    final loc = AppLocalizations.of(context);
    return Semantics(
      container: true,
      liveRegion: true,
      child: Text(
        _rejected
            ? '${loc.syncErrBadCodeTitle}\n${loc.syncErrBadCodeBody}'
            : loc.syncScanHint,
        style: _rejected
            ? _hintStyle.copyWith(
                color: rejectedColor,
                fontWeight: FontWeight.w700,
              )
            : _hintStyle.copyWith(color: color),
      ),
    );
  }

  Widget _cancelButton(BuildContext context) => GlassPill(
        onTap: () => Navigator.of(context).maybePop(),
        color: _ScanColors.pill,
        child: Text(
          AppLocalizations.of(context).commonCancel,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: _ScanColors.text,
          ),
        ),
      );

  Widget _torchButton({
    Color fill = _ScanColors.pill,
    Color color = _ScanColors.text,
  }) =>
      ValueListenableBuilder(
        valueListenable: _camera,
        builder: (context, state, _) => GlassTapTarget(
          label: AppLocalizations.of(context).syncTorch,
          selected: state.torchState == TorchState.on,
          onTap: _toggleTorch,
          child: GlassIconPill(
            icon: state.torchState == TorchState.on
                ? Icons.flash_on
                : Icons.flash_off,
            onTap: _toggleTorch,
            color: fill,
            iconColor: color,
          ),
        ),
      );

  Future<void> _toggleTorch() async {
    // 相机没启动或没有闪光灯
    if (_camera.value.torchState == TorchState.unavailable) return;
    await _camera.toggleTorch();
  }

  Widget _codeButton(BuildContext context) => KeyButton(
        label: AppLocalizations.of(context).syncShowMyCode,
        leading: const Icon(Icons.qr_code_2_rounded),
        minHeight: 58,
        fill: Colors.white,
        foreground: const Color(0xFF17151C),
        onPressed: _showMyCode,
      );
}

/// 相机没打开时的说明。没给权限时带去系统设置的按钮。
class _CameraError extends StatelessWidget {
  final MobileScannerException error;
  const _CameraError(this.error);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    final safe = MediaQuery.paddingOf(context);
    final duo = DuoLayout.of(context);
    // 让开盖在上面的返回和底部按钮；左右两栏时让开左边那一栏
    final covered = !duo.isBook && !duo.isLaptop;
    final wide = duo.form == DuoForm.closedWide;
    return ColoredBox(
      color: _ScanColors.background,
      child: Padding(
        padding: EdgeInsets.only(
          top: safe.top + (covered && !wide ? 60 : 12),
          bottom: safe.bottom + (covered && !wide ? 80 : 12),
        ),
        child: Row(
          children: [
            if (wide) const Spacer(flex: 5),
            Expanded(
              flex: 6,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    children: [
                      Icon(
                        denied
                            ? Icons.no_photography_outlined
                            : Icons.videocam_off_outlined,
                        size: 44,
                        color: _ScanColors.text,
                      ),
                      const SizedBox(height: 16),
                      FitTitle(
                        denied
                            ? loc.vaultTotpPermissionDeniedTitle
                            : loc.vaultTotpCameraErrorTitle,
                        textAlign: TextAlign.center,
                        style: context.appTitle(28, color: _ScanColors.text),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        denied
                            ? loc.syncScanCameraDenied
                            : loc.syncScanCameraError,
                        textAlign: TextAlign.center,
                        style: _hintStyle,
                      ),
                      if (denied) ...[
                        const SizedBox(height: 20),
                        KeyButton(
                          label: loc.vaultTotpOpenSettings,
                          fill: _ScanColors.accent,
                          foreground: _ScanColors.onAccent,
                          onPressed: () => openSyncSettings(context),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FrameScope extends InheritedWidget {
  final GlobalKey frameKey;
  const _FrameScope({required this.frameKey, required super.child});

  @override
  bool updateShouldNotify(_FrameScope old) => old.frameKey != frameKey;
}

/// 取景框的位置，占住剩下地方的正中间；框由 [_MaskPainter] 画。
class _Frame extends StatelessWidget {
  const _Frame();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 282, maxWidth: 268),
            child: AspectRatio(
              aspectRatio: 268 / 282,
              child: SizedBox.expand(
                key: context
                    .dependOnInheritedWidgetOfExactType<_FrameScope>()!
                    .frameKey,
              ),
            ),
          ),
        ),
      );
}

/// 取景框外面压暗，四个角画粗弧线。画的时候才去量框的位置，这时已经排好版了。
class _MaskPainter extends CustomPainter {
  final GlobalKey frameKey;
  _MaskPainter(this.frameKey);

  @override
  void paint(Canvas canvas, Size size) {
    final box = frameKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    // 只有一层 Stack，沿树往上走到整块画面
    RenderObject? stack = box;
    while (stack != null && stack is! RenderStack) {
      stack = stack.parent;
    }
    final frame = box.localToGlobal(Offset.zero, ancestor: stack) & box.size;
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addRRect(RRect.fromRectAndRadius(frame, const Radius.circular(34))),
      Paint()..color = _ScanColors.mask,
    );
    final corner = Path()
      ..moveTo(0, 46)
      ..lineTo(0, 26)
      ..arcToPoint(const Offset(26, 0), radius: const Radius.circular(26))
      ..lineTo(46, 0);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..color = _ScanColors.accent;
    for (final (i, at) in [
      frame.topLeft,
      frame.topRight,
      frame.bottomRight,
      frame.bottomLeft,
    ].indexed) {
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(i * math.pi / 2)
        ..drawPath(corner, stroke)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_MaskPainter old) => true;
}
