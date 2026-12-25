import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 电脑独有的几个设置，只影响这台电脑，不同步。
@immutable
class DesktopSettings {
  const DesktopSettings({
    this.openAtLogin = false,
    this.canOpenAtLogin = true,
    this.showInMenuBar = true,
    this.hotkey = 'alt+meta+k',
    this.hotkeyTaken = false,
    this.closeAfterCopy = true,
    this.allowScreenCapture = false,
  });

  /// 登录电脑时自动打开，只在菜单栏运行
  final bool openAtLogin;

  /// macOS 13 之前没有对应的接口，不显示这个开关
  final bool canOpenAtLogin;

  /// 关闭后，关掉窗口就会退出
  final bool showInMenuBar;

  /// 打开小窗的快捷键，修饰键在前，用 + 连接；空字符串是不用快捷键
  final String hotkey;

  /// 这个快捷键被别的 App 占用，没注册上
  final bool hotkeyTaken;

  /// 在小窗里复制后自动关掉小窗
  final bool closeAfterCopy;
  final bool allowScreenCapture;
}

/// 菜单栏图标、小窗、全局快捷键、窗口显示和隐藏。只有电脑上有实现。
abstract interface class DesktopShell {
  ValueListenable<DesktopSettings> get settings;

  Future<void> setOpenAtLogin(bool value);
  Future<void> setShowInMenuBar(bool value);

  /// 注册不上（被占用）时返回 false，保留原来的
  Future<bool> setHotkey(String value);
  Future<void> setCloseAfterCopy(bool value);
  Future<void> setAllowScreenCapture(bool value);

  Future<void> showMainWindow();
}

/// 手机上是 null
final desktopShellProvider = Provider<DesktopShell?>((ref) => null);

final desktopSettingsProvider = Provider.autoDispose<DesktopSettings>((ref) {
  final source = ref.watch(desktopShellProvider)?.settings;
  if (source == null) return const DesktopSettings();
  void changed() => ref.invalidateSelf();
  source.addListener(changed);
  ref.onDispose(() => source.removeListener(changed));
  return source.value;
});
