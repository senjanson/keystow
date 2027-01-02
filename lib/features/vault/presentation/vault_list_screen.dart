import 'dart:async';
import 'dart:math' as math;

import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderSliver;
import 'package:flutter/services.dart'
    show LogicalKeyboardKey, SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/crypto/totp.dart';
import '../../../core/layout/book_bookmark.dart';
import '../../../core/layout/book_tile.dart';
import '../../../core/layout/desktop_keys.dart';
import '../../../core/layout/duo_layout.dart';
import '../../../core/locale/user_error.dart';
import '../../../core/security/auto_lock_hold.dart';
import '../../../core/security/clipboard_service.dart';
import '../../../core/security/post_unlock_notice.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/field_tap_target.dart';
import '../../../core/theme/fit_label.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../core/theme/keys/key_art.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/providers/auth_provider.dart';
import '../../categories/domain/category_model.dart';
import '../../categories/providers/category_provider.dart';
import '../../settings/data/auto_backup_service.dart';
import '../../settings/data/cloud_backup_service.dart';
import '../../settings/data/ios_backup_guide.dart';
import '../domain/vault_item_model.dart';
import '../providers/vault_book_provider.dart';
import '../providers/vault_editor_provider.dart';
import '../providers/vault_providers.dart';
import '../providers/vault_sync_provider.dart';
import 'vault_item_detail_screen.dart';
import 'vault_item_edit_screen.dart';
import 'widgets/send_to_device.dart';
import 'widgets/vault_duo.dart';
import 'widgets/vault_home_extras.dart';
import 'widgets/vault_item_icon.dart';

/// 分类筛选里「收藏」的取值。和分类 id 共用 [vaultCategoryFilterProvider]，
/// 不改它的类型；分类 id 是 UUID，不会和它撞上。
const _kFavoritesFilter = '__favorites__';

/// 吸顶区：搜索框 50 高，下面留 8，上面的间距见 [VaultHomeMetrics.searchExtent]
const double _kSearchBoxHeight = 50;

/// 吸顶区：分类标签栏
const double _kFilterBarExtent = 48;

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

class _VaultListScreenState extends ConsumerState<VaultListScreen>
    with WidgetsBindingObserver {
  // 搜索词、分类筛选、滚动位置都放在 provider 里：切页签时这个页面会销毁重建
  late final TextEditingController _searchCtrl;
  final _searchFocus = FocusNode();
  late final _RememberingScrollController _scrollCtrl;

  final _filterBarKey = GlobalKey();

  /// 折叠时外面的布局整个换掉，列表和搜索框靠它原样挪过去
  final _contentKey = GlobalKey();

  DuoForm? _form;

  /// 折叠前列表最上面的那一条。各形态行高、列数不同，同样的滚动距离对不上同一条
  String? _anchorId;

  bool get _searching => ref.read(vaultSearchQueryProvider) != null;

  /// 这次启动里弹过的引导：第一次的（false）、再提醒的（true）各最多一次。没配置好就
  /// 每次解锁都弹的话，自动锁定设成 30 秒的用户会被反复打断。
  static final _iosBackupGuidesShown = <bool>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
    WidgetsBinding.instance.removeObserver(this);
    _justSavedTimer?.cancel();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  // ── 折叠时的滚动位置 ─────────────────────────────────────────────────
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 被别的页面盖住时列表不排版，露出来后 TickerMode 会变，再对位置
    TickerMode.valuesOf(context);
    _form = DuoLayout.of(context).form;
    if (_anchorId == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreAnchor());
  }

  @override
  void didChangeMetrics() {
    if (!mounted || _anchorId != null || !_scrollCtrl.hasClients) return;
    final form = DuoLayout.resolve(
      MediaQueryData.fromView(View.of(context)),
      const DuoPosture(),
    ).form;
    if (form == _form || _scrollCtrl.offset <= 0) return;
    final top = _pinnedBottom();
    if (top == null) return;
    var best = double.infinity;
    _visitContent((e) {
      final widget = e.widget;
      if (widget is! _VaultItemTile) return true;
      final box = e.findRenderObject();
      if (box is RenderBox && box.attached && box.hasSize) {
        final y = box.localToGlobal(Offset.zero).dy;
        if (y >= top - 8 && y < best) {
          best = y;
          _anchorId = widget.item.id;
        }
      }
      return false;
    });
  }

  void _restoreAnchor() {
    final id = _anchorId;
    if (!mounted || id == null || !_scrollCtrl.hasClients) return;
    // 还被盖着，没有排版过，等露出来
    if (!TickerMode.valuesOf(context).enabled) return;
    _anchorId = null;
    _visitContent((e) {
      final widget = e.widget;
      if (widget is! _ItemSliver) return true;
      final index = widget.items.indexWhere((i) => i.id == id);
      if (index < 0) return false;
      final sliver = e.findRenderObject();
      final extent = sliver is RenderSliver ? sliver.geometry : null;
      if (sliver is! RenderSliver || extent == null) return false;
      final metrics = VaultHomeMetrics.of(context);
      final rows = (widget.items.length / metrics.columns).ceil();
      final target = sliver.constraints.precedingScrollExtent +
          extent.scrollExtent / rows * (index ~/ metrics.columns) -
          _pinnedExtent(metrics);
      _scrollCtrl.jumpTo(
        target.clamp(0.0, _scrollCtrl.position.maxScrollExtent),
      );
      return false;
    });
  }

  /// 钉在列表顶上的几条一共多高
  double _pinnedExtent(VaultHomeMetrics metrics) =>
      metrics.titleExtent +
      metrics.searchExtent +
      (_filterBarKey.currentContext == null ? 0 : _kFilterBarExtent);

  double? _pinnedBottom() {
    final box = _contentKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero).dy +
        _pinnedExtent(VaultHomeMetrics.of(context));
  }

  /// 往下走遍列表里的部件，[visit] 返回 false 时不再往里走
  void _visitContent(bool Function(Element e) visit) {
    void walk(Element e) {
      if (visit(e)) e.visitChildren(walk);
    }

    (_contentKey.currentContext as Element?)?.visitChildren(walk);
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
        context.push('/restore');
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
    final session = ref.read(sessionManagerProvider);
    final db = session.database;
    if (db == null) return true;
    if (session.takeDatabaseLost()) return false;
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
    if (!AutoBackupService.isIos) return;

    if (await AutoBackupService.isAutoBackupConfigured()) return;
    if (!mounted) return;

    final repo = ref.read(vaultRepositoryProvider);
    Future<int> itemCount() async => (await repo?.getAll())?.length ?? 0;
    if (!await IosBackupGuide.shouldShow(itemCount: itemCount)) return;
    final reminder = await IosBackupGuide.isReminder();
    if (!mounted || !_iosBackupGuidesShown.add(reminder)) return;

    // 安装包没开通 iCloud 或系统没登录时不推荐 iCloud，只留选择文件夹（A6）
    final iCloudUsable = await CloudBackupService.isICloudUsable();
    if (!mounted) return;
    await IosBackupGuide.willShow();
    if (!mounted) return;

    final loc = AppLocalizations.of(context);
    final action = await showDialog<String>(
      context: context,
      barrierColor: context.skin.scrim,
      barrierDismissible: false,
      builder: (ctx) => GlassDialog(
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
      await IosBackupGuide.postpone(itemCount: itemCount);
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
      await IosBackupGuide.finish();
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
    await IosBackupGuide.finish();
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
    ref.read(vaultSearchQueryProvider.notifier).state = null;
    ref.read(searchNotifierProvider.notifier).clear();
  }

  void _onSearchChanged(String q) {
    ref.read(vaultSearchQueryProvider.notifier).state = q;
    ref.read(searchNotifierProvider.notifier).search(q);
  }

  /// 换了排序，列表内容整个变了，回到顶部
  void _resetScroll() {
    _scrollCtrl.memory.offset = 0;
    if (_scrollCtrl.hasClients) _scrollCtrl.jumpTo(0);
  }

  void _selectCategory(String? id) {
    if (id == ref.read(vaultCategoryFilterProvider)) return;
    ref.read(vaultCategoryFilterProvider.notifier).set(id);
    _scrollToListStart();
  }

  /// 换了分类，从新列表的第一条看起：分类标签已经吸顶时回到刚好吸顶的位置，
  /// 还没吸顶就不动，免得刚点的标签跑掉。
  void _scrollToListStart() {
    final bar = _filterBarKey.currentContext?.findRenderObject();
    if (!_scrollCtrl.hasClients || bar is! RenderSliver) return;
    final metrics = VaultHomeMetrics.of(context);
    final pinnedAt = bar.constraints.precedingScrollExtent -
        metrics.titleExtent -
        metrics.searchExtent;
    if (_scrollCtrl.offset > pinnedAt) _scrollCtrl.jumpTo(pinnedAt);
  }

  // ── 排序菜单 ─────────────────────────────────────────────────────────
  void _showSortMenu(BuildContext context) {
    final current = ref.read(vaultSortOrderProvider);
    _showKeySheet(
      context,
      (ctx) => _SortSheet(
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
    _showKeySheet(
      context,
      (ctx) => _OverflowSheet(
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
      if ((prev ?? 0) == next) return;
      if (!_searching) _startSearch();
      // 已经在搜索时光标可能在右页的密码框里，要拿回来
      _searchFocus.requestFocus();
    });
    ref.listen<String?>(vaultSearchQueryProvider, (_, next) {
      if (next == null) _searchCtrl.clear();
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
    var listAsync = ref.watch(vaultListProvider);
    // 解锁后还没读完时带着锁定时的空列表，不能当成密码库是空的
    if (listAsync.isLoading && (listAsync.valueOrNull?.isEmpty ?? false)) {
      listAsync = const AsyncValue.loading();
    }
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

    final duo = DuoLayout.of(context);
    final content = KeyedSubtree(
      key: _contentKey,
      child: searching
          ? _buildSearchingBody()
          : _buildNormalBody(sortOrder, filterCategoryId, listAsync),
    );

    final page = Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      // 展开时键盘只挤左页的搜索结果，右页不跟着变
      resizeToAvoidBottomInset: !duo.isBook,
      body: switch (duo.form) {
        DuoForm.phone => GlassBackground(
            child: SafeArea(bottom: false, child: content),
          ),
        DuoForm.open ||
        DuoForm.desktop =>
          _buildBook(content, sortOrder, filterCategoryId, listAsync),
        _ => GlassBackground(
            child: Padding(
              padding: _duoPadding(duo, searching: searching),
              child: content,
            ),
          ),
      },
    );
    return DesktopKeys(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => _step(1),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _step(-1),
        desktopKey(LogicalKeyboardKey.keyC): _copyShown,
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (!_searching) return false;
          _stopSearch();
          return true;
        },
      },
      child: page,
    );
  }

  // ── 电脑上的键盘操作 ─────────────────────────────────────────────────

  /// 右页显示的条目，和列表里从上到下的顺序
  VaultItemModel? _shown;
  List<VaultItemModel> _order = const [];

  /// 上下键换到相邻的一条，搜索时在结果里换。
  bool _step(int delta) {
    if (DesktopKeys.typing && !_searching ||
        ref.read(vaultEditingProvider) != null) {
      return false;
    }
    final order = _searching
        ? ref.read(searchNotifierProvider).valueOrNull ?? const []
        : _order;
    if (order.isEmpty) return false;
    final at = order.indexWhere((i) => i.id == _shown?.id);
    final next = at < 0 ? 0 : (at + delta).clamp(0, order.length - 1);
    if (next != at) _openAndReveal(order[next].id);
    return true;
  }

  Future<void> _openAndReveal(String id) async {
    if (!await openVaultItem(context, ref, id, browsing: true)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _visitContent((e) {
        final widget = e.widget;
        if (widget is! _VaultItemTile) return true;
        if (widget.item.id == id) {
          for (final edge in const [
            ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
            ScrollPositionAlignmentPolicy.keepVisibleAtStart,
          ]) {
            Scrollable.ensureVisible(e, alignmentPolicy: edge);
          }
        }
        return false;
      });
    });
  }

  /// ⌘C：没在输入、也没选中文字时，复制右页这一条的密码或卡号。
  bool _copyShown() {
    final item = _shown;
    if (item == null ||
        DesktopKeys.ownsCopy ||
        ref.read(vaultEditingProvider) != null ||
        !_hasPrimarySecret(item)) {
      return false;
    }
    _copyPrimarySecret(context, ref, item);
    return true;
  }

  /// 让开状态条。那一侧离导航已经有空，少让 12，列表能宽一些
  EdgeInsets _duoPadding(DuoLayout duo, {required bool searching}) {
    final side = duo.hasStrip ? duo.strip - 12 : 0.0;
    return EdgeInsets.only(
      left: duo.stripOnRight ? 0 : side,
      right: duo.stripOnRight ? side : 0,
      // 展开竖放的标题在状态栏旁边，和它同一高度
      top: duo.isTall ? (searching ? 86 : 0) : 14,
    );
  }

  /// 展开横放：左页是列表，右页是选中的条目。
  Widget _buildBook(
    Widget content,
    VaultSortOrder sortOrder,
    String? filterCategoryId,
    AsyncValue<List<VaultItemModel>> listAsync,
  ) {
    final duo = DuoLayout.of(context);
    final skin = context.skin;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final items = listAsync.valueOrNull;
    final categories = ref.watch(categoryListProvider).valueOrNull;

    final openedId = ref.watch(openedVaultItemProvider);
    var opened = items?.where((i) => i.id == openedId).firstOrNull;
    if (opened != null || openedId != _justSaved?.id) {
      _forgetSaved();
    } else {
      opened = _justSaved;
    }
    if (openedId != null &&
        opened == null &&
        items != null &&
        !listAsync.isLoading) {
      // 条目被删掉了。不清的话，从废纸篓恢复后右页会突然跳过去
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ref.read(openedVaultItemProvider) == openedId) {
          ref.read(openedVaultItemProvider.notifier).set(null);
        }
      });
    }
    _order = items == null || categories == null
        ? const []
        : [
            for (final section in _ListBody(
              filterCategoryId: filterCategoryId,
              sortOrder: sortOrder,
            )._sections(AppLocalizations.of(context), items, categories, ref))
              ...section.items,
          ];
    // 没点过时右页显示列表里的第一条，只是看着，不算使用
    final shown = _shown = opened ?? _order.firstOrNull;
    // 只有电脑上会在右页里编辑
    final editing = ref.watch(vaultEditingProvider);
    final selectedId = editing == null ? shown?.id : editing.existing?.item.id;

    final palette = shown == null ? null : vaultKeyPalette(shown);
    final empty = items != null && items.isEmpty;
    // 状态条那一边是右页时，时间和信号压在色块上
    final statusOnEnd = ltr == duo.stripOnRight;
    final overlay = statusOnEnd && palette != null
        ? vaultItemOverlayStyle(skin, palette)
        : statusOnEnd && empty
            ? AppTheme.overlayStyleFor(skin).copyWith(
                statusBarIconBrightness: Brightness.dark,
                statusBarBrightness: Brightness.light,
              )
            : AppTheme.overlayStyleFor(skin);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: BookPages(
        startColor: skin.bg,
        endColor: empty ? _EmptyBookPage.ground : skin.fillSubtle,
        start: _BookSelection(
          id: selectedId,
          child: _KeyboardInset(
            child: BookFade(
              height: 70,
              child: Builder(builder: (context) {
                final padding = MediaQuery.paddingOf(context);
                return Padding(
                  // 靠折痕的一侧由每一行自己让，选中行的底色要连过去
                  padding: EdgeInsets.only(
                    top: duo.isDesktop ? 22 : 16,
                    left: ltr ? padding.left : 0,
                    right: ltr ? 0 : padding.right,
                  ),
                  child: content,
                );
              }),
            ),
          ),
        ),
        end: editing != null
            ? VaultItemEditScreen(
                key: ObjectKey(editing),
                existing: editing.existing,
                password: editing.password,
                onClose: _closeEditor,
              )
            : shown != null
                ? VaultItemPane(item: shown)
                : empty
                    ? const _EmptyBookPage()
                    : const SizedBox.shrink(),
      ),
    );
  }

  /// 刚保存、列表里还没出现的条目。列表晚一点才更新，中间右页直接显示它，
  /// 不然会跳到第一条，这时复制的就是别的条目的密码。
  VaultItemModel? _justSaved;
  Timer? _justSavedTimer;

  void _forgetSaved() {
    _justSaved = null;
    _justSavedTimer?.cancel();
  }

  /// 右页的编辑关掉了，[saved] 是刚保存的条目，接着显示它。
  void _closeEditor(VaultItemModel? saved) {
    if (saved != null) {
      _justSaved = saved;
      // 一直没出现，多半是马上又被删了
      _justSavedTimer?.cancel();
      _justSavedTimer = Timer(const Duration(seconds: 10), () {
        if (mounted) setState(_forgetSaved);
      });
      ref.read(openedVaultItemProvider.notifier).set(saved.id);
    }
    ref.read(vaultEditingProvider.notifier).close();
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

    // 换排序方式时整个列表已经按时间或字母排好，不再重复列最近使用
    final showRecent = sortOrder == VaultSortOrder.grouped;
    final empty = ready && allItems.isEmpty;
    final duo = DuoLayout.of(context);
    final metrics = VaultHomeMetrics.of(context);
    final actions = [
      if (!duo.isDesktop &&
          (ref.watch(vaultClipboardSyncProvider)?.enabled ?? false))
        const _ClipboardButton(),
      GlassIconButton(
        icon: Icons.lock_outline_rounded,
        label: loc.vaultA11yLock,
        onTap: _lock,
      ),
      GlassIconButton(
        icon: Icons.more_horiz_rounded,
        label: loc.vaultDetailMoreTooltip,
        onTap: _showOverflow,
      ),
    ];

    return CustomScrollView(
      key: ValueKey<bool>(ready),
      controller: _scrollCtrl,
      slivers: [
        if (duo.isDuo)
          SliverPersistentHeader(
            pinned: true,
            delegate: _PinnedHeaderDelegate(
              extent: metrics.titleExtent,
              child:
                  duo.isTall ? const _TallTitle() : _DuoTitle(actions: actions),
            ),
          )
        else
          GlassSliverLargeTitle(title: loc.vaultListTitle, actions: actions),
        // 空密码库没有可搜、可排的内容
        if (!empty || duo.isTall)
          SliverPersistentHeader(
            pinned: true,
            delegate: _PinnedHeaderDelegate(
              extent: metrics.searchExtent,
              child: Padding(
                padding: metrics.insets(
                  top: metrics.searchExtent - _kSearchBoxHeight - 8,
                  bottom: 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: empty
                          ? const SizedBox.shrink()
                          : _SearchBox(
                              hint: loc.vaultListSearchCount(allItems.length),
                              sortOrder: sortOrder,
                              onSearch: _startSearch,
                              onSort: () => _showSortMenu(context),
                            ),
                    ),
                    // 展开竖放时标题旁边是状态栏，按钮放到搜索框这一行
                    if (duo.isTall)
                      for (final a in actions) ...[const SizedBox(width: 8), a],
                  ],
                ),
              ),
            ),
          ),
        const SliverPadding(padding: EdgeInsets.only(top: 8)),
        // 展开后右页就是正在看的那条，左页全留给列表
        if (showRecent && !duo.isBook)
          const SliverToBoxAdapter(child: VaultRecentlyUsedRow()),
        const SliverToBoxAdapter(child: VaultAlertCard()),
        if (filters.visible)
          SliverPersistentHeader(
            key: _filterBarKey,
            pinned: true,
            delegate: _PinnedHeaderDelegate(
              extent: _kFilterBarExtent,
              child: _CategoryFilterBar(
                data: filters,
                selectedId: filterCategoryId,
                onSelected: _selectCategory,
              ),
            ),
          ),
        _ListBody(filterCategoryId: filterCategoryId, sortOrder: sortOrder),
      ],
    );
  }

  Widget _buildSearchingBody() {
    return Column(
      children: [
        _SearchHeader(
          ctrl: _searchCtrl,
          focusNode: _searchFocus,
          hint: AppLocalizations.of(context).vaultListSearchHint,
          onClose: _stopSearch,
          onChanged: _onSearchChanged,
        ),
        Expanded(child: _SearchBody(ctrl: _searchCtrl)),
      ],
    );
  }
}

/// 手机上进剪贴板页的按钮，绿点表示有电脑在线。
class _ClipboardButton extends ConsumerWidget {
  const _ClipboardButton();

  static const _fill = Color(0xFFF9CB40);
  static const _ink = Color(0xFF2A2110);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final online = ref
        .watch(vaultSyncStateProvider)
        ?.peers
        .where((p) => p.online && p.platform.isDesktop)
        .firstOrNull;
    return GlassTapTarget(
      label: online == null
          ? loc.desktopClipboardA11y
          : loc.desktopClipboardOnlineA11y(online.name),
      onTap: () => context.push('/sync/clipboard'),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: kMinTapTarget,
            height: kMinTapTarget,
            decoration:
                const BoxDecoration(color: _fill, shape: BoxShape.circle),
            child: const Icon(
              Icons.content_copy_rounded,
              size: 20,
              color: _ink,
            ),
          ),
          if (online != null)
            Positioned(
              right: -1.5,
              top: -1.5,
              child: Container(
                width: 16,
                height: 16,
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  color: context.skin.bg,
                  shape: BoxShape.circle,
                ),
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xFF2EB872),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

IconData _sortIcon(VaultSortOrder order) {
  switch (order) {
    case VaultSortOrder.grouped:
      return Icons.filter_list_rounded;
    case VaultSortOrder.alphabetical:
      return Icons.sort_by_alpha;
    case VaultSortOrder.recentlyUsed:
      return Icons.history;
    case VaultSortOrder.addedTime:
      return Icons.calendar_today_outlined;
  }
}

// ── 吸顶区：常驻搜索框、分类标签 ──────────────────────────────────────

/// 固定高度、铺页面底色的吸顶条，列表从下面滚过时看不见。
class _PinnedHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double extent;
  final Widget child;

  _PinnedHeaderDelegate({required this.extent, required this.child});

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    // 高度是固定的，系统字号很大时限制一下缩放，不让文字撑出这块区域
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: SizedBox.expand(
        child: ColoredBox(color: context.skin.bg, child: child),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedHeaderDelegate old) => true;
}

/// Duo 合上、展开横放时的标题栏，一直钉在顶上，不收起。
class _DuoTitle extends StatelessWidget {
  final List<Widget> actions;
  const _DuoTitle({required this.actions});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: VaultHomeMetrics.of(context).insets(),
      child: Row(
        children: [
          Expanded(
            child: _HomeTitle(size: DuoLayout.of(context).isDesktop ? 32 : 36),
          ),
          for (final a in actions) ...[const SizedBox(width: 8), a],
        ],
      ),
    );
  }
}

/// 展开竖放时的标题，和状态栏同一高度。
class _TallTitle extends StatelessWidget {
  const _TallTitle();

  @override
  Widget build(BuildContext context) {
    final status = duoStatusInsets(DuoLayout.of(context));
    return Padding(
      padding: EdgeInsets.only(
        left: math.max(28, status.left + 12),
        right: math.max(28, status.right + 12),
        top: 22,
        bottom: 10,
      ),
      child: const Align(
        alignment: AlignmentDirectional.centerStart,
        child: _HomeTitle(size: 40),
      ),
    );
  }
}

class _HomeTitle extends StatelessWidget {
  final double size;
  const _HomeTitle({required this.size});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        header: true,
        child: Text(
          AppLocalizations.of(context).vaultListTitle,
          maxLines: 1,
          style: context.appTitle(
            size,
            color: context.skin.textPrimary,
            letterSpacing: -.5,
          ),
        ),
      ),
    );
  }
}

/// 看起来像输入框的色块，点了进入搜索态；行尾是排序按钮。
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
    final hintText = Text(
      hint,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: skin.textTertiary,
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: skin.fillSubtle,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: GlassTapTarget(
              label: loc.vaultA11ySearch,
              onTap: onSearch,
              child: SizedBox(
                height: _kSearchBoxHeight,
                child: Row(
                  children: [
                    const SizedBox(width: 16),
                    Icon(
                      Icons.search_rounded,
                      size: 22,
                      color: skin.textTertiary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DuoLayout.of(context).isDuo
                          // 左页窄，译文长时缩小，不截断
                          ? FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: hintText,
                            )
                          : hintText,
                    ),
                    if (DuoLayout.of(context).isDesktop) ...[
                      const SizedBox(width: 8),
                      Text(
                        desktopKeyLabel('F'),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: skin.textTertiary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          GlassTapTarget(
            label: loc.vaultA11ySort,
            onTap: onSort,
            child: SizedBox(
              width: _kSearchBoxHeight,
              height: _kSearchBoxHeight,
              child: Icon(
                _sortIcon(sortOrder),
                size: 22,
                color: skin.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 底部弹层 ──────────────────────────────────────────────────────────

/// 打开一个 [KeySheet]。内容放不下（字号很大、屏幕很矮）时可以滚动。
Future<void> _showKeySheet(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<void>(
      context: context,
      // 底部导航栏叠在页面上面，弹层要放到最外层才不会被它盖住
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      barrierColor: context.skin.scrim,
      elevation: 0,
      isScrollControlled: true,
      builder: (ctx) => KeySheet(
        padding: EdgeInsets.zero,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: builder(ctx),
        ),
      ),
    );

/// 弹层里的一行操作：图标、文字（可带一行小字）、行尾图标，行间一条细线。
class _SheetRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? preview;
  final IconData? trailing;
  final bool? selected;
  final bool isFirst;
  final VoidCallback onTap;

  const _SheetRow({
    required this.icon,
    required this.label,
    this.preview,
    this.trailing,
    this.selected,
    this.isFirst = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          decoration: isFirst
              ? null
              : BoxDecoration(
                  border: Border(top: BorderSide(color: skin.divider)),
                ),
          child: Row(
            children: [
              Icon(icon, size: 23, color: skin.textTertiary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 17,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
                        color: skin.textPrimary,
                      ),
                    ),
                    if (preview != null)
                      Text(
                        preview!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.3,
                          fontWeight: FontWeight.w500,
                          color: skin.textTertiary,
                        ),
                      ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 10),
                Icon(
                  trailing,
                  size: 20,
                  color:
                      selected == true ? skin.textPrimary : skin.textTertiary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SortSheet extends StatelessWidget {
  final VaultSortOrder current;
  final ValueChanged<VaultSortOrder> onSelected;
  const _SortSheet({required this.current, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final options = [
      (
        VaultSortOrder.grouped,
        Icons.folder_outlined,
        loc.vaultListSortLabelGrouped
      ),
      (
        VaultSortOrder.alphabetical,
        _sortIcon(VaultSortOrder.alphabetical),
        loc.vaultListSortLabelAlphabetical
      ),
      (
        VaultSortOrder.recentlyUsed,
        _sortIcon(VaultSortOrder.recentlyUsed),
        loc.vaultListSortLabelRecentlyUsed
      ),
      (
        VaultSortOrder.addedTime,
        _sortIcon(VaultSortOrder.addedTime),
        loc.vaultListSortLabelNewest
      ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 2, 4, 6),
          child: Semantics(
            header: true,
            child: FitTitle(
              loc.vaultListSortSheetTitle,
              style: context.appTitle(26, color: context.skin.textPrimary),
            ),
          ),
        ),
        for (final (i, (order, icon, label)) in options.indexed)
          _SheetRow(
            icon: icon,
            label: label,
            selected: order == current,
            trailing: order == current ? Icons.check_rounded : null,
            isFirst: i == 0,
            onTap: () => onSelected(order),
          ),
      ],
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SheetRow(
          icon: Icons.folder_outlined,
          label: loc.vaultListOverflowCategories,
          trailing: Icons.chevron_right_rounded,
          isFirst: true,
          onTap: onCategories,
        ),
        _SheetRow(
          icon: Icons.delete_outline_rounded,
          label: loc.vaultListOverflowTrash,
          trailing: Icons.chevron_right_rounded,
          onTap: onTrash,
        ),
      ],
    );
  }
}

// ── 搜索头部 ───────────────────────────────────────────────────────────
class _SearchHeader extends StatelessWidget {
  final TextEditingController ctrl;
  final FocusNode focusNode;
  final String hint;
  final VoidCallback onClose;
  final ValueChanged<String> onChanged;

  const _SearchHeader({
    required this.ctrl,
    required this.focusNode,
    required this.hint,
    required this.onClose,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final metrics = VaultHomeMetrics.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        metrics.start,
        6,
        metrics.end - 8,
        6,
      ),
      child: Row(
        children: [
          Expanded(
            child: FieldTapTarget(
                child: Container(
              constraints: const BoxConstraints(minHeight: _kSearchBoxHeight),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: skin.fillSubtle,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: skin.textPrimary, width: 2),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    size: 22,
                    color: skin.textTertiary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: ctrl,
                      focusNode: focusNode,
                      autofocus: true,
                      onChanged: onChanged,
                      cursorColor: skin.accent,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: skin.textPrimary,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                        // 长语言的提示放不下时整行缩小，不截成“…”
                        hint: FitHint(
                          hint,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: skin.textTertiary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )),
          ),
          const SizedBox(width: 2),
          TextButton(
            onPressed: onClose,
            style: TextButton.styleFrom(
              foregroundColor: skin.textPrimary,
              minimumSize: const Size(kMinTapTarget, kMinTapTarget),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: Text(
              loc.commonCancel,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 分类标签栏 ─────────────────────────────────────────────────────────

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
    final metrics = VaultHomeMetrics.of(context);
    final tabs = ListView(
      scrollDirection: Axis.horizontal,
      // 每个标签左右各带 10 的点按区，减掉后文字正好和页面边距对齐
      padding: EdgeInsetsDirectional.only(
        start: metrics.start - 10,
        end: metrics.end - 10,
      ),
      children: [
        _FilterTab(
          label: loc.vaultListFilterAll,
          count: data.total,
          selected: selectedId == null,
          onTap: () => onSelected(null),
        ),
        if (data.favorites > 0)
          _FilterTab(
            label: loc.vaultListFilterFavorites,
            count: data.favorites,
            selected: selectedId == _kFavoritesFilter,
            onTap: () => onSelected(
              selectedId == _kFavoritesFilter ? null : _kFavoritesFilter,
            ),
          ),
        for (final cat in data.categories)
          _FilterTab(
            label: cat.name,
            userText: true,
            count: data.countByCategory[cat.id] ?? 0,
            selected: selectedId == cat.id,
            onTap: () => onSelected(cat.id == selectedId ? null : cat.id),
          ),
      ],
    );
    if (!DuoLayout.of(context).isDesktop) return tabs;
    // 普通鼠标没有横向滚轮，放不下时要能按住拖动
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        scrollbars: false,
        dragDevices: PointerDeviceKind.values.toSet(),
      ),
      child: tabs,
    );
  }
}

/// 一个文字标签，选中的特粗。条数不画出来（分段标题上有），只读给读屏。
class _FilterTab extends StatelessWidget {
  final String label;

  /// 用户起的分类名，不能用只裁了 App 用字的特粗字体
  final bool userText;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _FilterTab({
    required this.label,
    this.userText = false,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final style = !selected
        ? TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: skin.textTertiary,
          )
        : userText
            ? context.userTitle(17, color: skin.textPrimary)
            : context.appTitle(17, color: skin.textPrimary);
    return Semantics(
      button: true,
      selected: selected,
      value: AppLocalizations.of(context).vaultListItemCount(count),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minWidth: kMinTapTarget),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            style: style,
            // 选中和没选中字体不同，用同一个行框让文字在一条线上
            strutStyle: StrutStyle(
              fontFamily: context.uiFamily,
              fontSize: 17,
              height: 1.2,
              forceStrutHeight: true,
            ),
          ),
        ),
      ),
    );
  }
}

// ── 列表主体 ───────────────────────────────────────────────────────────

/// 列表里的一段：段标题 + 若干行
class _Section {
  final String label;
  final List<VaultItemModel> items;

  /// 标题是用户起的分类名
  final bool userLabel;
  const _Section(this.label, this.items, {this.userLabel = false});
}

/// 首页滚动视图里的列表部分，产出 sliver：
/// 有数据时是一组「段标题 + 条目行」，加载、出错、空状态填满剩余高度。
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
    // 选中收藏：只显示收藏条目，平铺一段
    if (filterCategoryId == _kFavoritesFilter) {
      final favorites =
          _sorted(allItems.where((i) => i.isFavorite).toList(), ref);
      if (favorites.isEmpty) return const [];
      return [_Section(loc.vaultListSectionFavorites, favorites)];
    }

    // 选中分类：平铺一段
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
      return [_Section(catName, filtered, userLabel: true)];
    }

    // 非分组：平铺一段
    if (sortOrder != VaultSortOrder.grouped) {
      return [
        _Section(_sortHeaderLabel(loc, sortOrder), _sorted(allItems, ref))
      ];
    }

    // 分组视图：收藏 → 各分类 → 其他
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
      sections.add(_Section(cat.name, catItems, userLabel: true));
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
            padding: VaultHomeMetrics.of(context).insets(),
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
              return SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.only(bottom: bottomPad),
                  child: const _EmptyVault(),
                ),
              );
            }
            final sections = _sections(loc, allItems, categories, ref);
            if (sections.isEmpty) return fill(const _EmptyHint());

            // 懒加载：每段一个 SliverList，只建屏幕附近的行
            return SliverMainAxisGroup(
              slivers: [
                for (final (i, section) in sections.indexed) ...[
                  SliverToBoxAdapter(
                    child: _SectionHeader(
                      label: section.label,
                      userLabel: section.userLabel,
                      count: section.items.length,
                      isFirst: i == 0,
                    ),
                  ),
                  _ItemSliver(items: section.items),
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

/// 一段条目，按需构建。
class _ItemSliver extends StatelessWidget {
  final List<VaultItemModel> items;
  const _ItemSliver({required this.items});

  @override
  Widget build(BuildContext context) {
    final ids = {for (var i = 0; i < items.length; i++) items[i].id: i};
    // 条目增删、换位置时按 id 找回原来的行，滑动删除的状态不会串到别的行
    int? find(Key key) => key is ValueKey<String> ? ids[key.value] : null;
    final metrics = VaultHomeMetrics.of(context);
    if (metrics.columns == 1) {
      return SliverList.builder(
        itemCount: items.length,
        findChildIndexCallback: find,
        itemBuilder: (context, i) => _VaultItemTile(
          key: ValueKey<String>(items[i].id),
          item: items[i],
          start: metrics.start,
          end: metrics.end,
        ),
      );
    }
    // 展开竖放两列，中间隔 32。网格的行高要先给定，跟着系统字号算
    final scaler = MediaQuery.textScalerOf(context);
    final text = scaler.scale(17) * 1.35 + scaler.scale(13.5) * 1.33;
    return SliverGrid.builder(
      itemCount: items.length,
      findChildIndexCallback: find,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: metrics.columns,
        mainAxisExtent: math.max(metrics.rowHeight, text + 18),
      ),
      itemBuilder: (context, i) => _VaultItemTile(
        key: ValueKey<String>(items[i].id),
        item: items[i],
        start: i.isEven ? metrics.start : 16,
        end: i.isEven ? 16 : metrics.end,
      ),
    );
  }
}

// ── 搜索结果 ───────────────────────────────────────────────────────────
class _SearchBody extends ConsumerStatefulWidget {
  final TextEditingController ctrl;
  const _SearchBody({required this.ctrl});

  @override
  ConsumerState<_SearchBody> createState() => _SearchBodyState();
}

class _SearchBodyState extends ConsumerState<_SearchBody> {
  @override
  void initState() {
    super.initState();
    // 从别的页签回来：搜索词和结果还在，离开期间条目可能变过，重新查一次
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(searchNotifierProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.ctrl;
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
          textAlign: TextAlign.center,
          style: TextStyle(
            color: skin.textTertiary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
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
          textAlign: TextAlign.center,
          style: TextStyle(
            color: skin.textTertiary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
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
        _ItemSliver(items: items),
        SliverPadding(padding: EdgeInsets.only(bottom: bottomPad)),
      ],
    );
  }
}

// ── 段落标题 ───────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String label;
  final bool userLabel;
  final int count;
  final bool isFirst;

  const _SectionHeader({
    required this.label,
    required this.userLabel,
    required this.count,
    required this.isFirst,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Padding(
      padding:
          VaultHomeMetrics.of(context).insets(top: isFirst ? 8 : 22, bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: userLabel
                    ? context.userTitle(19, color: skin.textPrimary)
                    : context.appTitle(19, color: skin.textPrimary),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            AppLocalizations.of(context).vaultListItemCount(count),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: skin.textTertiary,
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

bool _hasPrimarySecret(VaultItemModel item) =>
    item.type == VaultItemType.login || item.type == VaultItemType.card;

/// 登录条目复制密码，银行卡复制卡号；[username] 为真时复制用户名。
///
/// 列表模型里没有解密内容，不知道有没有密码，所以按钮总是可点；点了解密后发现
/// 没有这一项（或解密失败），和复制失败一样提示，不往剪贴板写东西。
Future<void> _copyPrimarySecret(
  BuildContext context,
  WidgetRef ref,
  VaultItemModel item, {
  bool username = false,
}) async {
  final loc = AppLocalizations.of(context);
  final isCard = item.type == VaultItemType.card;
  final label = username
      ? loc.vaultListQuickCopyLabelUsername
      : isCard
          ? loc.vaultListQuickCopyLabelCardNumber
          : loc.vaultListQuickCopyLabelPassword;
  final result = await _decryptDetail(ref, item.id);
  if (!context.mounted) return;
  final login = result.detail?.loginData;
  final value = username
      ? login?.username
      : isCard
          ? result.detail?.cardData?.number
          : login?.password;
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

// ── 列表行（含滑动删除 + 长按快速复制 + 行内复制） ──────────────────────
class _VaultItemTile extends ConsumerWidget {
  final VaultItemModel item;

  /// 内容离这一行两边的距离
  final double start;
  final double end;

  const _VaultItemTile({
    super.key,
    required this.item,
    required this.start,
    required this.end,
  });

  Future<void> _onLongPress(BuildContext context) async {
    if (item.type == VaultItemType.secureNote ||
        item.type == VaultItemType.identity) {
      return;
    }
    await _showKeySheet(context, (_) => _QuickCopySheet(item: item));
  }

  /// 电脑上的右键菜单
  Future<void> _showContextMenu(
    BuildContext context,
    WidgetRef ref,
    Offset at,
    bool canSend,
  ) async {
    final loc = AppLocalizations.of(context);
    final overlay = Navigator.of(context, rootNavigator: true).overlay!.context;
    final box = overlay.findRenderObject()! as RenderBox;
    final action = await showMenu<Future<void> Function()>(
      context: context,
      useRootNavigator: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      position: RelativeRect.fromRect(
        box.globalToLocal(at) & Size.zero,
        Offset.zero & box.size,
      ),
      items: [
        if (item.type == VaultItemType.login)
          PopupMenuItem(
            value: () => _copyPrimarySecret(context, ref, item, username: true),
            child: Text(loc.vaultListQuickCopyCopyUsername),
          ),
        if (_hasPrimarySecret(item))
          PopupMenuItem(
            value: () => _copyPrimarySecret(context, ref, item),
            child: Text(
              item.type == VaultItemType.card
                  ? loc.vaultListQuickCopyCopyCardNumber
                  : loc.vaultListQuickCopyCopyPassword,
            ),
          ),
        if (canSend)
          PopupMenuItem(
            value: () => sendToDevice(context, ref, item),
            child: Text(loc.syncSendTitle),
          ),
        PopupMenuItem(
          value: () => _edit(context, ref),
          child: Text(loc.commonEdit),
        ),
        PopupMenuItem(
          value: () => _trash(context, ref),
          child: Text(loc.commonDelete),
        ),
      ],
    );
    if (action != null && context.mounted) await action();
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    if (!await openVaultItem(context, ref, item.id)) return;
    final result = await _decryptDetail(ref, item.id);
    if (!context.mounted) return;
    if (result.detail case final detail?) {
      await startVaultEdit(context, ref, existing: detail);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).vaultListQuickCopyNoData,
          ),
        ),
      );
    }
  }

  Future<void> _trash(BuildContext context, WidgetRef ref) async {
    // 右页正在改这一条：先问要不要放弃，删掉之后就没处保存了
    if (ref.read(vaultEditingProvider)?.existing?.item.id == item.id) {
      if (!await ref.read(unsavedEditsProvider).confirmLeave()) return;
      ref.read(vaultEditingProvider.notifier).close();
    }
    if (context.mounted) await moveToTrash(context, ref, item);
  }

  Widget _buildTrailing(
      BuildContext context, WidgetRef ref, KeyPalette palette) {
    final loc = AppLocalizations.of(context);
    final chip = KeyChip(itemId: item.id, palette: palette);
    final copyLabel = switch (item.type) {
      VaultItemType.login => loc.vaultA11yCopyPasswordOf(item.title),
      VaultItemType.card => loc.vaultListQuickCopyCopyCardNumber,
      VaultItemType.secureNote || VaultItemType.identity => null,
    };
    // 笔记和身份没有能一键复制的主字段，钥匙只作装饰，点了和点整行一样进详情
    if (copyLabel == null) return chip;
    // 单独成一个读屏节点，不并进整行（整行本身能点、能长按）
    return Semantics(
      container: true,
      child: GlassTapTarget(
        label: copyLabel,
        onTap: () => _copyPrimarySecret(context, ref, item),
        child: chip,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final palette = vaultKeyPalette(item);
    // 展开时右页显示的这一条，底色和右页连成一片
    final selected = _BookSelection.contains(context, item.id);
    final ink = selected ? palette.ink : skin.textPrimary;
    final faint = selected ? palette.ink : skin.textTertiary;
    final desktop = DuoLayout.of(context).isDesktop;
    final canSend = desktop && canSendToDevice(ref, item);
    // 页面底色会盖住 Scaffold 的水波纹，每行自己垫一层透明的 Material
    final row = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => openVaultItem(context, ref, item.id),
        onLongPress: desktop ? null : () => _onLongPress(context),
        onSecondaryTapUp: desktop
            ? (d) => _showContextMenu(context, ref, d.globalPosition, canSend)
            : null,
        borderRadius: desktop ? BorderRadius.circular(20) : null,
        child: Semantics(
          selected: selected ? true : null,
          child: BookBookmark(
            color: selected ? vaultItemGround(skin, palette) : null,
            inset: desktop ? 5 : 14,
            radius: desktop ? 20 : 22,
            child: Container(
              constraints: BoxConstraints(
                minHeight: VaultHomeMetrics.of(context).rowHeight,
              ),
              padding: EdgeInsetsDirectional.fromSTEB(start, 8, end, 8),
              child: Row(
                children: [
                  VaultItemIcon(
                    iconType: item.iconType,
                    iconValue: item.iconValue,
                    itemType: item.type,
                    size: 46,
                    palette: palette,
                  ),
                  const SizedBox(width: 13),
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
                            fontSize: 17,
                            height: 1.35,
                            fontWeight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                        if (item.subtitle != null)
                          Text(
                            item.subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            // 用户名、邮箱、卡号尾号在从右往左的语言里也按原样显示
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.33,
                              fontWeight: FontWeight.w500,
                              color: faint,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (item.isFavorite) ...[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.star_rounded,
                      size: 18,
                      color: faint,
                    ),
                  ],
                  const SizedBox(width: 10),
                  if (selected)
                    _LastUsed(item: item, ink: ink)
                  else
                    _buildTrailing(context, ref, palette),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    // 用鼠标不会想到往旁边滑，电脑上在右键菜单里删
    if (desktop) return row;
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: 28),
        color: skin.accent,
        child: Icon(
          Icons.delete_outline_rounded,
          size: 24,
          color: skin.onAccent,
        ),
      ),
      confirmDismiss: (_) async {
        final container = ProviderScope.containerOf(context, listen: false);
        final repo = container.read(vaultRepositoryProvider);
        final ok = await showGlassConfirm(
          context: context,
          title: loc.vaultListTrashDialogTitle,
          content: loc.vaultListTrashDialogContent(item.title),
          cancelLabel: loc.commonCancel,
          confirmLabel: loc.vaultListTrashConfirm,
          destructive: true,
          art: _FadedKey(itemId: item.id),
        );
        // 确认框开着时折叠或展开，这一行可能已经换掉，等不到下面的 onDismissed。
        // 期间锁定过就不删
        if (ok &&
            !context.mounted &&
            identical(container.read(vaultRepositoryProvider), repo)) {
          await repo?.delete(item.id);
        }
        return ok;
      },
      onDismissed: (_) async {
        final repo = ref.read(vaultRepositoryProvider);
        await repo?.delete(item.id);
      },
      child: row,
    );
  }
}

/// 选中行行尾：右页已经有复制按钮，这里改写上次使用的时间。
class _LastUsed extends StatelessWidget {
  final VaultItemModel item;
  final Color ink;
  const _LastUsed({required this.item, required this.ink});

  @override
  Widget build(BuildContext context) {
    final at = item.lastUsedAt;
    if (at == null) return const SizedBox(height: 46);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 110),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          vaultLastUsedText(context, at),
          maxLines: 1,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: ink.withValues(alpha: .8),
          ),
        ),
      ),
    );
  }
}

/// 右页正在显示哪一条，只在展开时有。
class _BookSelection extends InheritedWidget {
  final String? id;
  const _BookSelection({required this.id, required super.child});

  static bool contains(BuildContext context, String id) =>
      context.dependOnInheritedWidgetOfExactType<_BookSelection>()?.id == id;

  @override
  bool updateShouldNotify(_BookSelection old) => old.id != id;
}

/// 键盘弹起时让出它的高度。单独一层，键盘动画只重建这里，不重建列表。
class _KeyboardInset extends StatelessWidget {
  final Widget child;
  const _KeyboardInset({required this.child});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: child,
      );
}

/// 删除确认的头图：同一把钥匙，褪成灰色横放。
class _FadedKey extends StatelessWidget {
  final String itemId;
  const _FadedKey({required this.itemId});

  @override
  Widget build(BuildContext context) {
    final palette = KeyPalette.faded(context.skin.brightness);
    return Container(
      height: 150,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.ground,
        borderRadius: BorderRadius.circular(24),
      ),
      child: KeyArt(
        shape: KeyShape.forId(itemId),
        palette: palette,
        pose: const KeyPose(108, 62, -72, .86),
        size: Size.infinite,
        shadowOpacity: .12,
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SheetKeyTile(item: widget.item),
        const SizedBox(height: 8),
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
      ],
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

    final actions = <({
      IconData icon,
      String label,
      String? preview,
      VoidCallback onTap
    })>[];

    if (detail.loginData != null) {
      final login = detail.loginData!;
      if (login.password != null && login.password!.isNotEmpty) {
        actions.add((
          icon: Icons.key_rounded,
          label: loc.vaultListQuickCopyCopyPassword,
          preview: null,
          onTap: () =>
              _copy(login.password!, loc.vaultListQuickCopyLabelPassword),
        ));
      }
      if (login.username != null && login.username!.isNotEmpty) {
        actions.add((
          icon: Icons.person_outline_rounded,
          label: loc.vaultListQuickCopyCopyUsername,
          preview: login.username!,
          onTap: () =>
              _copy(login.username!, loc.vaultListQuickCopyLabelUsername),
        ));
      }
      // 复制的是当前验证码，不是密钥：登录时要填的是验证码。点的时候再算，
      // 弹窗开着跨过了 30 秒也不会复制到过期的码。密钥解析不了就不给这一项。
      final totp = TotpConfig.tryParse(login.totp ?? '');
      if (totp != null) {
        actions.add((
          icon: Icons.schedule_rounded,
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
        actions.add((
          icon: Icons.credit_card_outlined,
          label: loc.vaultListQuickCopyCopyCardNumber,
          preview: masked,
          onTap: () =>
              _copy(card.number!, loc.vaultListQuickCopyLabelCardNumber),
        ));
      }
      if (card.cvv != null && card.cvv!.isNotEmpty) {
        actions.add((
          icon: Icons.pin_outlined,
          label: loc.vaultListQuickCopyCopyCvv,
          preview: null,
          onTap: () => _copy(card.cvv!, loc.vaultListQuickCopyLabelCvv),
        ));
      }
    }

    if (actions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          loc.vaultListQuickCopyNoFields,
          style: TextStyle(color: skin.textSecondary, fontSize: 15),
        ),
      );
    }

    return Column(
      children: [
        for (final (i, a) in actions.indexed)
          _SheetRow(
            icon: a.icon,
            label: a.label,
            preview: a.preview,
            trailing: Icons.content_copy_rounded,
            isFirst: i == 0,
            onTap: a.onTap,
          ),
      ],
    );
  }
}

/// 快速复制面板顶部：条目的色块和它那把钥匙。
class _SheetKeyTile extends StatelessWidget {
  final VaultItemModel item;
  const _SheetKeyTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final palette = vaultKeyPalette(item);
    // 字号调大时色块长高、钥匙下移，不和文字叠在一起
    final extra =
        (MediaQuery.textScalerOf(context).scale(56) - 56).clamp(0.0, 200.0);
    return LayoutBuilder(
      builder: (context, c) => Container(
        width: c.maxWidth,
        constraints: BoxConstraints(minHeight: 128 + extra),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: palette.ground,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: KeyArt(
                shape: KeyShape.forId(item.id),
                palette: palette,
                // 横坐标按设计稿 346 宽给，跟着行尾走
                pose: KeyPose(252 + c.maxWidth - 346, 64 + extra, 62, .86),
                size: Size.infinite,
                shadowOpacity: palette.isDark ? .3 : .16,
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(18, 18, 140, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: FitTitle(
                      item.title,
                      style: context.userTitle(28, color: palette.ink),
                    ),
                  ),
                  if (item.subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: palette.ink,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 空态 ───────────────────────────────────────────────────────────────

/// 筛选后一条都没有（正常情况下筛选会自动取消，只是兜底）。
class _EmptyHint extends StatelessWidget {
  const _EmptyHint();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          // 外层要量固有高度，不能用带 LayoutBuilder 的 FitTitle
          child: Text(
            loc.vaultListEmptyTitle,
            textAlign: TextAlign.center,
            style: context.appTitle(30, color: skin.textPrimary),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          loc.vaultListEmptySubtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            height: 1.5,
            fontWeight: FontWeight.w500,
            color: skin.textTertiary,
          ),
        ),
      ],
    );
  }
}

/// 整个密码库是空的：一排空挂钩，外加给已有备份的用户的恢复入口。
class _EmptyVault extends StatelessWidget {
  const _EmptyVault();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          const SizedBox(height: 16),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: CustomPaint(
              size: const Size(346, 262),
              painter: _KeyRackPainter(
                bar: skin.textPrimary,
                ghost: skin.fillStrong.withValues(alpha: .7),
                key: skin.accent,
              ),
            ),
          ),
          const SizedBox(height: 36),
          // 展开时这两句大字写在右页
          if (!DuoLayout.of(context).isBook) ...[
            const _EmptyHint(),
            const SizedBox(height: 20),
          ],
          TextButton(
            onPressed: () => context.push('/restore'),
            style: TextButton.styleFrom(
              backgroundColor: skin.fillSubtle,
              foregroundColor: skin.textPrimary,
              minimumSize: const Size(kMinTapTarget, 50),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: Text(
              loc.vaultListEmptyRestoreHint,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// 展开时空密码库的右页：一整块黄色，画着钥匙孔，写着怎么开始。
class _EmptyBookPage extends StatelessWidget {
  const _EmptyBookPage();

  /// 不用朱红：导航里的“+”也是朱红，会看不见
  static const ground = Color(0xFFFFE45C);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final padding = MediaQuery.viewPaddingOf(context);
    const ink = Color(0xFF2A1F00);
    return Padding(
      padding: EdgeInsets.only(left: padding.left, right: padding.right),
      child: LayoutBuilder(
        builder: (context, c) => Stack(
          fit: StackFit.expand,
          children: [
            const CustomPaint(painter: _KeyholePainter(ink)),
            PositionedDirectional(
              start: 28,
              end: 24,
              bottom: math.max(28, padding.bottom + 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.3,
                      child: FitTitle(
                        loc.vaultListEmptyTitle,
                        style: context.appTitle(50, color: ink, height: 1.2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    loc.vaultListEmptySubtitle,
                    style: const TextStyle(
                      fontSize: 17,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 18),
                  KeyButton(
                    label: loc.vaultA11yNewItem,
                    onPressed: () => context.push('/vault/edit'),
                    fill: ink,
                    foreground: Colors.white,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KeyholePainter extends CustomPainter {
  final Color color;
  const _KeyholePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
        keyholePath(size.width / 2, 170, 66),
        Paint()..color = color,
      );

  @override
  bool shouldRepaint(_KeyholePainter old) => old.color != color;
}

/// 一根横杆三个挂钩：两边是空位的影子，中间挂着一把朱红钥匙。
class _KeyRackPainter extends CustomPainter {
  final Color bar;
  final Color ghost;
  final Color key;

  _KeyRackPainter({required this.bar, required this.ghost, required this.key});

  static final _left = KeyShape.build(KeyBow.flower, 'e82');
  static final _middle = KeyShape.build(KeyBow.ring, 'icon7');
  static final _right = KeyShape.build(KeyBow.heart, 'e320');
  static const _keyShade = Color(0xFFC22F15);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromLTRBR(0, 0, size.width, 8, const Radius.circular(4)),
      Paint()..color = bar,
    );
    final hook = Paint()
      ..color = bar
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (final x in const [54.0, 173.0, 292.0]) {
      canvas.drawLine(Offset(x, 4), Offset(x, 30), hook);
    }
    void at(double x, double angle, double scale, VoidCallback draw) {
      canvas
        ..save()
        ..translate(x, 64)
        ..rotate(angle)
        ..scale(scale);
      draw();
      canvas.restore();
    }

    final ghostPaint = Paint()..color = ghost;
    at(54, 0, .8, () => canvas.drawPath(_left.body, ghostPaint));
    at(292, 0, .8, () => canvas.drawPath(_right.body, ghostPaint));
    at(173, .07, .95, () {
      canvas
        ..drawPath(
          _middle.body.shift(const Offset(9, 11)),
          Paint()..color = const Color(0x29000000),
        )
        ..drawPath(_middle.body, Paint()..color = key)
        ..drawPath(_middle.shade, Paint()..color = _keyShade)
        ..save()
        ..clipPath(_middle.body)
        ..drawRect(
          const Rect.fromLTRB(-1.4, -90, 0, 260),
          Paint()..color = const Color(0x59FFFFFF),
        )
        ..restore();
    });
  }

  @override
  bool shouldRepaint(_KeyRackPainter old) =>
      old.bar != bar || old.ghost != ghost || old.key != key;
}
