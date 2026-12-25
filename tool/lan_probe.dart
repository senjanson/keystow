// 技术验证：局域网里的几台设备互相发现、建立加密连接、测速。不碰密码库。
//
//   Mac      fvm flutter build macos --debug -t tool/lan_probe.dart
//   iPhone   FLUTTER_XCODE_KEYSTOW_DEV_SUFFIX=.dev fvm flutter build ios --profile -t tool/lan_probe.dart
//   Android  KEYSTOW_DEV=1 fvm flutter build apk --profile -t tool/lan_probe.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lan_discovery/lan_discovery.dart';
import 'package:password_vault/features/sync/transport/noise.dart';
import 'package:password_vault/features/sync/transport/secure_channel.dart';

final _lines = ValueNotifier<List<String>>([]);
final _reports = StreamController<String>.broadcast();

void log(String s) {
  final line = '${DateTime.now().toIso8601String().substring(11, 23)} $s';
  // ignore: avoid_print
  print('PROBE $line');
  _lines.value = [..._lines.value, line];
  _reports.add(line);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MaterialApp(
      home: Scaffold(
        body: SafeArea(
          child: ValueListenableBuilder(
            valueListenable: _lines,
            builder: (_, lines, __) => ListView(
              children: [for (final l in lines) Text(l)],
            ),
          ),
        ),
      ),
    ),
  );
  final me = Platform.operatingSystem;
  final key = await NoiseKeyPair.generate();
  final server = await ServerSocket.bind(InternetAddress.anyIPv6, 0);
  final id = 'probe-$me-${key.publicKey[0]}${key.publicKey[1]}';
  log('$me listening on ${server.port}');

  server.listen((socket) async {
    try {
      final ch = await SecureChannel.accept(socket,
          staticKey: key, allowPattern: (p) => p == NoisePattern.xx);
      while (true) {
        final m = await ch.receive();
        final text = m.length < 2000 ? utf8.decode(m, allowMalformed: true) : '';
        if (text.startsWith('report ')) {
          log('<< ${text.substring(7)}');
        } else {
          await ch.send(m);
        }
      }
    } catch (e) {
      log('incoming closed: $e');
    }
  });

  final lan = LanDiscovery();
  log('plugin ready');
  final done = <String>{};
  lan.events.listen((e) async {
    switch (e) {
      case LanFailed():
        log('FAILED code=${e.code} browsing=${e.browsing}');
      case LanLost():
        log('lost ${e.name}');
        done.remove(e.name);
      case LanFound():
        final s = e.service;
        if (s.name.startsWith(id) || !done.add(s.name)) return;
        log('found ${s.name} ${s.addresses} port=${s.port} txt=${s.txt}');
        for (final address in s.addresses) {
          try {
            final sw = Stopwatch()..start();
            final socket = await Socket.connect(address, s.port,
                timeout: const Duration(seconds: 4));
            final ch = await SecureChannel.connect(socket,
                pattern: NoisePattern.xx, staticKey: key);
            final hs = sw.elapsedMilliseconds;
            sw.reset();
            for (var i = 0; i < 10; i++) {
              await ch.send(utf8.encode('ping $i'));
              await ch.receive();
            }
            final rtt = sw.elapsedMilliseconds / 10;
            final big = randomBytes(2 * 1024 * 1024);
            sw.reset();
            await ch.send(big);
            final back = await ch.receive();
            final ms = sw.elapsedMilliseconds;
            log('OK $me -> ${s.name} via $address handshake+connect=${hs}ms '
                'rtt=${rtt}ms 2x2MB=${ms}ms intact=${constantTimeEquals(big, back)}');
            for (final l in _lines.value) {
              await ch.send(utf8.encode('report $me: $l'));
            }
            final sub = _reports.stream
                .where((l) => !l.contains('<<'))
                .listen((l) => ch.send(utf8.encode('report $me: $l')).ignore());
            unawaited(ch.receive().then((_) {}, onError: (_) => sub.cancel()));
            break;
          } catch (err) {
            log('connect $address failed: $err');
          }
        }
    }
  });
  try {
    await lan.advertise(name: id, port: server.port, txt: {'v': '1'});
    log('advertise returned');
    await lan.browse();
    log('browse returned');
  } catch (e) {
    log('native error: $e');
  }
}
