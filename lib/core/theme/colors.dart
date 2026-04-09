import 'package:flutter/material.dart';

class _ColorPalette {
  final Color background;
  final Color surface;
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color onSecondary;
  final Color onSurface;
  final Color error;
  final Color divider;

  const _ColorPalette({
    required this.background,
    required this.surface,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.onSurface,
    required this.error,
    required this.divider,
  });
}

class AppColors {
  AppColors._();

  static const light = _ColorPalette(
    background: Color(0xFFF2F2F7),
    surface: Color(0xFFFFFFFF),
    primary: Color(0xFF007AFF),
    onPrimary: Colors.white,
    secondary: Color(0xFF34C759),
    onSecondary: Colors.white,
    onSurface: Color(0xFF1C1C1E),
    error: Color(0xFFFF3B30),
    divider: Color(0xFFE5E5EA),
  );

  static const dark = _ColorPalette(
    background: Color(0xFF000000),
    surface: Color(0xFF1C1C1E),
    primary: Color(0xFF0A84FF),
    onPrimary: Colors.white,
    secondary: Color(0xFF30D158),
    onSecondary: Colors.white,
    onSurface: Color(0xFFFFFFFF),
    error: Color(0xFFFF453A),
    divider: Color(0xFF38383A),
  );

  // 密码强度颜色
  static const strengthWeak = Color(0xFFFF3B30);
  static const strengthFair = Color(0xFFFF9500);
  static const strengthStrong = Color(0xFF34C759);
  static const strengthVeryStrong = Color(0xFF30D158);
}
