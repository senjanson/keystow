import 'package:lan_discovery/lan_discovery.dart';

/// 在局域网里广播自己、查找别人。测试里换成同一进程内的假网络。
abstract interface class PeerDiscovery {
  Stream<LanEvent> get events;
  Future<void> advertise({
    required String name,
    required int port,
    required Map<String, String> txt,
  });
  Future<void> stopAdvertising();
  Future<void> browse();
  Future<void> stopBrowsing();
}

class LanPeerDiscovery implements PeerDiscovery {
  final _lan = LanDiscovery();

  @override
  Stream<LanEvent> get events => _lan.events;

  @override
  Future<void> advertise({
    required String name,
    required int port,
    required Map<String, String> txt,
  }) =>
      _lan.advertise(name: name, port: port, txt: txt);

  @override
  Future<void> stopAdvertising() => _lan.stopAdvertising();

  @override
  Future<void> browse() => _lan.browse();

  @override
  Future<void> stopBrowsing() => _lan.stopBrowsing();
}
