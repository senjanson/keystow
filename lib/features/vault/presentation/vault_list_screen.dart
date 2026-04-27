import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/security/clipboard_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../../categories/providers/category_provider.dart';
import '../../settings/data/auto_backup_service.dart';
import '../../settings/data/cloud_backup_service.dart';
import '../domain/vault_item_model.dart';
import '../providers/vault_providers.dart';
import '../presentation/widgets/vault_item_icon.dart';

// ── Liquid Glass 设计令牌 ──────────────────────────────────────────────
//
// 取自 design_handoff_password_vault/README.md。这里只列首页用到的；
// 后续替换其他页面时再补全到 core/theme/。

const _kCardRadius = 16.0;
const _kPillRadius = 100.0;
const _kHPadding = 14.0;

const _kBgTop = Color(0xFFF5F5F7);
const _kBgBottom = Color(0xFFECECEE);
const _kInk = Color(0xFF111111);

const _kInk60 = Color(0x99000000);
const _kInk45 = Color(0x73000000);
const _kInk40 = Color(0x66000000);
const _kInk35 = Color(0x59000000);
const _kInk30 = Color(0x4D000000);
const _kInk22 = Color(0x38000000);
const _kInk08 = Color(0x14000000);
const _kInk06 = Color(0x0F000000);
const _kInk05 = Color(0x0D000000);

const _kGlassFill = Color(0x8CFFFFFF); // 55%
const _kGlassPillFill = Color(0x99FFFFFF); // 60%

const _kMonoFamily = 'monospace';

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

  // ── 数据库完整性校验 ─────────────────────────────────────────────────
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
  Future<void> _maybeShowIosBackupGuide() async {
    if (_iosBackupGuideChecked) return;
    _iosBackupGuideChecked = true;
    if (!Platform.isIOS) return;

    if (await AutoBackupService.isAutoBackupConfigured()) return;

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

  // ── 搜索控制 ─────────────────────────────────────────────────────────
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

  // ── 排序菜单（保留原业务，改为 Liquid Glass 风格 sheet） ────────────
  void _showSortMenu(BuildContext context) {
    final current = ref.read(vaultSortOrderProvider);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SortSheet(current: current, ref: ref),
    );
  }

  void _lock() async {
    await ClipboardService.clear();
    await ref.read(vaultStatusProvider.notifier).lock();
  }

  void _showOverflow() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _OverflowSheet(
        onCategories: () {
          Navigator.pop(ctx);
          context.push('/categories');
        },
        onTrash: () {
          Navigator.pop(ctx);
          context.push('/trash');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(searchActivateProvider, (prev, next) {
      if ((prev ?? 0) != next && !_searching) _startSearch();
    });

    final sortOrder = ref.watch(vaultSortOrderProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // 渐变背景
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_kBgTop, _kBgBottom],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: _searching
                ? _buildSearchingBody()
                : _buildNormalBody(sortOrder),
          ),
        ],
      ),
    );
  }

  Widget _buildNormalBody(VaultSortOrder sortOrder) {
    return Column(
      children: [
        _Header(
          sortOrder: sortOrder,
          onSort: () => _showSortMenu(context),
          onSearch: _startSearch,
          onLock: _lock,
          onMore: _showOverflow,
        ),
        const SizedBox(height: 8),
        const _CountMeta(),
        _CategoryFilterBar(
          selectedId: _filterCategoryId,
          onSelected: (id) => setState(() => _filterCategoryId = id),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: _ListBody(
            filterCategoryId: _filterCategoryId,
            sortOrder: sortOrder,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchingBody() {
    return Column(
      children: [
        _SearchHeader(
          ctrl: _searchCtrl,
          onClose: _stopSearch,
          onChanged: (q) => ref.read(searchNotifierProvider.notifier).search(q),
        ),
        Expanded(child: _SearchBody(ctrl: _searchCtrl)),
      ],
    );
  }
}

// ── 顶部头部（Liquid Glass） ──────────────────────────────────────────
class _Header extends StatelessWidget {
  final VaultSortOrder sortOrder;
  final VoidCallback onSort;
  final VoidCallback onSearch;
  final VoidCallback onLock;
  final VoidCallback onMore;

  const _Header({
    required this.sortOrder,
    required this.onSort,
    required this.onSearch,
    required this.onLock,
    required this.onMore,
  });

  String get _sortLabel {
    switch (sortOrder) {
      case VaultSortOrder.grouped:
        return 'Grouped';
      case VaultSortOrder.alphabetical:
        return 'A → Z';
      case VaultSortOrder.recentlyUsed:
        return 'Recent';
      case VaultSortOrder.addedTime:
        return 'Newest';
    }
  }

  IconData get _sortIcon {
    switch (sortOrder) {
      case VaultSortOrder.grouped:
        return Icons.folder_outlined;
      case VaultSortOrder.alphabetical:
        return Icons.sort_by_alpha;
      case VaultSortOrder.recentlyUsed:
        return Icons.history;
      case VaultSortOrder.addedTime:
        return Icons.calendar_today_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          _kHPadding + 4, 8, _kHPadding + 4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _GlassPill(
                onTap: onSort,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_sortIcon, size: 14, color: _kInk60),
                      SizedBox(width: 6),
                      Text(
                        _sortLabel,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: _kInk,
                          letterSpacing: -0.2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  _GlassIconPill(
                    icon: Icons.search_rounded,
                    iconSize: 17,
                    onTap: onSearch,
                  ),
                  SizedBox(width: 6),
                  _GlassIconPill(
                    icon: Icons.lock_outline_rounded,
                    iconSize: 15,
                    onTap: onLock,
                  ),
                  SizedBox(width: 6),
                  _GlassIconPill(
                    icon: Icons.more_horiz_rounded,
                    iconSize: 16,
                    onTap: onMore,
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Vault',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
                  color: _kInk,
                  height: 1.0,
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  '密码库',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black.withValues(alpha: 0.30),
                    height: 1.0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── 计数元信息 ─────────────────────────────────────────────────────────
class _CountMeta extends ConsumerWidget {
  const _CountMeta();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allAsync = ref.watch(vaultListProvider);
    final n = allAsync.valueOrNull?.length ?? 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(_kHPadding + 4, 0, _kHPadding + 4, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          '$n items · $n 项',
          style: const TextStyle(
            fontSize: 10.5,
            color: _kInk40,
            letterSpacing: 0.04,
            fontFamily: _kMonoFamily,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

// ── 玻璃药丸（无图标内容版） ───────────────────────────────────────────
class _GlassPill extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _GlassPill({
    required this.child,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(_kPillRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Material(
          color: _kGlassPillFill,
          child: InkWell(
            onTap: onTap,
            child: Container(
              height: 32,
              padding: EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_kPillRadius),
                border: Border.all(color: _kInk08, width: 0.5),
              ),
              alignment: Alignment.center,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassIconPill extends StatelessWidget {
  final IconData icon;
  final double iconSize;
  final VoidCallback? onTap;

  const _GlassIconPill({
    required this.icon,
    this.iconSize = 17,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // 圆角矩形 pill（不是圆形）：minWidth 32 / 高度 32 / 横向 padding 10。
    // 见 design device.jsx GlassPill。单图标场景下视觉宽度 ≈ 36。
    return ClipRRect(
      borderRadius: BorderRadius.circular(_kPillRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Material(
          color: _kGlassPillFill,
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_kPillRadius),
                border: Border.all(color: _kInk08, width: 0.5),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: iconSize, color: _kInk60),
            ),
          ),
        ),
      ),
    );
  }
}

// ── 玻璃卡片 ───────────────────────────────────────────────────────────
class _GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry margin;

  const _GlassCard({
    required this.child,
    this.margin = const EdgeInsets.symmetric(horizontal: _kHPadding),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_kCardRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _kGlassFill,
              borderRadius: BorderRadius.circular(_kCardRadius),
              border: Border.all(color: _kInk06, width: 0.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  offset: Offset(0, 1),
                  blurRadius: 2,
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

// ── 排序底部弹窗（玻璃风） ────────────────────────────────────────────
class _SortSheet extends StatelessWidget {
  final VaultSortOrder current;
  final WidgetRef ref;
  const _SortSheet({required this.current, required this.ref});

  void _select(BuildContext context, VaultSortOrder order) {
    ref.read(vaultSortOrderProvider.notifier).state = order;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(_kHPadding, 8, _kHPadding, 12),
        child: _GlassCard(
          margin: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'SORT  ·  排序',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                      color: _kInk40,
                    ),
                  ),
                ),
              ),
              _SortRow(
                label: '分组显示',
                en: 'Grouped',
                icon: Icons.folder_outlined,
                selected: current == VaultSortOrder.grouped,
                onTap: () => _select(context, VaultSortOrder.grouped),
              ),
              _SortRow(
                label: '字母排序',
                en: 'Alphabetical',
                icon: Icons.sort_by_alpha,
                selected: current == VaultSortOrder.alphabetical,
                onTap: () => _select(context, VaultSortOrder.alphabetical),
              ),
              _SortRow(
                label: '最近使用',
                en: 'Recently used',
                icon: Icons.history,
                selected: current == VaultSortOrder.recentlyUsed,
                onTap: () => _select(context, VaultSortOrder.recentlyUsed),
              ),
              _SortRow(
                label: '添加时间',
                en: 'Added',
                icon: Icons.calendar_today_outlined,
                selected: current == VaultSortOrder.addedTime,
                onTap: () => _select(context, VaultSortOrder.addedTime),
                isLast: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SortRow extends StatelessWidget {
  final String label;
  final String en;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final bool isLast;

  const _SortRow({
    required this.label,
    required this.en,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(
                  bottom: BorderSide(color: _kInk06, width: 0.5),
                ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 18, color: _kInk60),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    en,
                    style: const TextStyle(
                      fontSize: 14.5,
                      color: _kInk,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      color: _kInk40,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_rounded, size: 18, color: _kInk),
          ],
        ),
      ),
    );
  }
}

// ── 顶部右侧"更多"弹窗 ─────────────────────────────────────────────
class _OverflowSheet extends StatelessWidget {
  final VoidCallback onCategories;
  final VoidCallback onTrash;

  const _OverflowSheet({required this.onCategories, required this.onTrash});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(_kHPadding, 8, _kHPadding, 12),
        child: _GlassCard(
          margin: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SortRow(
                label: '管理分类',
                en: 'Categories',
                icon: Icons.folder_outlined,
                selected: false,
                onTap: onCategories,
              ),
              _SortRow(
                label: '废纸篓',
                en: 'Trash',
                icon: Icons.delete_outline,
                selected: false,
                onTap: onTrash,
                isLast: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── 搜索头部 ───────────────────────────────────────────────────────────
class _SearchHeader extends StatelessWidget {
  final TextEditingController ctrl;
  final VoidCallback onClose;
  final ValueChanged<String> onChanged;

  const _SearchHeader({
    required this.ctrl,
    required this.onClose,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          _kHPadding + 4, 10, _kHPadding + 4, 8),
      child: Row(
        children: [
          _GlassIconPill(icon: Icons.arrow_back_rounded, onTap: onClose),
          SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(_kPillRadius),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  height: 36,
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: _kGlassPillFill,
                    borderRadius: BorderRadius.circular(_kPillRadius),
                    border: Border.all(color: _kInk08, width: 0.5),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search_rounded,
                          size: 16, color: _kInk40),
                      SizedBox(width: 8),
                      Expanded(
                        child: Center(
                          child: TextField(
                            controller: ctrl,
                            autofocus: true,
                            onChanged: onChanged,
                            style: const TextStyle(
                              fontSize: 14,
                              color: _kInk,
                              letterSpacing: -0.2,
                              height: 1.0,
                            ),
                            decoration: const InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              contentPadding:
                                  EdgeInsets.symmetric(horizontal: 4),
                              hintText: '搜索标题或用户名…',
                              hintStyle: TextStyle(
                                fontSize: 14,
                                color: _kInk40,
                                height: 1.0,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 分类过滤芯片栏 ─────────────────────────────────────────────────────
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
        final allItems = allAsync.valueOrNull ?? const <VaultItemModel>[];
        final itemsWithCategory = allItems
            .where((i) => i.categoryId != null)
            .map((i) => i.categoryId!)
            .toSet();
        final visibleCats = categories
            .where((c) => itemsWithCategory.contains(c.id))
            .toList();

        if (visibleCats.isEmpty) return const SizedBox.shrink();

        // 计数
        final totalCount = allItems.length;

        return SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: _kHPadding),
            children: [
              _Chip(
                label: 'All',
                cn: '全部',
                count: totalCount,
                selected: selectedId == null,
                onTap: () => onSelected(null),
              ),
              for (final cat in visibleCats)
                _Chip(
                  label: cat.name,
                  cn: null,
                  count: allItems
                      .where((i) => i.categoryId == cat.id)
                      .length,
                  selected: selectedId == cat.id,
                  onTap: () =>
                      onSelected(cat.id == selectedId ? null : cat.id),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final String? cn;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.cn,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? _kInk : _kInk05;
    final fg = selected ? Colors.white : _kInk;
    final cnColor = selected
        ? Colors.white.withValues(alpha: 0.55)
        : _kInk35;
    final countColor = selected
        ? Colors.white.withValues(alpha: 0.55)
        : _kInk30;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(right: 6),
        padding: EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(_kPillRadius),
          border: selected
              ? null
              : Border.all(color: _kInk06, width: 0.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: fg,
                letterSpacing: -0.1,
              ),
            ),
            if (cn != null) ...[
              const SizedBox(width: 6),
              Text(
                cn!,
                style: TextStyle(fontSize: 10, color: cnColor),
              ),
            ],
            const SizedBox(width: 6),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 10,
                color: countColor,
                fontFamily: _kMonoFamily,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 列表主体 ───────────────────────────────────────────────────────────
class _ListBody extends ConsumerWidget {
  final String? filterCategoryId;
  final VaultSortOrder sortOrder;

  const _ListBody({this.filterCategoryId, required this.sortOrder});

  /// 对列表应用排序
  List<VaultItemModel> _sorted(List<VaultItemModel> items) {
    final list = List<VaultItemModel>.from(items);
    switch (sortOrder) {
      case VaultSortOrder.grouped:
        return list;
      case VaultSortOrder.alphabetical:
        list.sort((a, b) =>
            a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      case VaultSortOrder.recentlyUsed:
        list.sort((a, b) {
          final at = a.lastUsedAt ?? 0;
          final bt = b.lastUsedAt ?? 0;
          return bt.compareTo(at);
        });
      case VaultSortOrder.addedTime:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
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

            final bottomPad = MediaQuery.of(context).padding.bottom + 80;

            // 选中分类：平铺单卡
            if (filterCategoryId != null) {
              final filtered = _sorted(
                allItems
                    .where((i) => i.categoryId == filterCategoryId)
                    .toList(),
              );
              if (filtered.isEmpty) return const _EmptyHint();
              final cat = categories.firstWhere(
                (c) => c.id == filterCategoryId,
                orElse: () => categories.first,
              );
              return ListView(
                padding: EdgeInsets.fromLTRB(0, 6, 0, bottomPad),
                children: [
                  _SectionHeader(en: cat.name, cn: null, count: filtered.length),
                  _GlassCard(
                    child: Column(
                      children: [
                        for (var i = 0; i < filtered.length; i++)
                          _VaultItemTile(
                            item: filtered[i],
                            isLast: i == filtered.length - 1,
                          ),
                      ],
                    ),
                  ),
                ],
              );
            }

            // 非分组：单卡平铺
            if (sortOrder != VaultSortOrder.grouped) {
              final sorted = _sorted(allItems);
              return ListView(
                padding: EdgeInsets.fromLTRB(0, 6, 0, bottomPad),
                children: [
                  _SectionHeader(
                    en: _sortHeaderEn(sortOrder),
                    cn: _sortHeaderCn(sortOrder),
                    count: sorted.length,
                  ),
                  _GlassCard(
                    child: Column(
                      children: [
                        for (var i = 0; i < sorted.length; i++)
                          _VaultItemTile(
                            item: sorted[i],
                            isLast: i == sorted.length - 1,
                          ),
                      ],
                    ),
                  ),
                ],
              );
            }

            // 分组视图：每个 section 一张玻璃卡
            final favoriteIds = <String>{};
            final favorites = allItems.where((i) => i.isFavorite).toList();

            // 按分类分桶
            final byCategory = <String?, List<VaultItemModel>>{};
            for (final item in allItems) {
              byCategory.putIfAbsent(item.categoryId, () => []).add(item);
            }

            final sections = <Widget>[];

            if (favorites.isNotEmpty) {
              for (final f in favorites) {
                favoriteIds.add(f.id);
              }
              sections.add(_SectionHeader(
                en: 'Favorites',
                cn: '收藏',
                count: favorites.length,
              ));
              sections.add(_GlassCard(
                child: Column(
                  children: [
                    for (var i = 0; i < favorites.length; i++)
                      _VaultItemTile(
                        item: favorites[i],
                        isLast: i == favorites.length - 1,
                      ),
                  ],
                ),
              ));
            }

            for (final cat in categories) {
              final catItems = (byCategory[cat.id] ?? [])
                  .where((i) => !favoriteIds.contains(i.id))
                  .toList();
              if (catItems.isEmpty) continue;
              sections.add(_SectionHeader(
                en: cat.name,
                cn: null,
                count: catItems.length,
              ));
              sections.add(_GlassCard(
                child: Column(
                  children: [
                    for (var i = 0; i < catItems.length; i++)
                      _VaultItemTile(
                        item: catItems[i],
                        isLast: i == catItems.length - 1,
                      ),
                  ],
                ),
              ));
            }

            final uncategorized = (byCategory[null] ?? [])
                .where((i) => !favoriteIds.contains(i.id))
                .toList();
            if (uncategorized.isNotEmpty) {
              sections.add(_SectionHeader(
                en: 'Other',
                cn: '其他',
                count: uncategorized.length,
              ));
              sections.add(_GlassCard(
                child: Column(
                  children: [
                    for (var i = 0; i < uncategorized.length; i++)
                      _VaultItemTile(
                        item: uncategorized[i],
                        isLast: i == uncategorized.length - 1,
                      ),
                  ],
                ),
              ));
            }

            return ListView(
              padding: EdgeInsets.fromLTRB(0, 2, 0, bottomPad),
              children: sections,
            );
          },
        );
      },
    );
  }

  String _sortHeaderEn(VaultSortOrder o) {
    switch (o) {
      case VaultSortOrder.alphabetical:
        return 'Alphabetical';
      case VaultSortOrder.recentlyUsed:
        return 'Recently used';
      case VaultSortOrder.addedTime:
        return 'Newest first';
      case VaultSortOrder.grouped:
        return 'All';
    }
  }

  String _sortHeaderCn(VaultSortOrder o) {
    switch (o) {
      case VaultSortOrder.alphabetical:
        return '字母排序';
      case VaultSortOrder.recentlyUsed:
        return '最近使用';
      case VaultSortOrder.addedTime:
        return '最新添加';
      case VaultSortOrder.grouped:
        return '全部';
    }
  }
}

// ── 搜索结果 ───────────────────────────────────────────────────────────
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
          return const Center(
            child: Text(
              '输入关键词开始搜索',
              style: TextStyle(color: _kInk40, fontSize: 14),
            ),
          );
        }
        if (items.isEmpty) {
          return const Center(
            child: Text(
              '未找到匹配的密码',
              style: TextStyle(color: _kInk40, fontSize: 14),
            ),
          );
        }
        final bottomPad = MediaQuery.of(context).padding.bottom + 80;
        return ListView(
          padding: EdgeInsets.fromLTRB(0, 6, 0, bottomPad),
          children: [
            _GlassCard(
              child: Column(
                children: [
                  for (var i = 0; i < items.length; i++)
                    _VaultItemTile(
                      item: items[i],
                      isLast: i == items.length - 1,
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

// ── 段落标题 ───────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String en;
  final String? cn;
  final int count;

  const _SectionHeader({
    required this.en,
    required this.cn,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          _kHPadding + 2, 18, _kHPadding + 2, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            en.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _kInk60,
              letterSpacing: 0.6,
            ),
          ),
          if (cn != null) ...[
            const SizedBox(width: 8),
            Text(
              cn!,
              style: const TextStyle(
                fontSize: 11,
                color: _kInk30,
                letterSpacing: 0,
              ),
            ),
          ],
          const Spacer(),
          Text(
            count.toString().padLeft(2, '0'),
            style: const TextStyle(
              fontSize: 10.5,
              color: _kInk30,
              fontFamily: _kMonoFamily,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

// ── 列表行（含滑动删除 + 长按快速复制） ─────────────────────────────────
class _VaultItemTile extends ConsumerWidget {
  final VaultItemModel item;
  final bool isLast;

  const _VaultItemTile({required this.item, required this.isLast});

  Future<void> _onLongPress(BuildContext context) async {
    if (item.type == VaultItemType.secureNote ||
        item.type == VaultItemType.identity) {
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _QuickCopySheet(item: item),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: const Color(0xFFFF3B30),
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
              child: const Text('移入废纸篓',
                  style: TextStyle(color: Color(0xFFFF3B30))),
            ),
          ],
        ),
      ),
      onDismissed: (_) async {
        final repo = ref.read(vaultRepositoryProvider);
        await repo?.delete(item.id);
      },
      child: InkWell(
        onTap: () {
          ref.read(vaultRepositoryProvider)?.recordUsage(item.id);
          context.push('/vault/${item.id}');
        },
        onLongPress: () => _onLongPress(context),
        child: Container(
          decoration: BoxDecoration(
            border: isLast
                ? null
                : const Border(
                    bottom: BorderSide(color: _kInk06, width: 0.5),
                  ),
          ),
          padding: EdgeInsets.fromLTRB(
              _kHPadding, 11, _kHPadding, 11),
          child: Row(
            children: [
              VaultItemIcon(
                iconType: item.iconType,
                iconValue: item.iconValue,
                itemType: item.type,
                size: 38,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: _kInk,
                        letterSpacing: -0.2,
                        height: 1.25,
                      ),
                    ),
                    if (item.subtitle != null) ...[
                      const SizedBox(height: 1),
                      Text(
                        item.subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: _kInk45,
                          fontFamily: _kMonoFamily,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (item.isFavorite) ...[
                Icon(
                  Icons.star_rounded,
                  size: 16,
                  color: _kInk60,
                ),
                SizedBox(width: 6),
              ],
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: _kInk22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── 长按快速复制底部弹窗（玻璃风） ────────────────────────────────────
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
      if (mounted) {
        setState(() {
          _detail = detail;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '$e';
          _loading = false;
        });
      }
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
      child: Padding(
        padding: const EdgeInsets.fromLTRB(_kHPadding, 8, _kHPadding, 12),
        child: _GlassCard(
          margin: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.item.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: _kInk,
                          letterSpacing: -0.2,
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
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      widget.item.subtitle!,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: _kInk45,
                        fontFamily: _kMonoFamily,
                      ),
                    ),
                  ),
                ),
              const Divider(height: 0.5, thickness: 0.5, color: _kInk06),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                )
              else if (_error != null)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    '加载失败：$_error',
                    style: const TextStyle(color: Color(0xFFFF3B30)),
                  ),
                )
              else
                _buildActions(),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActions() {
    final detail = _detail;
    if (detail == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('无法加载数据', style: TextStyle(color: _kInk60)),
      );
    }

    final actions = <Widget>[];

    if (detail.loginData != null) {
      final login = detail.loginData!;
      if (login.username != null && login.username!.isNotEmpty) {
        actions.add(_QuickCopyTile(
          icon: Icons.person_outline,
          en: 'Copy username',
          cn: '复制用户名',
          preview: login.username!,
          onTap: () => _copy(login.username!, '用户名'),
        ));
      }
      if (login.password != null && login.password!.isNotEmpty) {
        actions.add(_QuickCopyTile(
          icon: Icons.lock_outline,
          en: 'Copy password',
          cn: '复制密码',
          preview: '••••••••',
          onTap: () => _copy(login.password!, '密码'),
        ));
      }
      if (login.totp != null && login.totp!.isNotEmpty) {
        actions.add(_QuickCopyTile(
          icon: Icons.timer_outlined,
          en: 'Copy TOTP secret',
          cn: '复制 TOTP 密钥',
          preview: null,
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
        actions.add(_QuickCopyTile(
          icon: Icons.credit_card_outlined,
          en: 'Copy card number',
          cn: '复制卡号',
          preview: masked,
          onTap: () => _copy(card.number!, '卡号'),
        ));
      }
      if (card.cvv != null && card.cvv!.isNotEmpty) {
        actions.add(_QuickCopyTile(
          icon: Icons.pin_outlined,
          en: 'Copy CVV',
          cn: '复制 CVV',
          preview: '•••',
          onTap: () => _copy(card.cvv!, 'CVV'),
        ));
      }
    }

    if (actions.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          '该类型没有可快速复制的字段',
          style: TextStyle(color: _kInk60, fontSize: 13),
        ),
      );
    }

    // 分隔每行
    final rows = <Widget>[];
    for (var i = 0; i < actions.length; i++) {
      rows.add(actions[i]);
    }
    return Column(children: rows);
  }
}

class _QuickCopyTile extends StatelessWidget {
  final IconData icon;
  final String en;
  final String cn;
  final String? preview;
  final VoidCallback onTap;

  const _QuickCopyTile({
    required this.icon,
    required this.en,
    required this.cn,
    required this.preview,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 18, color: _kInk60),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text(
                        en,
                        style: const TextStyle(
                          fontSize: 14,
                          color: _kInk,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        cn,
                        style: const TextStyle(fontSize: 11, color: _kInk40),
                      ),
                    ],
                  ),
                  if (preview != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      preview!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: _kInk45,
                        fontFamily: _kMonoFamily,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.content_copy_rounded, size: 14, color: _kInk30),
          ],
        ),
      ),
    );
  }
}

// ── 空态 ───────────────────────────────────────────────────────────────
class _EmptyHint extends StatelessWidget {
  const _EmptyHint();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: _kGlassFill,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _kInk08, width: 0.5),
            ),
            child: const Icon(Icons.lock_outline, size: 26, color: _kInk60),
          ),
          const SizedBox(height: 14),
          const Text(
            'No items yet',
            style: TextStyle(
              fontSize: 16,
              color: _kInk,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            '还没有密码 · 点击右下角 + 添加',
            style: TextStyle(fontSize: 12, color: _kInk40),
          ),
        ],
      ),
    );
  }
}
