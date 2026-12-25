import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
import 'core/theme/app_skin.dart';
import 'core/theme/app_text.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/keywall_skin.dart';
import 'core/theme/skin_provider.dart';
import 'core/theme/screen_adapter.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/settings/data/auto_backup_service.dart';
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

  /// 和 [_pausedAt] 同时开始。系统时间可以被改回去，单调时钟改不了；但单调时钟在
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HardwareKeyboard.instance.addHandler(_onKeyEvent);
    // 启动时清理上次进程被 kill 时残留的备份临时文件
    // fire-and-forget：不阻塞 UI，失败只记日志
    AutoBackupService.cleanupStaleTempFiles();
    AutoLockHold.changes.addListener(_onUserActivity);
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
    AutoLockHold.changes.removeListener(_onUserActivity);
    _idleTimer?.cancel();
    super.dispose();
  }

  void _onVaultStatusChanged(VaultStatus status) {
    if (status == VaultStatus.unlocked) {
      _idleElapsed = Duration.zero;
      _scheduleIdleTick(Duration.zero);
      // 解锁后才读得到设置，按用户的选择决定是否允许截屏
      final db = ref.read(sessionManagerProvider).database;
      if (db != null) unawaited(ScreenSecurityService.applyUserSetting(db));
    } else {
      _cancelIdleTimer();
      // 锁定和未解锁时一律禁止截屏
      unawaited(ScreenSecurityService.apply(false));
    }
  }

  /// 有操作：清零无操作时间，从现在起重新计。打开和关掉系统选择器也算：选择器
  /// 里的触摸到不了这里，关掉后要从头计，不能一回来就锁。
  void _onUserActivity() {
    _idleElapsed = Duration.zero;
    if (_idleTimer != null) _scheduleIdleTick();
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

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      // macOS 窗口隐藏或最小化时只会到 hidden，不会到 paused
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _startAwayTimer();
      case AppLifecycleState.inactive:
        // macOS 窗口还在屏幕上、但切到了别的 App 时是 inactive。不计时的话，
        // 窗口一直开着就永远不会自动锁定。移动端的 inactive 只是切换途中的过渡
        // （控制中心、Face ID 弹窗），不算离开。
        if (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS) {
          _startAwayTimer();
        }
      case AppLifecycleState.resumed:
        ClipboardService.onAppResumed();
        _inForeground = true;
        _checkAutoLock();
        // 可能刚在系统设置里打开了自动填充：重推一次键盘建议（锁定时是 null）
        ref.read(credentialIdentitySyncProvider)?.resync();
        // 回到前台算一次操作，重新开始计无操作时间
        _idleElapsed = Duration.zero;
        _scheduleIdleTick(Duration.zero);
      case AppLifecycleState.detached:
        break;
    }
  }

  void _startAwayTimer() {
    _inForeground = false;
    _cancelIdleTimer();
    if (_pausedAt != null) return;
    _pausedAt = DateTime.now();
    _heldAtPause = AutoLockHold.active;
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
    _awayWatch.stop();
    _pausedAt = null;
    final held = _heldAtPause;
    _heldAtPause = false;
    // 系统时间被改早时墙上时钟偏小甚至为负，单调时钟仍然准
    final elapsed =
        wallElapsed > monotonicElapsed ? wallElapsed : monotonicElapsed;

    final timeoutSeconds = _timeoutAtPause ?? await _readLockTimeout();

    if (timeoutSeconds == kLockTimeoutNever) return; // 不锁定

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

  // ── macOS 菜单回调 ────────────────────────────────────────────────

  void _menuNewItem() {
    if (ref.read(vaultStatusProvider) != VaultStatus.unlocked) return;
    ref.read(routerProvider).push('/vault/edit');
  }

  void _menuSearch() {
    if (ref.read(vaultStatusProvider) != VaultStatus.unlocked) return;
    ref.read(searchActivateProvider.notifier).state++;
  }

  void _menuLock() {
    if (ref.read(vaultStatusProvider) != VaultStatus.unlocked) return;
    ClipboardService.clear();
    ref.read(vaultStatusProvider.notifier).lock();
  }

  // ── macOS PlatformMenuBar ─────────────────────────────────────────

  Widget _withMacosMenuBar(Widget child) {
    return PlatformMenuBar(
      menus: [
        PlatformMenu(
          label: 'Keystow',
          menus: [
            const PlatformProvidedMenuItem(
              type: PlatformProvidedMenuItemType.about,
            ),
            const PlatformProvidedMenuItem(
              type: PlatformProvidedMenuItemType.quit,
            ),
          ],
        ),
        PlatformMenu(
          label: 'File',
          menus: [
            PlatformMenuItem(
              label: 'New Item',
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyN,
                meta: true,
              ),
              onSelected: _menuNewItem,
            ),
            PlatformMenuItemGroup(
              members: [
                PlatformMenuItem(
                  label: 'Lock Vault',
                  shortcut: const SingleActivator(
                    LogicalKeyboardKey.keyL,
                    meta: true,
                  ),
                  onSelected: _menuLock,
                ),
              ],
            ),
          ],
        ),
        PlatformMenu(
          label: 'View',
          menus: [
            PlatformMenuItem(
              label: 'Search',
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyF,
                meta: true,
              ),
              onSelected: _menuSearch,
            ),
          ],
        ),
      ],
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final appLocale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);

    Widget app = MaterialApp.router(
      title: 'Keystow',
      theme: AppTheme.fromSkin(keywallLight),
      darkTheme: AppTheme.fromSkin(keywallDark),
      themeMode: themeMode,
      routerConfig: router,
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
          child: appFrame(context, child),
        );
      },
    );

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS) {
      app = _withMacosMenuBar(app);
    }

    return app;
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
