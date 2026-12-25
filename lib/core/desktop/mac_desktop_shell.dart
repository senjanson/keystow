import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'desktop_shell.dart';

/// [DesktopShell] 的 Mac 实现，原生端是 macos/Runner/DesktopShell.swift。
///
/// 设置存在 SharedPreferences：锁定时也要能读，而且只管这台电脑。
/// “登录时打开”以系统里的状态为准，不另存。
class MacDesktopShell implements DesktopShell {
  MacDesktopShell(this._prefs)
      : _settings = ValueNotifier(
          DesktopSettings(
            showInMenuBar: _prefs.getBool(_kMenuBar) ?? _defaults.showInMenuBar,
            hotkey: _prefs.getString(_kHotkey) ?? _defaults.hotkey,
            closeAfterCopy:
                _prefs.getBool(_kCloseAfterCopy) ?? _defaults.closeAfterCopy,
            allowScreenCapture: _prefs.getBool(_kAllowCapture) ??
                _defaults.allowScreenCapture,
          ),
        );

  static const channel = MethodChannel('com.sen.password_vault/desktop');

  static const _defaults = DesktopSettings();
  static const _kMenuBar = 'desktop_show_in_menu_bar';
  static const _kHotkey = 'desktop_hotkey';
  static const _kCloseAfterCopy = 'desktop_close_after_copy';
  static const _kAllowCapture = 'desktop_allow_screen_capture';

  final SharedPreferences _prefs;
  final ValueNotifier<DesktopSettings> _settings;

  @override
  ValueListenable<DesktopSettings> get settings => _settings;

  /// 把保存的设置交给原生端：放上菜单栏图标、注册快捷键。原生端收到之前，
  /// 关窗口和退出都不会来问。
  Future<void> start() async {
    final s = _settings.value;
    final result = await channel.invokeMapMethod<String, Object?>('start', {
      'showInMenuBar': s.showInMenuBar,
      'hotkey': s.hotkey,
      'allowScreenCapture': s.allowScreenCapture,
    });
    _update(
      openAtLogin: result?['openAtLogin'] == true,
      canOpenAtLogin: result?['canOpenAtLogin'] == true,
      hotkeyTaken: result?['hotkeyTaken'] == true,
    );
  }

  void _update({
    bool? openAtLogin,
    bool? canOpenAtLogin,
    bool? showInMenuBar,
    String? hotkey,
    bool? hotkeyTaken,
    bool? closeAfterCopy,
    bool? allowScreenCapture,
  }) {
    final s = _settings.value;
    _settings.value = DesktopSettings(
      openAtLogin: openAtLogin ?? s.openAtLogin,
      canOpenAtLogin: canOpenAtLogin ?? s.canOpenAtLogin,
      showInMenuBar: showInMenuBar ?? s.showInMenuBar,
      hotkey: hotkey ?? s.hotkey,
      hotkeyTaken: hotkeyTaken ?? s.hotkeyTaken,
      closeAfterCopy: closeAfterCopy ?? s.closeAfterCopy,
      allowScreenCapture: allowScreenCapture ?? s.allowScreenCapture,
    );
  }

  @override
  Future<void> setOpenAtLogin(bool value) async {
    final now = await channel.invokeMethod<bool>('setOpenAtLogin', value);
    _update(openAtLogin: now ?? false);
  }

  @override
  Future<void> setShowInMenuBar(bool value) async {
    await channel.invokeMethod<void>('setShowInMenuBar', value);
    await _prefs.setBool(_kMenuBar, value);
    _update(showInMenuBar: value);
  }

  @override
  Future<bool> setHotkey(String value) async {
    final ok = await channel.invokeMethod<bool>('setHotkey', value) ?? false;
    // 没注册上时原来的还在用，状态不变
    if (!ok) return false;
    await _prefs.setString(_kHotkey, value);
    _update(hotkey: value, hotkeyTaken: false);
    return true;
  }

  @override
  Future<void> setCloseAfterCopy(bool value) async {
    await _prefs.setBool(_kCloseAfterCopy, value);
    _update(closeAfterCopy: value);
  }

  @override
  Future<void> setAllowScreenCapture(bool value) async {
    await channel.invokeMethod<void>('setAllowScreenCapture', value);
    await _prefs.setBool(_kAllowCapture, value);
    _update(allowScreenCapture: value);
  }

  @override
  Future<void> showMainWindow() => channel.invokeMethod<void>('showMainWindow');
}

/// `alt+meta+k` → `⌥⌘K`，顺序照苹果的习惯：⌃⌥⇧⌘
String hotkeyLabel(String hotkey) {
  final parts = hotkey.split('+');
  final key = parts.last;
  return [
    if (parts.contains('ctrl')) '⌃',
    if (parts.contains('alt')) '⌥',
    if (parts.contains('shift')) '⇧',
    if (parts.contains('meta')) '⌘',
    switch (key) {
      'space' => 'Space',
      'enter' => '↩',
      'tab' => '⇥',
      _ => key.toUpperCase(),
    },
  ].join();
}
