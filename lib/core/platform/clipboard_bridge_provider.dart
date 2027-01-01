import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/sync/domain/clipboard_bridge.dart';
import '../security/clipboard_service.dart';

final clipboardBridgeProvider = Provider<ClipboardBridge>((ref) {
  final bridge = switch (defaultTargetPlatform) {
    _ when kIsWeb => null,
    TargetPlatform.macOS => MacClipboardBridge(),
    TargetPlatform.windows || TargetPlatform.linux => PcClipboardBridge(),
    _ => null,
  };
  if (bridge == null) return const MobileClipboardBridge();
  ref.onDispose(bridge.dispose);
  return bridge;
});

/// Wayland 只让正在用的窗口看剪贴板：在别处复制的，切回本应用才知道。界面要说清楚
final clipboardNeedsFocusProvider = Provider<bool>((_) {
  if (kIsWeb || !Platform.isLinux) return false;
  final env = Platform.environment;
  return env['XDG_SESSION_TYPE'] == 'wayland' ||
      (env['WAYLAND_DISPLAY'] ?? '').isNotEmpty;
});

/// 写不进系统剪贴板。要让调用的人知道：不能回对方“已收到”，也不能提示“已复制”
class ClipboardWriteException implements Exception {
  const ClipboardWriteException();
}

Future<void> _writeSensitive(String text, Duration clearAfter) async {
  final ok = await ClipboardService.copyWithAutoClear(
    text,
    clearAfterSeconds: clearAfter.inSeconds,
  );
  if (!ok) throw const ClipboardWriteException();
}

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
      await _writeSensitive(text, clearAfter);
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

/// 电脑：原生端盯着系统剪贴板，自己写进去的不报。
abstract class _WatchingClipboardBridge implements ClipboardBridge {
  _WatchingClipboardBridge() {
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
            // 只有 macOS 会带
            remote: args['remote'] as bool? ?? false,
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
  ValueListenable<bool> get blockedBySystem => _blocked;

  void dispose() {
    _channel.setMethodCallHandler(null);
    unawaited(_copied.close());
  }
}

/// Mac：原生端（macos/Runner/ClipboardBridge.swift）定时看剪贴板的变化计数。
class MacClipboardBridge extends _WatchingClipboardBridge {
  static const _channel = _WatchingClipboardBridge._channel;

  @override
  Future<String?> read() => _channel.invokeMethod<String>('read');

  @override
  Future<void> write(
    String text, {
    bool sensitive = false,
    Duration clearAfter = const Duration(seconds: 30),
  }) async {
    if (sensitive) {
      await _writeSensitive(text, clearAfter);
    } else {
      final ok = await _channel.invokeMethod<bool>('setText', {'text': text});
      if (ok != true) throw const ClipboardWriteException();
    }
  }
}

/// Windows、Linux：系统在剪贴板变化时通知原生端（windows/runner/flutter_window.cpp、
/// linux/runner/my_application.cc）。自己写的按进程认，所以读写和手机一样用 Flutter 的。
class PcClipboardBridge extends _WatchingClipboardBridge {
  static const _plain = MobileClipboardBridge();

  @override
  Future<String?> read() => _plain.read();

  @override
  Future<void> write(
    String text, {
    bool sensitive = false,
    Duration clearAfter = const Duration(seconds: 30),
  }) =>
      _plain.write(text, sensitive: sensitive, clearAfter: clearAfter);
}
