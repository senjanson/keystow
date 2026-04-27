import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/glass.dart';
import '../domain/vault_item_model.dart';
import '../providers/vault_providers.dart';
import 'widgets/vault_item_icon.dart';

class TrashScreen extends ConsumerWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trashAsync = ref.watch(trashListProvider);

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
                        children: const [
                          Icon(
                            Icons.arrow_back_rounded,
                            size: 16,
                            color: GlassColors.ink60,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Vault',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: GlassColors.ink60,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Column(
                      children: const [
                        Text(
                          'Trash',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: GlassColors.ink,
                          ),
                        ),
                        Text(
                          '废纸篓',
                          style: TextStyle(
                            fontSize: 10,
                            color: GlassColors.ink40,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    trashAsync.maybeWhen(
                      data: (items) => items.isEmpty
                          ? const _GhostPill()
                          : GlassPill(
                              onTap: () =>
                                  _confirmEmptyTrash(context, ref),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: const Text(
                                'Empty',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: GlassColors.warn,
                                ),
                              ),
                            ),
                      orElse: () => const _GhostPill(),
                    ),
                  ],
                ),
              ),

              // 30 天提示 banner
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 14, 0, 0),
                child: GlassCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: const [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: GlassColors.ink40,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Items auto-delete after 30 days.',
                              style: TextStyle(
                                fontSize: 12,
                                color: GlassColors.ink60,
                                height: 1.5,
                              ),
                            ),
                            Text(
                              '30 天后自动清除。',
                              style: TextStyle(
                                fontSize: 12,
                                color: GlassColors.ink40,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // 列表
              Expanded(
                child: trashAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: GlassColors.ink,
                    ),
                  ),
                  error: (e, _) => Center(
                    child: Text('加载失败：$e',
                        style: const TextStyle(color: GlassColors.ink55)),
                  ),
                  data: (items) {
                    if (items.isEmpty) return const _EmptyState();
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(0, 0, 0, 24),
                      children: [
                        GlassCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              for (int i = 0; i < items.length; i++)
                                _TrashItem(
                                  item: items[i],
                                  isLast: i == items.length - 1,
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmEmptyTrash(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('清空废纸篓'),
        content: const Text('废纸篓中的所有条目将被永久删除，无法恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('清空',
                style: TextStyle(color: GlassColors.warn)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final repo = ref.read(vaultRepositoryProvider);
    await repo?.emptyTrash();
  }
}

// ── 占位 pill（保持顶栏对齐） ────────────────────────────────────────

class _GhostPill extends StatelessWidget {
  const _GhostPill();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(width: 56, height: 32);
  }
}

// ── 空态 ─────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.delete_outline_rounded,
            size: 56,
            color: GlassColors.ink22,
          ),
          const SizedBox(height: 12),
          const Text(
            'Trash is empty',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: GlassColors.ink55,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            '废纸篓为空',
            style: TextStyle(fontSize: 12, color: GlassColors.ink35),
          ),
        ],
      ),
    );
  }
}

// ── 行：灰度品牌图标 + 标题 + 副标题 + 剩余天数 + 操作按钮 ─────────

class _TrashItem extends ConsumerWidget {
  final VaultItemModel item;
  final bool isLast;
  const _TrashItem({required this.item, required this.isLast});

  int get _daysLeft {
    if (item.deletedAt == null) return 30;
    final dt = DateTime.fromMillisecondsSinceEpoch(item.deletedAt!);
    final diff = DateTime.now().difference(dt).inDays;
    return (30 - diff).clamp(0, 30);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          // 灰度品牌图标（用 ColorFiltered 模拟 grayscale + opacity）
          ColorFiltered(
            colorFilter: const ColorFilter.matrix([
              0.2126, 0.7152, 0.0722, 0, 0,
              0.2126, 0.7152, 0.0722, 0, 0,
              0.2126, 0.7152, 0.0722, 0, 0,
              0,      0,      0,      0.7, 0,
            ]),
            child: VaultItemIcon(
              iconType: item.iconType,
              iconValue: item.iconValue,
              itemType: item.type,
              size: 36,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    color: GlassColors.ink,
                  ),
                ),
                if (item.subtitle != null && item.subtitle!.isNotEmpty)
                  Text(
                    item.subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: GlassColors.ink45,
                      fontFamily: kMonoFamily,
                    ),
                  ),
              ],
            ),
          ),
          // 剩余天数
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${_daysLeft}d left',
                style: const TextStyle(
                  fontSize: 11,
                  color: GlassColors.ink50,
                  fontFamily: kMonoFamily,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 1),
              Text(
                '剩 $_daysLeft 天',
                style: const TextStyle(
                  fontSize: 10,
                  color: GlassColors.ink35,
                ),
              ),
            ],
          ),
          // 操作菜单（恢复 / 彻底删除）
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_vert_rounded,
              size: 18,
              color: GlassColors.ink40,
            ),
            tooltip: '操作',
            onSelected: (v) {
              if (v == 'restore') {
                _restore(context, ref);
              } else if (v == 'delete') {
                _deletePermanently(context, ref);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'restore',
                child: Text('恢复'),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text('彻底删除',
                    style: TextStyle(color: GlassColors.warn)),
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"${item.title}" 已恢复')),
      );
    }
  }

  Future<void> _deletePermanently(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('彻底删除'),
        content: Text('"${item.title}" 将被永久删除，无法恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('删除',
                style: TextStyle(color: GlassColors.warn)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final repo = ref.read(vaultRepositoryProvider);
    await repo?.deletePermanently(item.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"${item.title}" 已彻底删除')),
      );
    }
  }
}
