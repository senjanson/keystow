import 'package:flutter/foundation.dart';

/// 局域网里找到的一台设备。广播内容谁都能伪造，只能用来找地址，身份靠握手确认。
@immutable
class LanService {
  const LanService({
    required this.name,
    required this.addresses,
    required this.port,
    required this.txt,
  });

  final String name;

  /// IPv4 在前。IPv6 的本地链路地址带 `%网卡`
  final List<String> addresses;
  final int port;
  final Map<String, String> txt;
}

sealed class LanEvent {
  const LanEvent();
}

class LanFound extends LanEvent {
  const LanFound(this.service);
  final LanService service;
}

class LanLost extends LanEvent {
  const LanLost(this.name);
  final String name;
}

/// 系统不让查找或广播。iOS、macOS 上多半是没给“本地网络”权限。
class LanFailed extends LanEvent {
  const LanFailed(this.code, {required this.browsing});
  final int code;
  final bool browsing;

  /// kDNSServiceErr_PolicyDenied
  bool get noPermission => code == -65570;
}
