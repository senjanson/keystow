import 'dart:async';
import 'dart:io' show File, Platform;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/security/auto_lock_hold.dart';
import '../../../core/theme/glass.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/brand_icons.dart';
import '../data/icon_storage.dart';
import '../domain/vault_item_model.dart';
import 'widgets/vault_item_icon.dart'
    show brandIconPlateBuilder, brandIconPlateColor, iconCacheExtent;

class IconPickResult {
  final VaultIconType iconType;
  final String? iconValue;

  const IconPickResult({required this.iconType, this.iconValue});
}

Future<IconPickResult?> showIconPicker(
  BuildContext context, {
  required VaultIconType currentType,
  required String? currentValue,
}) {
  return showModalBottomSheet<IconPickResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _IconPickerSheet(
      currentType: currentType,
      currentValue: currentValue,
    ),
  );
}

enum _Tab { brands, upload }

class _IconPickerSheet extends StatefulWidget {
  final VaultIconType currentType;
  final String? currentValue;

  const _IconPickerSheet({
    required this.currentType,
    required this.currentValue,
  });

  @override
  State<_IconPickerSheet> createState() => _IconPickerSheetState();
}

class _IconPickerSheetState extends State<_IconPickerSheet> {
  late _Tab _tab;
  final _searchCtrl = TextEditingController();
  String _query = '';
  bool _uploading = false;
  bool _picking = false;

  // pending selection（可在按 Done 时一次性提交）
  late VaultIconType _pendingType;
  late String? _pendingValue;

  // 本次打开期间存到磁盘的图标。文件名只有通过 Done 的返回值才会进入条目，
  // 所以这里面除了被选中的那个，都不可能被任何条目引用，关闭时可以放心删。
  final _savedThisSession = <String>{};
  String? _committedFilename;

  @override
  void initState() {
    super.initState();
    _tab =
        widget.currentType == VaultIconType.custom ? _Tab.upload : _Tab.brands;
    _pendingType = widget.currentType;
    _pendingValue = widget.currentValue;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    for (final filename in _savedThisSession) {
      if (filename != _committedFilename) {
        IconStorage.delete(filename).ignore();
      }
    }
    super.dispose();
  }

  List<BrandIconInfo> _filteredFor(AppLocalizations loc) {
    if (_query.isEmpty) return kBrandIcons;
    final q = _query.toLowerCase();
    return kBrandIcons
        .where((b) =>
            b.label.toLowerCase().contains(q) ||
            b.key.contains(q) ||
            _brandCategoryLabel(loc, b.category).toLowerCase().contains(q))
        .toList();
  }

  String _brandCategoryLabel(AppLocalizations loc, BrandCategory cat) =>
      switch (cat) {
        BrandCategory.popular => loc.brandCatPopular,
        BrandCategory.cnSocial => loc.brandCatCnSocial,
        BrandCategory.cnShopping => loc.brandCatCnShopping,
        BrandCategory.cnFinance => loc.brandCatCnFinance,
        BrandCategory.globalTech => loc.brandCatGlobalTech,
        BrandCategory.globalSocial => loc.brandCatGlobalSocial,
        BrandCategory.globalFinance => loc.brandCatGlobalFinance,
        BrandCategory.cloud => loc.brandCatCloud,
        BrandCategory.email => loc.brandCatEmail,
        BrandCategory.gaming => loc.brandCatGaming,
        BrandCategory.security => loc.brandCatSecurity,
      };

  Future<void> _pickFromGallery() async {
    // 相册打开前连点第二下，原生层会报错（already_active），弹出“上传失败”
    if (_picking) return;
    _picking = true;
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    String? pickedPath;
    String? croppedPath;
    try {
      final picked = await AutoLockHold.during(
        () => ImagePicker().pickImage(source: ImageSource.gallery),
      );
      pickedPath = picked?.path;
      if (picked == null || !mounted) return;

      var readBytes = picked.readAsBytes;
      // image_cropper 没有 macOS 实现，调用只会报 MissingPlugin；
      // 跳过也不影响结果，saveImage 会居中裁成正方形
      if (!Platform.isMacOS) {
        final cropped = await AutoLockHold.during(
          () => ImageCropper().cropImage(
            sourcePath: picked.path,
            // 最终只存 256x256。不限的话裁出来还是原图分辨率，saveImage 在界面线程
            // 解码几千万像素的图会卡住好几秒，低内存设备可能被系统杀掉
            maxWidth: 1024,
            maxHeight: 1024,
            aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
            uiSettings: [
              // TOCropViewController 没有颜色参数，iOS 裁剪页固定是系统深色界面
              IOSUiSettings(
                title: loc.vaultIconCropTitle,
                aspectRatioLockEnabled: true,
                aspectRatioPickerButtonHidden: true,
                rotateButtonsHidden: true,
                resetButtonHidden: true,
              ),
              AndroidUiSettings(
                toolbarTitle: loc.vaultIconCropTitle,
                lockAspectRatio: true,
                hideBottomControls: false,
                // 工具栏、背景、控件跟皮肤；状态栏和导航栏图标随明暗切换
                toolbarColor: skin.bgTop,
                toolbarWidgetColor: skin.textPrimary,
                backgroundColor: skin.bgTop,
                activeControlsWidgetColor: skin.accent,
                statusBarLight: !skin.isDark,
                navBarLight: !skin.isDark,
              ),
            ],
          ),
        );
        croppedPath = cropped?.path;
        if (cropped == null || !mounted) return;
        readBytes = cropped.readAsBytes;
      }

      setState(() => _uploading = true);
      final bytes = await readBytes();
      final filename = '${DateTime.now().millisecondsSinceEpoch}.png';
      _savedThisSession.add(filename);
      await IconStorage.saveImage(Uint8List.fromList(bytes), filename);
      if (mounted) {
        setState(() {
          _pendingType = VaultIconType.custom;
          _pendingValue = filename;
        });
      } else {
        // 保存期间弹窗已关闭，dispose 时文件还没写完，这里补删
        IconStorage.delete(filename).ignore();
      }
    } catch (e) {
      debugPrint('Icon pick failed: $e');
      if (mounted) {
        // PlatformException 的 toString 带整段原生堆栈，不适合展示
        final detail =
            e is PlatformException ? (e.message ?? e.code) : e.toString();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(loc.vaultIconUploadError(detail))),
        );
      }
    } finally {
      _picking = false;
      _deleteTempFile(pickedPath);
      _deleteTempFile(croppedPath);
      if (mounted) setState(() => _uploading = false);
    }
  }

  /// 删 image_picker / image_cropper 留下的临时副本。
  ///
  /// 只在移动端删：桌面端（本项目有 macOS）的 picker 返回的是用户的原文件。
  void _deleteTempFile(String? path) {
    if (path == null || !(Platform.isIOS || Platform.isAndroid)) return;
    File(path).delete().ignore();
  }

  void _done() {
    if (_pendingType == VaultIconType.custom) {
      _committedFilename = _pendingValue;
    }
    Navigator.pop(
      context,
      IconPickResult(iconType: _pendingType, iconValue: _pendingValue),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final mq = MediaQuery.of(context);
    final h = mq.size.height * 0.86;
    final skin = context.skin;

    return Container(
      height: h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [skin.bgTop, skin.bgBottom],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: Column(
        children: [
          // 抓手
          Container(
            margin: const EdgeInsets.only(top: 8, bottom: 4),
            width: 38,
            height: 5,
            decoration: BoxDecoration(
              color: skin.fillStrong,
              borderRadius: BorderRadius.circular(100),
            ),
          ),

          // 顶栏：Cancel / 标题 / Done
          Padding(
            padding: const EdgeInsets.fromLTRB(kHPadding, 6, kHPadding, 6),
            child: Row(
              children: [
                GlassPill(
                  onTap: () => Navigator.pop(context),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    loc.commonCancel,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: skin.textSecondary,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  loc.vaultIconTitle,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: skin.textPrimary,
                  ),
                ),
                const Spacer(),
                _DonePill(label: loc.commonDone, onTap: _done),
              ],
            ),
          ),

          // 搜索框（仅 Brands tab 显示）
          if (_tab == _Tab.brands)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: skin.fillSubtle,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search_rounded,
                        size: 16, color: skin.textTertiary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Center(
                        child: TextField(
                          controller: _searchCtrl,
                          style: TextStyle(
                            fontSize: 13,
                            color: skin.textPrimary,
                            height: 1.0,
                          ),
                          decoration: InputDecoration(
                            filled: false,
                            fillColor: Colors.transparent,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            isDense: true,
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 4),
                            hintText: loc.vaultIconSearchHint,
                            hintStyle: TextStyle(
                              color: skin.textTertiary,
                              fontSize: 13,
                              height: 1.0,
                            ),
                          ),
                          onChanged: (v) => setState(() => _query = v.trim()),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Tab segment
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
            child: _TabSegment(
              value: _tab,
              onChanged: (t) => setState(() => _tab = t),
            ),
          ),

          // 内容
          Expanded(
            child: _tab == _Tab.brands
                ? _buildBrandsTab(loc)
                : _buildUploadTab(loc),
          ),

          // 底部"恢复默认"
          if (_pendingType != VaultIconType.auto)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
                child: GestureDetector(
                  onTap: () => setState(() {
                    _pendingType = VaultIconType.auto;
                    _pendingValue = null;
                  }),
                  child: Text(
                    loc.vaultIconResetToAuto,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: skin.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBrandsTab(AppLocalizations loc) {
    final filtered = _filteredFor(loc);
    final skin = context.skin;
    final Map<BrandCategory, List<BrandIconInfo>> grouped = {};
    for (final b in filtered) {
      grouped.putIfAbsent(b.category, () => []).add(b);
    }

    if (filtered.isEmpty) {
      return Center(
        child: Text(
          loc.vaultIconNoMatch,
          style: TextStyle(color: skin.textTertiary),
        ),
      );
    }

    // 按 kBrandIconCategoryOrder 顺序输出（避免 Map 迭代顺序依赖插入顺序导致
    // 搜索结果分组顺序看起来乱）
    final orderedCategories = [
      for (final c in kBrandIconCategoryOrder)
        if (grouped.containsKey(c)) c,
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
      children: [
        for (final cat in orderedCategories) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
            child: Text(
              _brandCategoryLabel(loc, cat).toUpperCase(),
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: skin.textTertiary,
                letterSpacing: 0.6,
              ),
            ),
          ),
          GlassCard(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.all(12),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemCount: grouped[cat]!.length,
              itemBuilder: (_, i) {
                final brand = grouped[cat]![i];
                final selected = _pendingType == VaultIconType.preset &&
                    _pendingValue == brand.key;
                return _BrandCell(
                  brand: brand,
                  selected: selected,
                  onTap: () => setState(() {
                    _pendingType = VaultIconType.preset;
                    _pendingValue = brand.key;
                  }),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildUploadTab(AppLocalizations loc) {
    final skin = context.skin;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_pendingType == VaultIconType.custom &&
              _pendingValue != null) ...[
            Text(
              loc.vaultIconCurrentLabel,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: skin.textTertiary,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 12),
            FutureBuilder<dynamic>(
              future: IconStorage.getFile(_pendingValue!),
              builder: (ctx, snap) {
                if (snap.hasData) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(
                      snap.data!,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    ),
                  );
                }
                return const SizedBox(width: 80, height: 80);
              },
            ),
            const SizedBox(height: 24),
          ],
          Icon(
            Icons.photo_library_outlined,
            size: 48,
            color: skin.textDisabled,
          ),
          const SizedBox(height: 16),
          Text(
            loc.vaultIconPickFromGallery,
            style: TextStyle(
              fontSize: 14,
              color: skin.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            loc.vaultIconAutoCrop,
            style: TextStyle(fontSize: 11, color: skin.textTertiary),
          ),
          const SizedBox(height: 24),
          _uploading
              ? SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: skin.textPrimary,
                  ),
                )
              : GestureDetector(
                  onTap: _pickFromGallery,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: skin.accent,
                      borderRadius: BorderRadius.circular(kPillRadius),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.photo_outlined,
                            size: 16, color: skin.onAccent),
                        const SizedBox(width: 8),
                        Text(
                          loc.vaultIconSelectButton,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: skin.onAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class _TabSegment extends StatelessWidget {
  final _Tab value;
  final ValueChanged<_Tab> onChanged;

  const _TabSegment({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final items = <(_Tab, String)>[
      (_Tab.brands, loc.vaultIconTabBrands),
      (_Tab.upload, loc.vaultIconTabUpload),
    ];
    final skin = context.skin;
    // 选中格：药丸底叠在背景上，深色皮肤下不会是刺眼的白块
    final selectedFill = Color.alphaBlend(skin.surfacePill, skin.bgTop);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: skin.fillSubtle,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          for (final (t, label) in items)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(t),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: value == t ? selectedFill : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: value == t
                        ? [
                            BoxShadow(
                              color: skin.surfaceShadow,
                              blurRadius: 2,
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: value == t ? skin.textPrimary : skin.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BrandCell extends StatelessWidget {
  final BrandIconInfo brand;
  final bool selected;
  final VoidCallback onTap;

  const _BrandCell({
    required this.brand,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  brand.assetPath,
                  width: 46,
                  height: 46,
                  cacheWidth: iconCacheExtent(context, 46),
                  fit: BoxFit.cover,
                  // 深色皮肤下和条目图标一样垫浅色底，透明底的深色标志才看得见
                  frameBuilder:
                      brandIconPlateBuilder(brandIconPlateColor(skin)),
                  errorBuilder: (_, __, ___) => Container(
                    width: 46,
                    height: 46,
                    color: skin.fillSubtle,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.image_outlined,
                      size: 22,
                      color: skin.textDisabled,
                    ),
                  ),
                ),
              ),
              if (selected)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: skin.accent, width: 2),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            brand.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              color: selected ? skin.textPrimary : skin.textSecondary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _DonePill extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _DonePill({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(kPillRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            constraints: const BoxConstraints(minWidth: 56, minHeight: 32),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: skin.accent,
              borderRadius: BorderRadius.circular(kPillRadius),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: skin.onAccent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
