import 'dart:async';

import 'package:flutter/foundation.dart';

import '../transport/secure_channel.dart';
import 'wire.dart';

/// 各处等多久。测试里改短。
@immutable
class SyncTiming {
  const SyncTiming({
    this.push = const Duration(seconds: 2),
    this.ping = const Duration(seconds: 10),
    this.dead = const Duration(seconds: 25),
    this.probe = const Duration(seconds: 3),
    this.connect = const Duration(seconds: 4),
    this.reply = const Duration(seconds: 10),
    this.transfer = const Duration(seconds: 60),
    this.yieldTo = const Duration(seconds: 3),
    this.retry = const [
      Duration(seconds: 1),
      Duration(seconds: 3),
      Duration(seconds: 10),
      Duration(seconds: 30),
      Duration(minutes: 1),
      Duration(minutes: 3),
    ],
    this.find = const Duration(seconds: 8),
    this.code = const Duration(minutes: 2),
    this.confirm = const Duration(minutes: 2),
    this.decide = const Duration(minutes: 10),
    this.pairDial = const Duration(seconds: 15),
    this.background = const Duration(minutes: 1),
    this.echo = const Duration(seconds: 3),
  });

  /// 本机改动后多久同步
  final Duration push;

  /// 多久发一次心跳；多久没收到任何消息算断了
  final Duration ping;
  final Duration dead;

  /// 怀疑连接已经断了时，等多久回应
  final Duration probe;
  final Duration connect;
  final Duration reply;
  final Duration transfer;

  /// 该由对方来连时，等多久还没连上就自己连
  final Duration yieldTo;
  final List<Duration> retry;

  /// 用户点了“立即同步”，最多找多久
  final Duration find;

  /// 二维码有效期；核对数字、确认扫码的时限；看预览的时限
  final Duration code;
  final Duration confirm;
  final Duration decide;

  /// 扫码后连不上时一直试多久。第一次用时系统会问“本地网络”权限，点允许之前都连不上
  final Duration pairDial;

  /// 手机在配对途中进了后台（比如输锁屏密码验证身份），等多久再断开
  final Duration background;

  /// 刚传过的文字多久内又出现在剪贴板里，算剪贴板工具重写的，不算用户又复制了一次
  final Duration echo;
}

/// 一条加密连接上的消息收发和心跳。
class MessageLink {
  MessageLink(
    this._channel, {
    required this.initiator,
    required SyncTiming timing,
  }) : _timing = timing;

  final SecureChannel _channel;
  final SyncTiming _timing;

  /// 连接是本机发起的
  final bool initiator;

  /// 可以中途换：配对完成后同一条连接接着用来同步
  void Function(Message) onMessage = _ignore;
  void Function() onClosed = _nothing;

  static void _ignore(Message _) {}
  static void _nothing() {}

  final _sinceHeard = Stopwatch();
  final _closed = Completer<void>();
  Timer? _pinger;
  bool _suspect = false;
  void Function()? _onHeard;

  bool get closed => _closed.isCompleted;
  Uint8List get handshakeHash => _channel.handshakeHash;
  set receiveLimit(int bytes) => _channel.receiveLimit = bytes;

  void start({
    required void Function(Message) onMessage,
    required void Function() onClosed,
  }) {
    this.onMessage = onMessage;
    this.onClosed = onClosed;
    _sinceHeard.start();
    _pinger = Timer.periodic(_timing.ping, (_) {
      final silent = _sinceHeard.elapsed > _timing.dead;
      // 合并很多条目时线程忙不过来，定时器会比已经到了的数据先跑，所以再等一轮
      if (silent && _suspect) {
        close();
        return;
      }
      _suspect = silent;
      send(const {'t': 'ping'});
    });
    unawaited(_read());
  }

  Future<void> _read() async {
    try {
      while (!closed) {
        final m = decodeMessage(await _channel.receive());
        _sinceHeard.reset();
        _suspect = false;
        _onHeard?.call();
        _onHeard = null;
        switch (m['t']) {
          case 'ping':
            unawaited(send(const {'t': 'pong'}));
          case 'pong':
            break;
          default:
            if (!closed) onMessage(m);
        }
      }
      // 断开、解不开、格式不对、字段类型不对，处理都一样：断开
      // ignore: avoid_catches_without_on_clauses
    } catch (e) {
      if (!closed && e is! ChannelException) {
        debugPrint('Sync link dropped: ${e.runtimeType}');
      }
      close();
    }
  }

  /// 按调用的先后顺序发出。发不出去就断开，返回 false
  Future<bool> send(Message message) async {
    if (closed) return false;
    try {
      await _channel.send(encodeMessage(message));
      return true;
      // ignore: avoid_catches_without_on_clauses
    } catch (e) {
      close();
      return false;
    }
  }

  /// 对方还在不在：发一次心跳，等不到任何回应就断开
  void probe() {
    if (closed || _onHeard != null) return;
    var heard = false;
    _onHeard = () => heard = true;
    send(const {'t': 'ping'});
    Timer(_timing.probe, () {
      // 同上：线程忙时多等一轮
      if (closed || heard) return;
      Timer(_timing.probe, () {
        if (!heard) close();
      });
    });
  }

  /// 说完最后一句再断。马上断开的话，系统可能连同没发完的一起丢掉
  Future<void> farewell(Message last) async {
    if (!await send(last)) return;
    await _closed.future.timeout(_timing.probe, onTimeout: close);
  }

  void close() {
    if (closed) return;
    _closed.complete();
    _pinger?.cancel();
    unawaited(_channel.close());
    onClosed();
  }
}
