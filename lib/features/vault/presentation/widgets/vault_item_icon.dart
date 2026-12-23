import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../../core/theme/app_skin.dart';
import '../../../../core/theme/keys/key_palette.dart';
import '../../../../core/theme/screen_adapter.dart';
import '../../data/icon_storage.dart';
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
      : systemDpr * ScreenAdapter.scaleForSize(view.physicalSize / systemDpr);
  return (size * dpr).ceil().clamp(1, 1024);
}

/// 用户上传的图标在深色皮肤下垫的浅色圆角底板颜色，浅色皮肤返回 null。
///
/// 透明底的深色图放在深色背景上会看不见。内置品牌图标都是不透明的整张图，不垫：
/// 底板会从圆角的抗锯齿边缘透出来，成了一圈白边。颜色从皮肤的主文字色（深色皮肤下是近白）推出来，略压暗一点不刺眼。
Color? brandIconPlateColor(AppSkin skin) => skin.isDark
    ? Color.alphaBlend(
        skin.textPrimary.withValues(alpha: 0.9),
        skin.surfaceOpaque,
      )
    : null;

/// 给 [Image] 的 frameBuilder 用：图片底下垫 [plate]。加载失败时 Image 走 errorBuilder，
/// 不经过 frameBuilder，回退图标不会被垫底。
ImageFrameBuilder? brandIconPlateBuilder(Color? plate) => plate == null
    ? null
    : (context, child, frame, wasSynchronouslyLoaded) => ColoredBox(
          key: VaultItemIcon.plateKey,
          color: plate,
          child: child,
        );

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

  /// 没有图片时回退图标用的颜色，一般传条目那把钥匙的配色；不传用中性灰底
  final KeyPalette? palette;

  const VaultItemIcon({
    super.key,
    required this.iconType,
    required this.iconValue,
    required this.itemType,
    this.size = 40,
    this.palette,
  });

  /// 深色皮肤下品牌图片底板的 key，测试用
  static const plateKey = ValueKey('vaultItemIconPlate');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skin = context.skin;
    final plate = brandIconPlateColor(skin);
    final radius = size * 0.3;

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
              filterQuality: FilterQuality.medium,
              errorBuilder: (_, __, ___) => _fallback(skin, radius),
            ),
          );
          break;
        }
        content = _fallback(skin, radius);

      case VaultIconType.custom:
        final filename = iconValue;
        if (filename != null && filename.isNotEmpty) {
          content = _CustomIconWidget(
            filename: filename,
            size: size,
            radius: radius,
            plate: plate,
            fallback: _fallback(skin, radius),
            ref: ref,
          );
          break;
        }
        content = _fallback(skin, radius);

      case VaultIconType.auto:
        content = _fallback(skin, radius);
    }

    // 白底图标放在浅色页面上看不出边，压一圈很淡的描边。深浅色都用黑色：
    // 白色描边压在彩色图标上会变成一圈白边
    return Container(
      width: size,
      height: size,
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: const Color(0x0F000000)),
      ),
      child: content,
    );
  }

  Widget _fallback(AppSkin skin, double radius) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: palette?.ground ?? skin.fillSubtle,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(
        _typeIcon(),
        color: palette?.ink ?? skin.textPrimary,
        size: size * 0.5,
      ),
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
  final Color? plate;
  final Widget fallback;
  final WidgetRef ref;

  const _CustomIconWidget({
    required this.filename,
    required this.size,
    required this.radius,
    required this.plate,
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
      base = await IconStorage.baseDirectoryPath();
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
      // 底板和图片先合成一层再裁圆角，边缘才不会透出底板的浅色
      clipBehavior: widget.plate == null
          ? Clip.antiAlias
          : Clip.antiAliasWithSaveLayer,
      child: Image.file(
        file,
        width: widget.size,
        height: widget.size,
        cacheWidth: iconCacheExtent(context, widget.size),
        fit: BoxFit.cover,
        frameBuilder: brandIconPlateBuilder(widget.plate),
        errorBuilder: (_, __, ___) => widget.fallback,
      ),
    );
  }
}
