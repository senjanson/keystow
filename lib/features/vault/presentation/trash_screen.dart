import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/colors.dart';
import '../domain/vault_item_model.dart';
import '../providers/vault_providers.dart';

class TrashScreen extends ConsumerWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;
    final trashAsync = ref.watch(trashListProvider);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('废纸篓'),
        actions: [
          trashAsync.maybeWhen(
            data: (items) => items.isNotEmpty
                ? TextButton(
                    onPressed: () => _confirmEmptyTrash(context, ref, colors),
                    child: Text(
                      '清空',
                      style: TextStyle(color: colors.error),
                    ),
                  )
                : const SizedBox.shrink(),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: trashAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('加载失败：$e')),
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.delete_outline,
                    size: 64,
                    color: colors.onSurface.withValues(alpha: 0.2),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '废纸篓为空',
                    style: TextStyle(
                      color: colors.onSurface.withValues(alpha: 0.4),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: items.length,
            itemBuilder: (ctx, i) =>
                _TrashItem(item: items[i], colors: colors),
          );
        },
      ),
    );
  }

  Future<void> _confirmEmptyTrash(
    BuildContext context,
    WidgetRef ref,
    dynamic colors,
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
            child: Text('清空', style: TextStyle(color: colors.error)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final repo = ref.read(vaultRepositoryProvider);
    await repo?.emptyTrash();
  }
}

// ── 废纸篓条目行 ──────────────────────────────────────────────────────

class _TrashItem extends ConsumerWidget {
  final VaultItemModel item;
  final dynamic colors;

  const _TrashItem({required this.item, required this.colors});

  IconData _typeIcon(VaultItemType type) {
    switch (type) {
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

  String _deletedAtLabel() {
    if (item.deletedAt == null) return '';
    final dt = DateTime.fromMillisecondsSinceEpoch(item.deletedAt!);
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays >= 1) return '${diff.inDays} 天前删除';
    if (diff.inHours >= 1) return '${diff.inHours} 小时前删除';
    return '${diff.inMinutes} 分钟前删除';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: colors.onSurface.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            _typeIcon(item.type),
            color: colors.onSurface.withValues(alpha: 0.4),
            size: 20,
          ),
        ),
        title: Text(
          item.title,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: colors.onSurface.withValues(alpha: 0.6),
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.subtitle != null)
              Text(
                item.subtitle!,
                style: TextStyle(
                  color: colors.onSurface.withValues(alpha: 0.35),
                  fontSize: 13,
                ),
              ),
            Text(
              _deletedAtLabel(),
              style: TextStyle(
                color: colors.onSurface.withValues(alpha: 0.3),
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 恢复
            IconButton(
              icon: Icon(Icons.restore, color: colors.primary),
              tooltip: '恢复',
              onPressed: () => _restore(context, ref),
            ),
            // 彻底删除
            IconButton(
              icon: Icon(Icons.delete_forever_outlined, color: colors.error),
              tooltip: '彻底删除',
              onPressed: () => _deletePermanently(context, ref),
            ),
          ],
        ),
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
            child: Text('删除', style: TextStyle(color: colors.error)),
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
