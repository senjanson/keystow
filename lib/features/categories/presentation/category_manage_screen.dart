import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/glass.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../vault/providers/vault_providers.dart';
import '../domain/category_model.dart';
import '../providers/category_provider.dart';

const _uuid = Uuid();

class CategoryManageScreen extends ConsumerWidget {
  const CategoryManageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final catsAsync = ref.watch(categoryListProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // 顶栏
              Padding(
                padding: const EdgeInsets.fromLTRB(kHPadding, 8, kHPadding, 6),
                child: Row(
                  children: [
                    GlassPill(
                      onTap: () => context.canPop()
                          ? context.pop()
                          : context.go('/settings'),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.arrow_back_rounded,
                              size: 16, color: GlassColors.ink60),
                          const SizedBox(width: 4),
                          Text(
                            loc.settingsTitle,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: GlassColors.ink60,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      loc.catTitle,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: GlassColors.ink,
                      ),
                    ),
                    const Spacer(),
                    GlassIconPill(
                      icon: Icons.add_rounded,
                      onTap: () => _showEditDialog(context, ref, null),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: catsAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: GlassColors.ink,
                    ),
                  ),
                  error: (e, _) => Center(
                    child: Text(loc.vaultListErrorLoading(e.toString()),
                        style: const TextStyle(color: GlassColors.ink55)),
                  ),
                  data: (cats) {
                    if (cats.isEmpty) {
                      return _EmptyState(
                        onAdd: () => _showEditDialog(context, ref, null),
                      );
                    }
                    return _CategoryList(cats: cats);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showEditDialog(
    BuildContext context,
    WidgetRef ref,
    CategoryModel? existing,
  ) async {
    await showDialog(
      context: context,
      builder: (_) => _CategoryEditDialog(existing: existing),
    );
  }
}

// ── 列表 ─────────────────────────────────────────────────────────────

class _CategoryList extends ConsumerWidget {
  final List<CategoryModel> cats;
  const _CategoryList({required this.cats});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 6, 0, 24),
      children: [
        // 段标题
        Padding(
          padding: const EdgeInsets.fromLTRB(
              kHPadding + 4, 12, kHPadding + 4, 6),
          child: Text(
            loc.catCountLabel(cats.length).toUpperCase(),
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: GlassColors.ink40,
              letterSpacing: 0.6,
            ),
          ),
        ),
        // 玻璃卡 + Reorderable
        GlassCard(
          padding: EdgeInsets.zero,
          child: ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: cats.length,
            onReorder: (oldIndex, newIndex) async {
              if (newIndex > oldIndex) newIndex--;
              final reordered = List<CategoryModel>.from(cats);
              reordered.insert(newIndex, reordered.removeAt(oldIndex));
              await ref
                  .read(categoryNotifierProvider.notifier)
                  .reorder(reordered);
            },
            proxyDecorator: (child, _, __) => Material(
              color: Colors.transparent,
              child: child,
            ),
            itemBuilder: (context, index) {
              final cat = cats[index];
              return _CategoryRow(
                key: ValueKey(cat.id),
                index: index,
                cat: cat,
                isLast: index == cats.length - 1,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CategoryRow extends ConsumerWidget {
  final int index;
  final CategoryModel cat;
  final bool isLast;
  const _CategoryRow({
    super.key,
    required this.index,
    required this.cat,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final allItemsAsync = ref.watch(vaultListProvider);
    final count = allItemsAsync.maybeWhen(
      data: (items) => items.where((i) => i.categoryId == cat.id).length,
      orElse: () => 0,
    );

    return Container(
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(
                bottom: BorderSide(color: GlassColors.ink06, width: 0.5),
              ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          // 图标块
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: (cat.color ?? GlassColors.ink).withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(7),
            ),
            alignment: Alignment.center,
            child: Icon(
              cat.iconData,
              size: 16,
              color: cat.color ?? GlassColors.ink,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  cat.name,
                  style: const TextStyle(
                    fontSize: 14.5,
                    color: GlassColors.ink,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  loc.catItemCount(count),
                  style: const TextStyle(
                    fontSize: 11,
                    color: GlassColors.ink40,
                  ),
                ),
              ],
            ),
          ),
          Text(
            count.toString().padLeft(2, '0'),
            style: const TextStyle(
              fontSize: 11.5,
              color: GlassColors.ink45,
              fontFamily: kMonoFamily,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          // 编辑
          GestureDetector(
            onTap: () => showDialog(
              context: context,
              builder: (_) => _CategoryEditDialog(existing: cat),
            ),
            child: Container(
              margin: const EdgeInsets.only(left: 8),
              padding: const EdgeInsets.all(4),
              child: const Icon(
                Icons.edit_outlined,
                size: 16,
                color: GlassColors.ink40,
              ),
            ),
          ),
          // 删除
          GestureDetector(
            onTap: () => _confirmDelete(context, ref),
            child: Container(
              padding: const EdgeInsets.all(4),
              child: const Icon(
                Icons.delete_outline_rounded,
                size: 16,
                color: GlassColors.warn,
              ),
            ),
          ),
          // Drag 手柄
          ReorderableDragStartListener(
            index: index,
            child: Container(
              padding: const EdgeInsets.all(4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  3,
                  (_) => Container(
                    margin: const EdgeInsets.symmetric(vertical: 1),
                    width: 14,
                    height: 1.5,
                    decoration: BoxDecoration(
                      color: GlassColors.ink30,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final loc = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.catDeleteTitle),
        content: Text(loc.catDeleteContent(cat.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(loc.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(loc.commonDelete,
                style: const TextStyle(color: GlassColors.warn)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(categoryNotifierProvider.notifier).delete(cat.id);
    }
  }
}

// ── 空态 ─────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.folder_outlined,
            size: 56,
            color: GlassColors.ink22,
          ),
          const SizedBox(height: 12),
          Text(
            loc.catEmptyTitle,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: GlassColors.ink55,
            ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: onAdd,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: GlassColors.ink,
                borderRadius: BorderRadius.circular(kPillRadius),
              ),
              child: Text(
                loc.catEmptyAddFirst,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 编辑弹窗 ─────────────────────────────────────────────────────────

class _CategoryEditDialog extends ConsumerStatefulWidget {
  final CategoryModel? existing;

  const _CategoryEditDialog({required this.existing});

  @override
  ConsumerState<_CategoryEditDialog> createState() =>
      _CategoryEditDialogState();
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
    final loc = AppLocalizations.of(context);
    final isNew = widget.existing == null;
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      title: Text(
        isNew ? loc.catDialogTitleNew : loc.catDialogTitleEdit,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: GlassColors.ink,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameCtrl,
              autofocus: true,
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                labelText: loc.catFieldNameLabel,
                hintText: loc.catFieldNameHint,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              loc.catSectionIcon,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: GlassColors.ink50,
              ),
            ),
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
                          ? _color.withValues(alpha: 0.18)
                          : GlassColors.ink05,
                      border: selected
                          ? Border.all(color: _color, width: 1.5)
                          : null,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      e.value,
                      color: selected ? _color : GlassColors.ink50,
                      size: 18,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              loc.catSectionColor,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: GlassColors.ink50,
              ),
            ),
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
                      border: selected
                          ? Border.all(color: GlassColors.ink, width: 2)
                          : null,
                    ),
                    child: selected
                        ? const Icon(Icons.check_rounded,
                            color: Colors.white, size: 16)
                        : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            loc.commonCancel,
            style: const TextStyle(color: GlassColors.ink55),
          ),
        ),
        TextButton(
          onPressed: _saving ? null : _save,
          style: TextButton.styleFrom(
            backgroundColor: GlassColors.ink,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
          child: _saving
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  loc.commonSave,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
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
      final colorInt = ((_color.a * 255).round() << 24) |
          ((_color.r * 255).round() << 16) |
          ((_color.g * 255).round() << 8) |
          (_color.b * 255).round();
      if (ex == null) {
        final cats =
            ref.read(categoryListProvider).valueOrNull ?? [];
        final maxSort = cats.isEmpty
            ? -1
            : cats
                .map((c) => c.sortOrder)
                .reduce((a, b) => a > b ? a : b);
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
