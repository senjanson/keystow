import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/skin_provider.dart';
import '../../../l10n/generated/app_localizations.dart';

/// 皮肤的显示名（外观页预览卡、设置页「外观」行的 detail）。
String appSkinName(AppLocalizations loc, AppSkinId id) => switch (id) {
      AppSkinId.aurora => loc.skinAurora,
      AppSkinId.paper => loc.skinPaper,
      AppSkinId.vaultNight => loc.skinVaultNight,
    };

/// 外观页高度固定的皮肤预览（迷你首页）。三张卡横排等宽。
const double _kPreviewHeight = 120;
const double _kPreviewRadius = 14;
const double _kPreviewGap = 10;

/// 「设置 → 通用 → 外观」：选皮肤、选明暗，点了立即生效。
///
/// 不是 go_router 的路由：设置页用根导航器 push，返回走 `Navigator.maybePop`。
class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final currentSkin = ref.watch(skinProvider);
    final themeMode = ref.watch(themeModeProvider);
    // 预览按当前生效的明暗画：跟随系统时看系统明暗
    final previewDark = switch (themeMode) {
      ThemeMode.system =>
        MediaQuery.platformBrightnessOf(context) == Brightness.dark,
      ThemeMode.light => false,
      ThemeMode.dark => true,
    };
    final darkOnly = currentSkin.darkOnly;
    // 根导航器上的页面不在 MainShell 里，拿到的是真实安全区
    final bottomPad = MediaQuery.paddingOf(context).bottom + 16;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              GlassPageHeader(
                title: loc.appearanceTitle,
                onBack: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(0, 0, 0, bottomPad),
                  children: [
                    GlassSectionTitle(label: loc.appearanceSkinSection),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: kHPadding),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final id in AppSkinId.values) ...[
                            if (id != AppSkinId.values.first)
                              const SizedBox(width: _kPreviewGap),
                            Expanded(
                              child: _SkinPreviewCard(
                                id: id,
                                name: appSkinName(loc, id),
                                dark: previewDark,
                                selected: id == currentSkin,
                                onTap: () =>
                                    ref.read(skinProvider.notifier).set(id),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    GlassSectionTitle(label: loc.appearanceModeSection),
                    GlassCard(
                      // 深夜保险库只有深色：三行置灰、不可点
                      child: Opacity(
                        opacity: darkOnly ? 0.4 : 1,
                        child: Column(
                          children: [
                            for (final mode in ThemeMode.values)
                              GlassRow(
                                label: _themeModeLabel(loc, mode),
                                isLast: mode == ThemeMode.values.last,
                                trailing: mode == themeMode
                                    ? Icon(
                                        Icons.check_rounded,
                                        size: 18,
                                        color: skin.accent,
                                        semanticLabel: loc.appearanceSelected,
                                      )
                                    : null,
                                onTap: darkOnly
                                    ? null
                                    : () => ref
                                        .read(themeModeProvider.notifier)
                                        .set(mode),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (darkOnly)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                            kHPadding + 4, 8, kHPadding + 4, 0),
                        child: Text(
                          loc.appearanceDarkOnlyHint,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: skin.textTertiary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _themeModeLabel(AppLocalizations loc, ThemeMode mode) =>
      switch (mode) {
        ThemeMode.system => loc.themeModeSystem,
        ThemeMode.light => loc.themeModeLight,
        ThemeMode.dark => loc.themeModeDark,
      };
}

/// 一张皮肤预览卡：上面是用这套皮肤画的迷你首页，下面是皮肤名。整卡可点。
class _SkinPreviewCard extends StatelessWidget {
  final AppSkinId id;
  final String name;
  final bool dark;
  final bool selected;
  final VoidCallback onTap;

  const _SkinPreviewCard({
    required this.id,
    required this.name,
    required this.dark,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // 描边、勾、皮肤名用当前页面的皮肤；预览里面用被预览的皮肤
    final skin = context.skin;
    final previewSkin = dark ? id.dark : id.light;
    final radius = BorderRadius.circular(_kPreviewRadius);

    return GlassTapTarget(
      label: name,
      selected: selected,
      onTap: onTap,
      child: Column(
        children: [
          SizedBox(
            height: _kPreviewHeight,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: radius,
                    child: Theme(
                      data: AppTheme.fromSkin(previewSkin),
                      child: const _MiniHome(),
                    ),
                  ),
                ),
                // 描边画在前景，选中与否不改变尺寸
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: radius,
                        border: Border.all(
                          color: selected ? skin.accent : skin.surfaceBorder,
                          width: selected ? 2 : 0.5,
                        ),
                      ),
                    ),
                  ),
                ),
                if (selected)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: skin.accent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 13,
                        color: skin.onAccent,
                        semanticLabel:
                            AppLocalizations.of(context).appearanceSelected,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? skin.textPrimary : skin.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// 迷你首页：背景 + 一条标题占位 + 两行小卡片 + 右下角强调色按钮。
/// 所有颜色从 `context.skin` 取，外面套了被预览皮肤的 [Theme]。
class _MiniHome extends StatelessWidget {
  const _MiniHome();

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return GlassBackground(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _bar(skin.textDisabled, width: 34, height: 6),
            const SizedBox(height: 8),
            const _MiniRow(),
            const SizedBox(height: 5),
            const _MiniRow(),
            const Spacer(),
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: 26,
                height: 14,
                decoration: BoxDecoration(
                  color: skin.accent,
                  borderRadius: BorderRadius.circular(kPillRadius),
                ),
                child: Icon(Icons.add_rounded, size: 11, color: skin.onAccent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniRow extends StatelessWidget {
  const _MiniRow();

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return GlassCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: skin.fillStrong,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _bar(skin.textDisabled, height: 4),
                const SizedBox(height: 3),
                FractionallySizedBox(
                  widthFactor: 0.6,
                  child: _bar(skin.fillStrong, height: 3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _bar(Color color, {double? width, required double height}) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(kPillRadius),
      ),
    );
