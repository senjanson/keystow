import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/colors.dart';
import '../data/brand_icons.dart';
import '../data/icon_storage.dart';
import '../domain/vault_item_model.dart';

/// 图标选择结果
class IconPickResult {
  final VaultIconType iconType;
  final String? iconValue; // brand key 或 custom 文件名，auto 时为 null

  const IconPickResult({required this.iconType, this.iconValue});
}

/// 打开图标选择器底部弹窗，返回选择结果（null = 取消）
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

class _IconPickerSheetState extends State<_IconPickerSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  final _searchCtrl = TextEditingController();
  String _query = '';
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _tab = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.currentType == VaultIconType.custom ? 1 : 0,
    );
  }

  @override
  void dispose() {
    _tab.dispose();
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

    // 调起裁剪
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
        Navigator.pop(
          context,
          IconPickResult(iconType: VaultIconType.custom, iconValue: filename),
        );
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;
    final h = MediaQuery.of(context).size.height * 0.78;

    return Container(
      height: h,
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // 拖拽指示条
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: colors.onSurface.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // 标题 + 重置按钮
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 16, 0),
            child: Row(
              children: [
                Text(
                  '选择图标',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const Spacer(),
                if (widget.currentType != VaultIconType.auto)
                  TextButton(
                    onPressed: () => Navigator.pop(
                      context,
                      const IconPickResult(iconType: VaultIconType.auto),
                    ),
                    child: const Text('恢复默认'),
                  ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Tab 栏
          TabBar(
            controller: _tab,
            tabs: const [
              Tab(text: '内置图标'),
              Tab(text: '从相册选择'),
            ],
          ),

          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                _buildPresetTab(colors),
                _buildCustomTab(colors),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetTab(dynamic colors) {
    final filtered = _filtered;
    // 按分组聚合
    final Map<String, List<BrandIconInfo>> grouped = {};
    for (final b in filtered) {
      grouped.putIfAbsent(b.category, () => []).add(b);
    }

    return Column(
      children: [
        // 搜索框
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: '搜索品牌…',
              prefixIcon: const Icon(Icons.search, size: 20),
              filled: true,
              fillColor: colors.surface,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (v) => setState(() => _query = v.trim()),
          ),
        ),

        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('未找到匹配品牌'))
              : ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    for (final entry in grouped.entries) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                        child: Text(
                          entry.key,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: colors.onSurface.withValues(alpha: 0.5),
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                      GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.75,
                        ),
                        itemCount: entry.value.length,
                        itemBuilder: (_, i) {
                          final brand = entry.value[i];
                          final selected =
                              widget.currentType == VaultIconType.preset &&
                                  widget.currentValue == brand.key;
                          return _BrandCell(
                            brand: brand,
                            selected: selected,
                            colors: colors,
                            onTap: () => Navigator.pop(
                              context,
                              IconPickResult(
                                iconType: VaultIconType.preset,
                                iconValue: brand.key,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildCustomTab(dynamic colors) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 若已有自定义图标则预览
          if (widget.currentType == VaultIconType.custom &&
              widget.currentValue != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                children: [
                  Text(
                    '当前图标',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurface.withValues(alpha: 0.5),
                        ),
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<dynamic>(
                    future: IconStorage.getFile(widget.currentValue!),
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
                ],
              ),
            ),

          Icon(
            Icons.photo_library_outlined,
            size: 48,
            color: colors.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            '从图库选择一张图片',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Text(
            '图片将自动裁剪为正方形',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurface.withValues(alpha: 0.5),
                ),
          ),
          const SizedBox(height: 24),
          _uploading
              ? const CircularProgressIndicator()
              : FilledButton.icon(
                  onPressed: _pickFromGallery,
                  icon: const Icon(Icons.photo_outlined),
                  label: const Text('选择图片'),
                ),
        ],
      ),
    );
  }
}

class _BrandCell extends StatelessWidget {
  final BrandIconInfo brand;
  final bool selected;
  final dynamic colors;
  final VoidCallback onTap;

  const _BrandCell({
    required this.brand,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: selected
                  ? Border.all(color: colors.primary, width: 2.5)
                  : null,
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: colors.primary.withValues(alpha: 0.3),
                        blurRadius: 6,
                      )
                    ]
                  : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(selected ? 9.5 : 12),
              child: Image.asset(
                brand.assetPath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: colors.surface,
                  child: Icon(Icons.image_outlined,
                      size: 24, color: colors.onSurface.withValues(alpha: 0.3)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            brand.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              color: selected
                  ? colors.primary
                  : colors.onSurface.withValues(alpha: 0.7),
              fontWeight:
                  selected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
