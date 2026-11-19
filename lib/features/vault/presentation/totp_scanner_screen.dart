import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/crypto/totp.dart';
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

/// 相机取景页的固定颜色：不随皮肤变，任何皮肤下都是深色遮罩 + 浅色文字和框线，
/// 盖在相机画面上都看得清。这页只用这里的颜色，跟皮肤走的只有主题里的 SnackBar。
abstract final class _ScanColors {
  /// 页面底色（相机画面出来之前、相机出错时）
  static const background = Color(0xFF0A0A0A);

  /// 遮罩上的文字、图标、取景框线、扫描线
  static const foreground = Colors.white;

  /// 遮罩上的次要文字
  static const foregroundMuted = Colors.white70;

  /// 遮罩上的玻璃药丸底和描边
  static const pillFill = Color(0x1FFFFFFF);
  static const pillBorder = Color(0x2EFFFFFF);

  /// 出错页「去设置」按钮
  static const buttonFill = Colors.white;
  static const buttonText = Colors.black;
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

class _TotpScannerScreenState extends State<TotpScannerScreen>
    with SingleTickerProviderStateMixin {
  bool _detected = false;
  late final MobileScannerController _scannerCtrl;
  late final AnimationController _scanLineCtrl;

  /// 最近一个不支持的码。相机每帧都会回调同一个码，靠它只更新一次提示。
  String? _rejectedRaw;

  @override
  void initState() {
    super.initState();
    // 只识别二维码，商品条形码不该触发“不支持”的提示
    _scannerCtrl = MobileScannerController(
      formats: const [BarcodeFormat.qrCode],
    );
    _scanLineCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scannerCtrl.dispose();
    _scanLineCtrl.dispose();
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
      final result = _parseOtpAuth(raw);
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

  /// 不是可用的 TOTP 码时返回 null（hotp、otpauth-migration、普通二维码、参数不支持）
  TotpScanResult? _parseOtpAuth(String raw) {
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

  static bool _canDecodeParam(String param) {
    try {
      Uri.decodeQueryComponent(param);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// label 解码失败（比如不是 UTF-8）时返回 null：账号留空，码本身仍然可用。
  static String? _decodeLabel(String path) {
    try {
      return Uri.decodeComponent(path.replaceFirst('/', '')).trim();
    } catch (_) {
      return null;
    }
  }

  static String? _nullIfBlank(String? value) =>
      value == null || value.trim().isEmpty ? null : value;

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
    final loc = AppLocalizations.of(context);
    // 页面固定深色，状态栏图标跟着用浅色，不随皮肤明暗
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _scanOverlayStyle,
      child: Scaffold(
        backgroundColor: _ScanColors.background,
        extendBodyBehindAppBar: true,
        body: Stack(
          children: [
            // 摄像头画面
            Positioned.fill(
              child: MobileScanner(
                controller: _scannerCtrl,
                onDetect: _onDetect,
                errorBuilder: (context, error, child) => TotpScannerErrorView(
                  error: error,
                  onOpenSettings: _openSettings,
                ),
              ),
            ),

            // 顶栏
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                child: Row(
                  children: [
                    _DarkPill(
                      onTap: () => Navigator.pop(context),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.arrow_back_rounded,
                              size: 16, color: _ScanColors.foreground),
                          const SizedBox(width: 4),
                          Text(
                            loc.vaultTotpNavCancel,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: _ScanColors.foreground,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      loc.vaultTotpTitle,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _ScanColors.foreground,
                      ),
                    ),
                    const Spacer(),
                    ValueListenableBuilder<MobileScannerState>(
                      valueListenable: _scannerCtrl,
                      builder: (context, state, child) => _DarkPill(
                        onTap: _toggleTorch,
                        child: Icon(
                          state.torchState == TorchState.on
                              ? Icons.flash_on
                              : Icons.flash_off,
                          size: 16,
                          color: _ScanColors.foreground,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 取景框（相机出错时不显示，免得像是还在扫）
            ValueListenableBuilder<MobileScannerState>(
              valueListenable: _scannerCtrl,
              builder: (context, state, child) =>
                  state.error == null ? child! : const SizedBox.shrink(),
              child: Center(
                child: SizedBox(
                  width: 240,
                  height: 240,
                  child: Stack(
                    children: [
                      // 4 角 bracket
                      const Positioned(
                          top: 0,
                          left: 0,
                          child: _Corner(corner: _CornerKind.tl)),
                      const Positioned(
                          top: 0,
                          right: 0,
                          child: _Corner(corner: _CornerKind.tr)),
                      const Positioned(
                          bottom: 0,
                          left: 0,
                          child: _Corner(corner: _CornerKind.bl)),
                      const Positioned(
                          bottom: 0,
                          right: 0,
                          child: _Corner(corner: _CornerKind.br)),
                      // 扫描线
                      AnimatedBuilder(
                        animation: _scanLineCtrl,
                        builder: (_, __) {
                          return Positioned(
                            left: 8,
                            right: 8,
                            top: 8 + (240 - 16) * _scanLineCtrl.value,
                            child: Container(
                              height: 2,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(100),
                                gradient: const LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    _ScanColors.foreground,
                                    Colors.transparent,
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: _ScanColors.foreground
                                        .withValues(alpha: 0.4),
                                    blurRadius: 16,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 底部提示 + 手动输入 pill
            Positioned(
              bottom: 30,
              left: 0,
              right: 0,
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ValueListenableBuilder<MobileScannerState>(
                      valueListenable: _scannerCtrl,
                      builder: (context, state, child) => state.error == null
                          ? child!
                          : const SizedBox.shrink(),
                      child: Padding(
                        padding: const EdgeInsets.only(
                          left: 24,
                          right: 24,
                          bottom: 18,
                        ),
                        child: Text(
                          _rejectedRaw == null
                              ? loc.vaultTotpFrameHint
                              : loc.vaultTotpUnsupportedCode,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: _ScanColors.foreground,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                    ),
                    _DarkPill(
                      // 表单里有 TOTP 输入框：带上标记返回，表单把焦点放过去
                      onTap: () => Navigator.pop(
                        context,
                        const TotpScanResult.manualEntry(),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.keyboard_alt_outlined,
                              size: 14, color: _ScanColors.foreground),
                          const SizedBox(width: 8),
                          Text(
                            loc.vaultTotpEnterManually,
                            style: const TextStyle(
                              color: _ScanColors.foreground,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 相机出错 ────────────────────────────────────────────────────────

/// 相机启动失败时盖在取景区域上的说明。权限被拒时给“去设置”按钮；
/// 底部的“手动输入”药丸照常可用。
class TotpScannerErrorView extends StatelessWidget {
  final MobileScannerException error;
  final VoidCallback onOpenSettings;

  const TotpScannerErrorView({
    super.key,
    required this.error,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: _ScanColors.background,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 80, 32, 140),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                denied
                    ? Icons.no_photography_outlined
                    : Icons.videocam_off_outlined,
                size: 40,
                color: _ScanColors.foregroundMuted,
              ),
              const SizedBox(height: 16),
              Text(
                denied
                    ? loc.vaultTotpPermissionDeniedTitle
                    : loc.vaultTotpCameraErrorTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _ScanColors.foreground,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                denied
                    ? loc.vaultTotpPermissionDeniedBody
                    : loc.vaultTotpCameraErrorBody,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _ScanColors.foregroundMuted,
                  fontSize: 13.5,
                  height: 1.45,
                ),
              ),
              if (denied) ...[
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: onOpenSettings,
                  style: FilledButton.styleFrom(
                    backgroundColor: _ScanColors.buttonFill,
                    foregroundColor: _ScanColors.buttonText,
                    minimumSize: const Size(120, 44),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(loc.vaultTotpOpenSettings),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── 暗色玻璃药丸 ─────────────────────────────────────────────────────

class _DarkPill extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final EdgeInsetsGeometry? padding;

  const _DarkPill({
    required this.child,
    required this.onTap,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(100),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            padding: padding ?? const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: _ScanColors.pillFill,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: _ScanColors.pillBorder, width: 0.5),
            ),
            // 不能用 Container 的 alignment：它会把药丸撑满父级给的整个空间，
            // 顶栏里就成了从上到下的竖条。
            child: Center(widthFactor: 1, heightFactor: 1, child: child),
          ),
        ),
      ),
    );
  }
}

// ── 取景框 4 角 ───────────────────────────────────────────────────────

enum _CornerKind { tl, tr, bl, br }

class _Corner extends StatelessWidget {
  final _CornerKind corner;
  const _Corner({required this.corner});

  @override
  Widget build(BuildContext context) {
    final radius = switch (corner) {
      _CornerKind.tl => const BorderRadius.only(topLeft: Radius.circular(28)),
      _CornerKind.tr => const BorderRadius.only(topRight: Radius.circular(28)),
      _CornerKind.bl =>
        const BorderRadius.only(bottomLeft: Radius.circular(28)),
      _CornerKind.br =>
        const BorderRadius.only(bottomRight: Radius.circular(28)),
    };
    final border = switch (corner) {
      _CornerKind.tl => const Border(
          top: BorderSide(color: _ScanColors.foreground, width: 3),
          left: BorderSide(color: _ScanColors.foreground, width: 3),
        ),
      _CornerKind.tr => const Border(
          top: BorderSide(color: _ScanColors.foreground, width: 3),
          right: BorderSide(color: _ScanColors.foreground, width: 3),
        ),
      _CornerKind.bl => const Border(
          bottom: BorderSide(color: _ScanColors.foreground, width: 3),
          left: BorderSide(color: _ScanColors.foreground, width: 3),
        ),
      _CornerKind.br => const Border(
          bottom: BorderSide(color: _ScanColors.foreground, width: 3),
          right: BorderSide(color: _ScanColors.foreground, width: 3),
        ),
    };
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: border,
      ),
    );
  }
}
