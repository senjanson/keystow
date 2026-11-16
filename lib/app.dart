import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/locale/locale_provider.dart';
import 'core/router/app_router.dart';
import 'core/security/biometric_service.dart';
import 'core/security/clipboard_service.dart';
import 'core/security/privacy_shield.dart';
import 'core/security/session_manager.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/screen_adapter.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/settings/data/auto_backup_service.dart';
import 'features/vault/providers/vault_providers.dart';
import 'l10n/generated/app_localizations.dart';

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // 启动时清理上次进程被 kill 时残留的备份临时文件
    // fire-and-forget：不阻塞 UI，失败只记日志
    AutoBackupService.cleanupStaleTempFiles();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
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
        _checkAutoLock();
      case AppLifecycleState.detached:
        break;
    }
  }

  void _startAwayTimer() {
    if (_pausedAt != null) return;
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
    const defaultTimeout = 30;
    final db = ref.read(sessionManagerProvider).database;
    if (db == null) return defaultTimeout;
    try {
      final setting = await db.getSetting('lockTimeout');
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
    // 系统时间被改早时墙上时钟偏小甚至为负，单调时钟仍然准
    final elapsed =
        wallElapsed > monotonicElapsed ? wallElapsed : monotonicElapsed;

    final timeoutSeconds = _timeoutAtPause ?? await _readLockTimeout();

    if (timeoutSeconds == 0) return; // 不锁定

    // 系统时间被改早得比离开时间还多时墙上时钟为负，同样视为已超时
    if (wallElapsed < 0 || elapsed >= timeoutSeconds) {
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
          label: 'Password Vault',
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

    Widget app = MaterialApp.router(
      title: 'Password Vault',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // Liquid Glass 设计为 light-only：白色玻璃 + 黑色文字，深色模式下
      // Scaffold/InputDecoration 默认深色会把毛玻璃 BackdropFilter 透出黑底，
      // 输入框和文字会全部不可见。强制 light，等设计系统补齐 dark 变体再放开。
      themeMode: ThemeMode.light,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      // 本地化：locale = null 时跟随系统，否则使用用户选定的 zh / en
      locale: appLocale.toFlutterLocale(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      // 把 MediaQuery 的 size/padding 同步按 ScreenAdapter scale 缩，
      // 让业务读到的 MediaQuery 跟 binding 改过的渲染坐标系一致。
      builder: (context, child) {
        // 系统生物识别弹窗不在 widget 树里，语言变化时把文案同步过去
        BiometricService.localize(AppLocalizations.of(context));
        return ScreenAdapterMediaQuery(
          child: PrivacyShield(child: child ?? const SizedBox.shrink()),
        );
      },
    );

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS) {
      app = _withMacosMenuBar(app);
    }

    return app;
  }
}
