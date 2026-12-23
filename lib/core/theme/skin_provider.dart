import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

/// 明暗设置。存在 shared_preferences 而不是加密库里：锁屏在解锁前就要按它显示。
class SkinSettings {
  final ThemeMode themeMode;

  const SkinSettings({this.themeMode = ThemeMode.system});

  static const themeModeKey = 'app_theme_mode';

  /// 第一版的皮肤设置，三套皮肤都已去掉，只在升级时读一次。
  static const legacySkinKey = 'app_skin';

  /// 第一版里只有深色的“深夜保险库”
  static const _legacyDarkOnlySkin = 'b';

  /// 在 `runApp` 前读好，通过 [initialSkinSettingsProvider] 传进去，避免首帧闪一下。
  static Future<SkinSettings> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final legacySkin = prefs.getString(legacySkinKey);
      if (legacySkin != null) {
        // 那套皮肤不管明暗设置都是深色，升级后改成“深色”，免得突然变亮
        if (legacySkin == _legacyDarkOnlySkin) {
          await prefs.setString(themeModeKey, ThemeMode.dark.storageValue);
        }
        await prefs.remove(legacySkinKey);
      }
      return SkinSettings(
        themeMode: ThemeModeStorage.fromStorage(prefs.getString(themeModeKey)),
      );
    } catch (e) {
      debugPrint('Load skin settings failed: ${e.runtimeType}');
      return const SkinSettings();
    }
  }
}

/// 启动时读到的明暗设置；`main()` 里 override，测试里不 override 就是默认值。
final initialSkinSettingsProvider =
    Provider<SkinSettings>((_) => const SkinSettings());

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(super.initial);

  Future<void> set(ThemeMode mode) async {
    if (state == mode) return;
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(SkinSettings.themeModeKey, mode.storageValue);
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
  (ref) => ThemeModeNotifier(ref.read(initialSkinSettingsProvider).themeMode),
);
