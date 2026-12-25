import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../core/layout/duo_cover.dart';
import '../../../core/layout/duo_layout.dart';
import '../../../core/locale/user_error.dart';
import '../../../core/theme/fit_label.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../core/theme/keys/key_art.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../vault/providers/vault_providers.dart';
import '../domain/category_model.dart';
import '../providers/category_provider.dart';

const _uuid = Uuid();

/// 分类存的还是原来那 8 种颜色（备份、导入都在用，不能改），显示时换成同色系的色块。
const _tiles = <int, KeyPalette>{
  0xFF007AFF: KeyPalette.blue,
  0xFF34C759: KeyPalette.mint,
  0xFFFF9500: KeyPalette.yellow,
  0xFFFF3B30: KeyPalette.coral,
  0xFFAF52DE: KeyPalette.violet,
  0xFF5856D6: KeyPalette.navy,
  0xFFFF2D55: KeyPalette.pink,
  0xFF00C7BE: KeyPalette.aqua,
};

/// 不在 8 种里的颜色（旧数据、手改过的备份）按色相找最近的一种，灰色和没设颜色的用灰蓝。
KeyPalette _tileOf(Color? color) {
  if (color == null) return KeyPalette.slate;
  final exact = _tiles[color.toARGB32()];
  if (exact != null) return exact;
  final hsv = HSVColor.fromColor(color);
  if (hsv.saturation < .15 || hsv.value < .15) return KeyPalette.slate;
  double distance(int c) {
    final d = (HSVColor.fromColor(Color(c)).hue - hsv.hue).abs();
    return d > 180 ? 360 - d : d;
  }

  return _tiles[_tiles.keys.reduce(
    (a, b) => distance(a) <= distance(b) ? a : b,
  )]!;
}

Future<void> _showEditSheet(BuildContext context, CategoryModel? existing) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    // Duo 的左右安全区由 KeySheet 自己让，这里再让一次会窄一截
    useSafeArea: !DuoLayout.of(context).isDuo,
    // 里面有没保存的输入，滚动时顺手下滑不能把它关掉
    enableDrag: false,
    backgroundColor: Colors.transparent,
    barrierColor: context.skin.scrim,
    elevation: 0,
    builder: (_) => _CategoryEditSheet(existing: existing),
  );
}

class CategoryManageScreen extends ConsumerStatefulWidget {
  const CategoryManageScreen({super.key});

  @override
  ConsumerState<CategoryManageScreen> createState() =>
      _CategoryManageScreenState();
}

class _CategoryManageScreenState extends ConsumerState<CategoryManageScreen> {
  final _scroll = RowScrollController();

  /// 折叠、展开时列表换到别的位置，靠它保住滚动位置和拖过的顺序
  final _contentKey = GlobalKey();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _back() => context.canPop() ? context.pop() : context.go('/vault');

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final catsAsync = ref.watch(categoryListProvider);
    final skin = context.skin;
    final count = catsAsync.valueOrNull?.length ?? 0;
    final duo = DuoLayout.of(context);
    _scroll.arrange(layout: duo.form);
    void add() => _showEditSheet(context, null);

    final content = KeyedSubtree(
      key: _contentKey,
      child: catsAsync.when(
        loading: () => Center(
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: skin.textPrimary,
          ),
        ),
        error: (e, st) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              userErrorMessage(loc, e, st, 'categories'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: skin.textSecondary,
              ),
            ),
          ),
        ),
        data: (cats) => cats.isEmpty
            ? _EmptyState(onAdd: add, showKey: !duo.isBook)
            : _CategoryList(cats: cats, controller: _scroll),
      ),
    );

    final subtitle = count == 0 ? null : loc.catCountLabel(count);
    const cover = KeyPalette.violet;
    return Scaffold(
      backgroundColor: Colors.transparent,
      // 输入框在弹层里，键盘弹起时后面的页面不用跟着挤
      resizeToAvoidBottomInset: false,
      body: GlassBackground(
        child: duo.isBook
            ? DuoCoverSpread(
                ground: cover.ground,
                cover: DuoCover(
                  ink: cover.ink,
                  title: loc.catTitle,
                  subtitle: subtitle,
                  onBack: _back,
                  art: DuoCoverArt.single(shape: _coverShape, palette: cover),
                  // 还没有分类时右页已经有添加按钮
                  footer: count == 0
                      ? null
                      : KeyButton(
                          label: loc.catDialogTitleNew,
                          minHeight: 58,
                          fill: cover.ink,
                          foreground: cover.ground,
                          onPressed: add,
                        ),
                ),
                content: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: content,
                  ),
                ),
              )
            : SafeArea(
                bottom: false,
                // 展开竖放时边距 28
                minimum: EdgeInsets.symmetric(horizontal: duo.isTall ? 8 : 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DuoPageHeader(
                      title: loc.catTitle,
                      subtitle: subtitle,
                      onBack: _back,
                      actions: [
                        GlassIconButton(
                          icon: Icons.add_rounded,
                          iconSize: 24,
                          label: loc.catDialogTitleNew,
                          onTap: add,
                        ),
                      ],
                    ),
                    Expanded(child: content),
                  ],
                ),
              ),
      ),
    );
  }

  static final _coverShape = KeyShape.build(KeyBow.clover, 'cats');
}

// ── 列表 ─────────────────────────────────────────────────────────────

class _CategoryList extends ConsumerStatefulWidget {
  final List<CategoryModel> cats;
  final ScrollController controller;
  const _CategoryList({required this.cats, required this.controller});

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
    return ReorderableListView.builder(
      scrollController: widget.controller,
      padding: EdgeInsets.fromLTRB(
        kHPadding,
        6,
        kHPadding,
        MediaQuery.paddingOf(context).bottom + 24,
      ),
      buildDefaultDragHandles: false,
      itemCount: cats.length,
      // onReorderItem 的 newIndex 已经按移走的那一项调整过
      onReorderItem: (oldIndex, newIndex) async {
        final reordered = List<CategoryModel>.from(cats);
        reordered.insert(newIndex, reordered.removeAt(oldIndex));
        // 数据库在后台 isolate，等 Stream 回写前会先渲染一帧旧顺序，所以先改本地
        setState(() => _cats = reordered);
        try {
          await ref.read(categoryNotifierProvider.notifier).reorder(reordered);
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
      itemBuilder: (context, index) => _CategoryRow(
        key: ValueKey(cats[index].id),
        index: index,
        cat: cats[index],
      ),
    );
  }
}

enum _RowAction { edit, delete }

class _CategoryRow extends ConsumerWidget {
  final int index;
  final CategoryModel cat;
  const _CategoryRow({
    super.key,
    required this.index,
    required this.cat,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final allItemsAsync = ref.watch(vaultListProvider);
    final count = allItemsAsync.maybeWhen(
      data: (items) => items.where((i) => i.categoryId == cat.id).length,
      orElse: () => 0,
    );
    final tile = _tileOf(cat.color);
    final ink = tile.ink;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        constraints: const BoxConstraints(minHeight: 78),
        padding: const EdgeInsetsDirectional.fromSTEB(18, 10, 8, 10),
        decoration: BoxDecoration(
          color: tile.ground,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Icon(cat.iconData, size: 27, color: ink),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    cat.name,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: context.userTitle(19, color: ink, height: 1.3),
                  ),
                  Text(
                    loc.catItemCount(count),
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.33,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<_RowAction>(
              tooltip: '${loc.vaultDetailMoreTooltip} ${cat.name}',
              offset: const Offset(0, 46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: _RowAction.edit,
                  child: Text(loc.catDialogTitleEdit),
                ),
                PopupMenuItem(
                  value: _RowAction.delete,
                  child: Text(
                    loc.catDeleteTitle,
                    style: TextStyle(color: context.skin.danger),
                  ),
                ),
              ],
              onSelected: (action) => switch (action) {
                _RowAction.edit => _showEditSheet(context, cat),
                _RowAction.delete => _confirmDelete(context, ref),
              },
              child: SizedBox.square(
                dimension: kMinTapTarget,
                child: Icon(Icons.more_horiz_rounded, size: 22, color: ink),
              ),
            ),
            // 拖动手柄：透明底让留白也能按住拖动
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
                  child: Icon(Icons.drag_handle_rounded, size: 22, color: ink),
                ),
              ),
            ),
          ],
        ),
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

  /// 展开时封面上已经有钥匙
  final bool showKey;
  const _EmptyState({required this.onAdd, required this.showKey});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 0, 32, 56),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showKey)
              SizedBox(
                width: 220,
                height: 130,
                child: KeyArt(
                  shape: KeyShape.forId('empty-categories'),
                  palette: KeyPalette.faded(skin.brightness),
                  pose: const KeyPose(48, 62, -74, .82),
                  size: const Size(220, 130),
                  shadowOpacity: .1,
                ),
              ),
            const SizedBox(height: 16),
            Text(
              loc.catEmptyTitle,
              textAlign: TextAlign.center,
              style: context.appTitle(28, color: skin.textPrimary),
            ),
            const SizedBox(height: 20),
            KeyButton(label: loc.catEmptyAddFirst, onPressed: onAdd),
          ],
        ),
      ),
    );
  }
}

// ── 编辑弹窗 ─────────────────────────────────────────────────────────

class _CategoryEditSheet extends ConsumerStatefulWidget {
  final CategoryModel? existing;

  const _CategoryEditSheet({required this.existing});

  @override
  ConsumerState<_CategoryEditSheet> createState() => _CategoryEditSheetState();
}

class _CategoryEditSheetState extends ConsumerState<_CategoryEditSheet> {
  late TextEditingController _nameCtrl;
  final _scrollCtrl = ScrollController();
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
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isNew = widget.existing == null;
    final skin = context.skin;
    final tile = _tileOf(_color);
    // 弹层底色在深色模式下偏亮，格子要再亮一档才分得开
    final idleFill = skin.isDark ? skin.fillStrong : skin.fillSubtle;
    // iPhone Duo 合上横放再弹出键盘只剩两百来点高，压紧才放得下输入框和按钮
    final tight = DuoLayout.of(context).form == DuoForm.closedWide &&
        MediaQuery.viewInsetsOf(context).bottom > 0;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      namesRoute: true,
      label: isNew ? loc.catDialogTitleNew : loc.catDialogTitleEdit,
      child: KeySheet(
        padding: EdgeInsets.zero,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                controller: _scrollCtrl,
                padding: EdgeInsets.fromLTRB(20, tight ? 12 : 20, 20, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _nameTile(loc, tile, tight: tight),
                    _sectionLabel(loc.catSectionIcon),
                    _Grid(
                      columns: 6,
                      gap: 8,
                      children: [
                        for (final (i, e) in kCategoryIcons.entries.indexed)
                          _Choice(
                            label: '${loc.catSectionIcon} ${i + 1}',
                            selected: _icon == e.key,
                            height: 50,
                            radius: 17,
                            fill: _icon == e.key ? tile.ground : idleFill,
                            onTap: () {
                              // 收起键盘，图标和颜色两行才能完整露出来
                              FocusScope.of(context).unfocus();
                              setState(() => _icon = e.key);
                            },
                            child: Icon(
                              e.value,
                              size: 24,
                              color:
                                  _icon == e.key ? tile.ink : skin.textPrimary,
                            ),
                          ),
                      ],
                    ),
                    _sectionLabel(loc.catSectionColor),
                    _Grid(
                      columns: 8,
                      gap: 6,
                      children: [
                        for (final (i, c) in kCategoryColors.indexed)
                          _Choice(
                            label: '${loc.catSectionColor} ${i + 1}',
                            selected: _color == c,
                            height: 38,
                            radius: 13,
                            fill: _tileOf(c).ground,
                            onTap: () {
                              FocusScope.of(context).unfocus();
                              setState(() => _color = c);
                            },
                            child: _color == c
                                ? Icon(
                                    Icons.check_rounded,
                                    size: 21,
                                    color: _tileOf(c).ink,
                                  )
                                : null,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: tight
                  ? const EdgeInsets.fromLTRB(20, 6, 20, 10)
                  : const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Row(
                children: [
                  Expanded(
                    flex: 100,
                    child: KeyButton(
                      label: loc.commonCancel,
                      style: KeyButtonStyle.quiet,
                      minHeight: tight ? 46 : 56,
                      fill: idleFill,
                      onPressed: _saving ? null : () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 135,
                    child: KeyButton(
                      label: loc.commonSave,
                      minHeight: tight ? 46 : 56,
                      busy: _saving,
                      onPressed: _save,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 18, 2, 10),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: context.skin.textTertiary,
          ),
        ),
      );

  /// 名称输入框就是这个分类在列表里的样子：同样的底色、图标和字
  Widget _nameTile(
    AppLocalizations loc,
    KeyPalette tile, {
    required bool tight,
  }) {
    final ink = tile.ink;
    final nameStyle =
        context.userTitle(tight ? 24 : 28, color: ink, height: 1.28);
    return Container(
      constraints: BoxConstraints(minHeight: tight ? 76 : 104),
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: tight ? 8 : 14),
      decoration: BoxDecoration(
        color: tile.ground,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Icon(
            kCategoryIcons[_icon] ?? Icons.folder_outlined,
            size: 34,
            color: ink,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  loc.catFieldNameLabel,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 1),
                TextField(
                  controller: _nameCtrl,
                  autofocus: true,
                  cursorColor: tile.isDark ? ink : context.skin.accent,
                  onChanged: (_) {
                    if (_nameError != null) {
                      setState(() => _nameError = null);
                    }
                  },
                  style: nameStyle,
                  decoration: InputDecoration(
                    errorText: _nameError,
                    // 色块有深有浅，红字不一定看得清，跟色块文字同色、加粗
                    errorStyle: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                    errorMaxLines: 3,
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
                    hint: FitHint(
                      loc.catFieldNameHint,
                      style: nameStyle.copyWith(
                        color: ink.withValues(alpha: .45),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showNameError(String message) {
    setState(() => _nameError = message);
    // 键盘弹起时可能已经滚到下面，错误写在最上面的色块里
    if (_scrollCtrl.hasClients) _scrollCtrl.jumpTo(0);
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
      _showNameError(loc.catNameRequired);
      return;
    }
    if (_isDuplicateName(name, cats)) {
      _showNameError(loc.catNameDuplicate);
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

// ── 弹层里的格子 ──────────────────────────────────────────────────────

/// 等宽的格子，最后一行不满时靠行首
class _Grid extends StatelessWidget {
  final int columns;
  final double gap;
  final List<Widget> children;
  const _Grid({
    required this.columns,
    required this.gap,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < children.length; i += columns) ...[
          if (i > 0) SizedBox(height: gap),
          Row(
            children: [
              for (var j = i; j < i + columns; j++) ...[
                if (j > i) SizedBox(width: gap),
                Expanded(
                  child: j < children.length
                      ? children[j]
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  final String label;
  final bool selected;
  final double height;
  final double radius;
  final Color fill;
  final VoidCallback onTap;
  final Widget? child;

  const _Choice({
    required this.label,
    required this.selected,
    required this.height,
    required this.radius,
    required this.fill,
    required this.onTap,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GlassTapTarget(
      label: label,
      selected: selected,
      onTap: onTap,
      child: Container(
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: child,
      ),
    );
  }
}
