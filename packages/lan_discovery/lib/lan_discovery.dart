import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'src/avahi.dart';
import 'src/lan_event.dart';

export 'src/lan_event.dart';

/// Linux 用 Dart 直接调 Avahi，其他系统走原生插件。
class LanDiscovery {
  LanDiscovery({this.type = '_keystow._tcp'}) {
    if (_avahi == null) channel.setMethodCallHandler(_onCall);
  }

  @visibleForTesting
  static const channel = MethodChannel('com.asen.password/lan_discovery');

  final String type;
  late final _avahi = Platform.isLinux
      ? AvahiDiscovery(type, (e) {
          if (!_events.isClosed) _events.add(e);
        })
      : null;
  final _events = StreamController<LanEvent>.broadcast();

  Stream<LanEvent> get events => _events.stream;

  Future<void> advertise({
    required String name,
    required int port,
    Map<String, String> txt = const {},
  }) =>
      _avahi?.advertise(name: name, port: port, txt: txt) ??
      channel.invokeMethod('advertise', {
        'type': type,
        'name': name,
        'port': port,
        'txt': txt,
      });

  Future<void> stopAdvertising() =>
      _avahi?.stopAdvertising() ?? channel.invokeMethod('stopAdvertising');

  Future<void> browse() =>
      _avahi?.browse() ?? channel.invokeMethod('browse', {'type': type});

  Future<void> stopBrowsing() =>
      _avahi?.stopBrowsing() ?? channel.invokeMethod('stopBrowsing');

  Future<void> dispose() async {
    await stopAdvertising();
    await stopBrowsing();
    await _avahi?.dispose();
    if (_avahi == null) channel.setMethodCallHandler(null);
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
