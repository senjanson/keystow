import 'package:flutter/material.dart';

import '../app_skin.dart';

/// C 极光玻璃（默认皮肤）：渐变底 + 柔和彩色光斑，毛玻璃卡片带顶部高光，靛蓝强调色。

const auroraLight = AppSkin(
  brightness: Brightness.light,
  backgroundStyle: SkinBackgroundStyle.aurora,
  bgTop: Color(0xFFF3F4FA),
  bgBottom: Color(0xFFE9EBF5),
  auroraColors: [
    Color(0x66A5B4FC), // 靛蓝
    Color(0x4DF9A8D4), // 粉
    Color(0x4467E8F9), // 青
  ],
  surfaceMaterial: SkinSurfaceMaterial.glass,
  surface: Color(0x99FFFFFF),
  surfacePill: Color(0xA6FFFFFF),
  surfaceBorder: Color(0x120F172A),
  surfaceShadow: Color(0x0F1E1B4B),
  surfaceHighlight: Color(0x59FFFFFF),
  blurSigma: 20,
  navBarFill: Color(0xCCFFFFFF),
  textPrimary: Color(0xFF111827),
  textSecondary: Color(0xA30F172A),
  textTertiary: Color(0x7A0F172A),
  textDisabled: Color(0x4D0F172A),
  divider: Color(0x120F172A),
  fillSubtle: Color(0x0F0F172A),
  fillStrong: Color(0x240F172A),
  accent: Color(0xFF4F46E5),
  onAccent: Color(0xFFFFFFFF),
  scrim: Color(0x520F172A),
  success: Color(0xFF2F8A5F),
  warning: Color(0xFFD97706),
  danger: Color(0xFFDC2626),
);

const auroraDark = AppSkin(
  brightness: Brightness.dark,
  backgroundStyle: SkinBackgroundStyle.aurora,
  bgTop: Color(0xFF0B1020),
  bgBottom: Color(0xFF111733),
  auroraColors: [
    Color(0x734F46E5), // 靛蓝
    Color(0x4D9333EA), // 紫
    Color(0x470891B2), // 青
  ],
  surfaceMaterial: SkinSurfaceMaterial.glass,
  surface: Color(0x99161C30),
  surfacePill: Color(0xB31B2238),
  surfaceBorder: Color(0x1FFFFFFF),
  surfaceShadow: Color(0x66000000),
  surfaceHighlight: Color(0x14FFFFFF),
  blurSigma: 24,
  navBarFill: Color(0xD9161C30),
  textPrimary: Color(0xFFF1F5F9),
  textSecondary: Color(0xB3F1F5F9),
  textTertiary: Color(0x85F1F5F9),
  textDisabled: Color(0x57F1F5F9),
  divider: Color(0x1FFFFFFF),
  fillSubtle: Color(0x17FFFFFF),
  fillStrong: Color(0x33FFFFFF),
  accent: Color(0xFF818CF8),
  onAccent: Color(0xFF0B1020),
  scrim: Color(0x99000000),
  success: Color(0xFF4ADE80),
  warning: Color(0xFFFBBF24),
  danger: Color(0xFFF87171),
);
