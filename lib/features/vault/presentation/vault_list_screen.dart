import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/crypto/totp.dart';
import '../../../core/locale/user_error.dart';
import '../../../core/security/auto_lock_hold.dart';
import '../../../core/security/clipboard_service.dart';
import '../../../core/security/post_unlock_notice.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/providers/auth_provider.dart';
import '../../categories/domain/category_model.dart';
import '../../categories/providers/category_provider.dart';
import '../../settings/data/auto_backup_service.dart';
import '../../settings/data/cloud_backup_service.dart';
import '../domain/vault_item_model.dart';
import '../providers/vault_providers.dart';
import 'widgets/vault_home_extras.dart';
import 'widgets/vault_item_icon.dart';

/// 分类筛选里「收藏」的取值。和分类 id 共用 [vaultCategoryFilterProvider]，
/// 不改它的类型；分类 id 是 UUID，不会和它撞上。
const _kFavoritesFilter = '__favorites__';

/// 列表行里的条目卡片（行内）左边距，卡片本身离屏幕边 [kHPadding]
const double _kRowInset = 14;

/// 吸顶区：搜索行（上下各留 4，中间 40 高的点按区）
const double _kSearchRowExtent = 48;

/// 吸顶区：分类标签栏 40 高 + 底部 6
const double _kFilterBarExtent = 46;

/// 吸顶区没有分类标签栏时，搜索行下面再补的留白
const double _kSearchOnlyBottomGap = 4;

/// 本次解锁是否已跑过启动检查。
///
/// 切 tab 会重建 VaultListScreen，标记不能放在 State 里。依赖 repo 后，
/// 锁定再解锁时 repo 重建，标记随之重置。
final _startupChecksDoneProvider = StateProvider<bool>((ref) {
  ref.watch(vaultRepositoryProvider);
  return false;
});

/// 新的滚动视图从记下的位置开始（切页签回来、退出搜索后），滚动时随时记下位置。
class _RememberingScrollController extends ScrollController {
  final VaultListScrollMemory memory;

  /// 列表数据还没到时为 false：这时内容很短，滚动位置会被夹回 0，
  /// 不能把它记下来覆盖掉切页签前的位置。
  bool recording = true;

  _RememberingScrollController(this.memory) : super(keepScrollOffset: false) {
    addListener(() {
      if (recording && hasClients && positions.length == 1) {
        memory.offset = offset;
      }
    });
  }

  @override
  double get initialScrollOffset => memory.offset;
}

class VaultListScreen extends ConsumerStatefulWidget {
  const VaultListScreen({super.key});

  @override
  ConsumerState<VaultListScreen> createState() => _VaultListScreenState();
}

class _VaultListScreenState extends ConsumerState<VaultListScreen> {
  // 搜索词、分类筛选、滚动位置都放在 provider 里：切页签时这个页面会销毁重建
  late final TextEditingController _searchCtrl;
  late final _RememberingScrollController _scrollCtrl;

  bool get _searching => ref.read(vaultSearchQueryProvider) != null;

  static const _iosBackupGuideShownKey = 'ios_backup_guide_shown_v1';

  /// 引导弹过之后，这次启动内不再弹。没配置好就每次解锁都弹的话，自动锁定设成
  /// 30 秒的用户会被反复打断。
  static bool _iosBackupGuideShownThisLaunch = false;

  @override
  void initState() {
    super.initState();
    _searchCtrl =
        TextEditingController(text: ref.read(vaultSearchQueryProvider) ?? '');
    _scrollCtrl =
        _RememberingScrollController(ref.read(vaultListScrollMemoryProvider));
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      _showPostUnlockNotice();
      // 锁定前有没保存的编辑，先回到编辑页。这次不弹启动检查的引导，免得挡在前面
      if (await _reopenEditDraft()) return;
      if (mounted) _runStartupChecks();
    });
  }

  Future<bool> _reopenEditDraft() async {
    final route = await ref.read(editDraftStoreProvider).takeRouteToRestore();
    if (route == null || !mounted) return false;
    context.push(route);
    return true;
  }

  /// 上次锁定前没来得及展示的提示（比如导入被锁定打断），解锁后在这里补上。
  void _showPostUnlockNotice() {
    final notice = ref.read(postUnlockNoticeProvider);
    if (notice == null) return;
    ref.read(postUnlockNoticeProvider.notifier).state = null;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(notice(AppLocalizations.of(context))),
        duration: const Duration(seconds: 8),
      ),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  // ── 启动检查（每次解锁一次，按顺序执行） ─────────────────────────────
  Future<void> _runStartupChecks() async {
    final repo = ref.read(vaultRepositoryProvider);
    if (repo == null) return;
    final done = ref.read(_startupChecksDoneProvider.notifier);
    if (done.state) return;
    done.state = true;

    final healthy = await _checkIntegrity();
    // 库已损坏时不再做删除操作
    if (healthy) {
      try {
        await repo.purgeExpiredTrash();
      } catch (e) {
        debugPrint('Purging expired trash failed: ${e.runtimeType}');
      }
    }

    // 检查期间可能已离开页面或已锁定
    if (!mounted || !identical(ref.read(vaultRepositoryProvider), repo)) return;
    if (!healthy) {
      final goRestore = await _showIntegrityDialog();
      if (!mounted) return;
      if (goRestore) {
        context.push('/settings');
        return;
      }
    }

    try {
      await _maybeShowIosBackupGuide();
    } catch (e) {
      debugPrint('iOS backup guide failed: ${e.runtimeType}');
    }
  }

  // ── 数据库完整性校验 ─────────────────────────────────────────────────
  Future<bool> _checkIntegrity() async {
    final db = ref.read(sessionManagerProvider).database;
    if (db == null) return true;
    try {
      return await db.integrityCheck();
    } catch (e) {
      // 严重损坏时 PRAGMA 本身会报错，同样要提示用户
      debugPrint('Integrity check failed: ${e.runtimeType}');
      return false;
    }
  }

  /// 返回 true 表示用户选择去恢复备份。
  Future<bool> _showIntegrityDialog() async {
    final loc = AppLocalizations.of(context);
    final goRestore = await showDialog<bool>(
      context: context,
      barrierColor: context.skin.scrim,
      builder: (ctx) => GlassDialog(
        maxWidth: 290,
        radius: 20,
        headerIconBg: GlassDialogIcon.warn.bgOf(ctx.skin),
        headerIconRadius: GlassDialogIcon.warn.radius,
        headerIcon: GlassDialogIcon.warn.iconOf(ctx.skin),
        title: loc.vaultListDbIntegrityTitle,
        body: Padding(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 14),
          child: Text(
            loc.vaultListDbIntegrityContent,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: ctx.skin.textSecondary,
            ),
          ),
        ),
        actions: [
          GlassDialogAction(
            label: loc.vaultListDbIntegrityIgnore,
            onPressed: () => Navigator.pop(ctx, false),
          ),
          GlassDialogAction(
            label: loc.vaultListDbIntegrityRestore,
            emphasized: true,
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );
    return goRestore ?? false;
  }

  // ── iOS 首次启动：引导配置外部备份目录 ──────────────────────────────
  Future<void> _maybeShowIosBackupGuide() async {
    if (!Platform.isIOS) return;

    if (await AutoBackupService.isAutoBackupConfigured()) return;

    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_iosBackupGuideShownKey) ?? false) return;
    if (!mounted) return;
    if (_iosBackupGuideShownThisLaunch) return;
    _iosBackupGuideShownThisLaunch = true;

    // 安装包没开通 iCloud 或系统没登录时不推荐 iCloud，只留选择文件夹（A6）
    final iCloudUsable = await CloudBackupService.isICloudUsable();
    if (!mounted) return;

    final loc = AppLocalizations.of(context);
    final action = await showDialog<String>(
      context: context,
      barrierColor: context.skin.scrim,
      barrierDismissible: false,
      builder: (ctx) => GlassDialog(
        maxWidth: 290,
        radius: 20,
        headerIconBg: GlassDialogIcon.cloud.bgOf(ctx.skin),
        headerIconRadius: GlassDialogIcon.cloud.radius,
        headerIcon: GlassDialogIcon.cloud.iconOf(ctx.skin),
        title: loc.vaultListIosBackupTitle,
        body: Padding(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 14),
          child: Text(
            '${loc.vaultListIosBackupContent}\n\n'
            '${loc.iosBackupWirelessDataNote}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: ctx.skin.textSecondary,
            ),
          ),
        ),
        actions: [
          GlassDialogAction(
            label: loc.vaultListIosBackupChooseDir,
            emphasized: true,
            onPressed: () => Navigator.pop(ctx, 'dir'),
          ),
          if (iCloudUsable)
            GlassDialogAction(
              label: loc.vaultListIosBackupIcloud,
              onPressed: () => Navigator.pop(ctx, 'icloud'),
            ),
          GlassDialogAction(
            label: loc.vaultListIosBackupLater,
            onPressed: () => Navigator.pop(ctx, 'later'),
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
        _showSnack(loc.vaultListIosIcloudUnavailable);
        return;
      }
      final ok = await CloudBackupService.isICloudUsable();
      if (!ok) {
        if (mounted) _showSnack(loc.vaultListIosIcloudSignIn);
        return;
      }
      await CloudBackupService.setICloudEnabled(true);
      await prefs.setBool(_iosBackupGuideShownKey, true);
      if (mounted) _showSnack(loc.vaultListIosIcloudEnabled);
      return;
    }

    final String? displayName;
    try {
      displayName = await AutoLockHold.during(
        AutoBackupService.iosPickBackupDirectory,
      );
    } on BackupDirInsideAppException {
      if (mounted) _showSnack(loc.settingsBackupDirInsideApp);
      return;
    }
    if (!mounted) return;
    if (displayName == null) {
      _showSnack(loc.vaultListIosNoDirSelected);
      return;
    }
    await prefs.setBool(_iosBackupGuideShownKey, true);
    _showSnack(loc.vaultListIosDirEnabled(displayName));
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ── 搜索控制 ─────────────────────────────────────────────────────────
  void _startSearch() {
    ref.read(vaultSearchQueryProvider.notifier).state = _searchCtrl.text;
  }

  void _stopSearch() {
    _searchCtrl.clear();
    ref.read(vaultSearchQueryProvider.notifier).state = null;
    ref.read(searchNotifierProvider.notifier).clear();
  }

  void _onSearchChanged(String q) {
    ref.read(vaultSearchQueryProvider.notifier).state = q;
    ref.read(searchNotifierProvider.notifier).search(q);
  }

  /// 换了筛选或排序，列表内容整个变了，回到顶部
  void _resetScroll() {
    _scrollCtrl.memory.offset = 0;
    if (_scrollCtrl.hasClients) _scrollCtrl.jumpTo(0);
  }

  void _selectCategory(String? id) {
    if (id == ref.read(vaultCategoryFilterProvider)) return;
    ref.read(vaultCategoryFilterProvider.notifier).set(id);
    _resetScroll();
  }

  // ── 排序菜单（保留原业务，改为 Liquid Glass 风格 sheet） ────────────
  void _showSortMenu(BuildContext context) {
    final current = ref.read(vaultSortOrderProvider);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SortSheet(
        current: current,
        onSelected: (order) {
          Navigator.pop(ctx);
          if (order == ref.read(vaultSortOrderProvider)) return;
          ref.read(vaultSortOrderProvider.notifier).set(order);
          _resetScroll();
        },
      ),
    );
  }

  void _lock() async {
    // 清除前要读剪贴板确认归属，iOS 可能为此弹粘贴授权，不能让锁定等它
    unawaited(ClipboardService.clear());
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

  /// 所选筛选还有没有条目：收藏看有没有收藏条目，分类看该分类下有没有条目
  static bool _filterHasItems(String filterId, List<VaultItemModel> items) =>
      filterId == _kFavoritesFilter
          ? items.any((i) => i.isFavorite)
          : items.any((i) => i.categoryId == filterId);

  @override
  Widget build(BuildContext context) {
    // 导入的收尾可能比解锁晚一点点，这时页面已经建好，initState 里读不到
    ref.listen<PostUnlockNotice?>(postUnlockNoticeProvider, (_, next) {
      if (next != null) _showPostUnlockNotice();
    });

    ref.listen<int>(searchActivateProvider, (prev, next) {
      if ((prev ?? 0) != next && !_searching) _startSearch();
    });

    // 建索引：解锁后列表页一显示就开始，搜的时候不用再等
    ref.watch(vaultSearchIndexProvider);
    // iOS 键盘上方的密码建议，跟着条目变化同步给系统
    ref.watch(credentialIdentitySyncProvider);

    final sortOrder = ref.watch(vaultSortOrderProvider);
    final searching = ref.watch(vaultSearchQueryProvider) != null;

    // 所选分类（或收藏）已没有条目时筛选栏不再显示它，甚至整栏隐藏，用户无法
    // 取消筛选，会误以为密码库空了。筛选是持久化的，重启后读回来的也可能已经空了。
    var filterCategoryId = ref.watch(vaultCategoryFilterProvider);
    final listAsync = ref.watch(vaultListProvider);
    final items = listAsync.valueOrNull;
    if (filterCategoryId != null &&
        items != null &&
        !listAsync.isLoading &&
        !_filterHasItems(filterCategoryId, items)) {
      filterCategoryId = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(vaultCategoryFilterProvider.notifier).set(null);
      });
    }

    // Android 返回键：搜索中先退出搜索，不直接退出 App
    return PopScope(
      canPop: !searching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _searching) _stopSearch();
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        body: GlassBackground(
          child: SafeArea(
            bottom: false,
            child: searching
                ? _buildSearchingBody()
                : _buildNormalBody(sortOrder, filterCategoryId, listAsync),
          ),
        ),
      ),
    );
  }

  Widget _buildNormalBody(
    VaultSortOrder sortOrder,
    String? filterCategoryId,
    AsyncValue<List<VaultItemModel>> listAsync,
  ) {
    final loc = AppLocalizations.of(context);
    final categoriesAsync = ref.watch(categoryListProvider);
    final allItems = listAsync.valueOrNull ?? const <VaultItemModel>[];
    final filters = _FilterBarData.from(
      categoriesAsync.valueOrNull ?? const <CategoryModel>[],
      allItems,
    );

    // 数据到了才记滚动位置；到的那一刻换一个新的滚动视图，从记下的位置开始
    final ready = categoriesAsync.hasValue && listAsync.hasValue;
    _scrollCtrl.recording = ready;

    final showRecent =
        filterCategoryId == null && sortOrder == VaultSortOrder.grouped;

    return CustomScrollView(
      key: ValueKey<bool>(ready),
      controller: _scrollCtrl,
      slivers: [
        GlassSliverLargeTitle(
          title: loc.vaultListTitle,
          actions: [
            GlassIconButton(
              icon: Icons.lock_outline_rounded,
              iconSize: 15,
              label: loc.vaultA11yLock,
              onTap: _lock,
            ),
            GlassIconButton(
              icon: Icons.more_horiz_rounded,
              iconSize: 16,
              label: loc.vaultDetailMoreTooltip,
              onTap: _showOverflow,
            ),
          ],
        ),
        SliverPersistentHeader(
          pinned: true,
          delegate: _SearchFilterHeaderDelegate(
            showFilters: filters.visible,
            skin: context.skin,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SearchBox(
                  hint: loc.vaultListSearchCount(allItems.length),
                  sortOrder: sortOrder,
                  onSearch: _startSearch,
                  onSort: () => _showSortMenu(context),
                ),
                if (filters.visible)
                  _CategoryFilterBar(
                    data: filters,
                    selectedId: filterCategoryId,
                    onSelected: _selectCategory,
                  ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: VaultAlertCard()),
        if (showRecent) const SliverToBoxAdapter(child: VaultRecentlyUsedRow()),
        _ListBody(filterCategoryId: filterCategoryId, sortOrder: sortOrder),
      ],
    );
  }

  Widget _buildSearchingBody() {
    return Column(
      children: [
        _SearchHeader(
          ctrl: _searchCtrl,
          hint: AppLocalizations.of(context).vaultListSearchHint,
          onClose: _stopSearch,
          onChanged: _onSearchChanged,
        ),
        Expanded(child: _SearchBody(ctrl: _searchCtrl)),
      ],
    );
  }
}

IconData _sortIcon(VaultSortOrder order) {
  switch (order) {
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

// ── 吸顶区：常驻搜索框 + 分类标签 ─────────────────────────────────────

/// 固定逻辑高度；底和大标题收起后的工具栏一样用 [glassBarBackground]：
/// 实色皮肤不透明，玻璃皮肤半透明加模糊，列表从下面滚过时看不清字、不抢眼。
class _SearchFilterHeaderDelegate extends SliverPersistentHeaderDelegate {
  final bool showFilters;
  final AppSkin skin;
  final Widget child;

  _SearchFilterHeaderDelegate({
    required this.showFilters,
    required this.skin,
    required this.child,
  });

  double get _extent =>
      _kSearchRowExtent +
      (showFilters ? _kFilterBarExtent : _kSearchOnlyBottomGap);

  @override
  double get minExtent => _extent;

  @override
  double get maxExtent => _extent;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    // 高度是固定的，系统字号很大时限制一下缩放，不让文字撑出这块区域
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: glassBarBackground(
        skin,
        child: ClipRect(
          child: Align(alignment: Alignment.topCenter, child: child),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _SearchFilterHeaderDelegate old) => true;
}

/// 看起来像输入框的药丸，点了进入搜索态；右边是排序小按钮。
class _SearchBox extends StatelessWidget {
  final String hint;
  final VaultSortOrder sortOrder;
  final VoidCallback onSearch;
  final VoidCallback onSort;

  const _SearchBox({
    required this.hint,
    required this.sortOrder,
    required this.onSearch,
    required this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final loc = AppLocalizations.of(context);
    return Padding(
      // 排序按钮外有一圈 3 像素的透明点按区，右边距减 3，看得见的药丸离屏幕边 16
      padding: const EdgeInsets.fromLTRB(kHPadding, 4, kHPadding - 3, 4),
      child: SizedBox(
        height: kMinTapTarget,
        child: Row(
          children: [
            Expanded(
              // 整块 40 高都能点，看得见的药丸 36 高
              child: GlassTapTarget(
                label: loc.vaultA11ySearch,
                onTap: onSearch,
                child: Center(
                  child: SizedBox(
                    height: 36,
                    child: GlassPill(
                      onTap: onSearch,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            size: 16,
                            color: skin.textTertiary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              hint,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                color: skin.textTertiary,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 3),
            GlassIconButton(
              icon: _sortIcon(sortOrder),
              iconSize: 16,
              label: loc.vaultA11ySort,
              onTap: onSort,
            ),
          ],
        ),
      ),
    );
  }
}

// ── 排序底部弹窗（玻璃风） ────────────────────────────────────────────
class _SortSheet extends StatelessWidget {
  final VaultSortOrder current;
  final ValueChanged<VaultSortOrder> onSelected;
  const _SortSheet({required this.current, required this.onSelected});

  void _select(BuildContext context, VaultSortOrder order) => onSelected(order);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(kHPadding, 8, kHPadding, 12),
        child: GlassCard(
          margin: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    loc.vaultListSortSheetTitle.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                      color: context.skin.textTertiary,
                    ),
                  ),
                ),
              ),
              _SortRow(
                label: loc.vaultListSortLabelGrouped,
                icon: _sortIcon(VaultSortOrder.grouped),
                selected: current == VaultSortOrder.grouped,
                onTap: () => _select(context, VaultSortOrder.grouped),
              ),
              _SortRow(
                label: loc.vaultListSortLabelAlphabetical,
                icon: _sortIcon(VaultSortOrder.alphabetical),
                selected: current == VaultSortOrder.alphabetical,
                onTap: () => _select(context, VaultSortOrder.alphabetical),
              ),
              _SortRow(
                label: loc.vaultListSortLabelRecentlyUsed,
                icon: _sortIcon(VaultSortOrder.recentlyUsed),
                selected: current == VaultSortOrder.recentlyUsed,
                onTap: () => _select(context, VaultSortOrder.recentlyUsed),
              ),
              _SortRow(
                label: loc.vaultListSortLabelNewest,
                icon: _sortIcon(VaultSortOrder.addedTime),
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
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final bool isLast;

  const _SortRow({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: isLast
              ? null
              : Border(
                  bottom: BorderSide(color: skin.divider, width: 0.5),
                ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 18, color: skin.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14.5,
                  color: skin.textPrimary,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            if (selected)
              Icon(Icons.check_rounded, size: 18, color: skin.textPrimary),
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
    final loc = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(kHPadding, 8, kHPadding, 12),
        child: GlassCard(
          margin: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SortRow(
                label: loc.vaultListOverflowCategories,
                icon: Icons.folder_outlined,
                selected: false,
                onTap: onCategories,
              ),
              _SortRow(
                label: loc.vaultListOverflowTrash,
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
  final String hint;
  final VoidCallback onClose;
  final ValueChanged<String> onChanged;

  const _SearchHeader({
    required this.ctrl,
    required this.hint,
    required this.onClose,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    // 返回按钮外有一圈 3 像素的透明点按区，左边距减 3，看得见的药丸离屏幕边 16
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding - 3, 8, kHPadding, 6),
      child: Row(
        children: [
          GlassIconButton(
            icon: Icons.arrow_back_rounded,
            label: loc.vaultA11yBack,
            onTap: onClose,
          ),
          const SizedBox(width: 5),
          Expanded(
            child: SizedBox(
              height: 36,
              child: GlassPill(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: 16,
                      color: skin.textTertiary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Center(
                        child: TextField(
                          controller: ctrl,
                          autofocus: true,
                          onChanged: onChanged,
                          style: TextStyle(
                            fontSize: 14,
                            color: skin.textPrimary,
                            letterSpacing: -0.2,
                            height: 1.0,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 4),
                            hintText: hint,
                            hintStyle: TextStyle(
                              fontSize: 14,
                              color: skin.textTertiary,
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
        ],
      ),
    );
  }
}

// ── 分类过滤芯片栏 ─────────────────────────────────────────────────────

/// 分类标签栏要显示的内容：有条目的分类、各自的数量、收藏数量。
class _FilterBarData {
  final List<CategoryModel> categories;
  final Map<String, int> countByCategory;
  final int total;
  final int favorites;

  const _FilterBarData({
    required this.categories,
    required this.countByCategory,
    required this.total,
    required this.favorites,
  });

  factory _FilterBarData.from(
    List<CategoryModel> categories,
    List<VaultItemModel> items,
  ) {
    final counts = <String, int>{};
    var favorites = 0;
    for (final i in items) {
      if (i.isFavorite) favorites++;
      final c = i.categoryId;
      if (c != null) counts[c] = (counts[c] ?? 0) + 1;
    }
    return _FilterBarData(
      categories: categories.where((c) => counts.containsKey(c.id)).toList(),
      countByCategory: counts,
      total: items.length,
      favorites: favorites,
    );
  }

  /// 只有「全部」一个标签时不显示整栏
  bool get visible => categories.isNotEmpty || favorites > 0;
}

class _CategoryFilterBar extends StatelessWidget {
  final _FilterBarData data;
  final String? selectedId;
  final ValueChanged<String?> onSelected;

  const _CategoryFilterBar({
    required this.data,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: _kFilterBarExtent - 40),
      child: SizedBox(
        height: 40,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: kHPadding),
          children: [
            _Chip(
              label: loc.vaultListFilterAll,
              count: data.total,
              selected: selectedId == null,
              onTap: () => onSelected(null),
            ),
            if (data.favorites > 0)
              _Chip(
                label: loc.vaultListFilterFavorites,
                count: data.favorites,
                selected: selectedId == _kFavoritesFilter,
                onTap: () => onSelected(
                  selectedId == _kFavoritesFilter ? null : _kFavoritesFilter,
                ),
              ),
            for (final cat in data.categories)
              _Chip(
                label: cat.name,
                count: data.countByCategory[cat.id] ?? 0,
                selected: selectedId == cat.id,
                onTap: () => onSelected(cat.id == selectedId ? null : cat.id),
              ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final bg = selected ? skin.accent : skin.fillSubtle;
    final fg = selected ? skin.onAccent : skin.textPrimary;
    final countColor =
        selected ? skin.onAccent.withValues(alpha: 0.55) : skin.textDisabled;

    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          margin: const EdgeInsets.only(right: 6),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(kPillRadius),
            border: selected
                ? null
                : Border.all(color: skin.surfaceBorder, width: 0.5),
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
              const SizedBox(width: 6),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 12,
                  color: countColor,
                  fontFamily: kMonoFamily,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── 列表主体 ───────────────────────────────────────────────────────────

/// 列表里的一段：段标题 + 一张玻璃卡
class _Section {
  final String label;
  final List<VaultItemModel> items;
  const _Section(this.label, this.items);
}

/// 首页滚动视图里的列表部分，产出 sliver：
/// 有数据时是一组「段标题 + 卡片」，加载、出错、空状态填满剩余高度。
class _ListBody extends ConsumerWidget {
  final String? filterCategoryId;
  final VaultSortOrder sortOrder;

  const _ListBody({
    this.filterCategoryId,
    required this.sortOrder,
  });

  /// 对列表应用排序
  List<VaultItemModel> _sorted(List<VaultItemModel> items, WidgetRef ref) {
    final list = List<VaultItemModel>.from(items);
    switch (sortOrder) {
      case VaultSortOrder.grouped:
        return list;
      case VaultSortOrder.alphabetical:
        final keys = ref.watch(vaultTitleSortKeysProvider);
        String key(VaultItemModel i) => keys[i.id] ?? i.title.toLowerCase();
        list.sort((a, b) => key(a).compareTo(key(b)));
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

  String _sortHeaderLabel(AppLocalizations loc, VaultSortOrder o) {
    switch (o) {
      case VaultSortOrder.alphabetical:
        return loc.vaultListSortLabelAlphabetical;
      case VaultSortOrder.recentlyUsed:
        return loc.vaultListSortLabelRecentlyUsed;
      case VaultSortOrder.addedTime:
        return loc.vaultListSortLabelNewest;
      case VaultSortOrder.grouped:
        return loc.vaultListFilterAll;
    }
  }

  List<_Section> _sections(
    AppLocalizations loc,
    List<VaultItemModel> allItems,
    List<CategoryModel> categories,
    WidgetRef ref,
  ) {
    // 选中收藏：只显示收藏条目，平铺单卡
    if (filterCategoryId == _kFavoritesFilter) {
      final favorites =
          _sorted(allItems.where((i) => i.isFavorite).toList(), ref);
      if (favorites.isEmpty) return const [];
      return [_Section(loc.vaultListSectionFavorites, favorites)];
    }

    // 选中分类：平铺单卡
    if (filterCategoryId != null) {
      final filtered = _sorted(
        allItems.where((i) => i.categoryId == filterCategoryId).toList(),
        ref,
      );
      if (filtered.isEmpty) return const [];
      // 分类刚被删掉、条目流还没更新时找不到它，categories 也可能已经空了
      final catName =
          categories.where((c) => c.id == filterCategoryId).firstOrNull?.name ??
              '';
      return [_Section(catName, filtered)];
    }

    // 非分组：单卡平铺
    if (sortOrder != VaultSortOrder.grouped) {
      return [
        _Section(_sortHeaderLabel(loc, sortOrder), _sorted(allItems, ref))
      ];
    }

    // 分组视图：收藏 → 各分类 → 其他，每段一张玻璃卡
    final sections = <_Section>[];
    final favorites = allItems.where((i) => i.isFavorite).toList();
    final favoriteIds = {for (final f in favorites) f.id};
    if (favorites.isNotEmpty) {
      sections.add(_Section(loc.vaultListSectionFavorites, favorites));
    }

    final byCategory = <String?, List<VaultItemModel>>{};
    for (final item in allItems) {
      if (favoriteIds.contains(item.id)) continue;
      byCategory.putIfAbsent(item.categoryId, () => []).add(item);
    }
    for (final cat in categories) {
      final catItems = byCategory[cat.id] ?? const <VaultItemModel>[];
      if (catItems.isEmpty) continue;
      sections.add(_Section(cat.name, catItems));
    }
    final uncategorized = byCategory[null] ?? const <VaultItemModel>[];
    if (uncategorized.isNotEmpty) {
      sections.add(_Section(loc.vaultListSectionOther, uncategorized));
    }
    return sections;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final categoriesAsync = ref.watch(categoryListProvider);
    final allAsync = ref.watch(vaultListProvider);
    // paddingOf：键盘动画不触发重建。MainShell 已经把底部导航的高度算进去了
    final bottomPad = MediaQuery.paddingOf(context).bottom + 16;

    Widget fill(Widget child) => SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomPad),
            child: Center(child: child),
          ),
        );

    Widget errorView(Object e, StackTrace st) => fill(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: kHPadding),
            child: Text(
              userErrorMessage(loc, e, st, 'vault list'),
              textAlign: TextAlign.center,
              style: TextStyle(color: context.skin.textSecondary),
            ),
          ),
        );

    return categoriesAsync.when(
      loading: () => fill(const CircularProgressIndicator()),
      error: errorView,
      data: (categories) {
        return allAsync.when(
          loading: () => fill(const CircularProgressIndicator()),
          error: errorView,
          data: (allItems) {
            if (allItems.isEmpty) {
              return fill(const _EmptyHint(showRestore: true));
            }
            final sections = _sections(loc, allItems, categories, ref);
            if (sections.isEmpty) return fill(const _EmptyHint());

            // 懒加载：每段一个 SliverList，只建屏幕附近的行
            return SliverMainAxisGroup(
              slivers: [
                for (final section in sections) ...[
                  SliverToBoxAdapter(
                    child: _SectionHeader(
                      label: section.label,
                      count: section.items.length,
                    ),
                  ),
                  _ItemCardSliver(items: section.items),
                ],
                SliverPadding(padding: EdgeInsets.only(bottom: bottomPad)),
              ],
            );
          },
        );
      },
    );
  }
}

/// 一张玻璃卡里的条目，按需构建。卡片的底色和描边画在整个 sliver 后面。
class _ItemCardSliver extends StatelessWidget {
  final List<VaultItemModel> items;
  const _ItemCardSliver({required this.items});

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final ids = {for (var i = 0; i < items.length; i++) items[i].id: i};
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: kHPadding),
      sliver: DecoratedSliver(
        decoration: BoxDecoration(
          color: skin.surface,
          borderRadius: BorderRadius.circular(kCardRadius),
          border: Border.all(color: skin.surfaceBorder, width: 0.5),
          boxShadow: [
            BoxShadow(
              color: skin.surfaceShadow,
              offset: const Offset(0, 1),
              blurRadius: 2,
            ),
          ],
        ),
        sliver: SliverList.builder(
          itemCount: items.length,
          // 条目增删、换位置时按 id 找回原来的行，滑动删除的状态不会串到别的行
          findChildIndexCallback: (key) =>
              key is ValueKey<String> ? ids[key.value] : null,
          itemBuilder: (context, i) => _VaultItemTile(
            key: ValueKey<String>(items[i].id),
            item: items[i],
            isFirst: i == 0,
            isLast: i == items.length - 1,
          ),
        ),
      ),
    );
  }
}

// ── 搜索结果 ───────────────────────────────────────────────────────────
class _SearchBody extends ConsumerWidget {
  final TextEditingController ctrl;
  const _SearchBody({required this.ctrl});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final state = ref.watch(searchNotifierProvider);

    // 条目增删改后要重新查，否则已删除的条目还能点开。
    ref.listen<AsyncValue<List<VaultItemModel>>>(vaultListProvider, (_, next) {
      if (next.isLoading || !next.hasValue) return;
      if (ctrl.text.trim().isEmpty) return;
      ref.read(searchNotifierProvider.notifier).refresh();
    });

    if (ctrl.text.trim().isEmpty) {
      return Center(
        child: Text(
          loc.vaultListSearchEmpty,
          style: TextStyle(color: skin.textTertiary, fontSize: 14),
        ),
      );
    }
    if (state.hasError && !state.isLoading) {
      return Center(
        child: Text(
          userErrorMessage(loc, state.error!, state.stackTrace, 'search'),
          style: TextStyle(color: skin.textSecondary),
        ),
      );
    }
    // 查询期间保留上一次的结果；还没有结果时什么都不显示，免得闪一下“无结果”
    final items = state.valueOrNull ?? const <VaultItemModel>[];
    if (items.isEmpty) {
      if (state.isLoading) return const SizedBox.shrink();
      return Center(
        child: Text(
          loc.vaultListSearchNoResult,
          style: TextStyle(color: skin.textTertiary, fontSize: 14),
        ),
      );
    }
    // paddingOf：键盘动画不触发重建，避免滑动删除的条目在结果刷新前被重建而断言。
    // 和正常态一样 +16：MainShell 给的 padding.bottom 已含底部导航的高度；
    // 键盘弹起时导航隐藏、Scaffold 把内容缩到键盘上方，这段留白仍在，最后一条滚得到
    final bottomPad = MediaQuery.paddingOf(context).bottom + 16;
    return CustomScrollView(
      key: const PageStorageKey('vault_search_results'),
      slivers: [
        const SliverPadding(padding: EdgeInsets.only(top: 6)),
        _ItemCardSliver(items: items),
        SliverPadding(padding: EdgeInsets.only(bottom: bottomPad)),
      ],
    );
  }
}

// ── 段落标题 ───────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String label;
  final int count;

  const _SectionHeader({
    required this.label,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding + 2, 18, kHPadding + 2, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: skin.textSecondary,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            count.toString().padLeft(2, '0'),
            style: TextStyle(
              fontSize: 12,
              color: skin.textDisabled,
              fontFamily: kMonoFamily,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

// ── 快速复制（行内复制按钮和长按面板共用） ─────────────────────────────

/// 解密条目详情。出错时 `failed` 为 true；原始异常（可能带解密后的内容）只进日志。
Future<({VaultItemDetail? detail, bool failed})> _decryptDetail(
  WidgetRef ref,
  String itemId,
) async {
  try {
    final repo = ref.read(vaultRepositoryProvider);
    final detail = await repo?.getDetail(itemId);
    return (detail: detail, failed: false);
  } catch (e, st) {
    logUserError(e, st, 'quick copy');
    return (detail: null, failed: true);
  }
}

void _showCopyResult(
  ScaffoldMessengerState messenger,
  AppLocalizations loc, {
  required bool copied,
  required String label,
}) {
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        copied
            ? loc.vaultListQuickCopyCopied(label)
            : loc.snackCopyFailed(label),
      ),
      duration: const Duration(seconds: 2),
    ),
  );
}

/// 把解密出的 [value] 写进敏感剪贴板（到时自动清除），复制成功才记录使用，最后提示。
///
/// [beforeNotice] 在提示前调用（长按面板用它关掉自己）；[context] 已卸载时不提示。
Future<void> _copySecretAndNotify(
  BuildContext context,
  WidgetRef ref, {
  required String itemId,
  required String value,
  required String label,
  VoidCallback? beforeNotice,
}) async {
  final repo = ref.read(vaultRepositoryProvider);
  final copied = await ClipboardService.copyWithAutoClear(value);
  // 快速复制不经过详情页，不在这里记录的话“最近使用”排序不会更新
  if (copied) repo?.recordUsage(itemId).catchError((_) {});
  if (!context.mounted) return;
  final loc = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  beforeNotice?.call();
  _showCopyResult(messenger, loc, copied: copied, label: label);
}

// ── 列表行（含滑动删除 + 长按快速复制 + 行内复制） ──────────────────────
class _VaultItemTile extends ConsumerWidget {
  final VaultItemModel item;
  final bool isFirst;
  final bool isLast;

  const _VaultItemTile({
    super.key,
    required this.item,
    required this.isFirst,
    required this.isLast,
  });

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

  /// 行内复制：登录条目复制密码，银行卡复制卡号。
  ///
  /// 列表模型里没有解密内容，不知道有没有密码，所以按钮总是可点；点了解密后发现
  /// 没有这一项（或解密失败），和复制失败一样提示，不往剪贴板写东西。
  Future<void> _copyPrimary(BuildContext context, WidgetRef ref) async {
    final loc = AppLocalizations.of(context);
    final isCard = item.type == VaultItemType.card;
    final label = isCard
        ? loc.vaultListQuickCopyLabelCardNumber
        : loc.vaultListQuickCopyLabelPassword;
    final result = await _decryptDetail(ref, item.id);
    if (!context.mounted) return;
    final value = isCard
        ? result.detail?.cardData?.number
        : result.detail?.loginData?.password;
    if (value == null || value.isEmpty) {
      _showCopyResult(
        ScaffoldMessenger.of(context),
        loc,
        copied: false,
        label: label,
      );
      return;
    }
    await _copySecretAndNotify(
      context,
      ref,
      itemId: item.id,
      value: value,
      label: label,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 卡片的圆角画在 sliver 背后，首尾两行自己裁圆角，滑动删除的红底才不会露出角
    final radius = BorderRadius.vertical(
      top: isFirst ? const Radius.circular(kCardRadius) : Radius.zero,
      bottom: isLast ? const Radius.circular(kCardRadius) : Radius.zero,
    );
    final tile = _buildTile(context, ref);
    return (isFirst || isLast)
        ? ClipRRect(borderRadius: radius, child: tile)
        : tile;
  }

  Widget _buildTrailing(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final copyLabel = switch (item.type) {
      VaultItemType.login => loc.vaultListQuickCopyCopyPassword,
      VaultItemType.card => loc.vaultListQuickCopyCopyCardNumber,
      VaultItemType.secureNote || VaultItemType.identity => null,
    };
    // 笔记和身份没有能一键复制的主字段，保留箭头；占同样宽度，各行标题右侧对齐
    if (copyLabel == null) {
      return SizedBox.square(
        dimension: kMinTapTarget,
        child: Icon(
          Icons.chevron_right_rounded,
          size: 18,
          color: skin.textDisabled,
        ),
      );
    }
    // 单独成一个读屏节点，不并进整行（整行本身能点、能长按）
    return Semantics(
      container: true,
      child: GlassTapTarget(
        label: copyLabel,
        onTap: () => _copyPrimary(context, ref),
        child: SizedBox.square(
          dimension: kMinTapTarget,
          child: Icon(
            Icons.content_copy_rounded,
            size: 16,
            color: skin.textTertiary,
          ),
        ),
      ),
    );
  }

  Widget _buildTile(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: skin.danger,
        child: Icon(Icons.delete_outline, color: skin.onAccent),
      ),
      confirmDismiss: (_) => showGlassConfirm(
        context: context,
        title: loc.vaultListTrashDialogTitle,
        content: loc.vaultListTrashDialogContent(item.title),
        cancelLabel: loc.commonCancel,
        confirmLabel: loc.vaultListTrashConfirm,
        destructive: true,
        icon: GlassDialogIcon.trash,
      ),
      onDismissed: (_) async {
        final repo = ref.read(vaultRepositoryProvider);
        await repo?.delete(item.id);
      },
      child: InkWell(
        onTap: () => context.push('/vault/${item.id}'),
        onLongPress: () => _onLongPress(context),
        child: Container(
          decoration: BoxDecoration(
            border: isLast
                ? null
                : Border(
                    bottom: BorderSide(color: skin.divider, width: 0.5),
                  ),
          ),
          // 右边是 40 宽的复制按钮，图标居中，图标离卡片右边和左边图标离左边一样
          padding: const EdgeInsets.fromLTRB(_kRowInset, 11, 2, 11),
          child: Row(
            children: [
              VaultItemIcon(
                iconType: item.iconType,
                iconValue: item.iconValue,
                itemType: item.type,
                size: 38,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: skin.textPrimary,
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
                        style: TextStyle(
                          fontSize: 12.5,
                          color: skin.textTertiary,
                          fontFamily: kMonoFamily,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (item.isFavorite) ...[
                const SizedBox(width: 6),
                Icon(
                  Icons.star_rounded,
                  size: 16,
                  color: skin.textSecondary,
                ),
              ],
              _buildTrailing(context, ref),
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
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final result = await _decryptDetail(ref, widget.item.id);
    if (!mounted) return;
    setState(() {
      _detail = result.detail;
      _failed = result.failed;
      _loading = false;
    });
  }

  Future<void> _copy(String value, String label) => _copySecretAndNotify(
        context,
        ref,
        itemId: widget.item.id,
        value: value,
        label: label,
        beforeNotice: () => Navigator.pop(context),
      );

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(kHPadding, 8, kHPadding, 12),
        child: GlassCard(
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
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: skin.textPrimary,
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
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          widget.item.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: skin.textTertiary,
                            fontFamily: kMonoFamily,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Divider(height: 0.5, thickness: 0.5, color: skin.divider),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                )
              else if (_failed)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    loc.commonErrorGeneric,
                    style: TextStyle(color: skin.danger),
                  ),
                )
              else
                _buildActions(loc, skin),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActions(AppLocalizations loc, AppSkin skin) {
    final detail = _detail;
    if (detail == null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          loc.vaultListQuickCopyNoData,
          style: TextStyle(color: skin.textSecondary),
        ),
      );
    }

    final actions = <Widget>[];

    if (detail.loginData != null) {
      final login = detail.loginData!;
      if (login.username != null && login.username!.isNotEmpty) {
        actions.add(_QuickCopyTile(
          icon: Icons.person_outline,
          label: loc.vaultListQuickCopyCopyUsername,
          preview: login.username!,
          onTap: () =>
              _copy(login.username!, loc.vaultListQuickCopyLabelUsername),
        ));
      }
      if (login.password != null && login.password!.isNotEmpty) {
        actions.add(_QuickCopyTile(
          icon: Icons.lock_outline,
          label: loc.vaultListQuickCopyCopyPassword,
          preview: '••••••••',
          onTap: () =>
              _copy(login.password!, loc.vaultListQuickCopyLabelPassword),
        ));
      }
      // 复制的是当前验证码，不是密钥：登录时要填的是验证码。点的时候再算，
      // 弹窗开着跨过了 30 秒也不会复制到过期的码。密钥解析不了就不给这一项。
      final totp = TotpConfig.tryParse(login.totp ?? '');
      if (totp != null) {
        actions.add(_QuickCopyTile(
          icon: Icons.timer_outlined,
          label: loc.vaultListQuickCopyCopyTotpCode,
          preview: null,
          onTap: () => _copy(
            totp.generate(DateTime.now().millisecondsSinceEpoch),
            loc.vaultListQuickCopyLabelTotpCode,
          ),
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
          label: loc.vaultListQuickCopyCopyCardNumber,
          preview: masked,
          onTap: () =>
              _copy(card.number!, loc.vaultListQuickCopyLabelCardNumber),
        ));
      }
      if (card.cvv != null && card.cvv!.isNotEmpty) {
        actions.add(_QuickCopyTile(
          icon: Icons.pin_outlined,
          label: loc.vaultListQuickCopyCopyCvv,
          preview: '•••',
          onTap: () => _copy(card.cvv!, loc.vaultListQuickCopyLabelCvv),
        ));
      }
    }

    if (actions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          loc.vaultListQuickCopyNoFields,
          style: TextStyle(color: skin.textSecondary, fontSize: 13),
        ),
      );
    }

    return Column(children: actions);
  }
}

class _QuickCopyTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? preview;
  final VoidCallback onTap;

  const _QuickCopyTile({
    required this.icon,
    required this.label,
    required this.preview,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 18, color: skin.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      color: skin.textPrimary,
                      letterSpacing: -0.2,
                    ),
                  ),
                  if (preview != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      preview!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: skin.textTertiary,
                        fontFamily: kMonoFamily,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(Icons.content_copy_rounded,
                size: 14, color: skin.textDisabled),
          ],
        ),
      ),
    );
  }
}

// ── 空态 ───────────────────────────────────────────────────────────────
class _EmptyHint extends StatelessWidget {
  /// 整个密码库是空的（不是筛选后没有）时，给已有备份的用户一个恢复入口
  final bool showRestore;
  const _EmptyHint({this.showRestore = false});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: skin.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: skin.surfaceBorder, width: 0.5),
          ),
          child: Icon(Icons.lock_outline, size: 26, color: skin.textSecondary),
        ),
        const SizedBox(height: 14),
        Text(
          loc.vaultListEmptyTitle,
          style: TextStyle(
            fontSize: 16,
            color: skin.textPrimary,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          loc.vaultListEmptySubtitle,
          style: TextStyle(fontSize: 12, color: skin.textTertiary),
        ),
        if (showRestore) ...[
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => context.push('/restore'),
            style: TextButton.styleFrom(
              foregroundColor: skin.textSecondary,
              minimumSize: const Size(44, 40),
              textStyle: const TextStyle(
                fontSize: 12.5,
                decoration: TextDecoration.underline,
              ),
            ),
            child: Text(loc.vaultListEmptyRestoreHint),
          ),
        ],
      ],
    );
  }
}
