import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/duo_cover.dart';
import '../../../core/layout/duo_layout.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../core/theme/keys/key_art.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/vault_item_model.dart';
import '../providers/vault_providers.dart';

class TrashScreen extends ConsumerStatefulWidget {
  const TrashScreen({super.key});

  @override
  ConsumerState<TrashScreen> createState() => _TrashScreenState();
}

class _TrashScreenState extends ConsumerState<TrashScreen> {
  final _scroll = RowScrollController();

  /// 折叠、展开时列表换到别的位置，靠它保住滚动位置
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
    final trashAsync = ref.watch(trashListProvider);
    final skin = context.skin;
    final hasItems = trashAsync.valueOrNull?.isNotEmpty ?? false;
    final duo = DuoLayout.of(context);
    final columns = duo.isTall ? 2 : 1;
    _scroll.arrange(layout: duo.form, columns: columns);

    final content = KeyedSubtree(
      key: _contentKey,
      child: trashAsync.when(
        loading: () => Center(
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: skin.textPrimary,
          ),
        ),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: kHPadding),
            child: Text(
              loc.vaultTrashLoadError(e.toString()),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                height: 1.45,
                color: skin.textSecondary,
              ),
            ),
          ),
        ),
        data: (items) => items.isEmpty
            ? _EmptyState(showKeys: !duo.isBook)
            : _TrashList(
                items: items,
                controller: _scroll,
                columns: columns,
                showKeys: !duo.isBook,
              ),
      ),
    );

    if (duo.isBook) {
      final faded = KeyPalette.faded(skin.brightness);
      return Scaffold(
        backgroundColor: skin.bg,
        body: DuoCoverSpread(
          ground: faded.ground,
          cover: DuoCover(
            ink: faded.ink,
            title: loc.vaultTrashTitle,
            subtitle: loc.vaultTrashBannerText,
            onBack: _back,
            art: DuoCoverArt(
              shadowOpacity: .06,
              keys: [
                (
                  shape: _FadedKeys._second,
                  palette: faded,
                  pose: const KeyPose(90, 78, -58, 1.3),
                  opacity: .6,
                ),
                (
                  shape: _FadedKeys._first,
                  palette: faded,
                  pose: const KeyPose(322, 78, 58, 1.3),
                  opacity: 1,
                ),
              ],
            ),
            footer: hasItems
                ? KeyButton(
                    label: loc.vaultTrashEmpty,
                    minHeight: 58,
                    fill: skin.bg,
                    foreground: skin.danger,
                    onPressed: () => _confirmEmptyTrash(context, ref),
                  )
                : null,
          ),
          content: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: content,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: skin.bg,
      body: SafeArea(
        bottom: false,
        // 展开竖放时边距 28
        minimum: EdgeInsets.symmetric(horizontal: duo.isTall ? 8 : 0),
        child: Column(
          children: [
            DuoPageHeader(
              title: loc.vaultTrashTitle,
              subtitle: loc.vaultTrashBannerText,
              onBack: _back,
              actions: [
                if (hasItems)
                  Semantics(
                    button: true,
                    child: GlassPill(
                      onTap: () => _confirmEmptyTrash(context, ref),
                      child: Text(
                        loc.vaultTrashEmpty,
                        style: context.appTitle(15, color: skin.danger),
                      ),
                    ),
                  ),
              ],
            ),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmEmptyTrash(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final loc = AppLocalizations.of(context);
    final confirmed = await showGlassConfirm(
      context: context,
      title: loc.vaultTrashConfirmEmptyTitle,
      content: loc.vaultTrashConfirmEmptyContent,
      cancelLabel: loc.commonCancel,
      confirmLabel: loc.vaultTrashConfirmEmptyAction,
      destructive: true,
      icon: GlassDialogIcon.trash,
      art: _DialogArt(
        itemIds: [
          for (final i in ref.read(trashListProvider).valueOrNull ?? const [])
            i.id,
        ],
      ),
    );
    if (!confirmed) return;
    final repo = ref.read(vaultRepositoryProvider);
    await repo?.emptyTrash();
  }
}

// ── 列表 ─────────────────────────────────────────────────────────────

class _TrashList extends StatelessWidget {
  final List<VaultItemModel> items;
  final ScrollController controller;
  final int columns;

  /// 底下空着时画两把灰钥匙。展开时封面上已经有了
  final bool showKeys;

  const _TrashList({
    required this.items,
    required this.controller,
    required this.columns,
    required this.showKeys,
  });

  @override
  Widget build(BuildContext context) {
    final textScale = math.max(1.0, MediaQuery.textScalerOf(context).scale(1));
    final rows = (items.length / columns).ceil();
    return LayoutBuilder(
      builder: (context, c) {
        // 列表短、底下空着时才画，不能垫在文字后面
        final free = c.maxHeight - rows * 74 * textScale;
        return Stack(
          children: [
            if (showKeys && free >= _FadedKeys.height)
              const PositionedDirectional(
                start: 0,
                bottom: 0,
                child: _FadedKeys(),
              ),
            ListView.builder(
              controller: controller,
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom + 24,
              ),
              itemCount: rows,
              itemBuilder: (context, i) => Column(
                key: ValueKey(items[i * columns].id),
                children: [
                  if (i > 0)
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: kHPadding,
                      endIndent: kHPadding,
                      color: context.skin.divider,
                    ),
                  if (columns == 1)
                    _TrashItem(item: items[i])
                  else
                    Row(
                      children: [
                        for (var j = i * columns; j < (i + 1) * columns; j++)
                          Expanded(
                            child: j < items.length
                                ? _TrashItem(item: items[j])
                                : const SizedBox.shrink(),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// 两把扔在一起的灰钥匙，纯装饰。
class _FadedKeys extends StatelessWidget {
  const _FadedKeys();

  static const height = 230.0;

  static final _first = KeyShape.build(KeyBow.clover, 'tr');
  static final _second = KeyShape.build(KeyBow.hex, 'tr2');

  @override
  Widget build(BuildContext context) {
    final palette = KeyPalette.faded(context.skin.brightness);
    const size = Size(402, height);
    // 整幅水平翻转后和设计稿的朝向一致
    return Transform.flip(
      flipX: true,
      child: Stack(
        children: [
          Opacity(
            opacity: .7,
            child: KeyArt(
              shape: _first,
              palette: palette,
              pose: const KeyPose(310, 100, 84, .92),
              size: size,
              shadowOpacity: 0,
            ),
          ),
          Opacity(
            opacity: .5,
            child: KeyArt(
              shape: _second,
              palette: palette,
              pose: const KeyPose(102, 146, -74, .8),
              size: size,
              shadowOpacity: 0,
            ),
          ),
        ],
      ),
    );
  }
}

/// 彻底删除和清空的确认头图：褪色的钥匙挂成一排，最多三把。
class _DialogArt extends StatelessWidget {
  final List<String> itemIds;
  const _DialogArt({required this.itemIds});

  @override
  Widget build(BuildContext context) {
    final palette = KeyPalette.faded(context.skin.brightness);
    final ids = itemIds.take(3).toList();
    return Container(
      height: 150,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.ground,
        borderRadius: BorderRadius.circular(24),
      ),
      child: LayoutBuilder(
        builder: (context, c) => Stack(
          children: [
            for (final (i, id) in ids.indexed)
              KeyArt(
                shape: KeyShape.forId(id),
                palette: palette,
                pose: ids.length == 1
                    ? const KeyPose(128, 66, -72, .86)
                    : KeyPose(
                        c.maxWidth / 2 + (i - (ids.length - 1) / 2) * 84,
                        40,
                        const [-4.0, 3.0, -2.0][i],
                        .54,
                      ),
                size: Size(c.maxWidth, 150),
                shadowOpacity: .12,
              ),
          ],
        ),
      ),
    );
  }
}

// ── 空态 ─────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final bool showKeys;
  const _EmptyState({required this.showKeys});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showKeys)
              const FittedBox(fit: BoxFit.scaleDown, child: _FadedKeys()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                AppLocalizations.of(context).vaultTrashEmptyTitle,
                textAlign: TextAlign.center,
                style: context.appTitle(24, color: context.skin.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 行：褪色的钥匙 + 标题 + 副标题 + 剩余天数 + 操作按钮 ───────────

class _TrashItem extends ConsumerWidget {
  final VaultItemModel item;
  const _TrashItem({required this.item});

  int get _daysLeft {
    if (item.deletedAt == null) return 30;
    final dt = DateTime.fromMillisecondsSinceEpoch(item.deletedAt!);
    final diff = DateTime.now().difference(dt).inDays;
    return (30 - diff).clamp(0, 30);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final daysLeft = _daysLeft;
    return Container(
      constraints: const BoxConstraints(minHeight: 74),
      // 菜单按钮四周有留白，往边上靠，三个点才和上面的“清空”对齐
      padding: const EdgeInsetsDirectional.fromSTEB(kHPadding, 10, 8, 10),
      child: Row(
        children: [
          KeyChip(
            itemId: item.id,
            palette: KeyPalette.faded(skin.brightness),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                    color: skin.textPrimary,
                  ),
                ),
                if (item.subtitle != null && item.subtitle!.isNotEmpty)
                  Text(
                    item.subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    // 用户名、邮箱在从右往左的语言里也按原样显示
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.33,
                      fontWeight: FontWeight.w500,
                      color: skin.textTertiary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // 剩余天数，最后三天标红
          Text(
            loc.vaultTrashDaysLeft(daysLeft),
            maxLines: 1,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: daysLeft <= 3 ? skin.danger : skin.textTertiary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          // 操作菜单（恢复 / 彻底删除）
          PopupMenuButton<String>(
            padding: EdgeInsets.zero,
            style: IconButton.styleFrom(
              fixedSize: const Size.square(44),
              minimumSize: const Size.square(44),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            icon: Icon(
              Icons.more_horiz_rounded,
              size: 21,
              color: skin.textTertiary,
            ),
            tooltip: loc.vaultTrashMenuTooltip,
            onSelected: (v) {
              if (v == 'restore') {
                _restore(context, ref);
              } else if (v == 'delete') {
                _deletePermanently(context);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'restore',
                child: Text(loc.vaultTrashMenuRestore),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text(
                  loc.vaultTrashMenuDelete,
                  style: TextStyle(color: skin.danger),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(vaultRepositoryProvider);
    await repo?.restore(item.id);
    if (context.mounted) {
      final loc = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.vaultTrashRestoredSnack(item.title))),
      );
    }
  }

  Future<void> _deletePermanently(BuildContext context) async {
    final loc = AppLocalizations.of(context);
    // 确认框开着时折叠或展开，这一行可能已经换掉，ref 不能再用，照样要删
    final container = ProviderScope.containerOf(context, listen: false);
    final repo = container.read(vaultRepositoryProvider);
    final confirmed = await showGlassConfirm(
      context: context,
      title: loc.vaultTrashConfirmDeleteTitle,
      content: loc.vaultTrashConfirmDeleteContent(item.title),
      cancelLabel: loc.commonCancel,
      confirmLabel: loc.commonDelete,
      destructive: true,
      icon: GlassDialogIcon.trash,
      art: _DialogArt(itemIds: [item.id]),
    );
    // 期间锁定过就不删
    if (!confirmed ||
        !identical(container.read(vaultRepositoryProvider), repo)) {
      return;
    }
    final deleted = await repo?.deletePermanently(item.id) ?? false;
    if (deleted && context.mounted) {
      final loc2 = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc2.vaultTrashDeletedSnack(item.title))),
      );
    }
  }
}
