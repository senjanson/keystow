import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/theme/skin_provider.dart';
import 'package:password_vault/core/theme/skins/aurora_skin.dart';
import 'package:password_vault/core/theme/skins/paper_skin.dart';
import 'package:password_vault/core/theme/skins/vault_night_skin.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('默认值', () {
    test('SkinSettings 默认极光玻璃 + 跟随系统', () {
      const s = SkinSettings();
      expect(s.skin, AppSkinId.aurora);
      expect(s.themeMode, ThemeMode.system);
    });

    test('provider 不 override 时是默认值', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(skinProvider), AppSkinId.aurora);
      expect(container.read(themeModeProvider), ThemeMode.system);
    });
  });

  group('SkinSettings.load', () {
    test('prefs 为空时返回默认值', () async {
      final s = await SkinSettings.load();
      expect(s.skin, AppSkinId.aurora);
      expect(s.themeMode, ThemeMode.system);
    });

    test('读出存的皮肤和明暗', () async {
      for (final (raw, skin) in [
        ('a', AppSkinId.paper),
        ('b', AppSkinId.vaultNight),
        ('c', AppSkinId.aurora),
      ]) {
        SharedPreferences.setMockInitialValues({
          SkinSettings.skinKey: raw,
          SkinSettings.themeModeKey: 'dark',
        });
        final s = await SkinSettings.load();
        expect(s.skin, skin, reason: raw);
        expect(s.themeMode, ThemeMode.dark);
      }
      SharedPreferences.setMockInitialValues({
        SkinSettings.themeModeKey: 'light',
      });
      expect((await SkinSettings.load()).themeMode, ThemeMode.light);
    });

    test('非法值回退默认', () async {
      SharedPreferences.setMockInitialValues({
        SkinSettings.skinKey: 'zzz',
        SkinSettings.themeModeKey: 'sepia',
      });
      final s = await SkinSettings.load();
      expect(s.skin, AppSkinId.aurora);
      expect(s.themeMode, ThemeMode.system);
    });
  });

  group('存储值', () {
    test('皮肤和明暗的存储值能来回转换', () {
      for (final id in AppSkinId.values) {
        expect(AppSkinIdX.fromStorage(id.storageValue), id);
      }
      for (final mode in ThemeMode.values) {
        expect(ThemeModeStorage.fromStorage(mode.storageValue), mode);
      }
      expect(AppSkinId.paper.storageValue, 'a');
      expect(AppSkinId.vaultNight.storageValue, 'b');
      expect(AppSkinId.aurora.storageValue, 'c');
    });
  });

  group('notifier.set', () {
    test('skinProvider.set 更新 state 并写 prefs', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(skinProvider.notifier).set(AppSkinId.paper);
      expect(container.read(skinProvider), AppSkinId.paper);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(SkinSettings.skinKey), 'a');

      await container.read(skinProvider.notifier).set(AppSkinId.vaultNight);
      expect(container.read(skinProvider), AppSkinId.vaultNight);
      expect(prefs.getString(SkinSettings.skinKey), 'b');
    });

    test('themeModeProvider.set 更新 state 并写 prefs', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(themeModeProvider.notifier).set(ThemeMode.dark);
      expect(container.read(themeModeProvider), ThemeMode.dark);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(SkinSettings.themeModeKey), 'dark');

      await container.read(themeModeProvider.notifier).set(ThemeMode.light);
      expect(container.read(themeModeProvider), ThemeMode.light);
      expect(prefs.getString(SkinSettings.themeModeKey), 'light');
    });

    test('写回来再 load 得到同样的设置', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(skinProvider.notifier).set(AppSkinId.paper);
      await container.read(themeModeProvider.notifier).set(ThemeMode.dark);

      final s = await SkinSettings.load();
      expect(s.skin, AppSkinId.paper);
      expect(s.themeMode, ThemeMode.dark);
    });
  });

  test('initialSkinSettingsProvider override 后 notifier 初始值跟着变', () {
    final container = ProviderContainer(
      overrides: [
        initialSkinSettingsProvider.overrideWithValue(
          const SkinSettings(
            skin: AppSkinId.vaultNight,
            themeMode: ThemeMode.light,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    expect(container.read(skinProvider), AppSkinId.vaultNight);
    expect(container.read(themeModeProvider), ThemeMode.light);
  });

  group('皮肤取值', () {
    test('深夜保险库只有深色：light / dark 都是深色', () {
      expect(AppSkinId.vaultNight.darkOnly, isTrue);
      expect(AppSkinId.aurora.darkOnly, isFalse);
      expect(AppSkinId.paper.darkOnly, isFalse);
      expect(AppSkinId.vaultNight.light.brightness, Brightness.dark);
      expect(AppSkinId.vaultNight.dark.brightness, Brightness.dark);
      expect(AppSkinId.vaultNight.light.bgTop, vaultNightDark.bgTop);
    });

    test('极光、纸感有浅深两套', () {
      expect(AppSkinId.aurora.light.bgTop, auroraLight.bgTop);
      expect(AppSkinId.aurora.dark.bgTop, auroraDark.bgTop);
      expect(AppSkinId.paper.light.bgTop, paperLight.bgTop);
      expect(AppSkinId.paper.dark.bgTop, paperDark.bgTop);
      for (final id in [AppSkinId.aurora, AppSkinId.paper]) {
        expect(id.light.brightness, Brightness.light, reason: '$id');
        expect(id.dark.brightness, Brightness.dark, reason: '$id');
      }
    });
  });
}
