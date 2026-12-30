import 'dart:io';

import 'package:dbus/dbus.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/desktop/linux_system_lock.dart';

const _login = 'org.freedesktop.login1';
final _manager = DBusObjectPath('/org/freedesktop/login1');
final _mine = DBusObjectPath('/org/freedesktop/login1/session/_32');
final _other = DBusObjectPath('/org/freedesktop/login1/session/_35');

class _Logind extends DBusObject {
  _Logind() : super(_manager);

  @override
  Future<DBusMethodResponse> handleMethodCall(DBusMethodCall call) async =>
      call.name == 'GetSession'
          ? DBusMethodSuccessResponse([_mine])
          : DBusMethodErrorResponse.unknownMethod();
}

/// 一条真的 D-Bus，上面有假的 logind 和锁屏程序
void main() {
  late Directory dir;
  late DBusServer server;
  late DBusAddress address;
  late DBusClient desktop;
  late LinuxSystemLock lock;
  late List<String> events;

  DBusClient connect() =>
      DBusClient(address, authClient: DBusAuthClient(uid: '1000'));

  LinuxSystemLock open(DBusClient Function() connect) => LinuxSystemLock(
        onAway: (reason, away) => events.add('${reason.name} $away'),
        onLock: () => events.add('lock now'),
        connectSystem: connect,
        connectSession: connect,
      );

  Future<void> emit(
    DBusObjectPath path,
    String interface,
    String name, [
    List<DBusValue> values = const [],
  ]) async {
    await desktop.emitSignal(
      path: path,
      interface: interface,
      name: name,
      values: values,
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }

  Future<void> session(DBusObjectPath path, String name, bool value) =>
      emit(path, 'org.freedesktop.DBus.Properties', 'PropertiesChanged', [
        const DBusString('$_login.Session'),
        DBusDict.stringVariant({name: DBusBoolean(value)}),
        DBusArray.string([]),
      ]);

  setUp(() async {
    events = [];
    dir = await Directory('/tmp').createTemp('syslock');
    server = DBusServer();
    address =
        await server.listenAddress(DBusAddress.unix(path: '${dir.path}/bus'));
    desktop = connect();
    await desktop.registerObject(_Logind());
    await desktop.requestName(_login);
    lock = open(connect);
    await lock.start();
  });

  tearDown(() async {
    await lock.stop();
    await desktop.close();
    await server.close();
    await dir.delete(recursive: true);
  });

  test('睡眠、醒来', () async {
    const name = 'PrepareForSleep';
    await emit(_manager, '$_login.Manager', name, [const DBusBoolean(true)]);
    await emit(_manager, '$_login.Manager', name, [const DBusBoolean(false)]);
    expect(events, ['sleep true', 'sleep false']);
  });

  test('各种桌面的锁屏', () async {
    for (final d in ['freedesktop', 'gnome', 'cinnamon', 'mate', 'xfce']) {
      events.clear();
      for (final on in [true, false]) {
        await emit(
          DBusObjectPath('/org/$d/ScreenSaver'),
          'org.$d.ScreenSaver',
          'ActiveChanged',
          [DBusBoolean(on)],
        );
      }
      expect(events, ['lock true', 'lock false'], reason: d);
    }
  });

  test('会话锁着、切到别的用户', () async {
    await session(_mine, 'LockedHint', true);
    await session(_mine, 'LockedHint', false);
    await session(_mine, 'Active', false);
    await session(_mine, 'Active', true);
    await session(_mine, 'IdleHint', true);
    await emit(_mine, '$_login.Session', 'Lock');
    expect(events, [
      'lock true',
      'lock false',
      'switched true',
      'switched false',
      'lock now',
    ]);
  });

  test('别的用户锁屏，不关这里的事', () async {
    await session(_other, 'LockedHint', true);
    await emit(_other, '$_login.Session', 'Lock');
    expect(events, isEmpty);
  });

  test('没有总线：安静地跳过', () async {
    final none = open(
      () => DBusClient(DBusAddress.unix(path: '/nonexistent')),
    );
    await none.start();
    await none.stop();
    expect(events, isEmpty);
  });
}
