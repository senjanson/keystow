import 'package:flutter/foundation.dart';

/// 系统剪贴板。同步服务只用这个接口，各平台自己实现。
abstract interface class ClipboardBridge {
  /// 电脑上别的 App 复制了文字（已按 [CopiedText.concealed] 标好，不含自己写进去的）。
  /// 手机系统不让后台读，流里没有东西
  Stream<CopiedText> get copied;

  /// 开始、停止盯着剪贴板。没开剪贴板同步时必须停着
  Future<void> startWatching();
  Future<void> stopWatching();

  /// 用户点了“粘贴并发送”才调用
  Future<String?> read();

  /// [sensitive]：标记为隐藏内容，[clearAfter] 后如果没被换掉就清空
  Future<void> write(
    String text, {
    bool sensitive = false,
    Duration clearAfter = const Duration(seconds: 30),
  });

  /// 系统不让后台读。用户随时可能在系统设置里改，要能通知出来
  ValueListenable<bool> get blockedBySystem;
}

class CopiedText {
  const CopiedText(this.text, {this.concealed = false, this.remote = false});
  final String text;

  /// 别的密码管理器标记为隐藏的内容
  final bool concealed;

  /// 系统的通用剪贴板从别的 Apple 设备传来的，不是在这台上复制的
  final bool remote;
}
