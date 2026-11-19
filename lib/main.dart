import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/database/app_database.dart';
import 'core/platform/app_error_handling.dart';
import 'core/security/session_manager.dart';
import 'core/theme/screen_adapter.dart';
import 'features/auth/providers/auth_provider.dart';

Future<void> main() async {
  // 未捕获的异常只进日志；release 下界面出错显示友好提示，不显示原始异常（B5）
  installGlobalErrorHandlers();

  // 无侵入式屏幕适配：把 devicePixelRatio 调整成「逻辑宽度恒等于设计稿
  // 宽度（375）」，并同步修正 hit-test 的 pointer 坐标。代码里所有写
  // 死的尺寸/字号都自动按真机宽度等比缩放，业务零侵入。
  ScreenAdapter.ensureInitialized();

  // App 强制 light 主题（玻璃材质设计），但 Android values-night/styles.xml
  // 在系统暗黑模式下会让状态栏图标变成白色，浅灰背景上几乎不可见。
  // 这里强制透明状态栏 + 深色图标，覆盖系统暗黑模式默认值。
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark, // Android：深色图标
      statusBarBrightness: Brightness.light, // iOS：浅色背景 → 深色图标
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // 整个 UI 按 375 宽的竖屏设计稿写死尺寸，横屏时高度只剩不到 300，
  // 锁屏和表单都会溢出，输入框还会被键盘挡住。
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // 打开数据库前把 sqlite3 的加载方式指到 SQLCipher
  await useSqlCipher();

  // 首帧前确定会话状态。失败也不拦启动，VaultStatusNotifier 还会再初始化一次。
  final sessionManager = SessionManager();
  try {
    await sessionManager.initialize();
  } catch (e, st) {
    debugPrint('SessionManager initialize failed: $e\n$st');
  }

  runApp(
    ProviderScope(
      overrides: [sessionManagerProvider.overrideWithValue(sessionManager)],
      child: const App(),
    ),
  );
}
