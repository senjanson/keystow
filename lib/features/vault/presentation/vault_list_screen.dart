import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/security/clipboard_service.dart';
import '../../../core/theme/colors.dart';
import '../../auth/providers/auth_provider.dart';
import '../../categories/providers/category_provider.dart';
import '../../settings/data/auto_backup_service.dart';
import '../../settings/data/cloud_backup_service.dart';
import '../domain/vault_item_model.dart';
import '../providers/vault_providers.dart';
import '../presentation/widgets/vault_item_icon.dart';

class VaultListScreen extends ConsumerStatefulWidget {
  const VaultListScreen({super.key});

  @override
  ConsumerState<VaultListScreen> createState() => _VaultListScreenState();
}

class _VaultListScreenState extends ConsumerState<VaultListScreen> {
  bool _searching = false;
  final _searchCtrl = TextEditingController();
  String? _filterCategoryId; // null = 全部
  bool _integrityChecked = false;
  bool _iosBackupGuideChecked = false;

  static const _iosBackupGuideShownKey = 'ios_backup_guide_shown_v1';

  @override
  void initState() {
    super.initState();
    // 首次进入页面时执行数据库完整性校验
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _runIntegrityCheck();
      if (!mounted) return;
      await _maybeShowIosBackupGuide();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── Task 11：数据库完整性校验 ──────────────────────────────────────

  Future<void> _runIntegrityCheck() async {
    if (_integrityChecked) return;
    _integrityChecked = true;
    final db = ref.read(sessionManagerProvider).database;
    if (db == null) return;
    final ok = await db.integrityCheck();
    if (!ok && mounted) {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('数据库完整性校验失败'),
          content: const Text(
            '检测到数据库可能已损坏。\n\n'
            '建议立即从备份中恢复数据，或联系开发者获取帮助。',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('忽略'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.push('/settings');
              },
              child: const Text('去恢复备份'),
            ),
          ],
        ),
      );
    }
  }

  // ── iOS 首次启动：引导配置外部备份目录 ──────────────────────────────
  //
  // iOS 沙盒限制：必须用户主动通过"文件"App 授权一个外部目录（或开启 iCloud
  // Drive），APP 才能在卸载后仍然保有备份。本 APP 首次启动时弹一次引导，
  // 展示给用户两条路径；用户选"稍后"则持久化一个标记，下次不再弹（但设置页
  // 顶部的红色警告仍会持续提醒未配置状态）。
  Future<void> _maybeShowIosBackupGuide() async {
    if (_iosBackupGuideChecked) return;
    _iosBackupGuideChecked = true;
    if (!Platform.isIOS) return;

    // 已完成任一安全配置 → 不弹
    if (await AutoBackupService.isAutoBackupConfigured()) return;

    // 已经弹过一次 → 不弹（避免骚扰）
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_iosBackupGuideShownKey) ?? false) return;
    if (!mounted) return;

    final action = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('请先配置自动备份'),
        content: const Text(
          '为了避免 APP 异常或被卸载时密码丢失，强烈建议你现在就启用自动备份。\n\n'
          'iOS 上必须满足以下任一条件才能启用：\n'
          '1. 通过"文件"App 选择一个外部目录（推荐 iCloud Drive 或第三方云盘文件夹）\n'
          '2. 开启 iCloud Drive 云备份\n\n'
          '你可以稍后在设置页随时更改。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'later'),
            child: const Text('稍后再说'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'icloud'),
            child: const Text('开启 iCloud'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, 'dir'),
            child: const Text('选择目录'),
          ),
        ],
      ),
    );

    // 用户主动选"稍后再说"才永久关闭引导；直接 dismiss (不可能，因为
    // barrierDismissible=false，但防御性处理) 或点了动作按钮却未完成配置
    // （如 Picker 里取消、iCloud 不可用）都保留下次再弹的机会，避免用户
    // 误操作后永久丢失引导入口。
    if (!mounted) return;
    if (action == null) return;
    if (action == 'later') {
      await prefs.setBool(_iosBackupGuideShownKey, true);
      return;
    }

    if (action == 'icloud') {
      if (!CloudBackupService.isICloudAvailable) {
        _showSnack('当前设备 iCloud 不可用，请改为选择外部目录');
        return;
      }
      final ok = await CloudBackupService.verifyICloudAvailable();
      if (!ok) {
        if (mounted) _showSnack('iCloud 不可用，请先在系统设置登录 iCloud Drive');
        return;
      }
      await CloudBackupService.setICloudEnabled(true);
      await prefs.setBool(_iosBackupGuideShownKey, true);
      if (mounted) _showSnack('iCloud Drive 备份已开启');
      return;
    }

    // action == 'dir'
    final displayName = await AutoBackupService.iosPickBackupDirectory();
    if (!mounted) return;
    if (displayName == null) {
      _showSnack('未选择目录，下次启动还会再提醒');
      return;
    }
    await prefs.setBool(_iosBackupGuideShownKey, true);
    _showSnack('已启用自动备份目录：$displayName');
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ── 搜索控制 ──────────────────────────────────────────────────────

  void _startSearch() {
    setState(() => _searching = true);
  }

  void _stopSearch() {
    setState(() {
      _searching = false;
      _searchCtrl.clear();
    });
    ref.read(searchNotifierProvider.notifier).clear();
  }

  // ── 排序菜单 ──────────────────────────────────────────────────────

  void _showSortMenu(BuildContext context) {
    final current = ref.read(vaultSortOrderProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                '排序方式',
                style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                  color: colors.onSurface.withValues(alpha: 0.55),
                ),
              ),
            ),
            _SortOption(
              label: '分组显示',
              icon: Icons.folder_outlined,
              selected: current == VaultSortOrder.grouped,
              onTap: () {
                ref.read(vaultSortOrderProvider.notifier).state =
                    VaultSortOrder.grouped;
                Navigator.pop(ctx);
              },
            ),
            _SortOption(
              label: '字母排序',
              icon: Icons.sort_by_alpha,
              selected: current == VaultSortOrder.alphabetical,
              onTap: () {
                ref.read(vaultSortOrderProvider.notifier).state =
                    VaultSortOrder.alphabetical;
                Navigator.pop(ctx);
              },
            ),
            _SortOption(
              label: '最近使用',
              icon: Icons.history,
              selected: current == VaultSortOrder.recentlyUsed,
              onTap: () {
                ref.read(vaultSortOrderProvider.notifier).state =
                    VaultSortOrder.recentlyUsed;
                Navigator.pop(ctx);
              },
            ),
            _SortOption(
              label: '添加时间',
              icon: Icons.calendar_today_outlined,
              selected: current == VaultSortOrder.addedTime,
              onTap: () {
                ref.read(vaultSortOrderProvider.notifier).state =
                    VaultSortOrder.addedTime;
                Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 监听 Cmd+F（macOS 菜单栏）触发的搜索激活信号
    ref.listen<int>(searchActivateProvider, (prev, next) {
      if ((prev ?? 0) != next && !_searching) _startSearch();
    });

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;
    final sortOrder = ref.watch(vaultSortOrderProvider);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: _buildAppBar(colors, sortOrder),
      body: _searching
          ? _SearchBody(ctrl: _searchCtrl)
          : Column(
              children: [
                _CategoryFilterBar(
                  selectedId: _filterCategoryId,
                  onSelected: (id) => setState(() => _filterCategoryId = id),
                ),
                Expanded(
                  child: _ListBody(
                    filterCategoryId: _filterCategoryId,
                    sortOrder: sortOrder,
                  ),
                ),
              ],
            ),
      floatingActionButton: _searching
          ? null
          : Padding(
              // Scaffold 用 viewPadding 定位 FAB，而非 MainShell 覆盖的 padding，
              // 需要手动补偿浮动导航栏的固定高度（92px）。
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).padding.bottom -
                    MediaQuery.of(context).viewPadding.bottom,
              ),
              child: FloatingActionButton(
                heroTag: 'add',
                onPressed: () => context.push('/vault/edit'),
                child: const Icon(Icons.add),
              ),
            ),
    );
  }

  AppBar _buildAppBar(dynamic colors, VaultSortOrder sortOrder) {
    if (_searching) {
      return AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _stopSearch,
        ),
        title: TextField(
          controller: _searchCtrl,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: '搜索标题或用户名…',
            border: InputBorder.none,
          ),
          onChanged: (q) =>
              ref.read(searchNotifierProvider.notifier).search(q),
        ),
      );
    }

    // 排序图标：非默认分组时高亮
    final sortActive = sortOrder != VaultSortOrder.grouped;

    return AppBar(
      title: const Text('密码库'),
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: _startSearch,
        ),
        // Task 9：排序按钮
        IconButton(
          icon: Icon(
            Icons.sort,
            color: sortActive ? colors.primary : null,
          ),
          tooltip: '排序方式',
          onPressed: () => _showSortMenu(context),
        ),
        IconButton(
          icon: const Icon(Icons.lock_outline),
          onPressed: () async {
            await ClipboardService.clear();
            await ref.read(vaultStatusProvider.notifier).lock();
          },
        ),
        PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'categories') context.push('/categories');
            if (value == 'trash') context.push('/trash');
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'categories', child: Text('管理分类')),
            const PopupMenuItem(
              value: 'trash',
              child: Row(
                children: [
                  Icon(Icons.delete_outline, size: 18),
                  SizedBox(width: 8),
                  Text('废纸篓'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── 排序选项行 ────────────────────────────────────────────────────────

class _SortOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SortOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return ListTile(
      leading: Icon(icon, color: selected ? primary : null),
      title: Text(
        label,
        style: selected
            ? TextStyle(color: primary, fontWeight: FontWeight.w600)
            : null,
      ),
      trailing: selected ? Icon(Icons.check, color: primary) : null,
      onTap: onTap,
    );
  }
}

// ── 分类过滤 Chip 栏 ─────────────────────────────────────────────────

class _CategoryFilterBar extends ConsumerWidget {
  final String? selectedId;
  final ValueChanged<String?> onSelected;

  const _CategoryFilterBar({
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoryListProvider);
    final allAsync = ref.watch(vaultListProvider);

    return categoriesAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (categories) {
        // 只展示有条目的分类
        final itemsWithCategory = allAsync.valueOrNull
                ?.where((i) => i.categoryId != null)
                .map((i) => i.categoryId!)
                .toSet() ??
            {};
        final visibleCats = categories
            .where((c) => itemsWithCategory.contains(c.id))
            .toList();

        if (visibleCats.isEmpty) return const SizedBox.shrink();

        return SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            children: [
              _FilterChip(
                label: '全部',
                icon: Icons.apps_outlined,
                selected: selectedId == null,
                onTap: () => onSelected(null),
              ),
              for (final cat in visibleCats)
                _FilterChip(
                  label: cat.name,
                  icon: cat.iconData,
                  selected: selectedId == cat.id,
                  onTap: () => onSelected(cat.id == selectedId ? null : cat.id),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? colors.primary : colors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected
                  ? Colors.white
                  : colors.onSurface.withValues(alpha: 0.6),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight:
                    selected ? FontWeight.w600 : FontWeight.normal,
                color: selected
                    ? Colors.white
                    : colors.onSurface.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 普通列表 ─────────────────────────────────────────────────────────

class _ListBody extends ConsumerWidget {
  final String? filterCategoryId;
  final VaultSortOrder sortOrder;

  const _ListBody({this.filterCategoryId, required this.sortOrder});

  /// 对列表应用排序
  List<VaultItemModel> _sorted(List<VaultItemModel> items) {
    final list = List<VaultItemModel>.from(items);
    switch (sortOrder) {
      case VaultSortOrder.grouped:
        return list; // 分组视图由下方逻辑处理
      case VaultSortOrder.alphabetical:
        list.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      case VaultSortOrder.recentlyUsed:
        list.sort((a, b) {
          final at = a.lastUsedAt ?? 0;
          final bt = b.lastUsedAt ?? 0;
          return bt.compareTo(at); // 降序（最近在前）
        });
      case VaultSortOrder.addedTime:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt)); // 降序（最新在前）
    }
    return list;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoryListProvider);
    final allAsync = ref.watch(vaultListProvider);

    return categoriesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('错误: $e')),
      data: (categories) {
        return allAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('错误: $e')),
          data: (allItems) {
            if (allItems.isEmpty) return const _EmptyHint();

            // 选中某个分类时，展示该分类的平铺列表（应用排序）
            if (filterCategoryId != null) {
              final filtered = _sorted(
                allItems.where((i) => i.categoryId == filterCategoryId).toList(),
              );
              if (filtered.isEmpty) return const _EmptyHint();
              return ListView.builder(
                padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
                itemCount: filtered.length,
                itemBuilder: (_, i) => _VaultItemTile(item: filtered[i]),
              );
            }

            // 非分组排序：平铺展示
            if (sortOrder != VaultSortOrder.grouped) {
              final sorted = _sorted(allItems);
              return ListView.builder(
                padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
                itemCount: sorted.length,
                itemBuilder: (_, i) => _VaultItemTile(item: sorted[i]),
              );
            }

            // 分组视图：构造扁平 entry 列表（header / item 交错），
            // 交给 ListView.builder 惰性构造，避免一次性 new 出上千个 Widget。
            final entries = <_GroupEntry>[];
            final Map<String?, List<VaultItemModel>> grouped = {};
            for (final item in allItems) {
              grouped.putIfAbsent(item.categoryId, () => []).add(item);
            }

            // 收藏区
            final favoriteIds = <String>{};
            final favorites = allItems.where((i) => i.isFavorite).toList();
            if (favorites.isNotEmpty) {
              entries.add(const _HeaderEntry(title: '收藏', icon: Icons.star_rounded));
              for (final f in favorites) {
                entries.add(_ItemEntry(f));
                favoriteIds.add(f.id);
              }
            }

            // 分类区（排除已在收藏区展示的条目）
            for (final cat in categories) {
              final catItems = (grouped[cat.id] ?? [])
                  .where((i) => !favoriteIds.contains(i.id))
                  .toList();
              if (catItems.isEmpty) continue;
              entries.add(_HeaderEntry(title: cat.name, icon: cat.iconData));
              for (final i in catItems) {
                entries.add(_ItemEntry(i));
              }
            }

            // 无分类区（排除已在收藏区展示的条目）
            final uncategorized = (grouped[null] ?? [])
                .where((i) => !favoriteIds.contains(i.id))
                .toList();
            if (uncategorized.isNotEmpty) {
              entries.add(const _HeaderEntry(
                title: '其他',
                icon: Icons.folder_outlined,
              ));
              for (final i in uncategorized) {
                entries.add(_ItemEntry(i));
              }
            }

            return ListView.builder(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).padding.bottom,
              ),
              itemCount: entries.length,
              itemBuilder: (_, index) {
                final entry = entries[index];
                if (entry is _HeaderEntry) {
                  return _SectionHeader(title: entry.title, icon: entry.icon);
                }
                return _VaultItemTile(item: (entry as _ItemEntry).item);
              },
            );
          },
        );
      },
    );
  }
}

// ── 搜索结果 ─────────────────────────────────────────────────────────

class _SearchBody extends ConsumerWidget {
  final TextEditingController ctrl;
  const _SearchBody({required this.ctrl});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(searchNotifierProvider);
    return state.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('搜索失败: $e')),
      data: (items) {
        if (ctrl.text.isEmpty) {
          return const Center(child: Text('输入关键词开始搜索'));
        }
        if (items.isEmpty) {
          return const Center(child: Text('未找到匹配的密码'));
        }
        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, i) => _VaultItemTile(item: items[i]),
        );
      },
    );
  }
}

// ── 分组视图的扁平 entry 类型 ─────────────────────────────────────────
//
// 用于分组 ListView.builder：把 section header 和 item 摆到同一个
// 扁平列表里，按 index 懒加载 widget，避免一次性构造所有子 Widget。

sealed class _GroupEntry {
  const _GroupEntry();
}

class _HeaderEntry extends _GroupEntry {
  final String title;
  final IconData icon;
  const _HeaderEntry({required this.title, required this.icon});
}

class _ItemEntry extends _GroupEntry {
  final VaultItemModel item;
  const _ItemEntry(this.item);
}

// ── 组件 ─────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            title,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _VaultItemTile extends ConsumerWidget {
  final VaultItemModel item;
  const _VaultItemTile({required this.item});

  // ── Task 10：长按快速复制 ──────────────────────────────────────────

  Future<void> _onLongPress(BuildContext context) async {
    // secureNote 和 identity 没有可快速复制的字段
    if (item.type == VaultItemType.secureNote ||
        item.type == VaultItemType.identity) {
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => _QuickCopySheet(item: item),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: colors.error,
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      confirmDismiss: (_) => showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('移入废纸篓'),
          content: Text('"${item.title}" 将移入废纸篓，可在废纸篓中恢复或彻底删除。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('移入废纸篓', style: TextStyle(color: colors.error)),
            ),
          ],
        ),
      ),
      onDismissed: (_) async {
        final repo = ref.read(vaultRepositoryProvider);
        await repo?.delete(item.id);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: VaultItemIcon(
            iconType: item.iconType,
            iconValue: item.iconValue,
            itemType: item.type,
            size: 40,
          ),
          title: Text(
            item.title,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          subtitle: item.subtitle != null
              ? Text(
                  item.subtitle!,
                  style: TextStyle(
                    color: colors.onSurface.withValues(alpha: 0.55),
                    fontSize: 13,
                  ),
                )
              : null,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (item.isFavorite)
                Icon(Icons.star_rounded, color: colors.primary, size: 18),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right,
                color: colors.onSurface.withValues(alpha: 0.3),
                size: 20,
              ),
            ],
          ),
          onTap: () {
            ref.read(vaultRepositoryProvider)?.recordUsage(item.id);
            context.push('/vault/${item.id}');
          },
          onLongPress: () => _onLongPress(context),
        ),
      ),
    );
  }
}

// ── 长按快速复制底部弹窗 ──────────────────────────────────────────────

class _QuickCopySheet extends ConsumerStatefulWidget {
  final VaultItemModel item;

  const _QuickCopySheet({required this.item});

  @override
  ConsumerState<_QuickCopySheet> createState() => _QuickCopySheetState();
}

class _QuickCopySheetState extends ConsumerState<_QuickCopySheet> {
  VaultItemDetail? _detail;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    try {
      final repo = ref.read(vaultRepositoryProvider);
      final detail = await repo?.getDetail(widget.item.id);
      if (mounted) setState(() { _detail = detail; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = '$e'; _loading = false; });
    }
  }

  Future<void> _copy(String value, String label) async {
    await ClipboardService.copyWithAutoClear(value);
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('已复制$label（30 秒后自动清除）'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 标题
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.item.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          if (widget.item.subtitle != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  widget.item.subtitle!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
                  ),
                ),
              ),
            ),
          const Divider(height: 1),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            )
          else if (_error != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('加载失败：$_error', style: const TextStyle(color: Colors.red)),
            )
          else
            _buildActions(),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildActions() {
    final detail = _detail;
    if (detail == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('无法加载数据'),
      );
    }

    final actions = <Widget>[];

    if (detail.loginData != null) {
      final login = detail.loginData!;
      if (login.username != null && login.username!.isNotEmpty) {
        actions.add(ListTile(
          leading: const Icon(Icons.person_outline),
          title: const Text('复制用户名'),
          subtitle: Text(
            login.username!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
          ),
          onTap: () => _copy(login.username!, '用户名'),
        ));
      }
      if (login.password != null && login.password!.isNotEmpty) {
        actions.add(ListTile(
          leading: const Icon(Icons.lock_outline),
          title: const Text('复制密码'),
          subtitle: const Text('••••••••', style: TextStyle(fontSize: 13)),
          onTap: () => _copy(login.password!, '密码'),
        ));
      }
      if (login.totp != null && login.totp!.isNotEmpty) {
        actions.add(ListTile(
          leading: const Icon(Icons.timer_outlined),
          title: const Text('复制 TOTP 密钥'),
          onTap: () => _copy(login.totp!, 'TOTP 密钥'),
        ));
      }
    }

    if (detail.cardData != null) {
      final card = detail.cardData!;
      if (card.number != null && card.number!.isNotEmpty) {
        final masked = card.number!.length > 4
            ? '•••• ${card.number!.substring(card.number!.length - 4)}'
            : card.number!;
        actions.add(ListTile(
          leading: const Icon(Icons.credit_card_outlined),
          title: const Text('复制卡号'),
          subtitle: Text(masked, style: const TextStyle(fontSize: 13)),
          onTap: () => _copy(card.number!, '卡号'),
        ));
      }
      if (card.cvv != null && card.cvv!.isNotEmpty) {
        actions.add(ListTile(
          leading: const Icon(Icons.pin_outlined),
          title: const Text('复制 CVV'),
          subtitle: const Text('•••', style: TextStyle(fontSize: 13)),
          onTap: () => _copy(card.cvv!, 'CVV'),
        ));
      }
    }

    if (actions.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('该类型没有可快速复制的字段'),
      );
    }

    return Column(children: actions);
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.lock_outline,
            size: 64,
            color: Theme.of(context)
                .colorScheme
                .primary
                .withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            '还没有密码',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '点击右下角 + 添加第一条',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.35),
            ),
          ),
        ],
      ),
    );
  }
}
