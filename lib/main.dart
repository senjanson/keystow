import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/database/app_database.dart';
import 'core/desktop/desktop_shell.dart';
import 'core/desktop/mac_desktop_host.dart';
import 'core/desktop/mac_desktop_shell.dart';
import 'core/desktop/system_lock_host.dart';
import 'core/platform/app_error_handling.dart';
import 'core/security/session_manager.dart';
import 'core/storage/private_file.dart';
import 'core/storage/settings_file.dart';
import 'core/storage/vault_data_directory.dart';
import 'core/theme/screen_adapter.dart';
import 'core/theme/skin_provider.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/sync/providers/sync_providers.dart';
import 'features/sync/service/lan_sync_provider.dart';

Future<void> main() async {
  // 未捕获的异常只进日志；release 下界面出错显示友好提示，不显示原始异常（B5）
  installGlobalErrorHandlers();

  // 无侵入式屏幕适配：把 devicePixelRatio 调整成「逻辑宽度恒等于设计稿
  // 宽度（375）」，并同步修正 hit-test 的 pointer 坐标。代码里所有写
  // 死的尺寸/字号都自动按真机宽度等比缩放，业务零侵入。
  ScreenAdapter.ensureInitialized();

  // 状态栏图标颜色不在这里写死：app.dart 的 builder 里按当前皮肤的明暗设置。

  // 普通手机锁竖屏，iPhone Duo 可以横过来
  await ScreenAdapter.lockOrientation();

  // 打开数据库前把 sqlite3 的加载方式指到 SQLCipher
  await useSqlCipher();

  await setAsideBrokenSettings();
  // 密码库是加密的，但也不必让同一台电脑的其他用户拿到
  if (Platform.isLinux) {
    try {
      await makePrivate(await vaultDataDirectory());
    } catch (e) {
      // 改不了权限也要能启动；文件夹建不出来的话，后面会有提示
      debugPrint('Protecting the data folder failed: ${e.runtimeType}');
    }
  }

  // 首帧前确定会话状态。失败也不拦启动，VaultStatusNotifier 还会再初始化一次。
  final sessionManager = SessionManager();
  try {
    await sessionManager.initialize();
  } catch (e, st) {
    debugPrint('SessionManager initialize failed: $e\n$st');
  }

  // 皮肤设置在首帧前读好，避免先闪一下默认皮肤（锁屏在解锁前就要按皮肤显示）
  final skinSettings = await SkinSettings.load();

  final macShell = !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS
      ? MacDesktopShell(await SharedPreferences.getInstance())
      : null;

  final container = ProviderContainer(
    overrides: [
      sessionManagerProvider.overrideWithValue(sessionManager),
      initialSkinSettingsProvider.overrideWithValue(skinSettings),
      syncServiceProvider.overrideWith(createLanSyncService),
      if (macShell != null) desktopShellProvider.overrideWithValue(macShell),
    ],
  );

  runApp(UncontrolledProviderScope(container: container, child: const App()));

  // 现在就建：等打开同步页面才建的话，启动后不会自动同步
  container.read(syncServiceProvider);

  if (macShell != null) {
    await MacDesktopHost(container, macShell).start();
  } else if (Platform.isWindows || Platform.isLinux) {
    unawaited(SystemLockHost(container).start());
  }
}
