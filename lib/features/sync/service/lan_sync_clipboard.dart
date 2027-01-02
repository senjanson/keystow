part of 'lan_sync_service.dart';

const _maxRecent = 20;

extension _ClipboardSync on LanSyncService {
  /// 本机愿不愿意和 [p] 互传。电脑锁着密码库时照样传；手机锁着时收到的没有地方放
  /// （只进最近记录，而锁定时最近记录是清空的），所以不收
  bool _clipReady(_Peer p) =>
      (_profile?.clipboard ?? false) &&
      p.record.syncClipboard &&
      !_screenLocked &&
      (_isDesktop || _unlocked);

  /// 两边都打开了、现在连着的
  List<_PeerSession> get _clipTargets => [
        for (final p in _peers.values)
          if (p.session case final s? when s.remoteClip && _clipReady(p)) s,
      ];

  /// 状态变了以后：需要时才盯着系统剪贴板
  void _updateClipboard() {
    final watch = _isDesktop && _clipTargets.isNotEmpty;
    if (watch != _watching) {
      _watching = watch;
      _run(
        'watch clipboard',
        watch ? _bridge.startWatching : _bridge.stopWatching,
      );
    }
    final p = _profile;
    final old = _clipboard.value;
    final enabled = p?.clipboard ?? false;
    final skip = p?.skipConcealed ?? true;
    final blocked = _bridge.blockedBySystem.value;
    if (old.enabled == enabled &&
        old.skipConcealed == skip &&
        old.blockedBySystem == blocked &&
        listEquals(old.recent, _recent)) {
      return;
    }
    _clipboard.value = ClipboardSyncState(
      enabled: enabled,
      skipConcealed: skip,
      blockedBySystem: blocked,
      recent: List.unmodifiable(_recent),
    );
  }

  Future<void> _setClipboardEnabled(bool value) async {
    final p = _profile;
    if (p == null) return;
    final old = p.clipboard;
    p.clipboard = value;
    await _saveSwitch(() => p.clipboard = old);
    if (!value) _clearRecent();
  }

  Future<void> _setSkipConcealed(bool value) async {
    final p = _profile;
    if (p == null) return;
    final old = p.skipConcealed;
    p.skipConcealed = value;
    await _saveSwitch(() => p.skipConcealed = old);
  }

  void _clearRecent() {
    _recent.clear();
    // 用户马上再复制同一段要照样发；从系统的通用剪贴板回来的还得认得出
    if (_lastShared case (final length, final hash, _)?) {
      _lastShared = (length, hash, _uptime.elapsed - _timing.echo);
    }
    _updateClipboard();
  }

  void _remember(String text, {required PeerRecord? from}) {
    if (!_unlocked) return;
    _recent
      ..removeWhere((e) => e.text == text)
      ..insert(
        0,
        ClipEntry(
          text: text,
          deviceName: from?.displayName ?? _selfName,
          isSelf: from == null,
          platform: from?.platform ?? _platform,
          at: _now(),
        ),
      );
    if (_recent.length > _maxRecent) _recent.removeLast();
    _updateClipboard();
  }

  /// 电脑上别的 App 复制了文字
  void _onCopied(CopiedText copied) {
    final text = copied.text;
    if (copied.concealed && (_profile?.skipConcealed ?? true)) return;
    if (text.isEmpty || _tooLong(text)) return;
    if (_isEcho(copied)) return;
    final targets = _clipTargets;
    if (targets.isEmpty) return;
    _markShared(text);
    for (final s in targets) {
      // 隐藏内容用户允许发时，对方也按敏感内容处理：不进记录，30 秒后清掉
      s.sendClip(text, sensitive: copied.concealed).ignore();
    }
    if (!copied.concealed) _remember(text, from: null);
  }

  void _markShared(String text) =>
      _lastShared = (text.length, text.hashCode, _uptime.elapsed);

  /// 刚收到或刚发过的又被剪贴板工具写了一遍，再发就会在两台电脑之间来回传。过了几秒
  /// 就是用户又复制了一次：对方的记录可能已经清掉了，要照样发
  ///
  /// 从别的 Apple 设备传来的不看时间：两台 Mac 之间还有系统的通用剪贴板，发给对方的会
  /// 从那里再回来一次，多久到说不准。
  bool _isEcho(CopiedText copied) {
    final last = _lastShared;
    return last != null &&
        last.$1 == copied.text.length &&
        last.$2 == copied.text.hashCode &&
        (copied.remote || _uptime.elapsed - last.$3 < _timing.echo);
  }

  bool _tooLong(String text) =>
      text.length > maxClipBytes || utf8.encode(text).length > maxClipBytes;

  Future<SendResult> _sendText(
    String text, {
    required String? peerId,
    required bool sensitive,
  }) async {
    if (text.isEmpty) return SendResult.empty;
    if (_tooLong(text)) return SendResult.tooLong;
    final targets = [
      for (final s in _clipTargets)
        if (peerId == null || s.peer.record.id == peerId) s,
    ];
    if (targets.isEmpty) return _whyNotSent(peerId);
    _markShared(text);
    final results = await Future.wait([
      for (final s in targets) s.sendClip(text, sensitive: sensitive),
    ]);
    if (!results.contains(true)) return SendResult.offline;
    if (!sensitive) _remember(text, from: null);
    return SendResult.sent;
  }

  /// 连着却发不了，是有一边没开剪贴板同步，不能说成不在线
  SendResult _whyNotSent(String? peerId) {
    final p = _peers[peerId];
    final s = p?.session;
    if (p == null || s == null || !s.heardState) return SendResult.offline;
    if (!_clipReady(p)) return SendResult.clipboardOffHere;
    return !p.record.platform.isDesktop && !s.remoteUnlocked
        ? SendResult.peerLocked
        : SendResult.clipboardOffThere;
  }

  void _onRemoteClip(_PeerSession s, Message m) {
    final id = m['id'];
    final text = m['text'];
    if (id is! int || text is! String || text.isEmpty || _tooLong(text)) {
      throw const WireException('bad clip');
    }
    // 对方还不知道这边刚关掉：不收，也不回应
    if (!_clipReady(s.peer) || !s.admitClip()) return;
    final sensitive = m['secret'] == true;
    _run('receive clip', () async {
      if (_isDesktop || sensitive) {
        // 密码也要记：剪贴板工具重写时会丢掉“隐藏”标记，不能当成新复制的再发出去
        _markShared(text);
        await _bridge.write(text, sensitive: sensitive);
      }
      if (!sensitive) _remember(text, from: s.peer.record);
      await s.link.send({'t': 'clipAck', 'id': id});
    });
  }
}
