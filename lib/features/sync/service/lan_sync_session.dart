part of 'lan_sync_service.dart';

/// 和一台配对过的设备之间的一条连接。
///
/// 同步是“拉”的：一方发出自己的版本清单（`sum`），另一方比较后只要缺的（`get`），
/// 合并完再把自己多出来的版本发回去，最后回一句 `done`。清单只发对方还不知道的部分。
/// 任何一步出错都断开，重连后从完整的清单重新开始。
class _PeerSession {
  _PeerSession(this.host, this.peer, this.link);

  final LanSyncService host;
  final _Peer peer;
  final MessageLink link;

  bool heardState = false;
  bool remoteUnlocked = false;
  bool _remoteVault = false;
  bool remoteClip = false;
  Message? _sentState;
  bool _stopped = false;

  /// 连接已经在读了（配对完成后接着用同一条）就不再启动
  void start({bool adopted = false}) {
    if (!adopted) {
      link.start(onMessage: handle, onClosed: onClosed);
    }
    sendState();
  }

  /// 不再处理对方的消息，只等告别的话发完
  void stop() {
    _stopped = true;
    _endSync();
  }

  void onClosed() {
    stop();
    for (final c in _clipAcks.values) {
      c.complete(false);
    }
    _clipAcks.clear();
    host._onSessionClosed(this);
  }

  void sendState() {
    if (_stopped) return;
    final m = <String, Object?>{
      't': 'state',
      'name': host._selfName,
      'unlocked': host._unlocked,
      'vault': host._vaultActive(peer),
      'clip': host._clipReady(peer),
    };
    if (!mapEquals(m, _sentState)) {
      _sentState = m;
      link.send(m);
    }
    _checkSync();
  }

  void handle(Message m) {
    if (_stopped) return;
    switch (m['t']) {
      case 'state':
        heardState = true;
        remoteUnlocked = m['unlocked'] == true;
        _remoteVault = m['vault'] == true;
        if (remoteUnlocked) peer.sharesVault = _remoteVault;
        remoteClip = m['clip'] == true;
        if (m['name'] case final String name) {
          peer.record.name = cleanName(name);
        }
        _checkSync();
        host._emit();
      case 'sum':
        if (_active) _enqueue(() => _onSummary(m));
      case 'get':
        if (_active) unawaited(_serve(m));
      case 'data':
        _onData(m);
      case 'icons':
        if (_active) unawaited(_serveIcons(m));
      case 'icon':
        _onIcon(m);
      case 'done':
        if (_active) _enqueue(() async => _onDone(m));
      case 'clip':
        host._onRemoteClip(this, m);
      case 'clipAck':
        _clipAcks.remove(m['id'])?.complete(true);
      case 'bye':
        host._onBye(this);
      default:
        // 新版本可能多出别的消息，不认识的跳过
        break;
    }
  }

  // ── 密码库 ────────────────────────────────────────────────────

  /// 两边都愿意时才同步。每次重新开始都换一个编号，之前没做完的一概作废
  bool _active = false;
  int _epoch = 0;

  void _checkSync() {
    final want = !_stopped && host._vaultActive(peer) && _remoteVault;
    if (want == _active) return;
    if (!want) {
      _endSync();
      return;
    }
    _active = true;
    _epoch++;
    push(force: true, full: true);
  }

  void _endSync() {
    _active = false;
    _epoch++;
    _known.clear();
    _awaiting.clear();
    _queued = 0;
    _received = _sent = 0;
    _pulled = _acked = false;
    for (final r in _requests.values) {
      r.fail();
    }
    _requests.clear();
    _wakeIdle();
  }

  /// 对方已经知道的版本
  final _known = <SyncKey, SyncRecordState>{};
  final _awaiting = <int>{};
  int _nextId = 0;
  int _queued = 0;
  int _pushing = 0;
  Future<void> _work = Future.value();

  bool get syncing =>
      _active && (_awaiting.isNotEmpty || _queued > 0 || _pushing > 0);

  void _enqueue(Future<void> Function() body) {
    if (_queued >= 64) {
      link.close();
      return;
    }
    final epoch = _epoch;
    _queued++;
    _work = _work.then((_) async {
      if (epoch != _epoch) return;
      await _guard(body);
      if (epoch != _epoch) return;
      _queued--;
      _settle();
    });
  }

  /// 锁定、暂停时停在原地，恢复后会重新开始；其他错误说明对方发的东西有问题，或者
  /// 本机写不进去，断开重来
  Future<void> _guard(Future<void> Function() body) async {
    try {
      await body();
    } on _VaultClosed {
      return;
      // ignore: avoid_catches_without_on_clauses
    } catch (e) {
      // 锁定途中数据库已关，报的错五花八门
      if (_active && host._vaultActive(peer)) {
        host._log('sync', e);
        link.close();
      }
    }
  }

  void _note(SyncRecordState r) {
    final key = (r.kind, r.id);
    final old = _known[key];
    _known[key] = old == null
        ? r
        : SyncRecordState(
            kind: r.kind,
            id: r.id,
            contentVersion: old.contentVersion.merge(r.contentVersion),
            metaVersion: old.metaVersion.merge(r.metaVersion),
          );
  }

  Future<List<SyncRecordState>> _unsent() async {
    final all = await host._vault((v) => v.store.summary(), sync: true);
    return [
      for (final s in all)
        if (_known[(s.kind, s.id)] case final known
            when known == null || !s.isSeenBy(known))
          s,
    ];
  }

  /// 把对方还不知道的版本告诉它。[force]：没有也发，为了等对方回 `done`
  Future<void> push({bool force = false, bool full = false}) async {
    if (!_active) return;
    final epoch = _epoch;
    _pushing++;
    await _guard(() async {
      final delta = await _unsent();
      if (epoch != _epoch || (delta.isEmpty && !force)) return;
      delta.forEach(_note);
      final n = _nextId++;
      _awaiting.add(n);
      unawaited(
        link.send({
          't': 'sum',
          'n': n,
          'full': full,
          'r': [for (final s in delta) s.toJson()],
        }),
      );
    });
    _pushing--;
    if (epoch == _epoch) _settle();
  }

  Future<void> _onSummary(Message m) async {
    final epoch = _epoch;
    final n = m['n'];
    if (n is! int) throw const WireException('bad summary');
    final remote = parseVersions(m['r']);
    remote.forEach(_note);
    host._emit();

    final missing = await host._vault(
      (v) async {
        var store = v.store;
        if (await store.behindOwnHistory(remote)) {
          host._replicaSuffix = LanSyncService._newSuffix();
          store = SyncStore(
            db: v.db,
            fieldKey: v.fieldKey,
            deviceId: host._replicaId,
          );
        }
        return store.missingFrom(remote);
      },
      sync: true,
    );
    if (epoch != _epoch) return;

    var got = 0;
    final icons = <String>{};
    if (missing.isNotEmpty) {
      final request = _Request();
      final id = _nextId++;
      _requests[id] = request;
      unawaited(
        link.send({
          't': 'get',
          'id': id,
          'keys': [
            for (final (kind, key) in missing) [kind, key],
          ],
        }),
      );
      final records = await request.wait(host._timing.transfer);
      if (epoch != _epoch) return;
      final result = await host._vault(
        (v) => v.store.apply(records),
        sync: true,
      );
      got = result.changed;
      _received += got;
      icons.addAll(result.missingIcons);
      await host._afterApply(result);
    }
    // 上次断在图标传到一半的，趁这时补上
    if (m['full'] == true) icons.addAll(await _customIcons());
    if (epoch != _epoch) return;
    await _fetchIcons(icons);
    if (epoch != _epoch) return;
    _pulled = true;
    // 合并的结果、本机还没来得及推的改动，一并告诉对方
    await push();
    if (epoch != _epoch) return;
    unawaited(link.send({'t': 'done', 'n': n, 'got': got}));
  }

  void _onDone(Message m) {
    if (!_awaiting.remove(m['n'])) return;
    if (m['got'] case final int got when got > 0) _sent += got;
    _acked = true;
  }

  // ── 要数据、给数据 ────────────────────────────────────────────

  final _requests = <int, _Request>{};
  int _serving = 0;

  static const _chunkChars = 1024 * 1024;

  Future<void> _serve(Message m) async {
    if (_serving >= 4) {
      link.close();
      return;
    }
    _serving++;
    await _guard(() async {
      final id = m['id'];
      if (id is! int) throw const WireException('bad request');
      final keys = parseKeys(m['keys']);
      final epoch = _epoch;
      final records =
          await host._vault((v) => v.store.export(keys), sync: true);
      if (epoch != _epoch) return;
      sendRecords(link, id, records);
    });
    _serving--;
  }

  /// 分成 1 MB 左右一条发，传大量数据时心跳也插得进去
  static void sendRecords(
    MessageLink link,
    int id,
    List<SyncRecordState> records,
  ) {
    var chunk = <Object?>[];
    var size = 0;
    void flush({required bool more}) {
      link.send({'t': 'data', 'id': id, 'more': more, 'r': chunk});
      chunk = [];
      size = 0;
    }

    for (final r in records) {
      if (!isSendable(r)) {
        debugPrint('Sync skipped a malformed record');
        continue;
      }
      final plain = r.content?['plain'];
      size += 500 + (plain is String ? plain.length : 0);
      if (size > _chunkChars && chunk.isNotEmpty) flush(more: true);
      chunk.add(r.toJson());
    }
    flush(more: false);
  }

  void _onData(Message m) {
    final request = _requests[m['id']];
    // 已经作废的请求，对方的回复可能还在路上
    if (request == null) return;
    if (request.add(m)) _requests.remove(m['id']);
  }

  // ── 自定义图标 ────────────────────────────────────────────────

  static const _maxIconsPerRequest = 1000;

  Future<Set<String>> _customIcons() => host._vault(
        (v) async => {
          for (final i in await v.db.select(v.db.vaultItems).get())
            if (i.iconType == VaultIconType.custom.dbValue &&
                i.iconValue != null)
              i.iconValue!,
          ...await v.conflicts.referencedIcons(skipUnreadable: true),
        },
      );

  Future<void> _fetchIcons(Set<String> names) async {
    final wanted = <String>{};
    for (final name in names) {
      if (isIconName(name) && !await host._icons.exists(name)) wanted.add(name);
    }
    if (wanted.isEmpty) return;
    final id = _nextId++;
    final request = _Request();
    _requests[id] = request;
    _iconRequests[id] = wanted.take(_maxIconsPerRequest).toSet();
    unawaited(
      link.send({'t': 'icons', 'id': id, 'names': [..._iconRequests[id]!]}),
    );
    try {
      await request.wait(host._timing.transfer);
      await _iconWrites;
    } finally {
      _iconRequests.remove(id);
    }
    host._onVaultChanged?.call();
  }

  final _iconRequests = <int, Set<String>>{};
  Future<void> _iconWrites = Future.value();

  void _onIcon(Message m) {
    final id = m['id'];
    final request = _requests[id];
    if (request == null) return;
    request.touch();
    final name = m['name'];
    final data = m['data'];
    // 只收要过的，每个只收一次；文件已经有的不会去要，所以换不掉别的条目的图标
    if (name is String &&
        data is String &&
        data.length <= maxIconBytes * 2 &&
        (_iconRequests[id]?.remove(name) ?? false)) {
      final Uint8List bytes;
      try {
        bytes = base64Decode(data);
      } on FormatException {
        throw const WireException('bad icon');
      }
      if (isSmallPng(bytes)) {
        // 图标写不进去只是显示默认图标，不影响同步
        _iconWrites = _iconWrites.then(
          (_) => host._run('save icon', () async {
            if (!await host._icons.exists(name)) {
              await host._icons.save(name, bytes);
            }
          }),
        );
      }
    }
    if (m['more'] != true) {
      _requests.remove(id);
      request.finish();
    }
  }

  Future<void> _serveIcons(Message m) async {
    if (_serving >= 4) {
      link.close();
      return;
    }
    _serving++;
    await _guard(() async {
      final id = m['id'];
      final names = m['names'];
      if (id is! int || names is! List || names.length > _maxIconsPerRequest) {
        throw const WireException('bad request');
      }
      for (final name in names) {
        if (name is! String || !isIconName(name)) {
          throw const WireException('bad icon name');
        }
        final bytes = await host._icons.read(name);
        if (!_active) return;
        if (bytes == null || bytes.length > maxIconBytes) continue;
        await link.send({
          't': 'icon',
          'id': id,
          'name': name,
          'data': base64Encode(bytes),
          'more': true,
        });
      }
      unawaited(link.send({'t': 'icon', 'id': id, 'more': false}));
    });
    _serving--;
  }

  // ── 一轮做完 ──────────────────────────────────────────────────

  int _received = 0;
  int _sent = 0;
  bool _pulled = false;
  bool _acked = false;
  final _idle = <Completer<void>>[];

  void _settle() {
    if (!_active) return;
    if (!syncing) {
      if (_acked || _pulled) {
        peer.record.lastSyncAt = host._now().millisecondsSinceEpoch;
        if (_received > 0 || _sent > 0) {
          peer.record
            ..lastReceived = _received
            ..lastSent = _sent;
        }
        _received = _sent = 0;
        host._saveSoon();
      }
      if (_pulled && _acked && !(peer.settled?.isCompleted ?? true)) {
        peer.settled!.complete();
      }
      _wakeIdle();
    }
    host._emit();
  }

  void _wakeIdle() {
    final waiting = [..._idle];
    _idle.clear();
    for (final c in waiting) {
      c.complete();
    }
  }

  /// 同步到两边都没有新东西为止
  Future<bool> syncRound() async {
    // 刚连上时还不知道对方锁没锁
    final deadline = Stopwatch()..start();
    while (!heardState && !link.closed && deadline.elapsed < host._timing.reply) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    for (var i = 0; i < 5; i++) {
      if (!_active) return false;
      final epoch = _epoch;
      await push(force: true);
      if (syncing) {
        final idle = Completer<void>();
        _idle.add(idle);
        await idle.future
            .timeout(host._timing.transfer, onTimeout: () => link.close());
      }
      if (epoch != _epoch) return false;
      try {
        if ((await _unsent()).isEmpty) return true;
      } on _VaultClosed {
        return false;
      }
    }
    return true;
  }

  // ── 剪贴板 ────────────────────────────────────────────────────

  final _clipAcks = <int, Completer<bool>>{};
  final _clipTimes = <Duration>[];

  Future<bool> sendClip(String text, {required bool sensitive}) {
    final id = _nextId++;
    final ack = Completer<bool>();
    _clipAcks[id] = ack;
    link.send({'t': 'clip', 'id': id, 'text': text, 'secret': sensitive});
    return ack.future.timeout(
      host._timing.reply,
      onTimeout: () {
        _clipAcks.remove(id);
        return false;
      },
    );
  }

  /// 对方出错时可能不停地发，超过的丢掉
  bool admitClip() {
    final now = host._uptime.elapsed;
    _clipTimes
      ..removeWhere((t) => now - t > const Duration(seconds: 10))
      ..add(now);
    return _clipTimes.length <= 30;
  }
}

/// 要过的一批数据，分几条消息到。
class _Request {
  final _done = Completer<void>();
  final _records = <SyncRecordState>[];
  final _sinceLast = Stopwatch()..start();
  int _chunks = 0;

  /// 收下一块，返回是不是最后一块
  bool add(Message m) {
    touch();
    _records.addAll(parseRecords(m['r']));
    if (++_chunks > 2000 || _records.length > 200000) {
      throw const WireException('too much data');
    }
    if (m['more'] == true) return false;
    finish();
    return true;
  }

  void touch() => _sinceLast.reset();

  void finish() {
    if (!_done.isCompleted) _done.complete();
  }

  void fail() {
    if (!_done.isCompleted) _done.completeError(const _VaultClosed());
  }

  /// 一直有数据进来就一直等，停下来超过 [quiet] 才算失败
  Future<List<SyncRecordState>> wait(Duration quiet) async {
    // 可能在等之前就失败了
    _done.future.ignore();
    final timer = Timer.periodic(quiet ~/ 4, (_) {
      if (_sinceLast.elapsed > quiet && !_done.isCompleted) {
        _done.completeError(const ChannelException('transfer timeout'));
      }
    });
    try {
      await _done.future;
      return _records;
    } finally {
      timer.cancel();
    }
  }
}
