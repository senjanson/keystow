import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show AppExitResponse;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/desktop/desktop_presence.dart';
import 'core/desktop/window_drag_area.dart';
import 'core/layout/duo_layout.dart';
import 'core/locale/locale_matcher.dart';
import 'core/locale/locale_provider.dart';
import 'core/platform/screen_security_service.dart';
import 'core/router/app_router.dart';
import 'core/security/auto_lock_hold.dart';
import 'core/security/biometric_service.dart';
import 'core/security/clipboard_service.dart';
import 'core/security/lock_timeout.dart';
import 'core/security/privacy_shield.dart';
import 'core/security/session_manager.dart';
import 'core/security/typing_activity.dart';
import 'core/theme/app_skin.dart';
import 'core/theme/app_text.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/keywall_skin.dart';
import 'core/theme/skin_provider.dart';
import 'core/theme/screen_adapter.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/settings/data/auto_backup_service.dart';
import 'features/vault/presentation/draft_loss_dialog.dart';
import 'features/vault/providers/password_health_provider.dart';
import 'features/vault/providers/vault_editor_provider.dart';
import 'features/vault/providers/vault_providers.dart';
import 'l10n/generated/app_localizations.dart';
import 'l10n/line_break.dart';

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> with WidgetsBindingObserver {
  DateTime? _pausedAt;

  /// 和 [_pausedAt] 同时开始（电脑上从最后一次操作开始）。系统时间可以被改回去，单调时钟改不了；但单调时钟在
  /// iOS、Android 设备休眠时不走，所以两个都记，取较长的那个。
  final _awayWatch = Stopwatch();

  /// 进后台时读好的超时设置。回到前台要在同一个回调里决定锁不锁，异步读的话，
  /// 读到之前会先画出已解锁的内容。
  int? _timeoutAtPause;

  /// 进后台时本 App 自己打开的系统选择器正开着。选择器的结果可能比回到前台的
  /// 通知先到，所以在离开时记下，不在回来时现查。
  bool _heldAtPause = false;

  // ── 前台无操作自动锁定（B1） ─────────────────────────────────────

  /// 距上次触摸、滚轮或按键过了多久，由计时器每次醒来时累加。不用时钟：前台
  /// 计时不怕改系统时间，测试里也能用假时间推进。
  Duration _idleElapsed = Duration.zero;

  /// 解锁且在前台时运行。每次最多睡 [_idlePollInterval]，醒来重新读设置：设置页改了
  /// 超时，最迟这么久就按新值计时。
  Timer? _idleTimer;
  Duration _idleTickDelay = Duration.zero;
  static const _idlePollInterval = Duration(seconds: kMinForegroundIdleSeconds);

  /// 上次读到的前台无操作上限，null 表示不锁定。
  Duration? _idleLimit;

  /// 正在前台。离开时停掉无操作计时，交给后台计时。
  bool _inForeground = true;

  // ── 电脑：离开后也从最后一次操作算起 ───────────────────────────────
  // 手机切到后台就是离开了，回来时再判断。电脑上窗口关着、切到别的 App 都很平常，
  // 不会“回来”，所以要到点主动锁；小窗里的操作也算。

  static bool get _isDesktop => ScreenAdapter.isDesktop;

  /// 最后一次操作的时间。单调时钟用 [_awayWatch]，每次操作清零、不停表。
  DateTime _lastActivity = DateTime.now();

  Timer? _awayTimer;

  /// 离开期间在主窗口解锁的：触控 ID 弹窗会让 App 失去前台，人其实没走
  bool _unlockedWhileAway = false;

  /// 离开期间关掉了系统选择器、触控 ID 弹窗。结果比回到前台的通知先到，等一等再按
  /// 平常的规则算；没回来就是真的走了，放宽到此为止。
  bool _holdEndedAway = false;
  static const _holdEndedGrace = Duration(seconds: 2);

  late final TypingActivity _typing;

  /// 小窗里点“打开主窗口”时先关小窗再切到前台，中间别锁
  static const _panelClosedGrace = Duration(milliseconds: 500);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HardwareKeyboard.instance.addHandler(_onKeyEvent);
    // 启动时清理上次进程被 kill 时残留的备份临时文件
    // fire-and-forget：不阻塞 UI，失败只记日志
    AutoBackupService.cleanupStaleTempFiles();
    _typing = TypingActivity(() {
      if (_inForeground) _onUserActivity();
    });
    AutoLockHold.changes.addListener(_onHoldChanged);
    if (_isDesktop) _awayWatch.start();
    DesktopPresence.activity.addListener(_onUserActivity);
    DesktopPresence.panelOpen.addListener(_onPanelChanged);
    ref.listenManual<VaultStatus>(
      vaultStatusProvider,
      (_, status) => _onVaultStatusChanged(status),
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    HardwareKeyboard.instance.removeHandler(_onKeyEvent);
    _typing.dispose();
    AutoLockHold.changes.removeListener(_onHoldChanged);
    DesktopPresence.activity.removeListener(_onUserActivity);
    DesktopPresence.panelOpen.removeListener(_onPanelChanged);
    _idleTimer?.cancel();
    _awayTimer?.cancel();
    super.dispose();
  }

  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  void _onVaultStatusChanged(VaultStatus status) {
    if (status == VaultStatus.unlocked) {
      _idleElapsed = Duration.zero;
      _scheduleIdleTick(Duration.zero);
      if (_isDesktop && !_inForeground) {
        _unlockedWhileAway = !DesktopPresence.panelOpen.value;
        _onUserActivity();
        unawaited(_cacheLockTimeout());
      }
      // 解锁后才读得到设置，按用户的选择决定是否允许截屏
      final db = ref.read(sessionManagerProvider).database;
      if (db != null) unawaited(ScreenSecurityService.applyUserSetting(db));
    } else {
      _cancelIdleTimer();
      _awayTimer?.cancel();
      _unlockedWhileAway = false;
      // 解锁期间的提示（比如“已复制”）不留到锁屏上
      _messengerKey.currentState
        ?..clearSnackBars()
        ..removeCurrentSnackBar();
      unawaited(_forgetVaultContents());
      // 锁定和未解锁时一律禁止截屏
      unawaited(ScreenSecurityService.apply(false));
    }
  }

  /// 没有页面在用的 provider 不会自己重建，锁定后还留着解锁时的标题和用户名。
  /// 读一次就换成空的；没用过的不用管。
  Future<void> _forgetVaultContents() async {
    // 这里在状态变化的回调里，其他 provider 还没收到通知，现在读到的仍是旧值
    await Future<void>.value();
    if (!mounted) return;
    void read(ProviderBase<Object?> provider) {
      if (ref.exists(provider)) ref.read(provider);
    }

    read(trashListProvider);
    read(vaultSearchIndexProvider);
    read(searchNotifierProvider);
    read(vaultSearchQueryProvider);
    read(credentialIdentitySyncProvider);
    read(passwordHealthReportProvider);
    if (!ref.exists(vaultListProvider)) return;
    await ref.read(vaultListProvider.future);
    // 排序键是从列表算出来的，要等列表空了再算
    if (mounted) read(vaultTitleSortKeysProvider);
  }

  /// 打开和关掉系统选择器也算操作：选择器里的触摸到不了这里，关掉后要从头计，
  /// 不能一回来就锁。
  void _onHoldChanged() {
    if (_isDesktop && !_inForeground && !AutoLockHold.active) {
      _heldAtPause = false;
      _holdEndedAway = true;
    }
    _onUserActivity();
  }

  /// 有操作：清零无操作时间，从现在起重新计。
  void _onUserActivity() {
    _idleElapsed = Duration.zero;
    if (_idleTimer != null) _scheduleIdleTick();
    if (!_isDesktop) return;
    _lastActivity = DateTime.now();
    _awayWatch.reset();
    if (!_inForeground) {
      _pausedAt = _lastActivity;
      _scheduleAwayTick();
    }
  }

  void _onPanelChanged() {
    if (_inForeground || DesktopPresence.panelOpen.value) return;
    _scheduleAwayTick(_panelClosedGrace);
  }

  void _scheduleAwayTick([Duration delay = Duration.zero]) {
    _awayTimer?.cancel();
    _awayTimer = Timer(delay, _onAwayTick);
  }

  /// 离开期间到点就锁。醒来重新算，不攒着：电脑睡眠时计时器不走。
  Future<void> _onAwayTick() async {
    bool gone() =>
        !mounted ||
        _inForeground ||
        ref.read(vaultStatusProvider) != VaultStatus.unlocked;
    if (gone()) return;
    final tick = _awayTimer;
    final timeout = _timeoutAtPause ?? await _readLockTimeout();
    // 读设置期间又有操作，已经排了新的
    if (gone() || !identical(tick, _awayTimer)) return;

    final limit = _desktopAwayLimit(timeout);
    if (limit == null) return;
    final wall = DateTime.now().difference(_lastActivity);
    final elapsed =
        wall > _awayWatch.elapsed ? wall : _awayWatch.elapsed;
    if (wall < Duration.zero || elapsed >= limit) {
      ref.read(vaultStatusProvider.notifier).lock(auto: true);
      return;
    }
    final remaining = limit - elapsed;
    _scheduleAwayTick(
      remaining < _idlePollInterval ? remaining : _idlePollInterval,
    );
  }

  /// 电脑上离开后，距最后一次操作多久锁定；null 表示不锁定。
  Duration? _desktopAwayLimit(int timeout) {
    if (timeout == kLockTimeoutNever) return null;
    final Duration limit;
    if (timeout == kLockTimeoutImmediate) {
      // 人还在用小窗，或者刚在系统弹窗里验证完：等一等，但不能一直不锁
      limit = DesktopPresence.panelOpen.value || _unlockedWhileAway
          ? _idlePollInterval
          : _holdEndedAway
              ? _holdEndedGrace
              : Duration.zero;
    } else {
      limit = Duration(seconds: timeout);
    }
    final held = _heldAtPause || AutoLockHold.active;
    return held && limit < AutoLockHold.maxHold ? AutoLockHold.maxHold : limit;
  }

  bool _onKeyEvent(KeyEvent event) {
    _onUserActivity();
    return false; // 只是记一下，不拦按键
  }

  void _cancelIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = null;
  }

  /// 排下一次检查：默认睡到上限或 [_idlePollInterval]，取较早的。
  void _scheduleIdleTick([Duration? delay]) {
    _cancelIdleTimer();
    if (!_inForeground) return;
    if (ref.read(vaultStatusProvider) != VaultStatus.unlocked) return;
    var next = delay ?? _idlePollInterval;
    final limit = _idleLimit;
    if (delay == null && limit != null) {
      final remaining = limit - _idleElapsed;
      if (remaining < next) next = remaining;
    }
    if (next < Duration.zero) next = Duration.zero;
    _idleTickDelay = next;
    _idleTimer = Timer(next, _onIdleTick);
  }

  Future<void> _onIdleTick() async {
    _idleTimer = null;
    _idleElapsed += _idleTickDelay;
    if (!mounted || !_inForeground) return;
    if (ref.read(vaultStatusProvider) != VaultStatus.unlocked) return;

    final timeout = await _readLockTimeout();
    // 读设置期间可能已离开前台、锁定，或者重新解锁排了新的检查
    if (!mounted || !_inForeground || _idleTimer != null) return;
    if (ref.read(vaultStatusProvider) != VaultStatus.unlocked) return;

    var limit = foregroundIdleLimit(timeout);
    // iOS 和桌面端的选择器开着时 App 还在前台，但触摸到不了这里
    if (limit != null && AutoLockHold.active && limit < AutoLockHold.maxHold) {
      limit = AutoLockHold.maxHold;
    }
    _idleLimit = limit;
    if (limit != null && _idleElapsed >= limit) {
      ref.read(vaultStatusProvider.notifier).lock(auto: true);
      return;
    }
    _scheduleIdleTick();
  }

  /// Windows、Linux 关窗口时系统来问（Mac 由 DesktopShell.swift 问）。没保存的先问
  /// 用户，再锁定、关好数据库：留到进程收尾时才关，Windows 上会崩溃。
  @override
  Future<AppExitResponse> didRequestAppExit() async {
    final container = ProviderScope.containerOf(context, listen: false);
    bool unlocked() => ref.read(vaultStatusProvider) == VaultStatus.unlocked;
    if (unlocked()) {
      final edits = ref.read(unsavedEditsProvider);
      if (edits.hasUnsaved) {
        if (!await edits.confirmLeave()) return AppExitResponse.cancel;
        ref.read(vaultEditingProvider.notifier).close();
      }
    }
    // 刚解锁、编辑页还没把草稿取走时也一样，不只是锁着的时候
    if (!await confirmDraftLoss(container)) return AppExitResponse.cancel;
    if (unlocked()) await ref.read(vaultStatusProvider.notifier).lock();
    // 自动锁定不清剪贴板，所以已经锁着也要清
    await ClipboardService.clearBeforeExit();
    return AppExitResponse.exit;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      // macOS 窗口隐藏或最小化时只会到 hidden，不会到 paused
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _startAwayTimer();
      case AppLifecycleState.inactive:
        // 电脑上窗口还在屏幕上、但切到了别的 App 时是 inactive。不计时的话，
        // 窗口一直开着就永远不会自动锁定。移动端的 inactive 只是切换途中的过渡
        // （控制中心、Face ID 弹窗），不算离开。
        if (_isDesktop) {
          _startAwayTimer();
        } else if (_pausedAt != null) {
          // 从后台回来先到 inactive，这时已经看得见内容；分屏时焦点在另一半、Android
          // 分享面板还盖着时，会一直停在这里等不到 resumed，所以现在就判断锁不锁
          _onVisibleAgain();
        }
      case AppLifecycleState.resumed:
        ClipboardService.onAppResumed();
        _onVisibleAgain();
        // 可能刚在系统设置里打开了自动填充：重推一次键盘建议（锁定时是 null）
        ref.read(credentialIdentitySyncProvider)?.resync();
      case AppLifecycleState.detached:
        break;
    }
  }

  void _onVisibleAgain() {
    _inForeground = true;
    _checkAutoLock();
    // 回到前台算一次操作，重新开始计无操作时间
    _idleElapsed = Duration.zero;
    _scheduleIdleTick(Duration.zero);
  }

  void _startAwayTimer() {
    _inForeground = false;
    _cancelIdleTimer();
    if (_pausedAt != null) return;
    _heldAtPause = AutoLockHold.active;
    if (_isDesktop) {
      _pausedAt = _lastActivity;
      _cacheLockTimeout().whenComplete(_scheduleAwayTick);
      return;
    }
    _pausedAt = DateTime.now();
    _awayWatch
      ..reset()
      ..start();
    _cacheLockTimeout();
  }

  Future<void> _cacheLockTimeout() async {
    _timeoutAtPause = null;
    // 还没解锁时读不到用户的设置，留到回到前台再读：那时可能已经解锁了
    if (ref.read(sessionManagerProvider).database == null) return;
    _timeoutAtPause = await _readLockTimeout();
  }

  Future<int> _readLockTimeout() async {
    const defaultTimeout = kDefaultLockTimeoutSeconds;
    final db = ref.read(sessionManagerProvider).database;
    if (db == null) return defaultTimeout;
    try {
      final setting = await db.getSetting(kLockTimeoutSettingKey);
      return int.tryParse(setting ?? '') ?? defaultTimeout;
    } catch (e, st) {
      // 读不到设置时按默认超时处理，不能因此跳过锁定
      debugPrint('Read lockTimeout failed: $e\n$st');
      return defaultTimeout;
    }
  }

  Future<void> _checkAutoLock() async {
    final pausedAt = _pausedAt;
    if (pausedAt == null) return;
    final wallElapsed = DateTime.now().difference(pausedAt).inSeconds;
    final monotonicElapsed = _awayWatch.elapsed.inSeconds;
    if (!_isDesktop) _awayWatch.stop();
    _awayTimer?.cancel();
    _pausedAt = null;
    final held = _heldAtPause;
    _heldAtPause = false;
    _unlockedWhileAway = false;
    _holdEndedAway = false;
    // 系统时间被改早时墙上时钟偏小甚至为负，单调时钟仍然准
    final elapsed =
        wallElapsed > monotonicElapsed ? wallElapsed : monotonicElapsed;

    final timeoutSeconds = _timeoutAtPause ?? await _readLockTimeout();

    if (timeoutSeconds == kLockTimeoutNever) return; // 不锁定

    // 电脑上「立即」是离开时就锁的。回来还没锁，是从小窗打开的，或者刚用触控 ID 解锁
    if (_isDesktop &&
        timeoutSeconds == kLockTimeoutImmediate &&
        wallElapsed >= 0 &&
        elapsed < kMinForegroundIdleSeconds) {
      return;
    }

    // 离开是因为本 App 自己打开的系统选择器：按放宽后的上限算，「立即」也一样，
    // 不然选好的文件回来没人接。系统时间被改早（墙上时钟为负）时不放宽
    if (held && wallElapsed >= 0) {
      final limit = math.max(timeoutSeconds, AutoLockHold.maxHold.inSeconds);
      if (elapsed < limit) return;
    }

    // 「立即」：离开过就锁。系统时间被改早得比离开时间还多时墙上时钟为负，同样视为已超时
    if (timeoutSeconds == kLockTimeoutImmediate ||
        wallElapsed < 0 ||
        elapsed >= timeoutSeconds) {
      final vaultStatus = ref.read(vaultStatusProvider);
      if (vaultStatus == VaultStatus.unlocked) {
        ref.read(vaultStatusProvider.notifier).lock(auto: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final appLocale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Keystow',
      theme: AppTheme.fromSkin(keywallLight),
      darkTheme: AppTheme.fromSkin(keywallDark),
      themeMode: themeMode,
      routerConfig: router,
      scaffoldMessengerKey: _messengerKey,
      debugShowCheckedModeBanner: false,
      // 本地化：locale = null 时跟随系统，否则使用用户选定的语言
      locale: appLocale.locale,
      localeListResolutionCallback: matchLocale,
      localizationsDelegates: const [
        // 包一层 AppLocalizations.delegate：韩文按词换行、日文行首禁则
        LineBreakLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        // 系统生物识别弹窗不在 widget 树里，语言变化时把文案同步过去
        BiometricService.localize(AppLocalizations.of(context));
        // 触摸、松手、滚轮、触控板手势都算操作，重置前台无操作计时。translucent 不拦事件
        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => _onUserActivity(),
          onPointerUp: (_) => _onUserActivity(),
          onPointerSignal: (_) => _onUserActivity(),
          onPointerPanZoomStart: (_) => _onUserActivity(),
          child: WindowDragArea(child: appFrame(context, child)),
        );
      },
    );
  }
}

/// 每个页面外面那几层：MediaQuery 缩放、状态栏颜色、底色、Duo 排版、隐私遮罩，
/// 俄语、越南语再换正文字体。
@visibleForTesting
Widget appFrame(BuildContext context, Widget? child) {
  Widget page = DuoScope(
    child: PrivacyShield(child: child ?? const SizedBox.shrink()),
  );
  // 俄语、越南语整套换正文字体（Figtree 没有这些字母）。
  // 要包在 DuoScope 外面：放里面会盖掉它给弹层、提示条改的宽度和位置
  final family = uiFamilyFor(Localizations.localeOf(context));
  if (family != kUiFamily) {
    page = Theme(
      data: AppTheme.fromSkin(context.skin, family: family),
      child: page,
    );
  }
  // 把 MediaQuery 的 size/padding 同步按 ScreenAdapter scale 缩，
  // 让业务读到的 MediaQuery 跟 binding 改过的渲染坐标系一致。
  return ScreenAdapterMediaQuery(
    // 状态栏 / 导航栏图标颜色跟当前皮肤的明暗走
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyleFor(context.skin),
      // 页面都是透明底，键盘弹出时内容缩到键盘上方。垫一层底色，否则键盘
      // 收起的途中，它原来的位置会露出黑底
      child: ColoredBox(color: context.skin.bg, child: page),
    ),
  );
}
