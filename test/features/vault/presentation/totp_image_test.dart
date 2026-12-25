import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/security/clipboard_service.dart';
import 'package:password_vault/features/settings/presentation/settings_screen.dart';
import 'package:password_vault/features/vault/presentation/totp_image.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(
    () => messenger.setMockMethodCallHandler(
      ClipboardService.sensitiveChannel,
      null,
    ),
  );

  void clipboardImage(String? path) => messenger.setMockMethodCallHandler(
        ClipboardService.sensitiveChannel,
        (call) async => call.method == 'readImage' ? path : null,
      );

  test('剪贴板里没有图片', () async {
    clipboardImage(null);
    expect((await pasteTotpImage()).picked, isFalse);
  });

  test('认不出二维码时也删掉临时图片', () async {
    final dir = Directory.systemTemp.createTempSync('totp_image');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/a.png')..writeAsStringSync('x');
    clipboardImage(file.path);

    final (:picked, :result) = await pasteTotpImage();
    expect(picked, isTrue);
    expect(result, isNull);
    expect(file.existsSync(), isFalse);
  });

  test('Mac 上不显示 iCloud 和 Google Drive 备份', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    expect(SettingsScreen.iCloudSupported(), isFalse);
    expect(SettingsScreen.gDriveSupported(), isFalse);
  });
}
