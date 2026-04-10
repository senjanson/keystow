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

/// 全屏 QR 扫码页，专门解析 otpauth://totp/... 格式
class TotpScannerScreen extends StatefulWidget {
  const TotpScannerScreen({super.key});

  @override
  State<TotpScannerScreen> createState() => _TotpScannerScreenState();
}

class _TotpScannerScreenState extends State<TotpScannerScreen> {
  bool _detected = false;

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

  /// 解析 otpauth://totp/<label>?secret=XXX&issuer=XXX
  TotpScanResult? _parseOtpAuth(String raw) {
    final uri = Uri.tryParse(raw);
    if (uri == null) return null;
    if (uri.scheme != 'otpauth') return null;
    if (uri.host != 'totp') return null;

    final secret = uri.queryParameters['secret'];
    if (secret == null || secret.isEmpty) return null;

    // label 格式："/issuer:account" 或 "/account"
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
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('扫描二维码'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          MobileScanner(onDetect: _onDetect),
          // 取景框
          Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          // 底部提示
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Column(
              children: [
                const Text(
                  '将网站显示的二维码对准框内',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 15),
                ),
                const SizedBox(height: 6),
                Text(
                  '仅支持 TOTP 格式的二维码',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

}
