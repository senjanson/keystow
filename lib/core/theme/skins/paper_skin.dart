import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../app_skin.dart';

/// A 暖调纸感：暖白纯色底，实色白卡片轻阴影（不模糊），墨绿强调色。
/// 大标题在 iOS 上用系统宋体，Android 没有自带中文衬线体，用默认字体。

/// iOS 系统宋体的字体名。设备上没有时 Flutter 会回退到系统默认字体。
const kPaperTitleFontIos = 'Songti SC';

String? get _paperTitleFont =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS
        ? kPaperTitleFontIos
        : null;

AppSkin get paperLight => AppSkin(
      brightness: Brightness.light,
      backgroundStyle: SkinBackgroundStyle.plain,
      bgTop: const Color(0xFFF6F3EE),
      bgBottom: const Color(0xFFF6F3EE),
      surfaceMaterial: SkinSurfaceMaterial.solid,
      surface: const Color(0xFFFFFFFF),
      surfacePill: const Color(0xFFFFFDF9),
      surfaceBorder: const Color(0x1A3D2E1F),
      surfaceShadow: const Color(0x123D2E1F),
      surfaceHighlight: const Color(0x00FFFFFF),
      blurSigma: 0,
      navBarFill: const Color(0xFFFFFFFF),
      textPrimary: const Color(0xFF1F1B16),
      textSecondary: const Color(0x9E1F1B16),
      textTertiary: const Color(0x781F1B16),
      textDisabled: const Color(0x4D1F1B16),
      divider: const Color(0x141F1B16),
      fillSubtle: const Color(0x0F1F1B16),
      fillStrong: const Color(0x261F1B16),
      accent: const Color(0xFF2F6B57),
      onAccent: const Color(0xFFFFFFFF),
      scrim: const Color(0x521F1B16),
      success: const Color(0xFF3F7F4F),
      warning: const Color(0xFFB7791F),
      danger: const Color(0xFFC0392B),
      titleFontFamily: _paperTitleFont,
    );

AppSkin get paperDark => AppSkin(
      brightness: Brightness.dark,
      backgroundStyle: SkinBackgroundStyle.plain,
      bgTop: const Color(0xFF1A1814),
      bgBottom: const Color(0xFF1A1814),
      surfaceMaterial: SkinSurfaceMaterial.solid,
      surface: const Color(0xFF24211C),
      surfacePill: const Color(0xFF2B2822),
      surfaceBorder: const Color(0x24F6F3EE),
      surfaceShadow: const Color(0x40000000),
      surfaceHighlight: const Color(0x00FFFFFF),
      blurSigma: 0,
      navBarFill: const Color(0xFF24211C),
      textPrimary: const Color(0xFFEDE8E0),
      textSecondary: const Color(0xB3EDE8E0),
      textTertiary: const Color(0x85EDE8E0),
      textDisabled: const Color(0x57EDE8E0),
      divider: const Color(0x1FEDE8E0),
      fillSubtle: const Color(0x14EDE8E0),
      fillStrong: const Color(0x33EDE8E0),
      accent: const Color(0xFF6FB39A),
      onAccent: const Color(0xFF10201A),
      scrim: const Color(0x99000000),
      success: const Color(0xFF7BC29A),
      warning: const Color(0xFFE0A955),
      danger: const Color(0xFFE57368),
      titleFontFamily: _paperTitleFont,
    );
