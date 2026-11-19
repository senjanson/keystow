import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_skin.dart';
import 'skins/aurora_skin.dart';
import 'skins/paper_skin.dart';
import 'skins/vault_night_skin.dart';

/// 三套皮肤。顺序就是外观页上的显示顺序。
enum AppSkinId { aurora, paper, vaultNight }

extension AppSkinIdX on AppSkinId {
  String get storageValue => switch (this) {
        AppSkinId.paper => 'a',
        AppSkinId.vaultNight => 'b',
        AppSkinId.aurora => 'c',
      };

  static AppSkinId fromStorage(String? value) => switch (value) {
        'a' => AppSkinId.paper,
        'b' => AppSkinId.vaultNight,
        _ => AppSkinId.aurora,
      };

  /// 这套皮肤只有深色（明暗选项对它无效）
  bool get darkOnly => this == AppSkinId.vaultNight;

  /// 浅色取值；只有深色的皮肤返回深色
  AppSkin get light => switch (this) {
        AppSkinId.aurora => auroraLight,
        AppSkinId.paper => paperLight,
        AppSkinId.vaultNight => vaultNightDark,
      };

  AppSkin get dark => switch (this) {
        AppSkinId.aurora => auroraDark,
        AppSkinId.paper => paperDark,
        AppSkinId.vaultNight => vaultNightDark,
      };
}

extension ThemeModeStorage on ThemeMode {
  String get storageValue => switch (this) {
        ThemeMode.system => 'system',
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
      };

  static ThemeMode fromStorage(String? value) => switch (value) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
}

/// 皮肤和明暗设置。存在 shared_preferences 而不是加密库里：锁屏在解锁前就要按皮肤显示。
class SkinSettings {
  final AppSkinId skin;
  final ThemeMode themeMode;

  const SkinSettings({
    this.skin = AppSkinId.aurora,
    this.themeMode = ThemeMode.system,
  });

  static const skinKey = 'app_skin';
  static const themeModeKey = 'app_theme_mode';

  /// 在 `runApp` 前读好，通过 [initialSkinSettingsProvider] 传进去，避免首帧闪一下默认皮肤。
  static Future<SkinSettings> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return SkinSettings(
        skin: AppSkinIdX.fromStorage(prefs.getString(skinKey)),
        themeMode: ThemeModeStorage.fromStorage(prefs.getString(themeModeKey)),
      );
    } catch (e) {
      debugPrint('Load skin settings failed: ${e.runtimeType}');
      return const SkinSettings();
    }
  }
}

/// 启动时读到的皮肤设置；`main()` 里 override，测试里不 override 就是默认值。
final initialSkinSettingsProvider =
    Provider<SkinSettings>((_) => const SkinSettings());

class SkinNotifier extends StateNotifier<AppSkinId> {
  SkinNotifier(super.initial);

  Future<void> set(AppSkinId skin) async {
    if (state == skin) return;
    state = skin;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(SkinSettings.skinKey, skin.storageValue);
  }
}

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(super.initial);

  Future<void> set(ThemeMode mode) async {
    if (state == mode) return;
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(SkinSettings.themeModeKey, mode.storageValue);
  }
}

final skinProvider = StateNotifierProvider<SkinNotifier, AppSkinId>(
  (ref) => SkinNotifier(ref.read(initialSkinSettingsProvider).skin),
);

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
  (ref) => ThemeModeNotifier(ref.read(initialSkinSettingsProvider).themeMode),
);
