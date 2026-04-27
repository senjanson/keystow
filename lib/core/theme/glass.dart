import 'dart:ui';

import 'package:flutter/material.dart';

/// Liquid Glass 设计令牌与共享组件
///
/// 取自 design_handoff_password_vault/。所有页面共用同一套色板/间距/控件，
/// 避免散落在各 screen 文件里的重复实现。

// ── 色板 ───────────────────────────────────────────────────────────────

class GlassColors {
  GlassColors._();

  // 背景
  static const bgTop = Color(0xFFF5F5F7);
  static const bgBottom = Color(0xFFECECEE);

  // 主墨色
  static const ink = Color(0xFF111111);

  static const ink60 = Color(0x99000000);
  static const ink55 = Color(0x8C000000);
  static const ink50 = Color(0x80000000);
  static const ink45 = Color(0x73000000);
  static const ink40 = Color(0x66000000);
  static const ink35 = Color(0x59000000);
  static const ink30 = Color(0x4D000000);
  static const ink22 = Color(0x38000000);
  static const ink14 = Color(0x24000000);
  static const ink10 = Color(0x1A000000);
  static const ink08 = Color(0x14000000);
  static const ink06 = Color(0x0F000000);
  static const ink05 = Color(0x0D000000);

  // 玻璃材质
  static const glassFill = Color(0x8CFFFFFF); // 55%
  static const glassPillFill = Color(0x99FFFFFF); // 60%

  // 强度色
  static const ok = Color(0xFF3F7F65); // ≈ oklch(0.5 0.02 150)
  static const warn = Color(0xFFCB6940);
}

// ── 字体常量 ───────────────────────────────────────────────────────────

const String kMonoFamily = 'monospace';

// ── 常用半径 ───────────────────────────────────────────────────────────

const double kCardRadius = 16.0;
const double kPillRadius = 100.0;
const double kHPadding = 14.0;

// ── 渐变背景 ───────────────────────────────────────────────────────────

class GlassBackground extends StatelessWidget {
  final Widget child;
  const GlassBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [GlassColors.bgTop, GlassColors.bgBottom],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

// ── 玻璃药丸（带子内容） ───────────────────────────────────────────────

class GlassPill extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  const GlassPill({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(kPillRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Material(
          color: GlassColors.glassPillFill,
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              padding: padding ??
                  const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(kPillRadius),
                border: Border.all(color: GlassColors.ink08, width: 0.5),
              ),
              alignment: Alignment.center,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

// ── 玻璃图标药丸（圆角矩形 pill 内嵌 icon） ────────────────────────────

class GlassIconPill extends StatelessWidget {
  final IconData icon;
  final double iconSize;
  final VoidCallback? onTap;
  const GlassIconPill({
    super.key,
    required this.icon,
    this.iconSize = 17,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassPill(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Icon(icon, size: iconSize, color: GlassColors.ink60),
    );
  }
}

// ── 玻璃卡片 ───────────────────────────────────────────────────────────

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry? padding;
  const GlassCard({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.symmetric(horizontal: kHPadding),
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(kCardRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: GlassColors.glassFill,
              borderRadius: BorderRadius.circular(kCardRadius),
              border: Border.all(color: GlassColors.ink06, width: 0.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  offset: Offset(0, 1),
                  blurRadius: 2,
                ),
              ],
            ),
            child: padding == null
                ? child
                : Padding(padding: padding!, child: child),
          ),
        ),
      ),
    );
  }
}

// ── 大标题（"Vault · 密码库"风格） ────────────────────────────────────

class GlassLargeTitle extends StatelessWidget {
  final String en;
  final String cn;
  final String? subtitle;
  const GlassLargeTitle({
    super.key,
    required this.en,
    required this.cn,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              en,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.6,
                color: GlassColors.ink,
                height: 1.0,
              ),
            ),
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(
                cn,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: GlassColors.ink30,
                  height: 1.0,
                ),
              ),
            ),
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: const TextStyle(
              fontSize: 10.5,
              color: GlassColors.ink40,
              letterSpacing: 0.04,
              fontFamily: kMonoFamily,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ],
    );
  }
}

// ── 段落标题：UPPERCASE EN + cn ──────────────────────────────────────

class GlassSectionTitle extends StatelessWidget {
  final String en;
  final String? cn;
  const GlassSectionTitle({super.key, required this.en, this.cn});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding + 4, 18, kHPadding + 4, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            en.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: GlassColors.ink50,
              letterSpacing: 0.6,
            ),
          ),
          if (cn != null) ...[
            const SizedBox(width: 8),
            Text(
              cn!,
              style: const TextStyle(fontSize: 11, color: GlassColors.ink30),
            ),
          ],
        ],
      ),
    );
  }
}

// ── 设置/列表通用行 ──────────────────────────────────────────────────

/// 与 design_handoff/.../settings.jsx `SettingsRow` 对应：
/// 左侧 28 灰底圆角图标 + EN/CN 双行标题 + 可选 detail/toggle/chev + 行底细分割线
class GlassRow extends StatelessWidget {
  final IconData? icon;
  final Widget? customLeading;
  final String en;
  final String? cn;
  final String? detail;
  final Widget? trailing;
  final bool showChevron;
  final bool isLast;
  final VoidCallback? onTap;

  const GlassRow({
    super.key,
    this.icon,
    this.customLeading,
    required this.en,
    this.cn,
    this.detail,
    this.trailing,
    this.showChevron = false,
    this.isLast = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final leading = customLeading ??
        (icon != null
            ? Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: GlassColors.ink06,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(icon, size: 16, color: GlassColors.ink),
              )
            : null);

    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(
                  bottom: BorderSide(color: GlassColors.ink06, width: 0.5),
                ),
        ),
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            if (leading != null) ...[
              leading,
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    en,
                    style: const TextStyle(
                      fontSize: 14.5,
                      color: GlassColors.ink,
                      letterSpacing: -0.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (cn != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      cn!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: GlassColors.ink35,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            if (detail != null) ...[
              const SizedBox(width: 8),
              Text(
                detail!,
                style: const TextStyle(
                  fontSize: 12,
                  color: GlassColors.ink45,
                  fontFamily: kMonoFamily,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
            if (showChevron) ...[
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: GlassColors.ink22,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── 玻璃风开关（黑底白滑块） ──────────────────────────────────────────

class GlassSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  const GlassSwitch({super.key, required this.value, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        width: 46,
        height: 28,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: value ? GlassColors.ink : GlassColors.ink14,
          borderRadius: BorderRadius.circular(kPillRadius),
        ),
        child: Stack(
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeInOut,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(kPillRadius),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x26000000),
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
