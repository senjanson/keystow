import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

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

class LanDiscovery {
  LanDiscovery({this.type = '_keystow._tcp'}) {
    channel.setMethodCallHandler(_onCall);
  }

  @visibleForTesting
  static const channel = MethodChannel('com.asen.password/lan_discovery');

  final String type;
  final _events = StreamController<LanEvent>.broadcast();

  Stream<LanEvent> get events => _events.stream;

  Future<void> advertise({
    required String name,
    required int port,
    Map<String, String> txt = const {},
  }) =>
      channel.invokeMethod('advertise', {
        'type': type,
        'name': name,
        'port': port,
        'txt': txt,
      });

  Future<void> stopAdvertising() => channel.invokeMethod('stopAdvertising');

  Future<void> browse() => channel.invokeMethod('browse', {'type': type});

  Future<void> stopBrowsing() => channel.invokeMethod('stopBrowsing');

  Future<void> dispose() async {
    await stopAdvertising();
    await stopBrowsing();
    channel.setMethodCallHandler(null);
    await _events.close();
  }

  Future<void> _onCall(MethodCall call) async {
    if (_events.isClosed) return;
    final args = (call.arguments as Map?)?.cast<String, Object?>() ?? const {};
    switch (call.method) {
      case 'found':
        final addresses = (args['addresses']! as List).cast<String>();
        _events.add(
          LanFound(
            LanService(
              name: args['name']! as String,
              port: args['port']! as int,
              addresses: [
                ...addresses.where((a) => !a.contains(':')),
                ...addresses.where((a) => a.contains(':')),
              ],
              txt: (args['txt'] as Map?)?.cast<String, String>() ?? const {},
            ),
          ),
        );
      case 'lost':
        _events.add(LanLost(args['name']! as String));
      case 'browseFailed':
        _events.add(LanFailed(args['code'] as int? ?? 0, browsing: true));
      case 'advertiseFailed':
        _events.add(LanFailed(args['code'] as int? ?? 0, browsing: false));
    }
  }
}
