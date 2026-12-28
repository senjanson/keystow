import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/platform/clipboard_bridge_provider.dart';
import '../../../core/security/auto_lock_hold.dart';
import 'totp_scanner_screen.dart';

/// 能不能扫码、识别图片里的二维码。mobile_scanner 不支持 Windows 和 Linux，只能手动输入密钥。
bool get canReadTotpQr =>
    defaultTargetPlatform != TargetPlatform.windows &&
    defaultTargetPlatform != TargetPlatform.linux;

/// 选一张图片，识别里面的动态码二维码，用在电脑上。
///
/// `picked` 为 false 是用户取消了；选了图片但认不出来时 `result` 为 null。
Future<({bool picked, TotpScanResult? result})> pickTotpImage() async {
  final file = await AutoLockHold.during(
    () => FilePicker.platform.pickFiles(type: FileType.image),
  );
  final path = file?.files.firstOrNull?.path;
  if (path == null) return (picked: false, result: null);
  return (picked: true, result: await readTotpImage(path));
}

/// 识别剪贴板图片里的动态码二维码。返回值和 [pickTotpImage] 一样，`picked` 为 false 是
/// 剪贴板里没有图片。
Future<({bool picked, TotpScanResult? result})> pasteTotpImage() async {
  final path = await readClipboardImage();
  if (path == null) return (picked: false, result: null);
  try {
    return (picked: true, result: await readTotpImage(path));
  } finally {
    // 图片里有密钥
    await File(path).delete();
  }
}

/// 识别图片文件里的动态码二维码，没有时返回 null。
Future<TotpScanResult?> readTotpImage(String path) async {
  final controller = MobileScannerController(autoStart: false);
  try {
    final capture = await controller.analyzeImage(
      path,
      formats: const [BarcodeFormat.qrCode],
    );
    for (final code in capture?.barcodes ?? const <Barcode>[]) {
      final result = parseOtpAuth(code.rawValue ?? '');
      if (result != null) return result;
    }
  } catch (e) {
    // 二维码内容是密钥，只记异常类型
    debugPrint('Read QR from image failed: ${e.runtimeType}');
  } finally {
    await controller.dispose();
  }
  return null;
}
