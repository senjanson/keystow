import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/screen_adapter.dart';
import '../../domain/vault_item_model.dart';

/// 图标按显示尺寸解码时用的像素宽度：逻辑尺寸 × 实际渲染用的像素比。
///
/// App 用 [ScreenAdapter] 按屏宽缩放界面，真正的像素比是系统的乘以缩放系数，
/// 只用系统的会解码得偏小、显示发糊。
int iconCacheExtent(BuildContext context, double size) {
  final view = View.of(context);
  final systemDpr = view.devicePixelRatio;
  final dpr = systemDpr <= 0
      ? 1.0
      : systemDpr * ScreenAdapter.scaleFor(view.physicalSize.width / systemDpr);
  return (size * dpr).ceil().clamp(1, 1024);
}

/// 缓存 custom_icons 目录路径，避免每次重复异步
final _customIconBasePath = StateProvider<String?>((ref) => null);

/// 通用图标 Widget，根据 iconType 自动渲染：
/// - auto   → 按条目类型显示 Material 图标
/// - preset → 加载 assets/icons/brands/{iconValue}.png
/// - custom → 加载 app support dir/custom_icons/{iconValue}
class VaultItemIcon extends ConsumerWidget {
  final VaultIconType iconType;
  final String? iconValue;
  final VaultItemType itemType;
  final double size;

  const VaultItemIcon({
    super.key,
    required this.iconType,
    required this.iconValue,
    required this.itemType,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;
    final radius = size * 0.25;

    Widget content;

    switch (iconType) {
      case VaultIconType.preset:
        final key = iconValue;
        if (key != null && key.isNotEmpty) {
          content = ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Image.asset(
              'assets/icons/brands/$key.png',
              width: size,
              height: size,
              // 按显示尺寸解码：原图解码出来比显示的大好几倍，列表里几十个很占内存
              cacheWidth: iconCacheExtent(context, size),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _fallback(colors, radius),
            ),
          );
          break;
        }
        content = _fallback(colors, radius);

      case VaultIconType.custom:
        final filename = iconValue;
        if (filename != null && filename.isNotEmpty) {
          content = _CustomIconWidget(
            filename: filename,
            size: size,
            radius: radius,
            fallback: _fallback(colors, radius),
            ref: ref,
          );
          break;
        }
        content = _fallback(colors, radius);

      case VaultIconType.auto:
        content = _fallback(colors, radius);
    }

    return SizedBox(width: size, height: size, child: content);
  }

  Widget _fallback(dynamic colors, double radius) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(_typeIcon(), color: colors.primary, size: size * 0.5),
    );
  }

  IconData _typeIcon() {
    switch (itemType) {
      case VaultItemType.login:
        return Icons.language_outlined;
      case VaultItemType.card:
        return Icons.credit_card_outlined;
      case VaultItemType.identity:
        return Icons.person_outline;
      case VaultItemType.secureNote:
        return Icons.note_outlined;
    }
  }
}

class _CustomIconWidget extends StatefulWidget {
  final String filename;
  final double size;
  final double radius;
  final Widget fallback;
  final WidgetRef ref;

  const _CustomIconWidget({
    required this.filename,
    required this.size,
    required this.radius,
    required this.fallback,
    required this.ref,
  });

  @override
  State<_CustomIconWidget> createState() => _CustomIconWidgetState();
}

class _CustomIconWidgetState extends State<_CustomIconWidget> {
  File? _file;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(_CustomIconWidget old) {
    super.didUpdateWidget(old);
    if (old.filename != widget.filename) _resolve();
  }

  Future<void> _resolve() async {
    // 先尝试已缓存的路径
    var base = widget.ref.read(_customIconBasePath);
    if (base == null) {
      final dir = await getApplicationSupportDirectory();
      base = p.join(dir.path, 'custom_icons');
      if (mounted) widget.ref.read(_customIconBasePath.notifier).state = base;
    }
    final file = File(p.join(base, widget.filename));
    if (mounted) setState(() => _file = file);
  }

  @override
  Widget build(BuildContext context) {
    final file = _file;
    if (file == null) return widget.fallback;
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: Image.file(
        file,
        width: widget.size,
        height: widget.size,
        cacheWidth: iconCacheExtent(context, widget.size),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => widget.fallback,
      ),
    );
  }
}
