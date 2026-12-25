import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// 假装相机已经打开，取景框才会显示
void mockCamera() {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const root = 'dev.steenbakker.mobile_scanner/scanner';
  messenger.setMockMethodCallHandler(
    const MethodChannel('$root/method'),
    (call) async => switch (call.method) {
      'state' => 1,
      'start' => <String, Object?>{
          'textureId': 1,
          'cameraDirection': 1,
          'currentTorchState': 0,
          'size': {'width': 1080.0, 'height': 1920.0},
        },
      _ => null,
    },
  );
  for (final name in ['event', 'deviceOrientation']) {
    messenger.setMockStreamHandler(
      EventChannel('$root/$name'),
      MockStreamHandler.inline(onListen: (_, __) {}),
    );
  }
}
