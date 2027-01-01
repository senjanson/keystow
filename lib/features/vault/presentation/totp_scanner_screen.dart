import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/crypto/totp.dart';
import '../../../core/layout/duo_cover.dart';
import '../../../core/layout/duo_layout.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/keys/key_art.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/app_settings_launcher.dart';

/// 扫码结果
class TotpScanResult {
  /// 要保存到条目的值：默认参数时是密钥，非默认参数时是完整 URI（见 [TotpConfig.storageValueFor]）
  final String secret;
  final String? issuer;
  final String? account;

  /// 用户点了“手动输入密钥”，没有扫到内容
  final bool manualEntry;

  const TotpScanResult({
    required this.secret,
    this.issuer,
    this.account,
  }) : manualEntry = false;

  const TotpScanResult.manualEntry()
      : secret = '',
        issuer = null,
        account = null,
        manualEntry = true;
}

/// 不是可用的 TOTP 码时返回 null（hotp、otpauth-migration、普通二维码、参数不支持）
TotpScanResult? parseOtpAuth(String raw) {
  final parsed = Uri.tryParse(raw.trim());
  if (parsed == null) return null;
  // 必须先确认是 otpauth://totp：普通二维码的文本可能恰好是合法 Base32，
  // 交给 storageValueFor 会被当成密钥。
  if (parsed.scheme != 'otpauth' || parsed.host != 'totp') return null;

  // 某个参数编码不对（比如 GBK 的 issuer）时只丢弃它，不放弃整个码
  final uri = parsed.replace(
    query: parsed.query.split('&').where(_canDecodeParam).join('&'),
  );
  final secret = TotpConfig.storageValueFor(uri.toString());
  if (secret == null) return null;

  String? issuer = uri.queryParameters['issuer'];
  String? account;

  final label = _decodeLabel(uri.path);
  if (label != null) {
    if (label.contains(':')) {
      final parts = label.split(':');
      if (issuer == null || issuer.trim().isEmpty) issuer = parts[0].trim();
      account = parts.sublist(1).join(':').trim();
    } else {
      account = label;
    }
  }

  return TotpScanResult(
    secret: secret,
    issuer: _nullIfBlank(issuer),
    account: _nullIfBlank(account),
  );
}

bool _canDecodeParam(String param) {
  try {
    Uri.decodeQueryComponent(param);
    return true;
  } catch (_) {
    return false;
  }
}

/// label 解码失败（比如不是 UTF-8）时返回 null：账号留空，码本身仍然可用。
String? _decodeLabel(String path) {
  try {
    return Uri.decodeComponent(path.replaceFirst('/', '')).trim();
  } catch (_) {
    return null;
  }
}

String? _nullIfBlank(String? value) =>
    value == null || value.trim().isEmpty ? null : value;

/// 相机取景页的固定颜色：不随皮肤变，任何皮肤下都是深色遮罩 + 浅色文字 + 朱红框线，
/// 盖在相机画面上都看得清。这页只用这里的颜色，跟皮肤走的只有主题里的 SnackBar。
abstract final class _ScanColors {
  /// 页面底色（相机画面出来之前、相机出错时）
  static const background = Color(0xFF15131B);

  /// 取景框外面盖在相机画面上的遮罩
  static const mask = Color(0x9E0B0A0F);

  /// 遮罩上的文字、图标
  static const foreground = Colors.white;

  /// 遮罩上的次要文字
  static const foregroundMuted = Color(0xFFD8D5E0);

  /// 遮罩上药丸的底
  static const pillFill = Color(0x26FFFFFF);

  /// 取景框的四个角、「去设置」按钮
  static const accent = Color(0xFFF2482B);
  static const onAccent = Color(0xFF1A0A06);

  /// 「手动输入密钥」按钮
  static const buttonFill = Colors.white;
  static const buttonText = Color(0xFF17151C);
}

const _scanOverlayStyle = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
);

class TotpScannerScreen extends StatefulWidget {
  /// 打开系统设置，测试里替换掉。返回 false 表示没打开。
  final Future<bool> Function() openAppSettings;

  const TotpScannerScreen({
    super.key,
    this.openAppSettings = AppSettingsLauncher.open,
  });

  @override
  State<TotpScannerScreen> createState() => _TotpScannerScreenState();
}

class _TotpScannerScreenState extends State<TotpScannerScreen> {
  bool _detected = false;
  late final MobileScannerController _scannerCtrl;

  /// 最近一个不支持的码。相机每帧都会回调同一个码，靠它只更新一次提示。
  String? _rejectedRaw;

  @override
  void initState() {
    super.initState();
    // 只识别二维码，商品条形码不该触发“不支持”的提示
    _scannerCtrl = MobileScannerController(
      formats: const [BarcodeFormat.qrCode],
    );
  }

  /// 换形态时画面整个搬过去。重建的话相机会先停再开，画面黑一下
  final _previewKey = GlobalKey();

  DuoForm? _form;
  Timer? _reorient;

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

  /// 插件只在“设备方向”变化时更新画面方向，而折叠、展开时手机可能根本没转，
  /// 画面会横着或拉变形。重开一次相机，让它按现在的界面方向来。
  Future<void> _restartCamera() async {
    if (!mounted || _detected || !_scannerCtrl.value.isRunning) return;
    final torch = _scannerCtrl.value.torchState == TorchState.on;
    try {
      await _scannerCtrl.stop();
      if (!mounted) return;
      await _scannerCtrl.start();
      if (torch && mounted) await _scannerCtrl.toggleTorch();
    } on MobileScannerException catch (e) {
      // 打不开时状态里有错误，页面会显示说明
      debugPrint('Restart scanner failed: ${e.errorCode}');
    }
  }

  @override
  void dispose() {
    _reorient?.cancel();
    _scannerCtrl.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_detected) return;
    // 返回的退场动画期间相机还在识别，这时 pop 关掉的是下面的编辑页
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    String? rejected;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null) continue;
      final result = parseOtpAuth(raw);
      if (result != null) {
        _detected = true;
        Navigator.of(context).pop(result);
        return;
      }
      rejected ??= raw;
    }
    if (mounted && rejected != null && rejected != _rejectedRaw) {
      setState(() => _rejectedRaw = rejected);
    }
  }

  Future<void> _toggleTorch() async {
    // 相机没启动或设备没有闪光灯时是 unavailable，此时 toggleTorch 要么抛异常要么不动作。
    // 图标读 torchState，这里 await 之后不需要碰 State。
    if (_scannerCtrl.value.torchState == TorchState.unavailable) return;
    await _scannerCtrl.toggleTorch();
  }

  Future<void> _openSettings() async {
    final opened = await widget.openAppSettings();
    if (opened || !mounted) return;
    final loc = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(loc.vaultTotpOpenSettingsFailed)),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 页面固定深色，状态栏图标跟着用浅色，不随皮肤明暗
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _scanOverlayStyle,
      child: Scaffold(
        backgroundColor: _ScanColors.background,
        extendBodyBehindAppBar: true,
        body: MediaQuery.withClampedTextScaling(
          // 字再大就会把取景框挤没
          maxScaleFactor: 1.3,
          child: Builder(
            builder: (context) {
              final duo = DuoLayout.of(context);
              if (duo.isBook) return _buildBook(context);
              if (duo.isLaptop) return _buildLaptop(context);
              if (duo.form == DuoForm.closedWide) return _buildWide(context);
              return LayoutBuilder(builder: _buildBody);
            },
          ),
        ),
      ),
    );
  }

  static const double _side = 24;
  static const double _buttonHeight = 58;
  static const _hintStyle = TextStyle(
    fontSize: 16,
    height: 1.5,
    fontWeight: FontWeight.w500,
    color: _ScanColors.foregroundMuted,
  );

  /// 摄像头画面，铺满 [size]。只认取景框 [frame] 里的码：桌上、屏幕上并排放着几个
  /// 二维码时，不会扫到旁边那个。四周放宽一点，没对得很准也认
  Widget _preview(
    Rect frame,
    Size size, {
    EdgeInsetsGeometry? errorPadding,
  }) =>
      MobileScanner(
        key: _previewKey,
        controller: _scannerCtrl,
        scanWindow: frame.inflate(24).intersect(Offset.zero & size),
        onDetect: _onDetect,
        errorBuilder: (context, error) => TotpScannerErrorView(
          error: error,
          onOpenSettings: _openSettings,
          padding: errorPadding ?? TotpScannerErrorView.defaultPadding,
        ),
      );

  /// 相机出错时不显示，免得像是还在扫
  Widget _hideOnError(Widget child) => ValueListenableBuilder(
        valueListenable: _scannerCtrl,
        builder: (context, state, child) =>
            state.error == null ? child! : const SizedBox.shrink(),
        child: child,
      );

  Widget _title(BuildContext context, TextStyle style) => Semantics(
        container: true,
        header: true,
        // 俄语“Сканировать”一个词就占满一行，要整词缩小，不从中间拆
        child: FitTitle(
          AppLocalizations.of(context).vaultTotpTitle,
          shrink: 1,
          style: style,
        ),
      );

  /// 提示，扫到不支持的码时换成说明
  Widget _hint(
    BuildContext context, {
    Color color = _ScanColors.foregroundMuted,
    Color rejectedColor = _ScanColors.foreground,
  }) {
    final loc = AppLocalizations.of(context);
    return Semantics(
      container: true,
      liveRegion: true,
      child: Text(
        _rejectedRaw == null
            ? loc.vaultTotpFrameHint
            : loc.vaultTotpUnsupportedCode,
        style: _rejectedRaw == null
            ? _hintStyle.copyWith(color: color)
            : _hintStyle.copyWith(
                color: rejectedColor,
                fontWeight: FontWeight.w700,
              ),
      ),
    );
  }

  Widget _cancelButton(BuildContext context) => GlassPill(
        onTap: () => Navigator.pop(context),
        color: _ScanColors.pillFill,
        child: Text(
          AppLocalizations.of(context).vaultTotpNavCancel,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: _ScanColors.foreground,
          ),
        ),
      );

  Widget _torchButton({
    Color fill = _ScanColors.pillFill,
    Color color = _ScanColors.foreground,
  }) =>
      ValueListenableBuilder<MobileScannerState>(
        valueListenable: _scannerCtrl,
        builder: (context, state, child) => GlassIconPill(
          icon: state.torchState == TorchState.on
              ? Icons.flash_on
              : Icons.flash_off,
          onTap: _toggleTorch,
          color: fill,
          iconColor: color,
        ),
      );

  Widget _manualButton(BuildContext context) => KeyButton(
        label: AppLocalizations.of(context).vaultTotpEnterManually,
        leading: const Icon(Icons.key_rounded),
        minHeight: _buttonHeight,
        fill: _ScanColors.buttonFill,
        foreground: _ScanColors.buttonText,
        // 表单里有 TOTP 输入框：带上标记返回，表单把焦点放过去
        onPressed: () => Navigator.pop(
          context,
          const TotpScanResult.manualEntry(),
        ),
      );

  // ── iPhone Duo ──────────────────────────────────────────────────

  /// 展开：一页是说明和按钮，另一页取景，取景框离折痕远远的
  Widget _buildBook(BuildContext context) => DuoCoverSpread(
        ground: _ScanColors.accent,
        contentColor: _ScanColors.background,
        cover: _cover(context),
        content: _viewfinder(),
      );

  /// 半开立着：上半屏对准，下半屏放在桌上操作
  Widget _buildLaptop(BuildContext context) => LaptopPages(
        top: _viewfinder(),
        bottom: ColoredBox(
          color: _ScanColors.accent,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 半页高，钥匙放在标题旁边才够大
              LayoutBuilder(
                builder: (context, c) => KeyArt(
                  shape: _coverKey,
                  palette: KeyPalette.violet,
                  pose: KeyPose(c.maxWidth - 150, 158, 62, 1.25),
                  size: Size.infinite,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: _cover(context, art: const SizedBox.shrink()),
              ),
            ],
          ),
        ),
      );

  Widget _cover(BuildContext context, {Widget? art}) => DuoCover(
        ink: _ScanColors.onAccent,
        title: AppLocalizations.of(context).vaultTotpTitle,
        onBack: () => Navigator.pop(context),
        actions: [
          _torchButton(
            fill: tileButtonFill(_ScanColors.onAccent),
            color: _ScanColors.onAccent,
          ),
        ],
        summary: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: _hideOnError(
            _hint(
              context,
              color: _ScanColors.onAccent,
              rejectedColor: _ScanColors.onAccent,
            ),
          ),
        ),
        art: art ??
            DuoCoverArt.single(shape: _coverKey, palette: KeyPalette.violet),
        footer: _manualButton(context),
      );

  static final _coverKey = KeyShape.build(KeyBow.square, 'totp-scan');

  /// 一整页画面，取景框在这一页让开状态条以后的正中间。
  Widget _viewfinder() => LayoutBuilder(
        builder: (context, c) {
          final safe = MediaQuery.paddingOf(context);
          final area = Rect.fromLTRB(
            safe.left,
            safe.top,
            c.maxWidth - safe.right,
            c.maxHeight - safe.bottom,
          );
          final frame = _frameIn(area.deflate(28));
          return Stack(
            fit: StackFit.expand,
            children: [
              _preview(
                frame,
                c.biggest,
                errorPadding: safe + const EdgeInsets.all(24),
              ),
              _hideOnError(
                IgnorePointer(
                  child: CustomPaint(
                    painter: _FramePainter(frame),
                  ),
                ),
              ),
            ],
          );
        },
      );

  /// 按设计稿的比例，放在 [area] 正中间
  static Rect _frameIn(Rect area) {
    final height =
        [area.height, area.width * 282 / 268, 330.0].reduce(math.min);
    return Rect.fromCenter(
      center: area.center,
      width: height * 268 / 282,
      height: height,
    );
  }

  /// 合上横放：太矮，文字和按钮在一侧，取景框在另一侧
  Widget _buildWide(BuildContext context) => LayoutBuilder(
        builder: (context, c) {
          final safe = MediaQuery.paddingOf(context);
          final rtl = Directionality.of(context) == TextDirection.rtl;
          final area = Rect.fromLTRB(
            safe.left,
            safe.top,
            c.maxWidth - safe.right,
            c.maxHeight - safe.bottom,
          );
          final textWidth = area.width * .46;
          final frameArea = rtl
              ? Rect.fromLTRB(
                  area.left,
                  area.top,
                  area.right - textWidth,
                  area.bottom,
                )
              : Rect.fromLTRB(
                  area.left + textWidth,
                  area.top,
                  area.right,
                  area.bottom,
                );
          final frame = _frameIn(frameArea.deflate(20));
          return Stack(
            fit: StackFit.expand,
            children: [
              _preview(
                frame,
                c.biggest,
                errorPadding: EdgeInsets.fromLTRB(
                  frameArea.left + 16,
                  frameArea.top,
                  c.maxWidth - frameArea.right + 16,
                  c.maxHeight - frameArea.bottom,
                ),
              ),
              _hideOnError(
                IgnorePointer(
                  child: CustomPaint(
                    painter: _FramePainter(frame),
                  ),
                ),
              ),
              Positioned(
                left: rtl ? area.right - textWidth : area.left,
                width: textWidth,
                top: area.top,
                bottom: c.maxHeight - area.bottom,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: kHPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          _cancelButton(context),
                          const Spacer(),
                          _torchButton(),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Expanded(
                        child: _hideOnError(
                          SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _title(
                                  context,
                                  context.appTitle(
                                    40,
                                    color: _ScanColors.foreground,
                                    height: 46 / 40,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                _hint(context),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _manualButton(context),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      );

  Widget _buildBody(BuildContext context, BoxConstraints c) {
    final loc = AppLocalizations.of(context);
    final duo = DuoLayout.of(context);
    // 合上时状态条占着一侧，内容在剩下的地方居中
    final safe = duo.isDuo ? duo.safe : EdgeInsets.zero;
    final contentWidth = c.maxWidth - safe.horizontal;
    final side = duo.isTall ? 28.0 : _side;
    final padding = MediaQuery.paddingOf(context);
    final top = math.max(padding.top, 10.0);
    final titleStyle = context.appTitle(
      40,
      color: _ScanColors.foreground,
      height: 46 / 40,
    );
    final textWidth = contentWidth - side * 2;

    double textHeight(String text, TextStyle style, {int? maxLines}) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: maxLines,
      )..layout(maxWidth: textWidth);
      final height = painter.height;
      painter.dispose();
      return height;
    }

    // 提示会换成更长的“不支持这个二维码”，按两句里高的那句留位置，
    // 换句子时取景框不会跳
    final hintHeight = math.max(
      textHeight(loc.vaultTotpFrameHint, _hintStyle),
      textHeight(loc.vaultTotpUnsupportedCode, _hintStyle),
    );
    final headerBottom = top +
        kMinTapTarget +
        24 +
        textHeight(loc.vaultTotpTitle, titleStyle, maxLines: 2) +
        6 +
        hintHeight +
        16;
    final bottomGap = math.max(padding.bottom + 6, 24.0);
    final buttonTop = c.maxHeight - bottomGap - _buttonHeight;

    // 设计稿 268×282、中心在 46% 高处；矮屏或文字多时缩小、下移
    final maxFrame = duo.isTall ? 420.0 : 282.0;
    final frameHeight = math
        .min(maxFrame, buttonTop - 16 - headerBottom)
        .clamp(120.0, maxFrame);
    final frameWidth = frameHeight * 268 / 282;
    final centerY = math.max(
      c.maxHeight * .461,
      headerBottom + frameHeight / 2,
    );
    final frame = Rect.fromCenter(
      center: Offset(safe.left + contentWidth / 2, centerY),
      width: frameWidth,
      height: frameHeight,
    );

    return Stack(
      children: [
        // 摄像头画面
        Positioned.fill(
          child: _preview(
            frame,
            c.biggest,
            errorPadding: duo.isDuo
                ? EdgeInsets.fromLTRB(
                    safe.left + 32,
                    top + kMinTapTarget + 16,
                    safe.right + 32,
                    bottomGap + _buttonHeight + 16,
                  )
                : null,
          ),
        ),

        // 遮罩、取景框和提示
        Positioned.fill(
          child: _hideOnError(
            IgnorePointer(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _FramePainter(frame)),
                  ),
                  Positioned(
                    left: safe.left + side,
                    right: safe.right + side,
                    top: top + kMinTapTarget + 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _title(context, titleStyle),
                        const SizedBox(height: 6),
                        _hint(context),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        Positioned(
          left: safe.left + (duo.isTall ? side : kHPadding),
          right: safe.right + (duo.isTall ? side : kHPadding),
          top: top,
          child: Row(
            children: [
              _cancelButton(context),
              const Spacer(),
              _torchButton(),
            ],
          ),
        ),

        Positioned(
          left: safe.left + side,
          right: safe.right + side,
          bottom: bottomGap,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: duo.isTall ? 420 : double.infinity,
              ),
              child: SizedBox(
                width: double.infinity,
                child: _manualButton(context),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── 相机出错 ────────────────────────────────────────────────────────

/// 相机启动失败时盖在取景区域上的说明。权限被拒时给“去设置”按钮；
/// 底部的“手动输入”照常可用。
class TotpScannerErrorView extends StatelessWidget {
  final MobileScannerException error;
  final VoidCallback onOpenSettings;

  /// 让开盖在上面的按钮
  final EdgeInsetsGeometry padding;

  const TotpScannerErrorView({
    super.key,
    required this.error,
    required this.onOpenSettings,
    this.padding = defaultPadding,
  });

  static const defaultPadding = EdgeInsets.fromLTRB(32, 120, 32, 120);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: _ScanColors.background,
      child: Center(
        child: SingleChildScrollView(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: _ScanColors.pillFill,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Icon(
                  denied
                      ? Icons.no_photography_outlined
                      : Icons.videocam_off_outlined,
                  size: 36,
                  color: _ScanColors.foreground,
                ),
              ),
              const SizedBox(height: 20),
              FitTitle(
                denied
                    ? loc.vaultTotpPermissionDeniedTitle
                    : loc.vaultTotpCameraErrorTitle,
                textAlign: TextAlign.center,
                style: context.appTitle(28, color: _ScanColors.foreground),
              ),
              const SizedBox(height: 8),
              Text(
                denied
                    ? loc.vaultTotpPermissionDeniedBody
                    : loc.vaultTotpCameraErrorBody,
                textAlign: TextAlign.center,
                style: _TotpScannerScreenState._hintStyle,
              ),
              if (denied) ...[
                const SizedBox(height: 24),
                Semantics(
                  container: true,
                  child: KeyButton(
                    label: loc.vaultTotpOpenSettings,
                    onPressed: onOpenSettings,
                    fill: _ScanColors.accent,
                    foreground: _ScanColors.onAccent,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── 取景框 ───────────────────────────────────────────────────────────

/// 取景框外面压暗，四个角画粗弧线。
class _FramePainter extends CustomPainter {
  final Rect frame;
  const _FramePainter(this.frame);

  @override
  void paint(Canvas canvas, Size size) {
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
  bool shouldRepaint(_FramePainter old) => old.frame != frame;
}
