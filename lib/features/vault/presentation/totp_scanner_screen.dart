import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// 扫码结果
class TotpScanResult {
  final String secret;
  final String? issuer;
  final String? account;

  const TotpScanResult({
    required this.secret,
    this.issuer,
    this.account,
  });
}

class TotpScannerScreen extends StatefulWidget {
  const TotpScannerScreen({super.key});

  @override
  State<TotpScannerScreen> createState() => _TotpScannerScreenState();
}

class _TotpScannerScreenState extends State<TotpScannerScreen>
    with SingleTickerProviderStateMixin {
  bool _detected = false;
  late final MobileScannerController _scannerCtrl;
  late final AnimationController _scanLineCtrl;
  bool _torchOn = false;

  @override
  void initState() {
    super.initState();
    _scannerCtrl = MobileScannerController();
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
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null) continue;
      final result = _parseOtpAuth(raw);
      if (result != null) {
        _detected = true;
        Navigator.of(context).pop(result);
        return;
      }
    }
  }

  TotpScanResult? _parseOtpAuth(String raw) {
    final uri = Uri.tryParse(raw);
    if (uri == null) return null;
    if (uri.scheme != 'otpauth') return null;
    if (uri.host != 'totp') return null;

    final secret = uri.queryParameters['secret'];
    if (secret == null || secret.isEmpty) return null;

    final label = Uri.decodeComponent(uri.path.replaceFirst('/', '')).trim();
    String? issuer = uri.queryParameters['issuer'];
    String? account;

    if (label.contains(':')) {
      final parts = label.split(':');
      issuer ??= parts[0].trim();
      account = parts.sublist(1).join(':').trim();
    } else {
      account = label.isEmpty ? null : label;
    }

    return TotpScanResult(secret: secret, issuer: issuer, account: account);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // 摄像头画面
          Positioned.fill(
            child: MobileScanner(
              controller: _scannerCtrl,
              onDetect: _onDetect,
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
                      children: const [
                        Icon(Icons.arrow_back_rounded,
                            size: 16, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Column(
                    children: const [
                      Text(
                        'Scan QR',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '扫码',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0x80FFFFFF),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  _DarkPill(
                    onTap: () async {
                      await _scannerCtrl.toggleTorch();
                      setState(() => _torchOn = !_torchOn);
                    },
                    child: Icon(
                      _torchOn ? Icons.flash_on : Icons.flash_off,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 取景框
          Center(
            child: SizedBox(
              width: 240,
              height: 240,
              child: Stack(
                children: [
                  // 4 角 bracket
                  const Positioned(top: 0, left: 0, child: _Corner(corner: _CornerKind.tl)),
                  const Positioned(top: 0, right: 0, child: _Corner(corner: _CornerKind.tr)),
                  const Positioned(bottom: 0, left: 0, child: _Corner(corner: _CornerKind.bl)),
                  const Positioned(bottom: 0, right: 0, child: _Corner(corner: _CornerKind.br)),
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
                                Colors.white,
                                Colors.transparent,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withValues(alpha: 0.4),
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
                  const Text(
                    'Position the code within the frame',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    '将二维码放入框内',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0x8CFFFFFF),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _DarkPill(
                    onTap: () {},
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.keyboard_alt_outlined,
                            size: 14, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          'Enter key manually',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                        SizedBox(width: 4),
                        Text(
                          '· 手动输入',
                          style: TextStyle(
                            color: Color(0x99FFFFFF),
                            fontSize: 12,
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
              color: const Color(0x1FFFFFFF),
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: const Color(0x2EFFFFFF), width: 0.5),
            ),
            alignment: Alignment.center,
            child: child,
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
      _CornerKind.bl => const BorderRadius.only(bottomLeft: Radius.circular(28)),
      _CornerKind.br => const BorderRadius.only(bottomRight: Radius.circular(28)),
    };
    final border = switch (corner) {
      _CornerKind.tl => const Border(
          top: BorderSide(color: Colors.white, width: 3),
          left: BorderSide(color: Colors.white, width: 3),
        ),
      _CornerKind.tr => const Border(
          top: BorderSide(color: Colors.white, width: 3),
          right: BorderSide(color: Colors.white, width: 3),
        ),
      _CornerKind.bl => const Border(
          bottom: BorderSide(color: Colors.white, width: 3),
          left: BorderSide(color: Colors.white, width: 3),
        ),
      _CornerKind.br => const Border(
          bottom: BorderSide(color: Colors.white, width: 3),
          right: BorderSide(color: Colors.white, width: 3),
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
