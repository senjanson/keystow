import 'dart:async';
import 'dart:convert';

import 'package:dbus/dbus.dart';

import 'lan_event.dart';

const _avahi = 'org.freedesktop.Avahi';
const _server = '$_avahi.Server';
const _browserInterface = '$_avahi.ServiceBrowser';
const _resolverInterface = '$_avahi.ServiceResolver';
const _groupInterface = '$_avahi.EntryGroup';

/// Linux 桌面自带的 Avahi，通过 D-Bus 调用。
class AvahiDiscovery {
  AvahiDiscovery(this.type, this._emit, {DBusClient Function()? connect})
      : _connect = connect ?? DBusClient.system;

  final String type;
  final void Function(LanEvent) _emit;
  final DBusClient Function() _connect;

  DBusClient? _client;
  DBusObjectPath? _group;
  DBusObjectPath? _browser;

  /// 正在查的设备。同一台设备在每个网卡、每种协议上各报一次
  final _lookups =
      <({String name, int interface, int protocol}), DBusObjectPath>{};

  ({String name, int port, Map<String, String> txt})? _advertised;
  bool _browsing = false;

  Future<void> _queue = Future.value();

  /// 一件做完再做下一件：信号可能比“新建成功”的回复先处理到，那时还不知道是谁的
  Future<void> _run(Future<void> Function() work) {
    final done = _queue.then((_) => work());
    _queue = done.then((_) {}, onError: (_) {});
    return done;
  }

  Future<void> advertise({
    required String name,
    required int port,
    required Map<String, String> txt,
  }) =>
      _run(() async {
        _advertised = (name: name, port: port, txt: txt);
        await _publish();
      });

  Future<void> stopAdvertising() => _run(() async {
        _advertised = null;
        await _unpublish();
      });

  Future<void> browse() => _run(() async {
        _browsing = true;
        await _startBrowsing();
      });

  Future<void> stopBrowsing() => _run(() async {
        _browsing = false;
        await _stopBrowsing();
      });

  Future<void> dispose() => _run(() async {
        _advertised = null;
        _browsing = false;
        // 断开以后 Avahi 会收回这个连接上的广播和查找
        await _client?.close();
        _client = null;
      });

  // ── 广播 ──

  Future<void> _publish() async {
    await _unpublish();
    final service = _advertised;
    if (service == null) return;
    final group = _group =
        await _create(DBusObjectPath.root, _server, 'EntryGroupNew', const []);
    await _call(group, _groupInterface, 'AddService', [
      _anyInterface,
      _anyProtocol,
      const DBusUint32(0),
      DBusString(service.name),
      DBusString(type),
      // 域名和主机名用系统默认的
      const DBusString(''),
      const DBusString(''),
      DBusUint16(service.port),
      DBusArray(DBusSignature('ay'), [
        for (final MapEntry(:key, :value) in service.txt.entries)
          DBusArray.byte(utf8.encode('$key=$value').take(255)),
      ]),
    ]);
    await _call(group, _groupInterface, 'Commit', const []);
  }

  Future<void> _unpublish() async {
    final group = _group;
    _group = null;
    if (group != null) await _free(group, _groupInterface);
  }

  // ── 查找 ──

  Future<void> _startBrowsing() async {
    await _stopBrowsing();
    _browser =
        await _create(DBusObjectPath.root, _server, 'ServiceBrowserNew', [
      _anyInterface,
      _anyProtocol,
      DBusString(type),
      const DBusString('local'),
      const DBusUint32(0),
    ]);
  }

  Future<void> _stopBrowsing() async {
    final browser = _browser;
    _browser = null;
    if (browser != null) await _free(browser, _browserInterface);
    final lookups = _lookups.values.toList();
    _lookups.clear();
    for (final path in lookups) {
      await _free(path, _resolverInterface);
    }
  }

  Future<void> _onBrowser(DBusSignal signal) async {
    if (signal.path != _browser) return;
    switch ((signal.name, signal.values)) {
      case (
          'ItemNew' || 'ItemRemove',
          [
            DBusInt32(value: final interface),
            DBusInt32(value: final protocol),
            DBusString(value: final name),
            final foundType,
            final domain,
            ...
          ]
        ):
        final key = (name: name, interface: interface, protocol: protocol);
        final old = _lookups.remove(key);
        if (old != null) await _free(old, _resolverInterface);
        if (signal.name == 'ItemNew') {
          // 同一网络里谁都能广播，不能无限地查
          if (_lookups.length >= 64) return;
          _lookups[key] = await _create(
              DBusObjectPath.root, _server, 'ServiceResolverNew', [
            DBusInt32(interface),
            DBusInt32(protocol),
            DBusString(name),
            foundType,
            domain,
            // 从哪种协议上找到的，就要哪种地址
            DBusInt32(protocol),
            const DBusUint32(0),
          ]);
        } else if (!_lookups.keys.any((k) => k.name == name)) {
          _emit(LanLost(name));
        }
      case ('Failure', _):
        _emit(const LanFailed(0, browsing: true));
    }
  }

  void _onResolver(DBusSignal signal) {
    if (signal.name != 'Found' || !_lookups.containsValue(signal.path)) return;
    if (signal.values
        case [
          DBusInt32(value: final interface),
          _,
          DBusString(value: final name),
          _,
          _,
          _,
          _,
          DBusString(value: final address),
          DBusUint16(value: final port),
          DBusArray(children: final txt),
          ...
        ]) {
      _emit(
        LanFound(
          LanService(
            name: name,
            port: port,
            addresses: [
              // 本地链路地址要说明走哪个网卡才连得上
              address.toLowerCase().startsWith('fe80:')
                  ? '$address%$interface'
                  : address,
            ],
            txt: _parseTxt(txt),
          ),
        ),
      );
    }
  }

  static Map<String, String> _parseTxt(List<DBusValue> entries) {
    final out = <String, String>{};
    for (final entry in entries) {
      final text =
          utf8.decode(entry.asByteArray().toList(), allowMalformed: true);
      final eq = text.indexOf('=');
      if (eq > 0) out[text.substring(0, eq)] = text.substring(eq + 1);
    }
    return out;
  }

  void _onGroup(DBusSignal signal) {
    if (signal.path != _group || signal.name != 'StateChanged') return;
    // 3 是重名，4 是失败
    if (signal.values.firstOrNull case DBusInt32(value: 3 || 4)) {
      _emit(const LanFailed(0, browsing: false));
    }
  }

  /// Avahi 重启后，之前的广播和查找都没了，要重新来
  Future<void> _onRestart({required bool running}) async {
    final lost = {for (final key in _lookups.keys) key.name};
    _group = _browser = null;
    _lookups.clear();
    lost.map(LanLost.new).forEach(_emit);
    if (!running) return;
    await _publish();
    if (_browsing) await _startBrowsing();
  }

  // ── D-Bus ──

  static const _anyInterface = DBusInt32(-1);
  static const _anyProtocol = DBusInt32(-1);

  Future<DBusClient> _ready() async {
    final ready = _client;
    if (ready != null) return ready;
    final client = _connect();
    try {
      // 没在运行时，这一句会让系统把它启动起来；没装就在这里报错
      await client.callMethod(
        destination: _avahi,
        path: DBusObjectPath.root,
        interface: _server,
        name: 'GetVersionString',
        replySignature: DBusSignature('s'),
      );
      void listen(String interface, FutureOr<void> Function(DBusSignal) on) {
        DBusSignalStream(client, sender: _avahi, interface: interface).listen(
          (signal) => _run(() async => on(signal)).ignore(),
        );
      }

      listen(_browserInterface, _onBrowser);
      listen(_resolverInterface, _onResolver);
      listen(_groupInterface, _onGroup);
      client.nameOwnerChanged.where((e) => e.name == _avahi).listen(
            (e) => _run(() => _onRestart(running: e.newOwner != null)).ignore(),
          );
      // 有回复就说明上面的订阅都生效了
      await client.getNameOwner(_avahi);
    } catch (_) {
      await client.close();
      rethrow;
    }
    return _client = client;
  }

  Future<DBusMethodSuccessResponse> _call(
    DBusObjectPath path,
    String interface,
    String name,
    List<DBusValue> values,
  ) async =>
      (await _ready())
          .callMethod(
            destination: _avahi,
            path: path,
            interface: interface,
            name: name,
            values: values,
          )
          // Avahi 卡住时不能让后面的事一直等
          .timeout(const Duration(seconds: 10));

  Future<DBusObjectPath> _create(
    DBusObjectPath path,
    String interface,
    String name,
    List<DBusValue> values,
  ) async =>
      (await _call(path, interface, name, values)).values.first.asObjectPath();

  /// 对方可能已经自己没了（Avahi 重启过）
  Future<void> _free(DBusObjectPath path, String interface) async {
    try {
      await _call(path, interface, 'Free', const []);
    } on DBusMethodResponseException {
      return;
    }
  }
}
