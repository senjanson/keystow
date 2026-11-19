import 'package:flutter/material.dart';

import '../app_skin.dart';

/// B 深夜保险库：近黑纯色底，实色卡片，靛蓝紫强调色。只有深色。

const vaultNightDark = AppSkin(
  brightness: Brightness.dark,
  backgroundStyle: SkinBackgroundStyle.plain,
  bgTop: Color(0xFF0D1015),
  bgBottom: Color(0xFF0D1015),
  surfaceMaterial: SkinSurfaceMaterial.solid,
  surface: Color(0xFF161A21),
  surfacePill: Color(0xFF1B2029),
  surfaceBorder: Color(0x1AFFFFFF),
  surfaceShadow: Color(0x66000000),
  surfaceHighlight: Color(0x00FFFFFF),
  blurSigma: 0,
  navBarFill: Color(0xFF161A21),
  textPrimary: Color(0xFFE6E9EF),
  textSecondary: Color(0xADE6E9EF),
  textTertiary: Color(0x80E6E9EF),
  textDisabled: Color(0x52E6E9EF),
  divider: Color(0x17FFFFFF),
  fillSubtle: Color(0x12FFFFFF),
  fillStrong: Color(0x2EFFFFFF),
  accent: Color(0xFF8B9BFF),
  onAccent: Color(0xFF0D1015),
  scrim: Color(0xA6000000),
  success: Color(0xFF5FD3A0),
  warning: Color(0xFFF2B661),
  danger: Color(0xFFFF7A7A),
);
