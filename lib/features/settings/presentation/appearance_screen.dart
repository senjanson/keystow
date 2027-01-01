import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/duo_cover.dart';
import '../../../core/layout/duo_layout.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/keys/key_art.dart';
import '../../../core/theme/keywall_skin.dart';
import '../../../core/theme/skin_provider.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'settings_duo.dart';

/// 明暗设置的显示名（外观页、设置页「外观」行的当前值）。
String themeModeLabel(AppLocalizations loc, ThemeMode mode) => switch (mode) {
      ThemeMode.system => loc.themeModeSystem,
      ThemeMode.light => loc.themeModeLight,
      ThemeMode.dark => loc.themeModeDark,
    };

/// 「设置 → 通用 → 外观」：选浅色、深色或跟随系统，点了立即生效。
///
/// 不是 go_router 的路由：设置页用根导航器 push，返回走 `Navigator.maybePop`。
class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final mode = ref.watch(themeModeProvider);
    void set(ThemeMode m) => ref.read(themeModeProvider.notifier).set(m);
    // 跟随系统时，选中的是系统当前的那一个
    final systemDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final dark = switch (mode) {
      ThemeMode.system => systemDark,
      ThemeMode.light => false,
      ThemeMode.dark => true,
    };
    return Scaffold(
      body: GlassBackground(
        child: SettingsSubPage(
          title: loc.appearanceTitle,
          subtitle: themeModeLabel(loc, mode),
          group: SettingsGroup.general,
          header: DuoPageHeader(
            title: loc.appearanceTitle,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: _PreviewRow(
                children: [
                  for (final (m, skin) in const [
                    (ThemeMode.light, keywallLight),
                    (ThemeMode.dark, keywallDark),
                  ]) ...[
                    if (m == ThemeMode.dark) const SizedBox(width: 16),
                    Expanded(
                      child: _PreviewCard(
                        skin: skin,
                        label: themeModeLabel(loc, m),
                        selected: dark == (m == ThemeMode.dark),
                        onTap: () => set(m),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 26),
            GlassCard(
              color: context.skin.fillSubtle,
              child: MergeSemantics(
                child: GlassRow(
                  icon: Icons.brightness_6_outlined,
                  label: loc.themeModeSystem,
                  isLast: true,
                  trailing: Semantics(
                    toggled: mode == ThemeMode.system,
                    enabled: true,
                    child: GlassSwitch(value: mode == ThemeMode.system),
                  ),
                  // 关掉时停在眼前这个明暗上，画面不跳
                  onTap: () => set(
                    mode != ThemeMode.system
                        ? ThemeMode.system
                        : systemDark
                            ? ThemeMode.dark
                            : ThemeMode.light,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 两张预览并排。Duo 上按屏幕高度限宽，不然宽而矮的窗口里一张预览就占满一屏。
class _PreviewRow extends StatelessWidget {
  final List<Widget> children;
  const _PreviewRow({required this.children});

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
    final duo = DuoLayout.of(context);
    if (!duo.isDuo) return row;
    final cardHeight =
        duo.size.height * (duo.form == DuoForm.closedWide ? .46 : .5);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: cardHeight * _PreviewCard.aspectRatio * 2 + 16,
        ),
        child: row,
      ),
    );
  }
}

/// 一张预览：缩小的首页，下面是名字。整块可点。
class _PreviewCard extends StatelessWidget {
  final AppSkin skin;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PreviewCard({
    required this.skin,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  static const _radius = 28.0;
  static const aspectRatio = 175 / 334;

  @override
  Widget build(BuildContext context) {
    final current = context.skin;
    return GlassTapTarget(
      label: label,
      selected: selected,
      onTap: onTap,
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: aspectRatio,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_radius),
              ),
              // 描边画在前景，选中与否不改变尺寸
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_radius),
                // 没选中时，和页面同色系的预览才需要细边；反色的预览自己就有轮廓，
                // 加浅色细边反而会在圆角上露出毛边
                border: selected
                    ? Border.all(color: current.accent, width: 4)
                    : skin.isDark == current.isDark
                        ? Border.all(color: current.divider, width: 1.5)
                        : null,
              ),
              child: FittedBox(
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                child: _MiniHome(skin: skin),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            label,
            textAlign: TextAlign.center,
            style: selected
                ? context.appTitle(17, color: current.textPrimary)
                : TextStyle(
                    fontSize: 17,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: current.textSecondary,
                  ),
          ),
        ],
      ),
    );
  }
}

/// 预览里的首页，按 402 宽画好再整体缩小。文字用色条代替，不用翻译。
class _MiniHome extends StatelessWidget {
  final AppSkin skin;
  const _MiniHome({required this.skin});

  @override
  Widget build(BuildContext context) {
    Widget bar(double w, double h, Color c) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(h / 2),
          ),
        );
    Widget tile(KeyPalette p, KeyBow bow, KeyPose pose, Size size) => Container(
          width: size.width,
          height: size.height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: p.ground,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Stack(
            children: [
              KeyArt(
                shape: KeyShape.build(bow, 'preview'),
                palette: p,
                pose: pose,
                size: size,
              ),
              PositionedDirectional(
                start: 16,
                top: 20,
                child: bar(74, 14, p.ink),
              ),
            ],
          ),
        );
    return Container(
      width: 402,
      height: 768,
      color: skin.bg,
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          bar(120, 30, skin.textPrimary),
          const SizedBox(height: 20),
          Container(
            height: 50,
            decoration: BoxDecoration(
              color: skin.fillSubtle,
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              tile(
                KeyPalette.violet,
                KeyBow.ring,
                const KeyPose(98, 128, -38, .98),
                const Size(176, 242),
              ),
              const SizedBox(width: 10),
              Column(
                children: [
                  tile(
                    KeyPalette.coral,
                    KeyBow.clover,
                    const KeyPose(143, 74, 42, .56),
                    const Size(176, 116),
                  ),
                  const SizedBox(height: 10),
                  tile(
                    KeyPalette.forest,
                    KeyBow.flower,
                    const KeyPose(120, 58, 62, .74),
                    const Size(176, 116),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 34),
          for (final (p, id) in const [
            (KeyPalette.yellow, 'a'),
            (KeyPalette.blue, 'b'),
            (KeyPalette.pink, 'c'),
            (KeyPalette.mint, 'd'),
          ])
            SizedBox(
              height: 66,
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: skin.fillStrong,
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  const SizedBox(width: 13),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      bar(96, 13, skin.textPrimary),
                      const SizedBox(height: 8),
                      bar(140, 9, skin.textDisabled),
                    ],
                  ),
                  const Spacer(),
                  KeyChip(itemId: id, palette: p),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
