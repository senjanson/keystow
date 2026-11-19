import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/crypto/totp.dart';
import '../../../core/locale/user_error.dart';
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
import '../../settings/providers/backup_health_provider.dart';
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
const _kInk30 = Color(0x4D000000);
const _kInk22 = Color(0x38000000);
const _kInk08 = Color(0x14000000);
const _kInk06 = Color(0x0F000000);
const _kInk05 = Color(0x0D000000);

const _kGlassFill = Color(0x8CFFFFFF); // 55%
const _kGlassPillFill = Color(0x99FFFFFF); // 60%

const _kMonoFamily = 'monospace';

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

  _RememberingScrollController(this.memory) : super(keepScrollOffset: false) {
    addListener(() {
      if (hasClients && positions.length == 1) memory.offset = offset;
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
    final route =
        await ref.read(editDraftStoreProvider).takeRouteToRestore();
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
      barrierColor: const Color(0x52141416),
      builder: (ctx) => GlassDialog(
        maxWidth: 290,
        radius: 20,
        headerIconBg: GlassDialogIcon.warn.bg,
        headerIconRadius: GlassDialogIcon.warn.radius,
        headerIcon: Icon(
          GlassDialogIcon.warn.icon,
          size: GlassDialogIcon.warn.size,
          color: GlassDialogIcon.warn.color,
        ),
        title: loc.vaultListDbIntegrityTitle,
        body: Padding(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 14),
          child: Text(
            loc.vaultListDbIntegrityContent,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: Color(0x8C000000),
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
      barrierDismissible: false,
      barrierColor: const Color(0x52141416),
      builder: (ctx) => GlassDialog(
        maxWidth: 290,
        radius: 20,
        headerIconBg: GlassDialogIcon.cloud.bg,
        headerIconRadius: GlassDialogIcon.cloud.radius,
        headerIcon: Icon(
          GlassDialogIcon.cloud.icon,
          size: GlassDialogIcon.cloud.size,
          color: GlassDialogIcon.cloud.color,
        ),
        title: loc.vaultListIosBackupTitle,
        body: Padding(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 14),
          child: Text(
            loc.vaultListIosBackupContent,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: Color(0x8C000000),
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
      final ok = await CloudBackupService.verifyICloudAvailable();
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
      displayName = await AutoBackupService.iosPickBackupDirectory();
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

    final sortOrder = ref.watch(vaultSortOrderProvider);
    final searching = ref.watch(vaultSearchQueryProvider) != null;

    // 所选分类已没有条目时筛选栏不再显示它，甚至整栏隐藏，用户无法取消筛选，
    // 会误以为密码库空了。筛选是持久化的，重启后读回来的分类也可能已经空了。
    var filterCategoryId = ref.watch(vaultCategoryFilterProvider);
    final listAsync = ref.watch(vaultListProvider);
    final items = listAsync.valueOrNull;
    if (filterCategoryId != null &&
        items != null &&
        !listAsync.isLoading &&
        !items.any((i) => i.categoryId == filterCategoryId)) {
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
              child: searching
                  ? _buildSearchingBody()
                  : _buildNormalBody(sortOrder, filterCategoryId),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNormalBody(VaultSortOrder sortOrder, String? filterCategoryId) {
    return Column(
      children: [
        _Header(
          sortOrder: sortOrder,
          onSort: () => _showSortMenu(context),
          onSearch: _startSearch,
          onLock: _lock,
          onMore: _showOverflow,
        ),
        const BackupAlertBanner(),
        const SizedBox(height: 8),
        _CountMeta(filterCategoryId: filterCategoryId),
        _CategoryFilterBar(
          selectedId: filterCategoryId,
          onSelected: _selectCategory,
        ),
        const SizedBox(height: 4),
        Expanded(
          child: _ListBody(
            filterCategoryId: filterCategoryId,
            sortOrder: sortOrder,
            scrollController: _scrollCtrl,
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
          onChanged: _onSearchChanged,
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

  String _sortLabel(AppLocalizations loc) {
    switch (sortOrder) {
      case VaultSortOrder.grouped:
        return loc.vaultListSortGrouped;
      case VaultSortOrder.alphabetical:
        return loc.vaultListSortAlphabetical;
      case VaultSortOrder.recentlyUsed:
        return loc.vaultListSortRecentlyUsed;
      case VaultSortOrder.addedTime:
        return loc.vaultListSortAddedTime;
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
    final loc = AppLocalizations.of(context);
    // 右侧图标按钮外有一圈 4 像素的透明点击区，上边距和标题间距各减 4，位置不变
    return Padding(
      padding: EdgeInsets.fromLTRB(
          _kHPadding + 4, 4, _kHPadding + 1, 0),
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
                        _sortLabel(loc),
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
                    semanticLabel: loc.vaultA11ySearch,
                    iconSize: 17,
                    onTap: onSearch,
                  ),
                  _GlassIconPill(
                    icon: Icons.lock_outline_rounded,
                    semanticLabel: loc.vaultA11yLock,
                    iconSize: 15,
                    onTap: onLock,
                  ),
                  _GlassIconPill(
                    icon: Icons.more_horiz_rounded,
                    semanticLabel: loc.vaultDetailMoreTooltip,
                    iconSize: 16,
                    onTap: onMore,
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 10),
          Text(
            loc.vaultListTitle,
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
              color: _kInk,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}

// ── 计数元信息 ─────────────────────────────────────────────────────────
class _CountMeta extends ConsumerWidget {
  final String? filterCategoryId;
  const _CountMeta({this.filterCategoryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final all = ref.watch(vaultListProvider).valueOrNull ?? const [];
    // 按分类筛选时显示筛出来的数量，否则数字和下面的列表对不上
    final n = filterCategoryId == null
        ? all.length
        : all.where((i) => i.categoryId == filterCategoryId).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(_kHPadding + 4, 0, _kHPadding + 4, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          loc.vaultListItemCount(n),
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
  final String semanticLabel;

  /// 药丸外面一圈透明的点击区：上下 4、左右 3，点击区至少 40×40，看得见的药丸不变。
  /// 一排药丸之间不用再留间距，这圈透明区就是原来的 6 像素间距。
  static const hitPadding = EdgeInsets.symmetric(horizontal: 3, vertical: 4);

  const _GlassIconPill({
    required this.icon,
    required this.semanticLabel,
    this.iconSize = 17,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(padding: hitPadding, child: _pill()),
      ),
    );
  }

  Widget _pill() {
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
  final ValueChanged<VaultSortOrder> onSelected;
  const _SortSheet({required this.current, required this.onSelected});

  void _select(BuildContext context, VaultSortOrder order) => onSelected(order);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(_kHPadding, 8, _kHPadding, 12),
        child: _GlassCard(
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
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                      color: _kInk40,
                    ),
                  ),
                ),
              ),
              _SortRow(
                label: loc.vaultListSortLabelGrouped,
                icon: Icons.folder_outlined,
                selected: current == VaultSortOrder.grouped,
                onTap: () => _select(context, VaultSortOrder.grouped),
              ),
              _SortRow(
                label: loc.vaultListSortLabelAlphabetical,
                icon: Icons.sort_by_alpha,
                selected: current == VaultSortOrder.alphabetical,
                onTap: () => _select(context, VaultSortOrder.alphabetical),
              ),
              _SortRow(
                label: loc.vaultListSortLabelRecentlyUsed,
                icon: Icons.history,
                selected: current == VaultSortOrder.recentlyUsed,
                onTap: () => _select(context, VaultSortOrder.recentlyUsed),
              ),
              _SortRow(
                label: loc.vaultListSortLabelNewest,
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
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14.5,
                  color: _kInk,
                  letterSpacing: -0.2,
                ),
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
    final loc = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(_kHPadding, 8, _kHPadding, 12),
        child: _GlassCard(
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
  final VoidCallback onClose;
  final ValueChanged<String> onChanged;

  const _SearchHeader({
    required this.ctrl,
    required this.onClose,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          _kHPadding + 1, 8, _kHPadding + 4, 6),
      child: Row(
        children: [
          _GlassIconPill(
            icon: Icons.arrow_back_rounded,
            semanticLabel: loc.vaultA11yBack,
            onTap: onClose,
          ),
          SizedBox(width: 5),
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
                            decoration: InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              hintText: loc.vaultListSearchHint,
                              hintStyle: const TextStyle(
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

        final loc = AppLocalizations.of(context);
        return SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: _kHPadding),
            children: [
              _Chip(
                label: loc.vaultListFilterAll,
                count: totalCount,
                selected: selectedId == null,
                onTap: () => onSelected(null),
              ),
              for (final cat in visibleCats)
                _Chip(
                  label: cat.name,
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
    final bg = selected ? _kInk : _kInk05;
    final fg = selected ? Colors.white : _kInk;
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

/// 列表里的一段：段标题 + 一张玻璃卡
class _Section {
  final String label;
  final List<VaultItemModel> items;
  const _Section(this.label, this.items);
}

class _ListBody extends ConsumerWidget {
  final String? filterCategoryId;
  final VaultSortOrder sortOrder;
  final ScrollController scrollController;

  const _ListBody({
    this.filterCategoryId,
    required this.sortOrder,
    required this.scrollController,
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
    // 选中分类：平铺单卡
    if (filterCategoryId != null) {
      final filtered = _sorted(
        allItems.where((i) => i.categoryId == filterCategoryId).toList(),
        ref,
      );
      if (filtered.isEmpty) return const [];
      // 分类刚被删掉、条目流还没更新时找不到它，categories 也可能已经空了
      final catName = categories
              .where((c) => c.id == filterCategoryId)
              .firstOrNull
              ?.name ??
          '';
      return [_Section(catName, filtered)];
    }

    // 非分组：单卡平铺
    if (sortOrder != VaultSortOrder.grouped) {
      return [_Section(_sortHeaderLabel(loc, sortOrder), _sorted(allItems, ref))];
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

    Widget errorView(Object e, StackTrace st) => Center(
          child: Text(userErrorMessage(loc, e, st, 'vault list')),
        );

    return categoriesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: errorView,
      data: (categories) {
        return allAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: errorView,
          data: (allItems) {
            if (allItems.isEmpty) return const _EmptyHint(showRestore: true);
            final sections = _sections(loc, allItems, categories, ref);
            if (sections.isEmpty) return const _EmptyHint();

            final bottomPad = MediaQuery.of(context).padding.bottom + 80;
            // 懒加载：每段一个 SliverList，只建屏幕附近的行
            return CustomScrollView(
              controller: scrollController,
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.only(
                    top: filterCategoryId == null &&
                            sortOrder == VaultSortOrder.grouped
                        ? 2
                        : 6,
                  ),
                ),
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
    final ids = {for (var i = 0; i < items.length; i++) items[i].id: i};
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: _kHPadding),
      sliver: DecoratedSliver(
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
          style: const TextStyle(color: _kInk40, fontSize: 14),
        ),
      );
    }
    if (state.hasError && !state.isLoading) {
      return Center(
        child: Text(
          userErrorMessage(loc, state.error!, state.stackTrace, 'search'),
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
          style: const TextStyle(color: _kInk40, fontSize: 14),
        ),
      );
    }
    // paddingOf：键盘动画不触发重建，避免滑动删除的条目在结果刷新前被重建而断言
    final bottomPad = MediaQuery.paddingOf(context).bottom + 80;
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
    return Padding(
      padding: EdgeInsets.fromLTRB(
          _kHPadding + 2, 18, _kHPadding + 2, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _kInk60,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(width: 8),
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 卡片的圆角画在 sliver 背后，首尾两行自己裁圆角，滑动删除的红底才不会露出角
    final radius = BorderRadius.vertical(
      top: isFirst ? const Radius.circular(_kCardRadius) : Radius.zero,
      bottom: isLast ? const Radius.circular(_kCardRadius) : Radius.zero,
    );
    final tile = _buildTile(context, ref);
    return (isFirst || isLast)
        ? ClipRRect(borderRadius: radius, child: tile)
        : tile;
  }

  Widget _buildTile(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: const Color(0xFFFF3B30),
        child: const Icon(Icons.delete_outline, color: Colors.white),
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
  bool _failed = false;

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
    } catch (e, st) {
      // 原始异常（可能带解密后的内容）只进日志
      logUserError(e, st, 'quick copy');
      if (mounted) {
        setState(() {
          _failed = true;
          _loading = false;
        });
      }
    }
  }

  Future<void> _copy(String value, String label) async {
    final repo = ref.read(vaultRepositoryProvider);
    final copied = await ClipboardService.copyWithAutoClear(value);
    // 快速复制不经过详情页，不在这里记录的话“最近使用”排序不会更新
    if (copied) repo?.recordUsage(widget.item.id).catchError((_) {});
    if (mounted) {
      final loc = AppLocalizations.of(context);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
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
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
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
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          widget.item.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: _kInk45,
                            fontFamily: _kMonoFamily,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const Divider(height: 0.5, thickness: 0.5, color: _kInk06),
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
                    style: const TextStyle(color: Color(0xFFFF3B30)),
                  ),
                )
              else
                _buildActions(loc),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActions(AppLocalizations loc) {
    final detail = _detail;
    if (detail == null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          loc.vaultListQuickCopyNoData,
          style: const TextStyle(color: _kInk60),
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
          style: const TextStyle(color: _kInk60, fontSize: 13),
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
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      color: _kInk,
                      letterSpacing: -0.2,
                    ),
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
  /// 整个密码库是空的（不是筛选后没有）时，给已有备份的用户一个恢复入口
  final bool showRestore;
  const _EmptyHint({this.showRestore = false});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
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
          Text(
            loc.vaultListEmptyTitle,
            style: const TextStyle(
              fontSize: 16,
              color: _kInk,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            loc.vaultListEmptySubtitle,
            style: const TextStyle(fontSize: 12, color: _kInk40),
          ),
          if (showRestore) ...[
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => context.push('/restore'),
              style: TextButton.styleFrom(
                foregroundColor: _kInk60,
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
      ),
    );
  }
}

// ── 备份连续失败的提示（B6） ──────────────────────────────────────────
/// 本地或云端备份连续失败达到阈值时，在首页顶部提示，点一下去设置页查看。
class BackupAlertBanner extends ConsumerWidget {
  const BackupAlertBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(backupHealthProvider);
    if (!health.needsAttention) return const SizedBox.shrink();
    final loc = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Semantics(
        button: true,
        child: Material(
          color: GlassColors.warn.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => context.push('/settings'),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        size: 18, color: GlassColors.warn),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        loc.vaultListBackupFailingBanner(
                            health.consecutiveFailures),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.4,
                          color: GlassColors.warn,
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded,
                        size: 18, color: GlassColors.warn),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
