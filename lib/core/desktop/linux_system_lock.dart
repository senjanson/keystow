import 'dart:async';
import 'dart:io';

import 'package:dbus/dbus.dart';
import 'package:flutter/foundation.dart';

import 'system_lock_host.dart';

/// 听 Linux 的睡眠、锁屏、切换用户。各种桌面发的信号不一样，能听的都听：
///
/// - 系统总线上的 logind：睡眠、`loginctl lock-session`、会话是否锁着、是否在前台；
/// - 会话总线上的锁屏程序：GNOME、KDE、Cinnamon、MATE、Xfce。
///
/// 没有总线或 logind 的系统听不到，应用照常用。
class LinuxSystemLock {
  LinuxSystemLock({
    required this.onAway,
    required this.onLock,
    this.connectSystem = DBusClient.system,
    this.connectSession = DBusClient.session,
  });

  final void Function(SystemAway reason, bool away) onAway;

  /// 系统要求锁屏。桌面不一定真的会锁，所以不当成“锁着”
  final VoidCallback onLock;

  final DBusClient Function() connectSystem;
  final DBusClient Function() connectSession;

  static const _login = 'org.freedesktop.login1';
  static const _screenSavers = [
    'org.freedesktop.ScreenSaver',
    'org.gnome.ScreenSaver',
    'org.cinnamon.ScreenSaver',
    'org.mate.ScreenSaver',
    'org.xfce.ScreenSaver',
  ];

  final _buses = <DBusClient>[];

  Future<void> start() => Future.wait([
        _watch('logind', connectSystem, _watchLogin),
        _watch('screen saver', connectSession, _watchScreenSavers),
      ]);

  Future<void> stop() => Future.wait([for (final b in _buses) b.close()]);

  Future<void> _watch(
    String what,
    DBusClient Function() connect,
    Future<void> Function(DBusClient bus) listen,
  ) async {
    try {
      final bus = connect();
      _buses.add(bus);
      // 先连上：没有总线时在这里报错，直接监听的话错误没人接。
      // 不用 ping：系统总线不让普通程序发
      await bus.getId();
      await listen(bus);
    } catch (e) {
      debugPrint('Cannot watch $what: $e');
    }
  }

  Future<void> _watchScreenSavers(DBusClient bus) async {
    for (final interface in _screenSavers) {
      DBusSignalStream(bus, interface: interface, name: 'ActiveChanged')
          .listen((s) {
        if (s.values case [DBusBoolean(:final value)]) {
          onAway(SystemAway.lock, value);
        }
      });
    }
    await bus.getId(); // 监听是排队发出去的，等总线都收到
  }

  Future<void> _watchLogin(DBusClient bus) async {
    DBusSignalStream(
      bus,
      sender: _login,
      interface: '$_login.Manager',
      name: 'PrepareForSleep',
    ).listen((s) {
      if (s.values case [DBusBoolean(:final value)]) {
        onAway(SystemAway.sleep, value);
      }
    });

    // 别的用户的会话也会发信号，只听自己的
    final session = await _sessionPath(bus);
    if (session != null) {
      DBusSignalStream(
        bus,
        sender: _login,
        path: session,
        interface: '$_login.Session',
        name: 'Lock',
      ).listen((_) => onLock());
      DBusSignalStream(
        bus,
        sender: _login,
        path: session,
        interface: 'org.freedesktop.DBus.Properties',
        name: 'PropertiesChanged',
      ).listen(_onSessionChanged);
    }
    await bus.getId();
  }

  void _onSessionChanged(DBusSignal signal) {
    if (signal.signature != DBusSignature('sa{sv}as')) return;
    final changed = signal.values[1].asStringVariantDict();
    if (changed['LockedHint'] case DBusBoolean(:final value)) {
      onAway(SystemAway.lock, value);
    }
    if (changed['Active'] case DBusBoolean(:final value)) {
      onAway(SystemAway.switched, !value);
    }
  }

  /// 从桌面菜单启动的程序不一定属于登录会话，`auto` 会找到这个用户正在用的那个
  Future<DBusObjectPath?> _sessionPath(DBusClient bus) async {
    for (final id in [Platform.environment['XDG_SESSION_ID'], 'auto']) {
      if (id == null || id.isEmpty) continue;
      try {
        final reply = await bus.callMethod(
          destination: _login,
          path: DBusObjectPath('/org/freedesktop/login1'),
          interface: '$_login.Manager',
          name: 'GetSession',
          values: [DBusString(id)],
          replySignature: DBusSignature('o'),
        );
        return reply.returnValues.first.asObjectPath();
      } on DBusMethodResponseException catch (e) {
        debugPrint('No login session $id: $e');
      }
    }
    return null;
  }
}
