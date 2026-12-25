import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'noise.dart';

/// 连接断开、超时或对方不按协议来。
class ChannelException implements Exception {
  const ChannelException(this.message);
  final String message;

  @override
  String toString() => 'ChannelException: $message';
}

/// 连接开头的 6 个字节：`KSTW`、协议版本、握手方式。明文，但会混进握手，
/// 中途被改的话握手失败。
const _magic = [0x4b, 0x53, 0x54, 0x57];
const syncProtocolVersion = 1;
const _preambleLength = 6;

const _handshakeTimeout = Duration(seconds: 10);

/// 握手消息都很短，陌生设备不能靠报一个大长度占内存
const _maxHandshakeFrame = 1024;

/// 一条应用消息的上限。自定义图标单独发，正常的一批改动远小于它
const maxMessageLength = 32 * 1024 * 1024;

/// 按需从 socket 里取固定长度的数据。
class _ByteReader {
  _ByteReader(Stream<Uint8List> source) {
    _sub = source.listen(
      (data) {
        _chunks.add(data);
        _available += data.length;
        // 对方发得比处理得快时先停收，不然全堆在内存里
        if (_available > _highWater && !_sub.isPaused) _sub.pause();
        _wake();
      },
      onError: (Object _) => _close(),
      onDone: _close,
      cancelOnError: true,
    );
  }

  static const _highWater = 1024 * 1024;

  late final StreamSubscription<Uint8List> _sub;
  final _chunks = <Uint8List>[];
  int _available = 0;
  int _offset = 0;
  bool _closed = false;
  Completer<void>? _waiting;

  void _close() {
    _closed = true;
    _wake();
  }

  void _wake() {
    final waiting = _waiting;
    _waiting = null;
    waiting?.complete();
  }

  Future<Uint8List> read(int length) async {
    while (_available < length) {
      if (_closed) throw const ChannelException('connection closed');
      if (_sub.isPaused) _sub.resume();
      await (_waiting ??= Completer<void>()).future;
    }
    final out = Uint8List(length);
    var filled = 0;
    while (filled < length) {
      final head = _chunks.first;
      final n = (head.length - _offset).clamp(0, length - filled);
      out.setRange(filled, filled + n, head, _offset);
      filled += n;
      _offset += n;
      if (_offset == head.length) {
        _chunks.removeAt(0);
        _offset = 0;
      }
    }
    _available -= length;
    if (_sub.isPaused && _available < _highWater) _sub.resume();
    return out;
  }

  Future<void> cancel() async {
    await _sub.cancel();
    _close();
  }
}

/// 一条加密连接。[connect] 主动连，[accept] 接受连接；握手成功才会拿到对象。
class SecureChannel {
  SecureChannel._(this._socket, this._reader, this._session, this.pattern);

  final Socket _socket;
  final _ByteReader _reader;
  final NoiseSession _session;
  final NoisePattern pattern;

  /// 收到的一条消息最长多少。还没确认对方身份时要调小
  int receiveLimit = maxMessageLength;

  Future<void> _sending = Future.value();
  bool _closed = false;

  Uint8List get remoteStatic => _session.remoteStatic;
  Uint8List get handshakeHash => _session.handshakeHash;
  InternetAddress get remoteAddress => _socket.remoteAddress;

  static Future<SecureChannel> connect(
    Socket socket, {
    required NoisePattern pattern,
    required NoiseKeyPair staticKey,
    Uint8List? remoteStatic,
    Uint8List? psk,
  }) {
    final preamble = [..._magic, syncProtocolVersion, pattern.index];
    return _guard(socket, (reader) async {
      socket.add(preamble);
      final handshake = await NoiseHandshake.start(
        pattern: pattern,
        initiator: true,
        staticKey: staticKey,
        remoteStatic: remoteStatic,
        psk: psk,
        prologue: preamble,
      );
      return _run(socket, reader, handshake);
    });
  }

  /// [pskFor] 只在扫码配对时调用，返回 null 表示现在没有在配对。
  /// [allow] 在握手中途按对方公钥决定要不要继续，重连时用来挡掉没配对过的设备。
  static Future<SecureChannel> accept(
    Socket socket, {
    required NoiseKeyPair staticKey,
    required bool Function(NoisePattern pattern) allowPattern,
    Uint8List? Function()? pskFor,
    Future<bool> Function(Uint8List remoteStatic)? allow,
  }) {
    return _guard(socket, (reader) async {
      final preamble = await reader.read(_preambleLength);
      for (var i = 0; i < _magic.length; i++) {
        if (preamble[i] != _magic[i]) throw const ChannelException('bad magic');
      }
      if (preamble[4] != syncProtocolVersion) {
        throw const ChannelException('unsupported version');
      }
      if (preamble[5] >= NoisePattern.values.length) {
        throw const ChannelException('unknown pattern');
      }
      final pattern = NoisePattern.values[preamble[5]];
      if (!allowPattern(pattern)) throw const ChannelException('not allowed');
      final psk = pattern.needsPsk ? pskFor?.call() : null;
      if (pattern.needsPsk && psk == null) {
        throw const ChannelException('not pairing');
      }
      final handshake = await NoiseHandshake.start(
        pattern: pattern,
        initiator: false,
        staticKey: staticKey,
        psk: psk,
        prologue: preamble,
      );
      return _run(socket, reader, handshake,
          allow: pattern == NoisePattern.ik ? allow : null);
    });
  }

  static Future<SecureChannel> _guard(
    Socket socket,
    Future<SecureChannel> Function(_ByteReader reader) body,
  ) async {
    socket.setOption(SocketOption.tcpNoDelay, true);
    // 写失败时错误从 done 里出来，没人接的话会变成未捕获异常
    unawaited(socket.done.then((_) {}, onError: (_) {}));
    final reader = _ByteReader(socket);
    try {
      return await body(reader).timeout(
        _handshakeTimeout,
        onTimeout: () => throw const ChannelException('handshake timeout'),
      );
    } catch (_) {
      await reader.cancel();
      socket.destroy();
      rethrow;
    }
  }

  static Future<SecureChannel> _run(
    Socket socket,
    _ByteReader reader,
    NoiseHandshake handshake, {
    Future<bool> Function(Uint8List remoteStatic)? allow,
  }) async {
    var checked = allow == null;
    while (!handshake.finished) {
      if (handshake.myTurn) {
        _writeFrame(socket, await handshake.write());
      } else {
        await handshake.read(await _readFrame(reader, _maxHandshakeFrame));
        final remote = handshake.remoteStatic;
        if (!checked && remote != null) {
          if (!await allow!(remote)) throw const ChannelException('unknown peer');
          checked = true;
        }
      }
    }
    final channel = SecureChannel._(
        socket, reader, await handshake.finish(), handshake.pattern);
    // 重连方式的第一条消息可以录下来重放，响应方回完就以为连上了。要等对方用这次的
    // 会话密钥发来确认，才能证明对方真的在场
    if (handshake.pattern == NoisePattern.ik) {
      if (handshake.initiator) {
        await channel.send(const []);
      } else {
        await channel.receive();
      }
    }
    return channel;
  }

  static void _writeFrame(Socket socket, Uint8List frame) {
    socket.add(
      (BytesBuilder(copy: false)
            ..addByte(frame.length >> 8)
            ..addByte(frame.length & 0xff)
            ..add(frame))
          .takeBytes(),
    );
  }

  static Future<Uint8List> _readFrame(_ByteReader reader, int max) async {
    final header = await reader.read(2);
    final length = header[0] << 8 | header[1];
    if (length == 0 || length > max) throw const ChannelException('bad frame');
    return reader.read(length);
  }

  /// 发一条消息。太长的拆成几帧，每帧第一个字节是 1 表示后面没有了。
  Future<void> send(List<int> message) {
    if (message.length > maxMessageLength) {
      throw ArgumentError('message too long');
    }
    // 排队：两条消息的帧不能交错
    return _sending = _sending.then((_) => _send(message), onError: (Object e) {
      throw e;
    });
  }

  Future<void> _send(List<int> message) async {
    if (_closed) throw const ChannelException('connection closed');
    const chunk = noiseMaxPlaintext - 1;
    var offset = 0;
    do {
      final end =
          offset + chunk < message.length ? offset + chunk : message.length;
      final plain = Uint8List(1 + end - offset)
        ..[0] = end == message.length ? 1 : 0
        ..setRange(1, 1 + end - offset, message, offset);
      _writeFrame(_socket, await _session.send.encrypt(plain));
      offset = end;
    } while (offset < message.length);
    try {
      await _socket.flush();
    } on SocketException {
      throw const ChannelException('connection closed');
    }
  }

  /// 收下一条消息。同一时间只能有一个调用。
  Future<Uint8List> receive({Duration? timeout}) {
    final result = _receive();
    if (timeout == null) return result;
    return result.timeout(
      timeout,
      onTimeout: () async {
        // 可能停在一帧中间，接不回去了
        await close();
        throw const ChannelException('receive timeout');
      },
    );
  }

  Future<Uint8List> _receive() async {
    final out = BytesBuilder(copy: false);
    while (true) {
      final Uint8List plain;
      try {
        plain =
            await _session.receive.decrypt(await _readFrame(_reader, 65535));
      } on NoiseException {
        await close();
        rethrow;
      }
      if (plain.isEmpty) throw const ChannelException('empty frame');
      out.add(Uint8List.sublistView(plain, 1));
      if (out.length > receiveLimit) {
        await close();
        throw const ChannelException('message too long');
      }
      if (plain[0] == 1) return out.takeBytes();
    }
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await _reader.cancel();
    _socket.destroy();
  }
}
