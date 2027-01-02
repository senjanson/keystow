import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/away_clear.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/sync/domain/sync_models.dart';
import '../../features/sync/presentation/sync_strings.dart';
import '../../features/sync/providers/sync_providers.dart';
import '../../features/sync/service/lan_sync_service.dart';
import '../../features/vault/data/icon_storage.dart';
import '../../features/vault/domain/vault_item_model.dart';
import '../../features/vault/presentation/draft_loss_dialog.dart';
import '../../features/vault/presentation/widgets/vault_home_extras.dart'
    show vaultKeyPalette;
import '../../features/vault/providers/vault_book_provider.dart';
import '../../features/vault/providers/vault_editor_provider.dart';
import '../../features/vault/providers/vault_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/line_break.dart';
import '../crypto/totp.dart';
import '../locale/locale_matcher.dart';
import '../locale/locale_provider.dart';
import '../locale/user_error.dart';
import '../locale/vault_error_translator.dart';
import '../platform/clipboard_bridge_provider.dart';
import '../router/app_router.dart';
import '../router/main_shell.dart';
import '../security/biometric_service.dart';
import '../security/clipboard_service.dart';
import '../security/privacy_shield.dart' show lockGround;
import '../security/session_manager.dart';
import '../theme/app_text.dart';
import '../theme/keys/key_palette.dart';
import '../theme/keywall_skin.dart';
import '../theme/skin_provider.dart';
import 'desktop_presence.dart';
import 'mac_desktop_shell.dart';

/// 接原生外壳的回调：应用菜单、小窗、系统锁屏、关窗口前的确认。
///
/// 小窗是原生画的，这里给它内容、替它做事。密码和验证码在这边解密、直接写进剪贴板，
/// 不传给小窗。
///
/// 不放进 widget 树：窗口关着时 Flutter 不出帧，widget 不会重建。
class MacDesktopHost with WidgetsBindingObserver {
  MacDesktopHost(this._container, this._shell);

  final ProviderContainer _container;
  final MacDesktopShell _shell;

  static const _maxResults = 6;
  static const _recentItems = 3;
  static const _recentClips = 2;

  String _query = '';
  bool _panelOpen = false;
  bool _biometric = false;
  int _failCount = 0;
  Timer? _throttleTimer;
  Timer? _messageTimer;

  /// 每次重新搜索加一，晚到的旧结果不要
  int _searchSeq = 0;

  Future<void> start() async {
    MacDesktopShell.channel.setMethodCallHandler(_onCall);
    _container
      ..listen(vaultStatusProvider, (_, __) => _onStatusChanged())
      ..listen(localeProvider, (_, __) => _refresh())
      ..listen(themeModeProvider, (_, __) => _refresh())
      ..listen(vaultListProvider, (_, __) => _pushItems());
    _shell.settings.addListener(_refresh);
    WidgetsBinding.instance.addObserver(this);
    final sync = _sync;
    sync?.state.addListener(_pushSync);
    sync?.clipboard.addListener(_pushSync);
    await _shell.start();
    _refresh();
  }

  @override
  void didChangePlatformBrightness() => _refresh();

  @override
  void didChangeLocales(List<Locale>? locales) => _refresh();

  VaultStatus get _status => _container.read(vaultStatusProvider);
  bool get _unlocked => _status == VaultStatus.unlocked;

  SyncService? get _sync {
    try {
      return _container.read(syncServiceProvider);
    } catch (_) {
      return null; // 没有接上同步服务（测试、演示）
    }
  }

  bool _screenLocked = false;

  /// 系统锁屏时同步服务不碰剪贴板
  void _setScreenLocked(bool locked) {
    _screenLocked = locked;
    final sync = _sync;
    if (sync is LanSyncService) sync.setScreenLocked(locked);
  }

  // ── 语言、明暗 ───────────────────────────────────────────────────

  Locale get _locale =>
      _container.read(localeProvider).locale ??
      matchLocale(
        PlatformDispatcher.instance.locales,
        AppLocalizations.supportedLocales,
      );

  AppLocalizations get _loc => lookupAppLocalizations(_locale);

  Brightness get _brightness => switch (_container.read(themeModeProvider)) {
        ThemeMode.light => Brightness.light,
        ThemeMode.dark => Brightness.dark,
        ThemeMode.system => PlatformDispatcher.instance.platformBrightness,
      };

  // ── 原生端的回调 ─────────────────────────────────────────────────

  Future<Object?> _onCall(MethodCall call) async {
    switch (call.method) {
      case 'systemLocked':
        _setScreenLocked(true);
        BiometricService.cancelPending();
        AwayClear.systemLocks.value++;
        // 睡眠、系统锁屏时一定锁，和自动锁定的设置无关
        if (_unlocked) await _lock(auto: true);
      case 'systemUnlocked':
        _setScreenLocked(false);
      case 'confirmLeave':
        return _confirmLeave(quitting: call.arguments == true);
      case 'windowShown':
        await _uncover();
      case 'menu':
        await _onMenu(call.arguments as String);
      case 'edit':
        _onEdit(call.arguments as String);
      case 'panelOpened':
        await _onPanelOpened();
      case 'panelClosed':
        _onPanelClosed();
      case 'activity':
        DesktopPresence.touch();
      case 'query':
        _query = call.arguments as String;
        _clearMessage();
        await _pushItems();
      case 'activate':
        final args = call.arguments as Map;
        await _activate(
          args['id'] as String,
          secondary: args['secondary'] as bool,
        );
      case 'copyClip':
        await _copyClip(call.arguments as int);
      case 'unlock':
        await _unlock(call.arguments as String);
      case 'biometric':
        await _unlockWithBiometrics();
      case 'lock':
        await _lock();
      case 'openMain':
        await _shell.showMainWindow();
    }
    return null;
  }

  /// [quitting] 为 false 时只是把窗口藏起来，锁定时暂存的草稿还在
  Future<bool> _confirmLeave({required bool quitting}) async {
    if (_unlocked && _container.read(unsavedEditsProvider).hasUnsaved) {
      // 窗口藏着时看不到弹窗
      await _shell.showMainWindow();
      // 选了放弃会关掉编辑页：窗口只是藏起来，不关掉的话重开还在
      if (!await leaveDesktopEditor(_container)) return false;
    }
    // 刚解锁、编辑页还没把草稿取走时也一样，不只是锁着的时候
    if (!quitting ||
        !await _container.read(editDraftStoreProvider).hasDraft()) {
      return true;
    }
    await _shell.showMainWindow();
    return confirmDraftLoss(_container);
  }

  /// 窗口藏着时锁定的，露面时盖着一层底色，等锁屏画出来再撤掉
  Future<void> _uncover() async {
    for (var i = 0; i < 2; i++) {
      SchedulerBinding.instance.scheduleForcedFrame();
      await SchedulerBinding.instance.endOfFrame;
    }
    await MacDesktopShell.channel.invokeMethod<void>('uncover');
  }

  /// 和左边的导航走同一套流程：编辑页有没保存的内容时先问
  Future<void> _onMenu(String id) async {
    if (!_unlocked) return;
    final router = _container.read(routerProvider);
    final shell = _container.read(shellNavigatorKeyProvider);
    switch (id) {
      case 'newItem':
        await openDesktopEditor(_container, router);
      case 'find':
        await startDesktopSearch(_container, router, shell);
      case 'settings':
        await goDesktopTab(_container, router, shell, '/settings');
      case 'lock':
        await _lock();
    }
  }

  void _onEdit(String id) {
    final context = primaryFocus?.context;
    if (context == null) return;
    const cause = SelectionChangedCause.keyboard;
    final intent = switch (id) {
      'undo:' => const UndoTextIntent(cause),
      'redo:' => const RedoTextIntent(cause),
      'cut:' => const CopySelectionTextIntent.cut(cause),
      'copy:' => CopySelectionTextIntent.copy,
      'paste:' => const PasteTextIntent(cause),
      'selectAll:' => const SelectAllTextIntent(cause),
      _ => null,
    };
    if (intent != null) Actions.maybeInvoke(context, intent);
  }

  // ── 锁定、解锁 ───────────────────────────────────────────────────

  Future<void> _lock({bool auto = false}) async {
    // 和主窗口的锁定按钮一样：手动锁定时连剪贴板里的密码一起清掉
    if (!auto) unawaited(ClipboardService.clear());
    await _container.read(vaultStatusProvider.notifier).lock(auto: auto);
  }

  void _onStatusChanged() {
    // 算密钥的途中系统锁了屏：锁屏时还没解开，没有可锁的，现在补上
    if (_unlocked && _screenLocked) unawaited(_lock(auto: true));
    _query = '';
    _failCount = 0;
    _clearMessage();
    _refresh();
    if (!_unlocked) unawaited(_refreshUnlockOptions());
    // 窗口藏着时不出帧，补画一帧：程序坞缩略图、下次露面时都不是锁定前的内容
    if (!SchedulerBinding.instance.framesEnabled) {
      SchedulerBinding.instance.scheduleForcedFrame();
    }
  }

  Future<void> _refreshUnlockOptions() async {
    if (_status != VaultStatus.locked) return;
    final auth = _container.read(vaultStatusProvider.notifier);
    try {
      _biometric = await BiometricService.isAvailable() &&
          await auth.hasBiometricKey() &&
          !await auth.needsPasswordUnlock();
      _push({'biometric': _biometric});
      await _refreshThrottle();
    } catch (e, st) {
      logUserError(e, st, 'panel unlock options');
    }
  }

  Future<void> _unlock(String password) async {
    final auth = _container.read(vaultStatusProvider.notifier);
    _clearMessage();
    _push({'busy': true});
    try {
      if (await auth.unlockWithPassword(password)) return;
      _failCount++;
      final loc = _loc;
      _showMessage(
        _failCount == 1
            ? loc.authLockWrongPassword
            : loc.authLockWrongPasswordCount(_failCount),
        error: true,
        clearPassword: true,
      );
      await _refreshThrottle();
    } on UnlockThrottledException {
      await _refreshThrottle();
    } catch (e, st) {
      logUserError(e, st, 'panel unlock');
      _showMessage(
        localizeVaultError(_loc, e),
        error: true,
        clearPassword: true,
      );
    } finally {
      _push({'busy': false});
    }
  }

  Future<void> _unlockWithBiometrics() async {
    final auth = _container.read(vaultStatusProvider.notifier);
    _clearMessage();
    _push({'busy': true});
    // 系统弹窗会抢走焦点，别让小窗当成点了外面
    await _authenticating(true);
    try {
      final ok =
          await auth.unlockWithBiometrics(reason: _loc.authLockBiometricReason);
      if (!ok) await _refreshUnlockOptions();
    } catch (e, st) {
      logUserError(e, st, 'panel biometric unlock');
      _showMessage(localizeVaultError(_loc, e), error: true);
      if (e is VaultOperationException &&
          e.kind == VaultErrorKind.biometricsChanged) {
        await _refreshUnlockOptions();
      }
    } finally {
      _push({'busy': false});
      await _authenticating(false);
    }
  }

  Future<void> _authenticating(bool value) => MacDesktopShell.channel
      .invokeMethod<void>('authenticating', value);

  /// 输错太多次：显示还要等多久，到点自动去掉
  Future<void> _refreshThrottle() async {
    _throttleTimer?.cancel();
    if (_status != VaultStatus.locked || !_panelOpen) return;
    final wait = await _container
        .read(vaultStatusProvider.notifier)
        .unlockWaitRemaining();
    if (wait == null || !_panelOpen) return;
    final loc = _loc;
    final seconds = math.max(1, (wait.inMilliseconds / 1000).ceil());
    _showMessage(
      loc.authLockThrottled(
        seconds < 60
            ? loc.authLockWaitSeconds(seconds)
            : loc.authLockWaitMinutes((seconds / 60).ceil()),
      ),
      error: true,
    );
    _throttleTimer = Timer(const Duration(seconds: 1), () {
      _clearMessage();
      unawaited(_refreshThrottle());
    });
  }

  // ── 小窗 ─────────────────────────────────────────────────────────

  Future<void> _onPanelOpened() async {
    _panelOpen = true;
    _query = '';
    DesktopPresence.panelOpen.value = true;
    DesktopPresence.touch();
    _refresh();
    await _refreshUnlockOptions();
  }

  void _onPanelClosed() {
    _panelOpen = false;
    _query = '';
    _throttleTimer?.cancel();
    _messageTimer?.cancel();
    DesktopPresence.panelOpen.value = false;
  }

  Future<void> _closePanel() =>
      MacDesktopShell.channel.invokeMethod<void>('closePanel');

  void _push(Map<String, Object?> data) =>
      unawaited(MacDesktopShell.channel.invokeMethod<void>('panel', data));

  void _showMessage(
    String text, {
    bool error = false,
    bool clearPassword = false,
  }) {
    _messageTimer?.cancel();
    _push({
      'message': stripLineBreakHints(text),
      'error': error,
      if (clearPassword) 'clearPassword': true,
    });
  }

  void _clearMessage() {
    _messageTimer?.cancel();
    _push({'message': ''});
  }

  /// 文案、配色、状态全部重新给一遍
  void _refresh() {
    final loc = _loc;
    final brightness = _brightness;
    final skin = brightness == Brightness.dark ? keywallDark : keywallLight;
    Map<String, String> clean(Map<String, String> m) =>
        m.map((k, v) => MapEntry(k, stripLineBreakHints(v)));
    unawaited(
      MacDesktopShell.channel.invokeMethod<void>('update', {
        'unlocked': _unlocked,
        'cover': lockGround(brightness).toARGB32(),
        'titles': clean(_menuTitles(loc)),
      }),
    );
    final hotkey = _shell.settings.value;
    _push({
      'status': _status.name,
      'rtl': _locale.languageCode == 'ar',
      'colors': {
        'bg': skin.bg.toARGB32(),
        'ink': skin.textPrimary.toARGB32(),
        'sub': skin.textTertiary.toARGB32(),
        'fill': skin.fillSubtle.toARGB32(),
        'line': skin.divider.toARGB32(),
        'strong': skin.strongFill.toARGB32(),
        'onStrong': skin.onStrongFill.toARGB32(),
        'danger': skin.danger.toARGB32(),
        'ok': skin.success.toARGB32(),
      },
      'fonts': _fonts(_locale),
      'strings': clean({
        'search': loc.vaultListSearchCount(_items.length),
        'clipboard': loc.syncClipboard,
        'hotkey': hotkey.hotkey.isEmpty || hotkey.hotkeyTaken
            ? ''
            : loc.shellHotkeyHint(hotkeyLabel(hotkey.hotkey)),
        'openMain': loc.shellOpenMain,
        'lock': loc.shellMenuLock,
        'copy': loc.commonCopy,
        'locked': loc.shellLocked,
        'touchId': loc.shellUnlockTouchId,
        'password':
            _biometric ? loc.shellPasswordOr : loc.authLockPasswordHint,
        'unlock': loc.authLockUnlockButton,
        'setup': loc.shellSetup,
      }),
    });
    unawaited(_pushItems());
    _pushSync();
  }

  /// 字体文件的 PostScript 名，和 pubspec 里注册的是同一批
  static Map<String, String> _fonts(Locale locale) {
    final ui = uiFamilyFor(locale);
    final title = titleFamilyFor(locale);
    return {
      'medium': '$ui-Medium',
      'semibold': '$ui-SemiBold',
      'bold': '$ui-Bold',
      'extraBold': '$ui-ExtraBold',
      'black': '$ui-Black',
      if (title != null) 'title': '$title-Black',
    };
  }

  static Map<String, String> _menuTitles(AppLocalizations loc) => {
        'about': loc.shellMenuAbout,
        'settings': loc.shellMenuSettings,
        'services': loc.shellMenuServices,
        'hide': loc.shellMenuHide,
        'hideOthers': loc.shellMenuHideOthers,
        'showAll': loc.shellMenuShowAll,
        'quit': loc.shellMenuQuit,
        'file': loc.shellMenuFile,
        'newItem': loc.vaultA11yNewItem,
        'lock': loc.shellMenuLock,
        'closeWindow': loc.shellMenuCloseWindow,
        'edit': loc.shellMenuEdit,
        'undo': loc.shellMenuUndo,
        'redo': loc.shellMenuRedo,
        'cut': loc.shellMenuCut,
        'copy': loc.shellMenuCopy,
        'paste': loc.shellMenuPaste,
        'selectAll': loc.shellMenuSelectAll,
        'find': loc.shellMenuFind,
        'view': loc.shellMenuView,
        'fullScreen': loc.shellMenuFullScreen,
        'window': loc.shellMenuWindow,
        'minimize': loc.shellMenuMinimize,
        'zoom': loc.shellMenuZoom,
        'openWindow': loc.shellOpenMain,
        'bringAllToFront': loc.shellMenuBringAllToFront,
      };

  // ── 条目 ─────────────────────────────────────────────────────────

  List<VaultItemModel> get _items => _unlocked
      ? _container.read(vaultListProvider).valueOrNull ?? const []
      : const [];

  /// 没输入时是最近用过的几条，输入后是搜索结果
  Future<void> _pushItems() async {
    if (!_panelOpen) return;
    final seq = ++_searchSeq;
    // 刚解锁，条目还在读，读完会再来一次。现在推送的是锁着时留下的空列表，小窗会当成
    // 没有结果。先等一拍：状态刚变的时候，列表还没开始重新读
    await Future<void>.value();
    if (seq != _searchSeq || !_panelOpen) return;
    if (_unlocked && _container.read(vaultListProvider).isLoading) return;
    final items = [..._items]..sort(
        (a, b) => (b.lastUsedAt ?? b.updatedAt)
            .compareTo(a.lastUsedAt ?? a.updatedAt),
      );
    final typed = _query;
    final query = typed.trim();
    final index =
        _unlocked ? _container.read(vaultSearchIndexProvider) : null;
    final List<VaultItemModel> found;
    if (query.isEmpty || index == null) {
      found = items.take(_recentItems).toList();
    } else {
      await index.sync(items);
      if (seq != _searchSeq || !_unlocked) return;
      final byId = {for (final i in items) i.id: i};
      final hits = [
        for (final id in index.search(query, [for (final i in items) i.id]))
          byId[id]!,
      ];
      // 只放得下几条：标题以搜索词开头的排在前面
      final q = query.toLowerCase();
      bool leads(VaultItemModel i) => i.title.toLowerCase().startsWith(q);
      found = [
        ...hits.where(leads),
        ...hits.where((i) => !leads(i)),
      ].take(_maxResults).toList();
    }
    final loc = _loc;
    final iconFolder = found.any((i) => i.iconType == VaultIconType.custom)
        ? await IconStorage.baseDirectoryPath()
        : null;
    if (seq != _searchSeq) return;
    _push({
      // 小窗靠它知道条目跟上了搜索框没有
      'query': typed,
      'items': [for (final i in found) _itemData(loc, i, iconFolder)],
      'strings': {
        'empty': stripLineBreakHints(
          !_unlocked
              ? ''
              : query.isEmpty
                  ? loc.shellEmpty
                  : loc.vaultListSearchNoResult,
        ),
        'search': stripLineBreakHints(loc.vaultListSearchCount(items.length)),
      },
    });
  }

  Map<String, Object?> _itemData(
    AppLocalizations loc,
    VaultItemModel item,
    String? iconFolder,
  ) {
    final palette = vaultKeyPalette(item);
    final icon = item.iconValue;
    final hasIcon = icon != null && icon.isNotEmpty;
    return {
      'id': item.id,
      'title': item.title,
      'subtitle': item.subtitle ?? '',
      if (hasIcon && item.iconType == VaultIconType.preset)
        'asset': 'assets/icons/brands/$icon.png',
      if (hasIcon &&
          item.iconType == VaultIconType.custom &&
          iconFolder != null &&
          IconStorage.isSafeFilename(icon))
        'file': '$iconFolder/$icon',
      'glyph': item.type.name,
      'ground': _ground(palette).toARGB32(),
      'ink': palette.ink.toARGB32(),
      'action': stripLineBreakHints(switch (item.type) {
        VaultItemType.login => loc.vaultListQuickCopyCopyPassword,
        VaultItemType.card => loc.vaultListQuickCopyCopyCardNumber,
        _ => loc.shellOpenItem,
      }),
      if (item.type == VaultItemType.login)
        'secondary': stripLineBreakHints(loc.vaultListQuickCopyCopyTotpCode),
    };
  }

  /// 深色界面里色块压暗一档，和界面稿一致
  Color _ground(KeyPalette palette) {
    if (_brightness == Brightness.light) return palette.ground;
    final hsl = HSLColor.fromColor(palette.ground);
    return hsl.withLightness(hsl.lightness * .93).toColor();
  }

  /// 登录条目复制密码（或验证码），银行卡复制卡号，其余在主窗口打开
  Future<void> _activate(String id, {required bool secondary}) async {
    final repo = _container.read(vaultRepositoryProvider);
    if (!_unlocked || repo == null) return;
    final loc = _loc;
    final String label;
    final String? value;
    try {
      final detail = await repo.getDetail(id);
      switch (detail?.item.type) {
        case VaultItemType.login when secondary:
          label = loc.vaultListQuickCopyLabelTotpCode;
          value = TotpConfig.tryParse(detail?.loginData?.totp ?? '')
              ?.generate(DateTime.now().millisecondsSinceEpoch);
        case VaultItemType.login:
          label = loc.vaultListQuickCopyLabelPassword;
          value = detail?.loginData?.password;
        case VaultItemType.card:
          label = loc.vaultListQuickCopyLabelCardNumber;
          value = detail?.cardData?.number;
        case null:
          return;
        default:
          return _openItem(id);
      }
    } catch (e, st) {
      logUserError(e.runtimeType, st, 'panel copy');
      return _showMessage(loc.commonErrorGeneric, error: true);
    }
    if (value == null || value.isEmpty) {
      return _showMessage(loc.shellMissing(label), error: true);
    }
    if (!await ClipboardService.copyWithAutoClear(value)) {
      return _showMessage(loc.snackCopyFailed(label), error: true);
    }
    repo.recordUsage(id).catchError((_) {});
    await _copied(loc.shellCopied(label));
  }

  Future<void> _openItem(String id) async {
    await _shell.showMainWindow();
    if (!_unlocked) return;
    final went = await goDesktopTab(
      _container,
      _container.read(routerProvider),
      _container.read(shellNavigatorKeyProvider),
      '/vault',
    );
    if (!went || !_unlocked) return;
    _container.read(openedVaultItemProvider.notifier).set(id);
  }

  Future<void> _copied(String message) async {
    if (_shell.settings.value.closeAfterCopy) return _closePanel();
    _showMessage(message);
    _messageTimer = Timer(const Duration(seconds: 3), _clearMessage);
  }

  // ── 剪贴板、同步状态 ─────────────────────────────────────────────

  List<ClipEntry> get _clips {
    final clipboard = _sync?.clipboard.value;
    if (clipboard == null || !clipboard.enabled) return const [];
    return clipboard.recent.take(_recentClips).toList();
  }

  Future<void> _copyClip(int index) async {
    final clips = _clips;
    if (index >= clips.length) return;
    try {
      await _container.read(clipboardBridgeProvider).write(clips[index].text);
    } catch (e, st) {
      logUserError(e.runtimeType, st, 'panel copy clip');
      return _showMessage(_loc.commonErrorGeneric, error: true);
    }
    await _copied(_loc.syncClipCopied);
  }

  void _pushSync() {
    if (!_panelOpen) return;
    final loc = _loc;
    final (text, color) = _syncStatus(loc);
    final context = _container
        .read(routerProvider)
        .routerDelegate
        .navigatorKey
        .currentContext;
    _push({
      'syncText': stripLineBreakHints(text),
      'syncColor': color.toARGB32(),
      'clips': [
        for (final clip in _clips)
          {
            // 只显示一行，不用把 100 KB 都传过去
            'text': clip.text
                .substring(0, math.min(clip.text.length, 200))
                .replaceAll(RegExp(r'\s+'), ' ')
                .trim(),
            'from': stripLineBreakHints(
              loc.syncJoin(
                clip.isSelf ? loc.syncDesktopThisComputer : clip.deviceName,
                context == null ? '' : syncTimeText(context, clip.at),
              ),
            ),
            'glyph': clip.platform.isDesktop ? 'computer' : 'phone',
            'ground': _ground(_devicePalette(clip.platform)).toARGB32(),
            'ink': _devicePalette(clip.platform).ink.toARGB32(),
          },
      ],
    });
  }

  static KeyPalette _devicePalette(DevicePlatform platform) =>
      switch (platform) {
        DevicePlatform.macos => KeyPalette.violet,
        DevicePlatform.ios => KeyPalette.mint,
        DevicePlatform.android => KeyPalette.peach,
        DevicePlatform.windows => KeyPalette.blue,
        DevicePlatform.linux => KeyPalette.pink,
      };

  /// 没有配对的设备时不显示
  (String, Color) _syncStatus(AppLocalizations loc) {
    const green = Color(0xFF2EB872);
    const amber = Color(0xFFF0B84A);
    const gray = Color(0xFF8E8B96);
    final state = _sync?.state.value;
    if (state == null || state.peers.isEmpty) return ('', gray);
    if (_unlocked && state.conflicts > 0) {
      return (loc.syncConflictsBanner(state.conflicts), amber);
    }
    if (state.paused) return (loc.syncPausedTitle, amber);
    if (state.peers.any((p) => p.syncing)) return (loc.syncLinkSyncing, green);
    final peers = [...state.peers]
      ..sort((a, b) => (b.online ? 1 : 0).compareTo(a.online ? 1 : 0));
    final peer = peers.first;
    return switch (peer.link) {
      PeerLink.connected when _unlocked && peer.sharesVault => (
          loc.shellSynced(peer.name),
          green
        ),
      PeerLink.connected => (
          loc.syncJoin(peer.name, loc.syncLinkConnected),
          green
        ),
      PeerLink.offline || PeerLink.connecting => (
          loc.syncJoin(peer.name, peerLinkText(loc, peer.link)),
          gray
        ),
      _ => (loc.syncJoin(peer.name, peerLinkText(loc, peer.link)), amber),
    };
  }
}
