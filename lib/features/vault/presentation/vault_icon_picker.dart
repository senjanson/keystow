import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/glass.dart';
import '../data/brand_icons.dart';
import '../data/icon_storage.dart';
import '../domain/vault_item_model.dart';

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

  // pending selection（可在按 Done 时一次性提交）
  late VaultIconType _pendingType;
  late String? _pendingValue;

  @override
  void initState() {
    super.initState();
    _tab = widget.currentType == VaultIconType.custom
        ? _Tab.upload
        : _Tab.brands;
    _pendingType = widget.currentType;
    _pendingValue = widget.currentValue;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<BrandIconInfo> get _filtered {
    if (_query.isEmpty) return kBrandIcons;
    final q = _query.toLowerCase();
    return kBrandIcons
        .where((b) =>
            b.label.toLowerCase().contains(q) ||
            b.key.contains(q) ||
            b.category.contains(q))
        .toList();
  }

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;

    final cropped = await ImageCropper().cropImage(
      sourcePath: picked.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      uiSettings: [
        IOSUiSettings(
          title: '裁剪图标',
          aspectRatioLockEnabled: true,
          aspectRatioPickerButtonHidden: true,
          rotateButtonsHidden: true,
          resetButtonHidden: true,
        ),
        AndroidUiSettings(
          toolbarTitle: '裁剪图标',
          lockAspectRatio: true,
          hideBottomControls: false,
        ),
      ],
    );
    if (cropped == null || !mounted) return;

    setState(() => _uploading = true);
    try {
      final bytes = await cropped.readAsBytes();
      final filename = '${DateTime.now().millisecondsSinceEpoch}.png';
      await IconStorage.saveImage(Uint8List.fromList(bytes), filename);
      if (mounted) {
        setState(() {
          _pendingType = VaultIconType.custom;
          _pendingValue = filename;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('图片处理失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  void _done() {
    Navigator.pop(
      context,
      IconPickResult(iconType: _pendingType, iconValue: _pendingValue),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final h = mq.size.height * 0.86;

    return Container(
      height: h,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [GlassColors.bgTop, GlassColors.bgBottom],
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: Column(
        children: [
          // 抓手
          Container(
            margin: const EdgeInsets.only(top: 8, bottom: 4),
            width: 38,
            height: 5,
            decoration: BoxDecoration(
              color: GlassColors.ink22,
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
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: GlassColors.ink60,
                    ),
                  ),
                ),
                const Spacer(),
                Column(
                  children: const [
                    Text(
                      'Choose icon',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: GlassColors.ink,
                      ),
                    ),
                    Text(
                      '选择图标',
                      style: TextStyle(
                        fontSize: 10,
                        color: GlassColors.ink40,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                _BlackPill(label: 'Done', onTap: _done),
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
                  color: GlassColors.ink05,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded,
                        size: 16, color: GlassColors.ink40),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Center(
                        child: TextField(
                          controller: _searchCtrl,
                          style: const TextStyle(
                            fontSize: 13,
                            color: GlassColors.ink,
                            height: 1.0,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding:
                                EdgeInsets.symmetric(horizontal: 4),
                            hintText: 'Search · 搜索',
                            hintStyle: TextStyle(
                              color: GlassColors.ink40,
                              fontSize: 13,
                              height: 1.0,
                            ),
                          ),
                          onChanged: (v) =>
                              setState(() => _query = v.trim()),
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
                ? _buildBrandsTab()
                : _buildUploadTab(),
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
                  child: const Text(
                    '恢复默认 · Reset to auto',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: GlassColors.ink55,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBrandsTab() {
    final filtered = _filtered;
    final Map<String, List<BrandIconInfo>> grouped = {};
    for (final b in filtered) {
      grouped.putIfAbsent(b.category, () => []).add(b);
    }

    if (filtered.isEmpty) {
      return const Center(
        child: Text(
          '未找到匹配品牌',
          style: TextStyle(color: GlassColors.ink45),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
      children: [
        for (final entry in grouped.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
            child: Text(
              entry.key.toUpperCase(),
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: GlassColors.ink40,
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
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemCount: entry.value.length,
              itemBuilder: (_, i) {
                final brand = entry.value[i];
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

  Widget _buildUploadTab() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_pendingType == VaultIconType.custom &&
              _pendingValue != null) ...[
            const Text(
              'Current',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: GlassColors.ink40,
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
          const Icon(
            Icons.photo_library_outlined,
            size: 48,
            color: GlassColors.ink22,
          ),
          const SizedBox(height: 16),
          const Text(
            '从图库选择一张图片',
            style: TextStyle(
              fontSize: 14,
              color: GlassColors.ink60,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Auto-cropped to square · 自动裁剪为正方形',
            style: TextStyle(fontSize: 11, color: GlassColors.ink35),
          ),
          const SizedBox(height: 24),
          _uploading
              ? const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: GlassColors.ink,
                  ),
                )
              : GestureDetector(
                  onTap: _pickFromGallery,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: GlassColors.ink,
                      borderRadius: BorderRadius.circular(kPillRadius),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.photo_outlined,
                            size: 16, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          '选择图片',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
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
    const items = <(_Tab, String, String)>[
      (_Tab.brands, 'Brands', '品牌'),
      (_Tab.upload, 'Upload', '上传'),
    ];
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: GlassColors.ink06,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          for (final (t, en, cn) in items)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(t),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: value == t ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: value == t
                        ? const [
                            BoxShadow(
                              color: Color(0x0F000000),
                              blurRadius: 2,
                              offset: Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        en,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: value == t
                              ? GlassColors.ink
                              : GlassColors.ink55,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        cn,
                        style: const TextStyle(
                          fontSize: 10,
                          color: GlassColors.ink35,
                        ),
                      ),
                    ],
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
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 46,
                    height: 46,
                    color: GlassColors.ink05,
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.image_outlined,
                      size: 22,
                      color: GlassColors.ink30,
                    ),
                  ),
                ),
              ),
              if (selected)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: GlassColors.ink, width: 2),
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
              color: selected ? GlassColors.ink : GlassColors.ink55,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _BlackPill extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _BlackPill({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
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
              color: GlassColors.ink,
              borderRadius: BorderRadius.circular(kPillRadius),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
