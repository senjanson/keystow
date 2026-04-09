import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/colors.dart';
import '../domain/category_model.dart';
import '../providers/category_provider.dart';

const _uuid = Uuid();

class CategoryManageScreen extends ConsumerWidget {
  const CategoryManageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;
    final catsAsync = ref.watch(categoryListProvider);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('管理分类'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showEditDialog(context, ref, colors, null),
          ),
        ],
      ),
      body: catsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('错误: $e')),
        data: (cats) {
          if (cats.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.folder_outlined, size: 64, color: colors.onSurface.withValues(alpha: 0.2)),
                  const SizedBox(height: 12),
                  Text('暂无分类', style: TextStyle(color: colors.onSurface.withValues(alpha: 0.4))),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => _showEditDialog(context, ref, colors, null),
                    child: const Text('添加第一个分类'),
                  ),
                ],
              ),
            );
          }

          return ReorderableListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: cats.length,
            onReorder: (oldIndex, newIndex) async {
              if (newIndex > oldIndex) newIndex--;
              final reordered = List<CategoryModel>.from(cats);
              reordered.insert(newIndex, reordered.removeAt(oldIndex));
              await ref.read(categoryNotifierProvider.notifier).reorder(reordered);
            },
            itemBuilder: (context, index) {
              final cat = cats[index];
              return Container(
                key: ValueKey(cat.id),
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: (cat.color ?? colors.primary).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(cat.iconData, size: 18, color: cat.color ?? colors.primary),
                  ),
                  title: Text(cat.name),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        onPressed: () => _showEditDialog(context, ref, colors, cat),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete_outline, size: 18, color: colors.error),
                        onPressed: () => _confirmDelete(context, ref, colors, cat),
                      ),
                      const Icon(Icons.drag_handle, size: 18),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showEditDialog(
    BuildContext context,
    WidgetRef ref,
    dynamic colors,
    CategoryModel? existing,
  ) async {
    await showDialog(
      context: context,
      builder: (_) => _CategoryEditDialog(colors: colors, existing: existing),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    dynamic colors,
    CategoryModel cat,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除分类'),
        content: Text('确定删除分类"${cat.name}"？已归入该分类的密码将移至无分类。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('删除', style: TextStyle(color: colors.error)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(categoryNotifierProvider.notifier).delete(cat.id);
    }
  }
}

// ── 编辑弹窗 ─────────────────────────────────────────────────────────

class _CategoryEditDialog extends ConsumerStatefulWidget {
  final dynamic colors;
  final CategoryModel? existing;

  const _CategoryEditDialog({
    required this.colors,
    required this.existing,
  });

  @override
  ConsumerState<_CategoryEditDialog> createState() => _CategoryEditDialogState();
}

class _CategoryEditDialogState extends ConsumerState<_CategoryEditDialog> {
  late TextEditingController _nameCtrl;
  String _icon = 'folder';
  Color _color = kCategoryColors.first;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _nameCtrl = TextEditingController(text: ex?.name ?? '');
    _icon = ex?.icon ?? 'folder';
    _color = ex?.color ?? kCategoryColors.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.existing == null;
    return AlertDialog(
      title: Text(isNew ? '新建分类' : '编辑分类'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameCtrl,
              autofocus: true,
              decoration: const InputDecoration(labelText: '分类名称', hintText: '例：工作'),
            ),
            const SizedBox(height: 16),
            Text('图标', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kCategoryIcons.entries.map((e) {
                final selected = _icon == e.key;
                return GestureDetector(
                  onTap: () => setState(() => _icon = e.key),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: selected
                          ? _color.withValues(alpha: 0.2)
                          : widget.colors.background,
                      border: selected
                          ? Border.all(color: _color, width: 2)
                          : null,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(e.value, color: selected ? _color : widget.colors.onSurface.withValues(alpha: 0.5), size: 20),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text('颜色', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kCategoryColors.map((c) {
                final selected = _color == c;
                return GestureDetector(
                  onTap: () => setState(() => _color = c),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: selected ? Border.all(color: widget.colors.onSurface, width: 2) : null,
                    ),
                    child: selected ? const Icon(Icons.check, color: Colors.white, size: 16) : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
        TextButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('保存'),
        ),
      ],
    );
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) return;
    setState(() => _saving = true);

    try {
      final notifier = ref.read(categoryNotifierProvider.notifier);
      final ex = widget.existing;
      final colorInt = ((_color.a * 255).round() << 24) | ((_color.r * 255).round() << 16) | ((_color.g * 255).round() << 8) | (_color.b * 255).round();
      if (ex == null) {
        // 新分类排到末尾：取当前最大 sortOrder + 1
        final cats = ref.read(categoryListProvider).valueOrNull ?? [];
        final maxSort = cats.isEmpty ? -1 : cats.map((c) => c.sortOrder).reduce((a, b) => a > b ? a : b);
        await notifier.create(
          CategoryModel(
            id: _uuid.v4(),
            name: _nameCtrl.text.trim(),
            icon: _icon,
            colorValue: colorInt,
            sortOrder: maxSort + 1,
          ),
        );
      } else {
        await notifier.update(
          ex.copyWith(
            name: _nameCtrl.text.trim(),
            icon: _icon,
            colorValue: colorInt,
          ),
        );
      }
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
