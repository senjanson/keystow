import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../core/locale/user_error.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/glass_dialog.dart';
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
    final skin = context.skin;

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
                          : context.go('/vault'),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.arrow_back_rounded,
                              size: 16, color: skin.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            loc.navVault,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: skin.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      loc.catTitle,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: skin.textPrimary,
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
                  loading: () => Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: skin.textPrimary,
                    ),
                  ),
                  error: (e, st) => Center(
                    child: Text(userErrorMessage(loc, e, st, 'categories'),
                        style: TextStyle(color: skin.textSecondary)),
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

class _CategoryList extends ConsumerStatefulWidget {
  final List<CategoryModel> cats;
  const _CategoryList({required this.cats});

  @override
  ConsumerState<_CategoryList> createState() => _CategoryListState();
}

class _CategoryListState extends ConsumerState<_CategoryList> {
  late List<CategoryModel> _cats;

  @override
  void initState() {
    super.initState();
    _cats = widget.cats;
  }

  @override
  void didUpdateWidget(covariant _CategoryList oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 只在拿到新数据时同步，无关的重建不能冲掉拖动后的本地顺序
    if (!identical(oldWidget.cats, widget.cats)) _cats = widget.cats;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final cats = _cats;
    final skin = context.skin;
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 6, 0, 24),
      children: [
        // 段标题
        Padding(
          padding:
              const EdgeInsets.fromLTRB(kHPadding + 4, 12, kHPadding + 4, 6),
          child: Text(
            loc.catCountLabel(cats.length).toUpperCase(),
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: skin.textTertiary,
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
            // onReorderItem 的 newIndex 已经按移走的那一项调整过
            onReorderItem: (oldIndex, newIndex) async {
              final reordered = List<CategoryModel>.from(cats);
              reordered.insert(newIndex, reordered.removeAt(oldIndex));
              // 数据库在后台 isolate，等 Stream 回写前会先渲染一帧旧顺序，所以先改本地
              setState(() => _cats = reordered);
              try {
                await ref
                    .read(categoryNotifierProvider.notifier)
                    .reorder(reordered);
              } catch (e, st) {
                if (!context.mounted) return;
                setState(() => _cats = widget.cats);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      loc.vaultEditSaveFailed(
                        userErrorMessage(loc, e, st, 'reorder categories'),
                      ),
                    ),
                  ),
                );
              }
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
    final skin = context.skin;

    return Container(
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(color: skin.divider, width: 0.5),
              ),
      ),
      // 右侧按钮的点按区 40 高，上下内边距少 1，行高和原来一样
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Row(
        children: [
          // 图标块
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: (cat.color ?? skin.textPrimary).withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(7),
            ),
            alignment: Alignment.center,
            child: Icon(
              cat.iconData,
              size: 16,
              color: cat.color ?? skin.textPrimary,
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
                  style: TextStyle(
                    fontSize: 14.5,
                    color: skin.textPrimary,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  loc.catItemCount(count),
                  style: TextStyle(
                    fontSize: 11,
                    color: skin.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            count.toString().padLeft(2, '0'),
            style: TextStyle(
              fontSize: 11.5,
              color: skin.textTertiary,
              fontFamily: kMonoFamily,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          // 编辑（图标大小不变，点按区 40×40）
          GlassTapTarget(
            label: loc.catDialogTitleEdit,
            onTap: () => showDialog(
              context: context,
              builder: (_) => _CategoryEditDialog(existing: cat),
            ),
            child: SizedBox.square(
              dimension: kMinTapTarget,
              child: Icon(
                Icons.edit_outlined,
                size: 16,
                color: skin.textTertiary,
              ),
            ),
          ),
          // 删除
          GlassTapTarget(
            label: loc.catDeleteTitle,
            onTap: () => _confirmDelete(context, ref),
            child: SizedBox.square(
              dimension: kMinTapTarget,
              child: Icon(
                Icons.delete_outline_rounded,
                size: 16,
                color: skin.danger,
              ),
            ),
          ),
          // Drag 手柄：透明底让留白也能按住拖动
          Semantics(
            container: true,
            label: loc.catA11yReorder,
            child: ReorderableDragStartListener(
              index: index,
              child: Container(
                width: kMinTapTarget,
                height: kMinTapTarget,
                color: Colors.transparent,
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(
                    3,
                    (_) => Container(
                      margin: const EdgeInsets.symmetric(vertical: 1),
                      width: 14,
                      height: 1.5,
                      decoration: BoxDecoration(
                        color: skin.textDisabled,
                        borderRadius: BorderRadius.circular(10),
                      ),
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
    final ok = await showGlassConfirm(
      context: context,
      title: loc.catDeleteTitle,
      content: loc.catDeleteContent(cat.name),
      cancelLabel: loc.commonCancel,
      confirmLabel: loc.commonDelete,
      destructive: true,
      icon: GlassDialogIcon.trash,
    );
    if (!ok || !context.mounted) return;
    try {
      await ref.read(categoryNotifierProvider.notifier).delete(cat.id);
    } catch (e, st) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              loc.catDeleteFailed(
                userErrorMessage(loc, e, st, 'delete category'),
              ),
            ),
          ),
        );
      }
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
    final skin = context.skin;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.folder_outlined,
            size: 56,
            color: skin.textDisabled,
          ),
          const SizedBox(height: 12),
          Text(
            loc.catEmptyTitle,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: skin.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: onAdd,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: skin.accent,
                borderRadius: BorderRadius.circular(kPillRadius),
              ),
              child: Text(
                loc.catEmptyAddFirst,
                style: TextStyle(
                  color: skin.onAccent,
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
  String? _nameError;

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
    final skin = context.skin;
    // 分类色都是中等亮度的饱和色，选中勾用皮肤里的浅色：浅色皮肤 onAccent 是白，深色皮肤 textPrimary 是近白
    final checkOnColor = skin.isDark ? skin.textPrimary : skin.onAccent;
    return GlassDialog(
      maxWidth: 320,
      headerIconBg: _color.withValues(alpha: 0.18),
      headerIconRadius: 12,
      headerIcon: Icon(
        kCategoryIcons[_icon] ?? Icons.folder_outlined,
        size: 20,
        color: _color,
      ),
      title: isNew ? loc.catDialogTitleNew : loc.catDialogTitleEdit,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
              decoration: BoxDecoration(
                color: skin.fillSubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.catFieldNameLabel,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: skin.textTertiary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 1),
                  TextField(
                    controller: _nameCtrl,
                    autofocus: true,
                    cursorColor: skin.accent,
                    onChanged: (_) {
                      if (_nameError != null) {
                        setState(() => _nameError = null);
                      }
                    },
                    style: TextStyle(
                      fontSize: 14,
                      color: skin.textPrimary,
                    ),
                    decoration: InputDecoration(
                      errorText: _nameError,
                      isDense: true,
                      filled: false,
                      fillColor: Colors.transparent,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      hintText: loc.catFieldNameHint,
                      hintStyle: TextStyle(
                        fontSize: 14,
                        color: skin.textDisabled,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.only(left: 2, bottom: 6),
              child: Text(
                loc.catSectionIcon.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: skin.textTertiary,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kCategoryIcons.entries.map((e) {
                final selected = _icon == e.key;
                return GestureDetector(
                  onTap: () {
                    // 收起键盘，图标和颜色两行才能完整露出来
                    FocusScope.of(context).unfocus();
                    setState(() => _icon = e.key);
                  },
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: selected
                          ? _color.withValues(alpha: 0.18)
                          : skin.fillSubtle,
                      border: selected
                          ? Border.all(color: _color, width: 1.5)
                          : null,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      e.value,
                      color: selected ? _color : skin.textTertiary,
                      size: 18,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.only(left: 2, bottom: 6),
              child: Text(
                loc.catSectionColor.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: skin.textTertiary,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kCategoryColors.map((c) {
                final selected = _color == c;
                return GestureDetector(
                  onTap: () {
                    FocusScope.of(context).unfocus();
                    setState(() => _color = c);
                  },
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: selected
                          ? Border.all(color: skin.textPrimary, width: 2)
                          : null,
                    ),
                    child: selected
                        ? Icon(Icons.check_rounded,
                            color: checkOnColor, size: 14)
                        : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        GlassDialogAction(
          label: loc.commonCancel,
          onPressed: _saving ? null : () => Navigator.pop(context),
        ),
        GlassDialogAction(
          label: loc.commonSave,
          emphasized: true,
          onPressed: _saving ? null : _save,
          leading: _saving
              ? SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: skin.textPrimary,
                  ),
                )
              : null,
        ),
      ],
    );
  }

  /// 名字没改时放行：存量数据里可能已有重名分类，不能因此卡住改图标或颜色。
  bool _isDuplicateName(String name, List<CategoryModel> cats) {
    final key = name.toLowerCase();
    final ex = widget.existing;
    if (ex != null && ex.name.trim().toLowerCase() == key) return false;
    return cats.any(
      (c) => c.id != ex?.id && c.name.trim().toLowerCase() == key,
    );
  }

  Future<void> _save() async {
    final loc = AppLocalizations.of(context);
    final name = _nameCtrl.text.trim();
    final cats = ref.read(categoryListProvider).valueOrNull ?? [];
    if (name.isEmpty) {
      setState(() => _nameError = loc.catNameRequired);
      return;
    }
    if (_isDuplicateName(name, cats)) {
      setState(() => _nameError = loc.catNameDuplicate);
      return;
    }
    setState(() => _saving = true);

    try {
      final notifier = ref.read(categoryNotifierProvider.notifier);
      final ex = widget.existing;
      final colorInt = ((_color.a * 255).round() << 24) |
          ((_color.r * 255).round() << 16) |
          ((_color.g * 255).round() << 8) |
          (_color.b * 255).round();
      if (ex == null) {
        final maxSort = cats.isEmpty
            ? -1
            : cats.map((c) => c.sortOrder).reduce((a, b) => a > b ? a : b);
        await notifier.create(
          CategoryModel(
            id: _uuid.v4(),
            name: name,
            icon: _icon,
            colorValue: colorInt,
            sortOrder: maxSort + 1,
          ),
        );
      } else {
        await notifier.update(
          ex.copyWith(
            name: name,
            icon: _icon,
            colorValue: colorInt,
          ),
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (e, st) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              loc.vaultEditSaveFailed(
                userErrorMessage(loc, e, st, 'save category'),
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
