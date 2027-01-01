import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/features/vault/data/app_settings_launcher.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(AppSettingsLauncher.channel, null);
  });

  test('Android 走原生通道打开应用设置', () async {
    final calls = <String>[];
    messenger.setMockMethodCallHandler(AppSettingsLauncher.channel,
        (call) async {
      calls.add(call.method);
      return true;
    });

    final opened =
        await AppSettingsLauncher.open(platform: TargetPlatform.android);

    expect(opened, isTrue);
    expect(calls, ['openAppSettings']);
  });

  test('原生没实现这个通道时返回 false，不抛异常', () async {
    final opened =
        await AppSettingsLauncher.open(platform: TargetPlatform.android);
    expect(opened, isFalse);
  });

  test('iOS 打开 app-settings: 地址', () async {
    Uri? launched;
    final opened = await AppSettingsLauncher.open(
      platform: TargetPlatform.iOS,
      launch: (uri) async {
        launched = uri;
        return true;
      },
    );
    expect(opened, isTrue);
    expect(launched.toString(), 'app-settings:');
  });

  test('macOS 打开系统设置里的相机权限', () async {
    Uri? launched;
    final opened = await AppSettingsLauncher.open(
      platform: TargetPlatform.macOS,
      launch: (uri) async {
        launched = uri;
        return true;
      },
    );
    expect(opened, isTrue);
    expect(
      launched.toString(),
      'x-apple.systempreferences:com.apple.preference.security?Privacy_Camera',
    );
  });

  test('其他平台不支持，返回 false', () async {
    expect(
      await AppSettingsLauncher.open(platform: TargetPlatform.linux),
      isFalse,
    );
  });
}
