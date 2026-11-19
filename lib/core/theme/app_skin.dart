import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'skins/aurora_skin.dart';

/// 背景画法：纯色 / 上下渐变 / 渐变 + 彩色光斑
enum SkinBackgroundStyle { plain, gradient, aurora }

/// 卡片、药丸的材质：毛玻璃 / 实色
enum SkinSurfaceMaterial { glass, solid }

/// 皮肤：所有界面颜色和少量材质参数的唯一来源。
///
/// 页面里一律通过 `context.skin.xxx` 取色，不写硬编码颜色，
/// 这样换皮肤时只换这一份取值，布局不动。三套皮肤的取值在 `skins/` 下。
@immutable
class AppSkin extends ThemeExtension<AppSkin> {
  final Brightness brightness;
  final SkinBackgroundStyle backgroundStyle;

  /// 背景上下两端的颜色；plain 只用 [bgTop]
  final Color bgTop;
  final Color bgBottom;

  /// 光斑颜色，仅 aurora 使用
  final List<Color> auroraColors;

  final SkinSurfaceMaterial surfaceMaterial;

  /// 卡片底色
  final Color surface;

  /// 药丸（小按钮、搜索框）底色
  final Color surfacePill;

  /// 卡片、药丸描边
  final Color surfaceBorder;

  /// 卡片阴影
  final Color surfaceShadow;

  /// 卡片顶部高光（从上往下淡出），仅 glass 使用；solid 皮肤给透明
  final Color surfaceHighlight;

  /// 毛玻璃模糊强度，仅 glass 使用
  final double blurSigma;

  /// 底部导航底色
  final Color navBarFill;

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

  /// 弹窗背后的遮罩
  final Color scrim;

  /// 状态色
  final Color success;
  final Color warning;
  final Color danger;

  /// 大标题字体，null 用系统默认
  final String? titleFontFamily;

  const AppSkin({
    required this.brightness,
    required this.backgroundStyle,
    required this.bgTop,
    required this.bgBottom,
    this.auroraColors = const [],
    required this.surfaceMaterial,
    required this.surface,
    required this.surfacePill,
    required this.surfaceBorder,
    required this.surfaceShadow,
    required this.surfaceHighlight,
    required this.blurSigma,
    required this.navBarFill,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textDisabled,
    required this.divider,
    required this.fillSubtle,
    required this.fillStrong,
    required this.accent,
    required this.onAccent,
    required this.scrim,
    required this.success,
    required this.warning,
    required this.danger,
    this.titleFontFamily,
  });

  /// 卡片在背景上的实际颜色（半透明底色叠在背景顶色上），给需要不透明底的地方用，
  /// 例如 Material 的弹窗、底部弹层。
  Color get surfaceOpaque => Color.alphaBlend(surface, bgTop);

  bool get isDark => brightness == Brightness.dark;

  @override
  AppSkin copyWith({
    Brightness? brightness,
    SkinBackgroundStyle? backgroundStyle,
    Color? bgTop,
    Color? bgBottom,
    List<Color>? auroraColors,
    SkinSurfaceMaterial? surfaceMaterial,
    Color? surface,
    Color? surfacePill,
    Color? surfaceBorder,
    Color? surfaceShadow,
    Color? surfaceHighlight,
    double? blurSigma,
    Color? navBarFill,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textDisabled,
    Color? divider,
    Color? fillSubtle,
    Color? fillStrong,
    Color? accent,
    Color? onAccent,
    Color? scrim,
    Color? success,
    Color? warning,
    Color? danger,
    Object? titleFontFamily = _keep,
  }) {
    return AppSkin(
      brightness: brightness ?? this.brightness,
      backgroundStyle: backgroundStyle ?? this.backgroundStyle,
      bgTop: bgTop ?? this.bgTop,
      bgBottom: bgBottom ?? this.bgBottom,
      auroraColors: auroraColors ?? this.auroraColors,
      surfaceMaterial: surfaceMaterial ?? this.surfaceMaterial,
      surface: surface ?? this.surface,
      surfacePill: surfacePill ?? this.surfacePill,
      surfaceBorder: surfaceBorder ?? this.surfaceBorder,
      surfaceShadow: surfaceShadow ?? this.surfaceShadow,
      surfaceHighlight: surfaceHighlight ?? this.surfaceHighlight,
      blurSigma: blurSigma ?? this.blurSigma,
      navBarFill: navBarFill ?? this.navBarFill,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textDisabled: textDisabled ?? this.textDisabled,
      divider: divider ?? this.divider,
      fillSubtle: fillSubtle ?? this.fillSubtle,
      fillStrong: fillStrong ?? this.fillStrong,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      scrim: scrim ?? this.scrim,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      titleFontFamily: identical(titleFontFamily, _keep)
          ? this.titleFontFamily
          : titleFontFamily as String?,
    );
  }

  @override
  AppSkin lerp(covariant AppSkin? other, double t) {
    if (other == null) return this;
    // 枚举、字体这类不能插值的值在中点切换
    final b = t < 0.5 ? this : other;
    Color c(Color a, Color z) => Color.lerp(a, z, t)!;
    return AppSkin(
      brightness: b.brightness,
      backgroundStyle: b.backgroundStyle,
      bgTop: c(bgTop, other.bgTop),
      bgBottom: c(bgBottom, other.bgBottom),
      auroraColors: auroraColors.length == other.auroraColors.length
          ? [
              for (var i = 0; i < auroraColors.length; i++)
                c(auroraColors[i], other.auroraColors[i]),
            ]
          : b.auroraColors,
      surfaceMaterial: b.surfaceMaterial,
      surface: c(surface, other.surface),
      surfacePill: c(surfacePill, other.surfacePill),
      surfaceBorder: c(surfaceBorder, other.surfaceBorder),
      surfaceShadow: c(surfaceShadow, other.surfaceShadow),
      surfaceHighlight: c(surfaceHighlight, other.surfaceHighlight),
      blurSigma: lerpDouble(blurSigma, other.blurSigma, t)!,
      navBarFill: c(navBarFill, other.navBarFill),
      textPrimary: c(textPrimary, other.textPrimary),
      textSecondary: c(textSecondary, other.textSecondary),
      textTertiary: c(textTertiary, other.textTertiary),
      textDisabled: c(textDisabled, other.textDisabled),
      divider: c(divider, other.divider),
      fillSubtle: c(fillSubtle, other.fillSubtle),
      fillStrong: c(fillStrong, other.fillStrong),
      accent: c(accent, other.accent),
      onAccent: c(onAccent, other.onAccent),
      scrim: c(scrim, other.scrim),
      success: c(success, other.success),
      warning: c(warning, other.warning),
      danger: c(danger, other.danger),
      titleFontFamily: b.titleFontFamily,
    );
  }
}

const Object _keep = Object();

extension SkinContext on BuildContext {
  /// 当前皮肤。
  ///
  /// 没挂 [AppSkin] 的 `Theme`（例如测试里直接用裸 `MaterialApp`）时回退到
  /// 默认皮肤的浅色（极光玻璃），不让组件因为缺主题扩展而崩。
  AppSkin get skin => Theme.of(this).extension<AppSkin>() ?? auroraLight;
}
