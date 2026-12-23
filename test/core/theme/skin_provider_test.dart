import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/theme/skin_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('没有设置过、存了非法值，都是跟随系统', () async {
    expect((await SkinSettings.load()).themeMode, ThemeMode.system);
    SharedPreferences.setMockInitialValues({
      SkinSettings.themeModeKey: 'sepia',
    });
    expect((await SkinSettings.load()).themeMode, ThemeMode.system);
  });

  group('从第一版升级', () {
    // (旧皮肤, 旧明暗, 升级后的明暗)
    for (final (skin, mode, expected) in [
      // 深夜保险库只有深色，原来的明暗设置不起作用
      ('b', null, ThemeMode.dark),
      ('b', 'light', ThemeMode.dark),
      ('b', 'system', ThemeMode.dark),
      ('b', 'dark', ThemeMode.dark),
      ('a', null, ThemeMode.system),
      ('a', 'light', ThemeMode.light),
      ('a', 'dark', ThemeMode.dark),
      ('c', 'system', ThemeMode.system),
      ('c', 'light', ThemeMode.light),
      ('zzz', 'dark', ThemeMode.dark),
      // 从没进过外观页的用户没有皮肤记录
      (null, 'light', ThemeMode.light),
    ]) {
      test('皮肤 $skin、明暗 $mode', () async {
        SharedPreferences.setMockInitialValues({
          if (skin != null) SkinSettings.legacySkinKey: skin,
          if (mode != null) SkinSettings.themeModeKey: mode,
        });
        expect((await SkinSettings.load()).themeMode, expected);
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.containsKey(SkinSettings.legacySkinKey), isFalse);
        // 第二次启动结果不变
        expect((await SkinSettings.load()).themeMode, expected);
      });
    }

    test('升级后再改成浅色，下次启动不会被改回深色', () async {
      SharedPreferences.setMockInitialValues({
        SkinSettings.legacySkinKey: 'b',
      });
      final first = await SkinSettings.load();
      final container = ProviderContainer(
        overrides: [initialSkinSettingsProvider.overrideWithValue(first)],
      );
      addTearDown(container.dispose);
      expect(container.read(themeModeProvider), ThemeMode.dark);
      await container.read(themeModeProvider.notifier).set(ThemeMode.light);
      expect((await SkinSettings.load()).themeMode, ThemeMode.light);
    });
  });

  test('明暗的存储值能来回转换', () {
    for (final mode in ThemeMode.values) {
      expect(ThemeModeStorage.fromStorage(mode.storageValue), mode);
    }
  });

  test('themeModeProvider.set 更新 state 并写 prefs', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final prefs = await SharedPreferences.getInstance();
    for (final mode in [ThemeMode.dark, ThemeMode.light, ThemeMode.system]) {
      await container.read(themeModeProvider.notifier).set(mode);
      expect(container.read(themeModeProvider), mode);
      expect(prefs.getString(SkinSettings.themeModeKey), mode.storageValue);
    }
  });
}
