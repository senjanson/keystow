import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/sync/domain/clipboard_bridge.dart';
import '../security/clipboard_service.dart';

final clipboardBridgeProvider = Provider<ClipboardBridge>((ref) {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS) {
    final bridge = MacClipboardBridge();
    ref.onDispose(bridge.dispose);
    return bridge;
  }
  return const MobileClipboardBridge();
});

/// 剪贴板里的图片，存成临时 PNG 返回路径，没有图片时是 null。只有 Mac 有，
/// 用户点了才能调，用完要删掉文件。
Future<String?> readClipboardImage() =>
    ClipboardService.sensitiveChannel.invokeMethod<String>('readImage');

/// 手机：系统不让后台读，只有用户点了才读写。
class MobileClipboardBridge implements ClipboardBridge {
  const MobileClipboardBridge();

  @override
  Stream<CopiedText> get copied => const Stream.empty();

  @override
  Future<void> startWatching() async {}

  @override
  Future<void> stopWatching() async {}

  @override
  Future<String?> read() async =>
      (await Clipboard.getData(Clipboard.kTextPlain))?.text;

  @override
  Future<void> write(
    String text, {
    bool sensitive = false,
    Duration clearAfter = const Duration(seconds: 30),
  }) async {
    if (sensitive) {
      await ClipboardService.copyWithAutoClear(
        text,
        clearAfterSeconds: clearAfter.inSeconds,
      );
    } else {
      await Clipboard.setData(ClipboardData(text: text));
    }
  }

  @override
  ValueListenable<bool> get blockedBySystem => const _NeverBlocked();
}

class _NeverBlocked implements ValueListenable<bool> {
  const _NeverBlocked();

  @override
  bool get value => false;
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
}

/// Mac：原生端（macos/Runner/ClipboardBridge.swift）定时看剪贴板的变化计数。
class MacClipboardBridge implements ClipboardBridge {
  MacClipboardBridge() {
    _channel.setMethodCallHandler(_onCall);
  }

  /// 和 [ClipboardService] 共用一个通道，原生端才知道哪些是自己写的
  static const _channel = ClipboardService.sensitiveChannel;

  final _copied = StreamController<CopiedText>.broadcast();
  final _blocked = ValueNotifier(false);

  Future<void> _onCall(MethodCall call) async {
    switch (call.method) {
      case 'copied':
        final args = call.arguments as Map;
        _blocked.value = false;
        _copied.add(
          CopiedText(
            args['text'] as String,
            concealed: args['concealed'] as bool,
          ),
        );
      case 'blocked':
        _blocked.value = call.arguments as bool;
    }
  }

  @override
  Stream<CopiedText> get copied => _copied.stream;

  @override
  Future<void> startWatching() async =>
      _blocked.value = await _channel.invokeMethod<bool>('start') ?? false;

  @override
  Future<void> stopWatching() => _channel.invokeMethod<void>('stop');

  @override
  Future<String?> read() => _channel.invokeMethod<String>('read');

  @override
  Future<void> write(
    String text, {
    bool sensitive = false,
    Duration clearAfter = const Duration(seconds: 30),
  }) async {
    if (sensitive) {
      await ClipboardService.copyWithAutoClear(
        text,
        clearAfterSeconds: clearAfter.inSeconds,
      );
    } else {
      await _channel.invokeMethod<bool>('setText', {'text': text});
    }
  }

  @override
  ValueListenable<bool> get blockedBySystem => _blocked;

  void dispose() {
    _channel.setMethodCallHandler(null);
    unawaited(_copied.close());
  }
}
