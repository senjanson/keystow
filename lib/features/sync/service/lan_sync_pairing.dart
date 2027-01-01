part of 'lan_sync_service.dart';

/// 正在显示的二维码。用过一次就作废
class _ShownCode {
  _ShownCode(this.psk, this.timer);
  final Uint8List psk;
  final Timer timer;
}

/// 一次配对。[initiator] 是主动连的一方（扫码的手机、点了附近设备的电脑），由它算
/// 预览、去重；另一方只在两边都确认之后才交出数据。
class _Pairing {
  _Pairing({required this.scanned, required this.initiator, this.name});

  /// 扫码配对；否则是核对数字
  final bool scanned;
  final bool initiator;
  String? name;

  SecureChannel? channel;
  MessageLink? link;
  Hello? hello;
  String? remoteId;

  Uint8List? ownNonce;
  Uint8List? commitment;
  bool digitsShown = false;

  /// 扫码配对时两边显示的同一个数字
  String? code;

  bool selfConfirmed = false;
  bool peerConfirmed = false;
  bool get confirmed => selfConfirmed && peerConfirmed;

  /// 发起方：对方的全部数据
  _Request? request;
  List<SyncRecordState>? remoteData;

  /// 用户看到的那份计划
  MergePlan? plan;

  /// 开始写数据了，不能再取消
  bool merging = false;
  Completer<void>? accepted;
  bool ended = false;
  Timer? timer;

  /// 消息要按顺序处理完一条再处理下一条
  Future<void> work = Future.value();
}

extension _PairingFlow on LanSyncService {
  /// 连上来的陌生设备还没走到显示数字那一步，不能让它占着位置，挡住真正来扫码的
  bool get _onlyStranger =>
      _attempt != null &&
      !_attempt!.initiator &&
      !_attempt!.scanned &&
      !_attempt!.digitsShown;

  bool get _canScan =>
      _page && _code != null && (_attempt == null || _onlyStranger);
  bool get _canCompare => _page && _attempt == null && _strangers < 5;

  // ── 开始 ──────────────────────────────────────────────────────

  Future<void> _startPairing() async {
    if (_attempt?.merging ?? false) return;
    // 换二维码时不经过空闲：配对页看到空闲会以为结束了，自己关掉
    _reset(idle: false);
    final run = ++_pairingRun;
    _page = true;
    _strangers = 0;
    try {
      await _prepareIdentity();
      await _applyNetwork();
      if (run != _pairingRun) return;
      final server = _server;
      final addresses = await _localAddresses();
      final secret = PairingCode.newSecret();
      final psk = await PairingCode.psk(secret);
      if (run != _pairingRun) return;
      if (server == null) throw const _VaultClosed();
      if (addresses.isEmpty) {
        _finishPairing(const PairingFailed(PairingError.unreachable));
        return;
      }
      _code = _ShownCode(
          psk,
          Timer(_timing.code, () {
            // 正在核对数字时二维码已经清掉了，不会走到这里
            _finishPairing(const PairingFailed(PairingError.expired));
          }));
      _pairing.value = PairingShowCode(
        payload: PairingCode(
          publicKey: _profile!.keys!.publicKey,
          secret: secret,
          port: server.port,
          addresses: addresses,
          name: _selfName,
        ).encode(),
        expiresAt: _now().add(_timing.code),
      );
      _emit();
      // ignore: avoid_catches_without_on_clauses
    } catch (e) {
      _log('start pairing', e);
      if (run != _pairingRun) return;
      _finishPairing(PairingFailed(_prepareError(e)));
    }
  }

  static PairingError _prepareError(Object e) => switch (e) {
        SecretStoreLocked() || SecretStoreUnavailable() => PairingError.keyring,
        _SyncPaused() => PairingError.paused,
        _ => PairingError.failed,
      };

  /// 密码库要开着，而且没有停在“恢复备份后等用户选”
  Future<void> _prepareIdentity() async {
    await _sessionWork;
    if (!_vaultReady) throw const _VaultClosed();
    await _profiles.unlock(setup: true);
    // 恢复过备份、又刚移除最后一台设备的，先忘掉版本再配对
    if (_profile != null) await _refreshVaultState();
    if (_profile?.keys == null) {
      // 上次可能没读系统安全存储，或者没读到，再试一次
      _setProfile(null);
      _onSessionChanged();
      await _sessionWork;
    }
    final profile = _profile;
    if (!_vaultReady || profile == null) throw const _VaultClosed();
    if (_paused && _peers.isNotEmpty) throw const _SyncPaused();
    if (profile.keys != null) return;
    await profile.createIdentity();
    try {
      await _profiles.save(profile);
    } catch (_) {
      profile.keys = null;
      rethrow;
    }
  }

  Future<void> _pairWithCode(String payload) async {
    if (_attempt?.merging ?? false) return;
    _reset();
    final PairingCode? code;
    try {
      code = PairingCode.parse(payload);
    } on NewerPairingCode {
      _pairing.value = const PairingFailed(PairingError.selfTooOld);
      return;
    }
    final own = _profile?.keys?.publicKey;
    if (code == null || (own != null && listEquals(code.publicKey, own))) {
      _pairing.value = const PairingFailed(PairingError.badCode);
      return;
    }
    final a = _begin(scanned: true, name: code.name);
    await _attemptStep(a, () async {
      final psk = await PairingCode.psk(code!.secret);
      await _reach(
        a,
        [for (final ip in code.addresses) ip.address],
        code.port,
        NoisePattern.xkPsk3,
        remoteStatic: code.publicKey,
        psk: psk,
      );
    });
  }

  Future<void> _pairWithNearby(String nearbyId) async {
    if (_attempt?.merging ?? false) return;
    final service = _services[nearbyId]?.lan;
    final page = _page;
    _reset();
    _page = page;
    final a = _begin(
      scanned: false,
      name: cleanName(service?.txt['name'] ?? ''),
    );
    if (service == null) {
      _fail(a, PairingError.unreachable);
      return;
    }
    await _attemptStep(
      a,
      () => _reach(a, service.addresses, service.port, NoisePattern.xx),
    );
  }

  _Pairing _begin({required bool scanned, required String name}) {
    _pairingRun++;
    final a =
        _attempt = _Pairing(scanned: scanned, initiator: true, name: name);
    _pairing.value = PairingConnecting(peerName: name);
    return a;
  }

  /// 出了意料之外的错就结束这次配对
  Future<void> _attemptStep(_Pairing a, Future<void> Function() body) async {
    try {
      await body();
      // ignore: avoid_catches_without_on_clauses
    } catch (e) {
      if (a.ended) return;
      _log('pairing', e);
      _fail(a, _prepareError(e));
    }
  }

  // ── 发起方：连接 ──────────────────────────────────────────────

  Future<void> _reach(
    _Pairing a,
    List<String> hosts,
    int port,
    NoisePattern pattern, {
    Uint8List? remoteStatic,
    Uint8List? psk,
  }) async {
    await _prepareIdentity();
    // 先开始查找：系统的“本地网络”权限弹窗由它触发，拒绝了也由它报告
    await _applyNetwork();
    final spent = Stopwatch()..start();
    while (!a.ended) {
      var refused = false;
      for (final host in hosts) {
        final Socket socket;
        try {
          socket = await Socket.connect(host, port, timeout: _timing.connect);
        } on Exception {
          if (a.ended) return;
          continue;
        }
        if (a.ended) {
          socket.destroy();
          return;
        }
        final SecureChannel channel;
        try {
          channel = await SecureChannel.connect(
            socket,
            pattern: pattern,
            staticKey: _profile!.keys!,
            remoteStatic: remoteStatic,
            psk: psk,
          );
        } on Exception {
          refused = true;
          continue;
        }
        await _greet(a, channel);
        return;
      }
      if (refused) {
        // 找到了那台电脑，但它不认：二维码过期、用过了，或者没停在添加页面
        _fail(a, a.scanned ? PairingError.expired : PairingError.rejected);
        return;
      }
      if (_problem == SyncProblem.noPermission) {
        _fail(a, PairingError.noPermission);
        return;
      }
      if (spent.elapsed > _timing.pairDial) {
        _fail(a, PairingError.unreachable);
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
  }

  // ── 接受方：有人连上来 ────────────────────────────────────────

  Future<void> _acceptPairing(SecureChannel channel) async {
    final scanned = channel.pattern == NoisePattern.xkPsk3;
    // 握手要一会儿，这期间可能已经和别的设备开始了，或者码过期了
    if (scanned ? !_canScan : !_canCompare) {
      await channel.close();
      return;
    }
    if (_attempt case final stranger?) _discard(stranger);
    final a = _attempt = _Pairing(scanned: scanned, initiator: false);
    if (scanned) {
      _clearCode();
      _pairing.value = const PairingConnecting();
    } else {
      // 还没显示数字之前，陌生设备连上来又断开不影响正在显示的二维码
      _strangers++;
    }
    await _attemptStep(a, () => _greet(a, channel));
  }

  // ── 两边都一样的部分 ──────────────────────────────────────────

  Future<void> _greet(_Pairing a, SecureChannel channel) async {
    // 对方是谁还不知道，不让它发大消息占内存
    channel.receiveLimit = 64 * 1024;
    a
      ..channel = channel
      ..remoteId = await deviceIdOf(channel.remoteStatic);
    final Hello hello;
    try {
      hello = await _exchangeHello(channel);
      // ignore: avoid_catches_without_on_clauses
    } catch (_) {
      // 二维码里的密钥是对方最后才验的，换过码、用过的到这里才被拒绝
      _fail(
        a,
        a.scanned && a.initiator ? PairingError.expired : PairingError.rejected,
      );
      return;
    }
    if (a.ended || _attempt != a) {
      await channel.close();
      return;
    }
    a
      ..hello = hello
      ..name = hello.name;
    final problem = _versionProblem(hello);
    if (problem != null) {
      // 对方也要读到这边的版本才说得出原因，晚一点再断
      a.channel = null;
      unawaited(_linger(channel));
      _fail(
        a,
        problem == PeerLink.peerTooOld
            ? PairingError.peerTooOld
            : PairingError.selfTooOld,
      );
      return;
    }
    if (a.remoteId == _profile?.deviceId ||
        (_peers.length >= _maxPeers && !_peers.containsKey(a.remoteId))) {
      _fail(a, PairingError.failed);
      return;
    }
    // 数字要先互相算出来，正常只要一瞬间
    _limit(a, a.scanned ? _timing.confirm : _timing.reply);
    final link = a.link = MessageLink(
      channel,
      initiator: a.initiator,
      timing: _timing,
    );
    if (!a.scanned) a.ownNonce = randomBytes(checkNonceLength);
    final commitment = a.scanned ? null : await commitNonce(a.ownNonce!);
    if (a.scanned) {
      // 二维码里有对方的密钥，已经认准了。这个数字给人看：两部手机同名时，知道扫的
      // 是哪一部
      final none = Uint8List(checkNonceLength);
      a.code = await checkDigits(
        initiatorNonce: none,
        responderNonce: none,
        handshakeHash: link.handshakeHash,
      );
    }
    if (a.ended) return;
    if (a.code case final code?) {
      // 显示二维码的一方也要确认：路过的人对着没锁的电脑扫一下，不能就拿走密码库
      _pairing.value = PairingConfirmScan(
        peerName: hello.name,
        platform: DevicePlatform.parse(hello.platform),
        code: code,
      );
    }
    link.start(
      onMessage: (m) => _onPairingMessage(a, m),
      onClosed: () => _fail(a, PairingError.rejected),
    );
    if (a.initiator && commitment != null) {
      unawaited(link.send({'t': 'commit', 'h': base64Encode(commitment)}));
    }
  }

  void _limit(_Pairing a, Duration limit) {
    a.timer?.cancel();
    a.timer = Timer(limit, () => _fail(a, PairingError.rejected));
  }

  void _onPairingMessage(_Pairing a, Message m) {
    if (a.ended) return;
    switch (m['t']) {
      case 'cancel':
        _fail(a, PairingError.rejected);
      case 'data':
        // 只有发起方要过数据才会有
        final request = a.request;
        if (request == null) throw const WireException('unexpected data');
        request.add(m);
      case 'accepted':
        // 只有用户点了合并、问过对方之后才有效，否则谁都能把自己变成配对过的设备
        final accepted = a.accepted;
        if (accepted == null || accepted.isCompleted) {
          throw const WireException('unexpected accept');
        }
        // 下一条消息就是同步用的了，要在这里马上接过去
        _adopt(a, _newRecord(a), hold: true).start(adopted: true);
        accepted.complete();
      default:
        a.work = a.work.then((_) async {
          if (!a.ended) {
            await _attemptStep(a, () => _onPairingStep(a, m));
          }
        });
    }
  }

  Future<void> _onPairingStep(_Pairing a, Message m) async {
    final link = a.link!;
    Uint8List bytes(String key) {
      final raw = m[key];
      if (raw is! String) throw const WireException('bad pairing message');
      final out = base64Decode(raw);
      if (out.length != 32) throw const WireException('bad pairing message');
      return out;
    }

    switch (m['t']) {
      case 'commit' when !a.scanned && !a.initiator && a.commitment == null:
        a.commitment = bytes('h');
        await link.send({'t': 'nonce', 'n': base64Encode(a.ownNonce!)});
      case 'nonce' when !a.scanned && a.initiator && !a.digitsShown:
        final theirs = bytes('n');
        a.digitsShown = true;
        await link.send({'t': 'reveal', 'n': base64Encode(a.ownNonce!)});
        await _showDigits(a, a.ownNonce!, theirs);
      case 'reveal'
          when !a.scanned &&
              !a.initiator &&
              a.commitment != null &&
              !a.digitsShown:
        final theirs = bytes('n');
        a.digitsShown = true;
        if (!constantTimeEquals(await commitNonce(theirs), a.commitment!)) {
          throw const WireException('commitment mismatch');
        }
        await _showDigits(a, theirs, a.ownNonce!);
      case 'confirm' when !a.peerConfirmed && (a.scanned || a.digitsShown):
        a.peerConfirmed = true;
        await _whenConfirmed(a);
      case 'all' when !a.initiator && a.confirmed && !a.merging:
        final id = m['id'];
        if (id is! int) throw const WireException('bad request');
        final records = await _vault((v) => v.store.exportAll());
        if (!a.ended) _PeerSession.sendRecords(link, id, records);
      case 'merge' when !a.initiator && a.confirmed && !a.merging:
        await _mergeAsResponder(a);
      default:
        throw const WireException('unexpected pairing message');
    }
  }

  Future<void> _showDigits(
    _Pairing a,
    Uint8List initiatorNonce,
    Uint8List responderNonce,
  ) async {
    final digits = await checkDigits(
      initiatorNonce: initiatorNonce,
      responderNonce: responderNonce,
      handshakeHash: a.link!.handshakeHash,
    );
    if (a.ended) return;
    _clearCode();
    _limit(a, _timing.confirm);
    _pairing.value = PairingConfirmCode(
      peerName: a.name!,
      platform: DevicePlatform.parse(a.hello!.platform),
      code: digits,
    );
  }

  // ── 确认 ──────────────────────────────────────────────────────

  Future<void> _confirmPairing() async {
    final a = _attempt;
    if (a == null || a.ended || a.selfConfirmed) return;
    switch (_pairing.value) {
      case PairingConfirmScan():
        _pairing.value = PairingWaiting(peerName: a.name!, code: a.code);
      case PairingConfirmCode(
          :final peerName,
          :final platform,
          :final code,
        ):
        _pairing.value = PairingConfirmCode(
          peerName: peerName,
          platform: platform,
          code: code,
          waitingForPeer: true,
        );
      default:
        return;
    }
    a.selfConfirmed = true;
    unawaited(a.link!.send({'t': 'confirm'}));
    await _attemptStep(a, () => _whenConfirmed(a));
  }

  Future<void> _whenConfirmed(_Pairing a) async {
    if (!a.confirmed || a.ended) return;
    if (!_vaultReady) throw const _VaultClosed();
    _limit(a, _timing.decide);
    if (!a.initiator) {
      _pairing.value = PairingWaiting(peerName: a.name!);
      return;
    }
    if (a.request != null) return;
    _pairing.value = PairingConnecting(peerName: a.name);
    a.link!.receiveLimit = maxMessageLength;
    final request = a.request = _Request();
    unawaited(a.link!.send({'t': 'all', 'id': 0}));
    // 在后台等：这时还要能处理对方的“取消”
    unawaited(
      _attemptStep(a, () async {
        final remote = await request.wait(_timing.transfer);
        final local = await _vault((v) => v.store.exportAll());
        if (a.ended) return;
        final plan = planFirstMerge(local, remote);
        a
          ..remoteData = remote
          ..plan = plan;
        _pairing.value =
            PairingPreview(peerName: a.name!, preview: plan.preview);
      }),
    );
  }

  // ── 合并 ──────────────────────────────────────────────────────

  Future<void> _confirmMerge(Set<String> delete) async {
    final a = _attempt;
    final remote = a?.remoteData;
    if (a == null || a.ended || a.merging || remote == null) return;
    a.merging = true;
    a.timer?.cancel();
    _pairing.value = PairingMerging(peerName: a.name!);
    await _attemptStep(a, () async {
      final accepted = a.accepted = Completer<void>();
      unawaited(a.link!.send({'t': 'merge'}));
      await accepted.future.timeout(_timing.transfer);
      final peer = _peers[a.remoteId]!;
      try {
        // 快照、合并、去重在一个事务里，中途出错或被杀，密码库还是原样
        final result = await _vault(
          (v) => v.db.transaction(() async {
            await v.snapshots.take(
              peerId: a.remoteId!,
              selfId: _profile!.deviceId,
              now: _now(),
            );
            final result = await applyFirstMerge(
              db: v.db,
              store: v.store,
              fieldKey: v.fieldKey,
              remote: remote,
              previewed: a.plan,
              delete: delete,
            );
            await v.snapshots.markMerged();
            return result;
          }),
        );
        _profile!.peers[peer.record.id] = peer.record;
        await _saveProfile();
        peer.hold = false;
        await _afterApply(result);
        // 图标等同步开始后一起要
        // ignore: avoid_catches_without_on_clauses
      } catch (_) {
        await _forget([peer]);
        rethrow;
      }
      await _completeMerge(a, peer);
    });
  }

  Future<void> _mergeAsResponder(_Pairing a) async {
    a
      ..merging = true
      ..timer?.cancel();
    _pairing.value = PairingMerging(peerName: a.name!);
    await _vault(
      (v) => v.db.transaction(
        () => v.snapshots.take(
          peerId: a.remoteId!,
          selfId: _profile!.deviceId,
          now: _now(),
        ),
      ),
    );
    final record = _newRecord(a);
    _profile!.peers[record.id] = record;
    await _saveProfile();
    if (a.ended) {
      // 存盘时断了，对方没收到同意
      _profile!.peers.remove(record.id);
      await _saveProfile();
      return;
    }
    a.link!.receiveLimit = maxMessageLength;
    final session = _adopt(a, record, hold: false);
    unawaited(a.link!.send({'t': 'accepted'}));
    session.start(adopted: true);
    // 不能在这里等：后面的消息还要处理
    unawaited(_attemptStep(a, () => _completeMerge(a, session.peer)));
  }

  PeerRecord _newRecord(_Pairing a) => PeerRecord(
        id: a.remoteId!,
        publicKey: a.channel!.remoteStatic,
        name: a.name!,
        platform: DevicePlatform.parse(a.hello!.platform),
        pairedAt: _now().millisecondsSinceEpoch,
        address: a.hello!.port > 0
            ? formatHostPort(a.channel!.remoteAddress.address, a.hello!.port)
            : null,
      );

  /// 配对用的连接接着用来同步。以前配过的，旧的那份换掉
  _PeerSession _adopt(_Pairing a, PeerRecord record, {required bool hold}) {
    final old = _peers[record.id];
    old?.timer?.cancel();
    final peer = _peers[record.id] = _Peer(record)
      ..hold = hold
      ..settled = Completer<void>();
    old?.session?.link.close();
    final link = a.link!;
    final session = peer.session = _PeerSession(this, peer, link);
    link
      ..onMessage = session.handle
      ..onClosed = session.onClosed;
    _matchServices();
    return session;
  }

  /// 等第一轮同步做完。途中断了也算配好了：两边都已经存下，重连后接着同步
  Future<void> _completeMerge(_Pairing a, _Peer peer) async {
    peer.session?.sendState();
    await _run('refresh', _refreshVaultState);
    if (peer.session != null) {
      await peer.settled!.future.timeout(_timing.transfer, onTimeout: () {});
    }
    if (a.ended) return;
    a.ended = true;
    _finishPairing(
      PairingDone(peerId: peer.record.id, peerName: peer.record.displayName),
    );
  }

  /// 合并途中对方说没合成
  void _onPeerGone(_Peer peer) {
    final a = _attempt;
    if (a == null || !a.merging || a.remoteId != peer.record.id) return;
    _run('drop snapshot', () async {
      await _vault((v) => v.snapshots.clear());
      await _refreshVaultState();
    });
    _fail(a, PairingError.failed);
  }

  // ── 结束 ──────────────────────────────────────────────────────

  Future<void> _cancelPairing() async {
    final a = _attempt;
    if (a != null && a.merging) return;
    _reset();
    await _applyNetwork();
  }

  void _abortPairing(PairingError? error) {
    final a = _attempt;
    if (a != null) {
      // 写到一半的由写入那边决定成没成
      if (a.merging && !_disposed) return;
      _fail(a, error ?? PairingError.failed);
    } else if (_page) {
      _finishPairing(PairingFailed(error ?? PairingError.failed));
    }
  }

  /// 回到最开始，正在进行的作废。[idle]：为 false 时界面先停在原来那一步，由调用的
  /// 一方接着给出新的状态
  void _reset({bool idle = true}) {
    _pairingRun++;
    final a = _attempt;
    if (a != null) _discard(a);
    _attempt = null;
    _clearCode();
    _page = false;
    if (idle) _pairing.value = const PairingIdle();
  }

  void _discard(_Pairing a) {
    a
      ..ended = true
      ..timer?.cancel()
      ..request?.fail();
    final link = a.link;
    // 已经接过去同步的连接不归这里管
    if (link != null && _peers[a.remoteId]?.session?.link != link) {
      unawaited(link.farewell(const {'t': 'cancel'}));
    } else if (link == null) {
      unawaited(a.channel?.close());
    }
  }

  void _fail(_Pairing a, PairingError error) {
    if (a.ended) return;
    // 两边都确认过，数据已经传过去做预览了，不能再说没传
    if (error == PairingError.rejected && a.confirmed) {
      error = PairingError.notMerged;
    }
    if (!a.initiator && !a.scanned && !a.digitsShown && _attempt == a) {
      // 陌生设备在显示数字之前就断了：当没来过，二维码接着显示
      _discard(a);
      _attempt = null;
      return;
    }
    _discard(a);
    if (_attempt != a) return;
    _finishPairing(PairingFailed(error, peerName: a.name));
  }

  void _finishPairing(PairingState result) {
    _pairingRun++;
    // 二维码到期时，可能正好有电脑刚连上来
    if (_attempt case final a? when !a.ended) _discard(a);
    _attempt = null;
    _clearCode();
    _page = false;
    _pairing.value = result;
    _run('network', _applyNetwork);
  }

  void _clearCode() {
    _code?.timer.cancel();
    _code = null;
  }
}
