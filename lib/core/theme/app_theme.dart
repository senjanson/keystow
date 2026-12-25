import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_skin.dart';
import 'app_text.dart';

/// 按皮肤生成 [ThemeData]。
///
/// 页面自己画的控件一律从 `context.skin` 取色；这里负责 Material 自带的控件
/// （TextField 光标和选区、SnackBar、对话框、进度圈、开关、滑块、ListTile 等）
/// 在浅色和深色下也看得清。
class AppTheme {
  AppTheme._();

  /// [family] 是正文字体，俄语、越南语界面传 [kCyrVietFamily]（见 [uiFamilyFor]）。
  static ThemeData fromSkin(AppSkin skin, {String family = kUiFamily}) {
    final brightness = skin.brightness;
    final isDark = skin.isDark;
    final surface = skin.surfaceOpaque;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: skin.accent,
      onPrimary: skin.onAccent,
      secondary: skin.accent,
      onSecondary: skin.onAccent,
      error: skin.danger,
      onError: skin.onAccent,
      surface: surface,
      onSurface: skin.textPrimary,
      onSurfaceVariant: skin.textSecondary,
      outline: skin.surfaceBorder,
      outlineVariant: skin.divider,
      inverseSurface: skin.textPrimary,
      onInverseSurface: skin.bg,
      inversePrimary: skin.accent,
      surfaceTint: Colors.transparent,
      scrim: skin.scrim,
      shadow: skin.surfaceShadow,
    );

    // Material 给小字加了字距，中文和 Figtree 都不需要，清成 0
    TextTheme tight(TextTheme t) => t.apply(letterSpacingFactor: 0);
    final typography = Typography.material2021(
      englishLike: tight(Typography.englishLike2021),
      dense: tight(Typography.dense2021),
      tall: tight(Typography.tall2021),
    );
    final baseText = (isDark ? typography.white : typography.black).apply(
      fontFamily: family,
      bodyColor: skin.textPrimary,
      displayColor: skin.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: family,
      colorScheme: colorScheme,
      extensions: <ThemeExtension<dynamic>>[skin],
      scaffoldBackgroundColor: skin.bg,
      canvasColor: surface,
      dividerColor: skin.divider,
      typography: typography,
      textTheme: baseText,
      iconTheme: IconThemeData(color: skin.textSecondary),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: skin.accent,
        selectionColor: skin.accent.withValues(alpha: 0.28),
        selectionHandleColor: skin.accent,
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: skin.accent,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: skin.bg,
        foregroundColor: skin.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: overlayStyleFor(skin),
        titleTextStyle: TextStyle(
          color: skin.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        barrierColor: skin.scrim,
        titleTextStyle: TextStyle(
          color: skin.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
        contentTextStyle: TextStyle(color: skin.textSecondary, fontSize: 14),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        modalBackgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: skin.scrim,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: skin.textPrimary,
        contentTextStyle: TextStyle(
          fontFamily: family,
          color: skin.bg,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        // 底色是反色（浅色模式深底、深色模式浅底），朱红也要反着取
        actionTextColor:
            isDark ? const Color(0xFFB3230C) : const Color(0xFFFF8A73),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: skin.accent,
        linearTrackColor: skin.fillSubtle,
        circularTrackColor: Colors.transparent,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? skin.accent
              : skin.fillStrong,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: skin.accent,
        inactiveTrackColor: skin.fillStrong,
        thumbColor: skin.accent,
        overlayColor: skin.accent.withValues(alpha: 0.12),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? skin.accent
              : Colors.transparent,
        ),
        checkColor: WidgetStatePropertyAll(skin.onAccent),
        side: BorderSide(color: skin.textTertiary, width: 1.5),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? skin.accent
              : skin.textTertiary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: TextStyle(color: skin.textTertiary),
        labelStyle: TextStyle(color: skin.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: skin.accent,
          foregroundColor: skin.onAccent,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: skin.accentText),
      ),
      dividerTheme: DividerThemeData(
        color: skin.divider,
        thickness: 0.5,
        space: 0,
      ),
      listTileTheme: ListTileThemeData(
        tileColor: Colors.transparent,
        textColor: skin.textPrimary,
        iconColor: skin.textSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        textStyle: TextStyle(color: skin.textPrimary),
      ),
    );
  }

  /// 状态栏和系统导航栏的图标颜色跟皮肤明暗走。
  ///
  /// Android 看 `statusBarIconBrightness`（图标本身的颜色），
  /// iOS 看 `statusBarBrightness`（背景的明暗，系统据此选反色图标），两个都要设。
  static SystemUiOverlayStyle overlayStyleFor(AppSkin skin) {
    final dark = skin.isDark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness:
          dark ? Brightness.light : Brightness.dark,
      systemNavigationBarDividerColor: Colors.transparent,
    );
  }
}
