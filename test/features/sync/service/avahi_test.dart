import 'dart:convert';
import 'dart:io';

// 只有测试直接用，应用经过 lan_discovery 用
// ignore: depend_on_referenced_packages
import 'package:dbus/dbus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lan_discovery/lan_discovery.dart';
// ignore: implementation_imports
import 'package:lan_discovery/src/avahi.dart';

import 'machines.dart' show until;

const _name = 'org.freedesktop.Avahi';

/// 一条真的 D-Bus，上面跑一个假的 Avahi
class FakeAvahi {
  FakeAvahi(this._address);
  final DBusAddress _address;
  DBusClient? _bus;
  var _next = 0;
  final calls = <String>[];
  final live = <String, List<DBusValue>>{};

  /// 新建查找时马上报出来的设备，排在“新建成功”的回复后面
  final onNetwork = <String>[];

  DBusClient connect() =>
      DBusClient(_address, authClient: DBusAuthClient(uid: '1000'));

  Future<void> start() async {
    final bus = _bus = connect();
    await bus.registerObject(_Handler(DBusObjectPath.root, this));
    await bus.requestName(_name);
  }

  Future<void> stop() async {
    await _bus?.close();
    _bus = null;
    live.clear();
  }

  String only(String kind) =>
      live.keys.singleWhere((path) => path.startsWith('/$kind'));

  Future<void> signal(
    String path,
    String interface,
    String name,
    List<DBusValue> values,
  ) =>
      _bus!.emitSignal(
        path: DBusObjectPath(path),
        interface: '$_name.$interface',
        name: name,
        values: values,
      );

  Future<void> item(
    String name, {
    bool added = true,
    int interface = 2,
    int protocol = 0,
  }) =>
      signal(
        only('ServiceBrowser'),
        'ServiceBrowser',
        added ? 'ItemNew' : 'ItemRemove',
        [
          DBusInt32(interface),
          DBusInt32(protocol),
          DBusString(name),
          const DBusString('_keystow._tcp'),
          const DBusString('local'),
          const DBusUint32(0),
        ],
      );

  Future<void> found(
    String resolver, {
    required String name,
    required String address,
    int interface = 2,
    int protocol = 0,
    List<List<int>> txt = const [],
  }) =>
      signal(resolver, 'ServiceResolver', 'Found', [
        DBusInt32(interface),
        DBusInt32(protocol),
        DBusString(name),
        const DBusString('_keystow._tcp'),
        const DBusString('local'),
        const DBusString('other.local'),
        DBusInt32(protocol),
        DBusString(address),
        const DBusUint16(50123),
        DBusArray(DBusSignature('ay'), txt.map(DBusArray.byte)),
        const DBusUint32(0),
      ]);

  Future<DBusMethodResponse> _handle(
    DBusObjectPath path,
    DBusMethodCall call,
  ) async {
    calls.add(call.name);
    if (call.name == 'GetVersionString') {
      return DBusMethodSuccessResponse([const DBusString('avahi 0.8')]);
    }
    if (call.name.endsWith('New')) {
      final made = '/${call.name.replaceAll('New', '')}/${_next++}';
      live[made] = call.values;
      await _bus!.registerObject(_Handler(DBusObjectPath(made), this));
      if (call.name == 'ServiceBrowserNew') {
        for (final n in onNetwork) {
          item(n).ignore();
        }
      }
      return DBusMethodSuccessResponse([DBusObjectPath(made)]);
    }
    if (call.name == 'AddService') live[path.value] = call.values;
    if (call.name == 'Free') live.remove(path.value);
    return DBusMethodSuccessResponse();
  }
}

class _Handler extends DBusObject {
  _Handler(super.path, this._avahi);
  final FakeAvahi _avahi;

  @override
  Future<DBusMethodResponse> handleMethodCall(DBusMethodCall call) =>
      _avahi._handle(path, call);
}

void main() {
  late Directory dir;
  late DBusServer server;
  late FakeAvahi avahi;
  late AvahiDiscovery lan;
  late List<LanEvent> events;

  setUp(() async {
    dir = await Directory('/tmp').createTemp('avahi');
    server = DBusServer();
    final address =
        await server.listenAddress(DBusAddress.unix(path: '${dir.path}/bus'));
    avahi = FakeAvahi(address);
    events = [];
    lan = AvahiDiscovery('_keystow._tcp', events.add, connect: avahi.connect);
  });

  tearDown(() async {
    await lan.dispose();
    await avahi.stop();
    await server.close();
    await dir.delete(recursive: true);
  });

  Iterable<LanService> found() =>
      events.whereType<LanFound>().map((e) => e.service);

  test('广播的名字、端口和内容', () async {
    await avahi.start();
    await lan.advertise(
      name: 'a1b2',
      port: 50123,
      txt: {'name': '书房', 'os': 'linux'},
    );
    final v = avahi.live[avahi.only('EntryGroup')]!;
    expect(v[3].asString(), 'a1b2');
    expect(v[4].asString(), '_keystow._tcp');
    expect(v[7].asUint16(), 50123);
    expect(
      v[8].asArray().map((e) => utf8.decode(e.asByteArray().toList())),
      ['name=书房', 'os=linux'],
    );
    expect(avahi.calls.last, 'Commit');

    await lan.advertise(name: 'c3d4', port: 1, txt: {});
    expect(avahi.live[avahi.only('EntryGroup')]![3].asString(), 'c3d4');
    await lan.stopAdvertising();
    expect(avahi.live, isEmpty);
  });

  test('一开始就在的设备不会漏掉', () async {
    await avahi.start();
    avahi.onNetwork.addAll(['one', 'two', 'three']);
    await lan.browse();
    await until(
      () =>
          avahi.live.keys
              .where((p) => p.startsWith('/ServiceResolver'))
              .length ==
          3,
      '三台都去查了',
    );
  });

  test('查到地址、端口和内容，IPv6 本地链路地址带网卡', () async {
    await avahi.start();
    await lan.browse();
    await avahi.item('peer');
    await until(() => avahi.live.length == 2, '去查 IPv4');
    final v4 = avahi.only('ServiceResolver');
    await avahi.found(
      v4,
      name: 'peer',
      address: '192.168.1.8',
      txt: [
        utf8.encode('name=书房=大'),
        utf8.encode('没有等号'),
        [0x74, 0x61, 0x67, 0x3d, 0xff],
      ],
    );
    await until(() => found().length == 1, 'IPv4 结果');
    expect(found().single.addresses, ['192.168.1.8']);
    expect(found().single.port, 50123);
    expect(found().single.txt, {'name': '书房=大', 'tag': '\ufffd'});

    await avahi.item('peer', interface: 3, protocol: 1);
    await until(() => avahi.live.length == 3, '再查 IPv6');
    final v6 = avahi.live.keys
        .singleWhere((p) => p.startsWith('/ServiceResolver') && p != v4);
    await avahi.found(
      v6,
      name: 'peer',
      address: 'fe80::1',
      interface: 3,
      protocol: 1,
    );
    await until(() => found().length == 2, 'IPv6 结果');
    expect(found().last.addresses, ['fe80::1%3']);
  });

  test('所有网卡上都不见了才算离开', () async {
    await avahi.start();
    await lan.browse();
    await avahi.item('peer');
    await avahi.item('peer', interface: 3);
    await until(() => avahi.live.length == 3, '两个网卡都去查');
    await avahi.item('peer', added: false);
    await until(() => avahi.live.length == 2, '停掉一个');
    expect(events.whereType<LanLost>(), isEmpty);
    await avahi.item('peer', interface: 3, added: false);
    await until(() => events.whereType<LanLost>().isNotEmpty, '离开');
    expect(events.whereType<LanLost>().single.name, 'peer');
  });

  test('有人刷广播时最多同时查 64 个', () async {
    await avahi.start();
    await lan.browse();
    for (var i = 0; i < 80; i++) {
      await avahi.item('flood$i');
      // 测试用的 D-Bus 不管写没写完，一口气发太多会丢
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    // 信号按顺序处理，轮到这一条时前面 80 条都处理完了
    await avahi.item('flood0', added: false);
    await until(() => avahi.calls.contains('Free'), '停掉第一台');
    expect(
      avahi.calls.where((c) => c == 'ServiceResolverNew'),
      hasLength(64),
    );
    await lan.stopBrowsing();
    expect(avahi.live, isEmpty);
  });

  test('没装 Avahi 就报错，装上后再试能用', () async {
    await expectLater(
        lan.browse(), throwsA(isA<DBusServiceUnknownException>()));
    await avahi.start();
    await lan.browse();
    expect(avahi.live.keys.single, startsWith('/ServiceBrowser'));
  });

  test('没有系统 D-Bus 也只是报错', () async {
    final none = AvahiDiscovery(
      '_keystow._tcp',
      events.add,
      connect: () => DBusClient(
        DBusAddress.unix(path: '${dir.path}/none'),
        authClient: DBusAuthClient(uid: '1000'),
      ),
    );
    await expectLater(none.browse(), throwsA(isA<SocketException>()));
    await none.dispose();
  });

  test('Avahi 重启后重新广播和查找', () async {
    await avahi.start();
    await lan.advertise(name: 'me', port: 7, txt: {});
    await lan.browse();
    await avahi.item('peer');
    await until(() => avahi.live.length == 3, '去查');
    await avahi.stop();
    await until(() => events.whereType<LanLost>().isNotEmpty, '都不见了');
    await avahi.start();
    await until(() => avahi.live.length == 2, '重新开始');
    expect(avahi.live[avahi.only('EntryGroup')]![3].asString(), 'me');
    expect(avahi.only('ServiceBrowser'), isNotEmpty);
  });

  test('广播失败会告诉上层', () async {
    await avahi.start();
    await lan.advertise(name: 'me', port: 7, txt: {});
    await avahi.signal(avahi.only('EntryGroup'), 'EntryGroup', 'StateChanged',
        [const DBusInt32(4), const DBusString('')]);
    await until(() => events.isNotEmpty, '失败');
    expect((events.single as LanFailed).browsing, isFalse);
  });
}
