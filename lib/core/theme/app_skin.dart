import 'package:flutter/material.dart';

import 'keywall_skin.dart';

/// 所有界面颜色的唯一来源，只有浅色和深色两份取值，见 `keywall_skin.dart`。
///
/// 页面里一律通过 `context.skin.xxx` 取色，不写硬编码颜色。
/// 钥匙和色块的颜色跟着条目走，不在这里，见 `keys/key_palette.dart`。
@immutable
class AppSkin extends ThemeExtension<AppSkin> {
  final Brightness brightness;

  /// 页面背景
  final Color bg;

  /// 卡片底色
  final Color surface;

  /// 药丸（小按钮、搜索框）底色
  final Color surfacePill;

  /// 卡片、药丸描边
  final Color surfaceBorder;

  /// 卡片阴影
  final Color surfaceShadow;

  /// 底部导航：底色、未选中的图标文字、选中块的底色和前景
  final Color navBarFill;
  final Color navBarIdle;
  final Color navBarSelected;
  final Color onNavBarSelected;

  /// 页面里最重的按钮（复制密码、保存）和选中的选项：底色、前景
  final Color strongFill;
  final Color onStrongFill;

  /// 主文字
  final Color textPrimary;

  /// 次要文字、常规图标
  final Color textSecondary;

  /// 辅助文字、提示文字
  final Color textTertiary;

  /// 禁用文字、弱化图标（如行尾箭头）
  final Color textDisabled;

  /// 分割线
  final Color divider;

  /// 浅底：图标底板、未选中的标签
  final Color fillSubtle;

  /// 稍重的浅底：未打开的开关轨道等需要看得出边界的地方
  final Color fillStrong;

  /// 强调色及其上面的文字、图标
  final Color accent;
  final Color onAccent;

  /// 写在页面背景上的强调色文字。[accent] 直接当文字用对比度不够
  final Color accentText;

  /// 提醒条底色和文字
  final Color noticeFill;
  final Color onNoticeFill;

  /// 密码里数字、符号的颜色，字母用 [textPrimary]
  final Color passwordDigit;
  final Color passwordSymbol;

  /// 弹窗背后的遮罩
  final Color scrim;

  /// 状态色
  final Color success;
  final Color warning;
  final Color danger;

  const AppSkin({
    required this.brightness,
    required this.bg,
    required this.surface,
    required this.surfacePill,
    required this.surfaceBorder,
    required this.surfaceShadow,
    required this.navBarFill,
    required this.navBarIdle,
    required this.navBarSelected,
    required this.onNavBarSelected,
    required this.strongFill,
    required this.onStrongFill,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textDisabled,
    required this.divider,
    required this.fillSubtle,
    required this.fillStrong,
    required this.accent,
    required this.onAccent,
    required this.accentText,
    required this.noticeFill,
    required this.onNoticeFill,
    required this.passwordDigit,
    required this.passwordSymbol,
    required this.scrim,
    required this.success,
    required this.warning,
    required this.danger,
  });

  /// 卡片在背景上的实际颜色（半透明底色叠在背景色上），给需要不透明底的地方用，
  /// 例如 Material 的弹窗、底部弹层。
  Color get surfaceOpaque => Color.alphaBlend(surface, bg);

  bool get isDark => brightness == Brightness.dark;

  @override
  AppSkin copyWith({
    Brightness? brightness,
    Color? bg,
    Color? surface,
    Color? surfacePill,
    Color? surfaceBorder,
    Color? surfaceShadow,
    Color? navBarFill,
    Color? navBarIdle,
    Color? navBarSelected,
    Color? onNavBarSelected,
    Color? strongFill,
    Color? onStrongFill,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textDisabled,
    Color? divider,
    Color? fillSubtle,
    Color? fillStrong,
    Color? accent,
    Color? onAccent,
    Color? accentText,
    Color? noticeFill,
    Color? onNoticeFill,
    Color? passwordDigit,
    Color? passwordSymbol,
    Color? scrim,
    Color? success,
    Color? warning,
    Color? danger,
  }) {
    return AppSkin(
      brightness: brightness ?? this.brightness,
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfacePill: surfacePill ?? this.surfacePill,
      surfaceBorder: surfaceBorder ?? this.surfaceBorder,
      surfaceShadow: surfaceShadow ?? this.surfaceShadow,
      navBarFill: navBarFill ?? this.navBarFill,
      navBarIdle: navBarIdle ?? this.navBarIdle,
      navBarSelected: navBarSelected ?? this.navBarSelected,
      onNavBarSelected: onNavBarSelected ?? this.onNavBarSelected,
      strongFill: strongFill ?? this.strongFill,
      onStrongFill: onStrongFill ?? this.onStrongFill,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textDisabled: textDisabled ?? this.textDisabled,
      divider: divider ?? this.divider,
      fillSubtle: fillSubtle ?? this.fillSubtle,
      fillStrong: fillStrong ?? this.fillStrong,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentText: accentText ?? this.accentText,
      noticeFill: noticeFill ?? this.noticeFill,
      onNoticeFill: onNoticeFill ?? this.onNoticeFill,
      passwordDigit: passwordDigit ?? this.passwordDigit,
      passwordSymbol: passwordSymbol ?? this.passwordSymbol,
      scrim: scrim ?? this.scrim,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
    );
  }

  @override
  AppSkin lerp(covariant AppSkin? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color z) => Color.lerp(a, z, t)!;
    return AppSkin(
      brightness: t < 0.5 ? brightness : other.brightness,
      bg: c(bg, other.bg),
      surface: c(surface, other.surface),
      surfacePill: c(surfacePill, other.surfacePill),
      surfaceBorder: c(surfaceBorder, other.surfaceBorder),
      surfaceShadow: c(surfaceShadow, other.surfaceShadow),
      navBarFill: c(navBarFill, other.navBarFill),
      navBarIdle: c(navBarIdle, other.navBarIdle),
      navBarSelected: c(navBarSelected, other.navBarSelected),
      onNavBarSelected: c(onNavBarSelected, other.onNavBarSelected),
      strongFill: c(strongFill, other.strongFill),
      onStrongFill: c(onStrongFill, other.onStrongFill),
      textPrimary: c(textPrimary, other.textPrimary),
      textSecondary: c(textSecondary, other.textSecondary),
      textTertiary: c(textTertiary, other.textTertiary),
      textDisabled: c(textDisabled, other.textDisabled),
      divider: c(divider, other.divider),
      fillSubtle: c(fillSubtle, other.fillSubtle),
      fillStrong: c(fillStrong, other.fillStrong),
      accent: c(accent, other.accent),
      onAccent: c(onAccent, other.onAccent),
      accentText: c(accentText, other.accentText),
      noticeFill: c(noticeFill, other.noticeFill),
      onNoticeFill: c(onNoticeFill, other.onNoticeFill),
      passwordDigit: c(passwordDigit, other.passwordDigit),
      passwordSymbol: c(passwordSymbol, other.passwordSymbol),
      scrim: c(scrim, other.scrim),
      success: c(success, other.success),
      warning: c(warning, other.warning),
      danger: c(danger, other.danger),
    );
  }
}

extension SkinContext on BuildContext {
  /// 当前皮肤。没挂 [AppSkin] 的 `Theme`（例如测试里的裸 `MaterialApp`）回退到浅色。
  AppSkin get skin => Theme.of(this).extension<AppSkin>() ?? keywallLight;
}
