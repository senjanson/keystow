import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/security/biometric_service.dart';

/// 模拟 Android 上 App 自己的生物识别通道（StrongBiometrics.kt），测试默认就是这个
/// 平台。在 setUp 或测试里调用，结束时自动撤掉。
void mockAndroidBiometrics({
  String level = 'STRONG',
  FutureOr<String?> Function()? enrollment,
  FutureOr<bool> Function()? authenticate,
}) {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = BiometricService.enrollmentChannel;
  messenger.setMockMethodCallHandler(
    channel,
    (call) async => switch (call.method) {
      'level' => level,
      'state' => enrollment == null ? 'enrolled' : await enrollment(),
      'authenticate' => authenticate == null || await authenticate(),
      _ => null,
    },
  );
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
}
