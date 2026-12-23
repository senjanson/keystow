import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/layout/duo_layout.dart';
import '../../providers/vault_book_provider.dart';
import '../../providers/vault_providers.dart';

/// 折叠前后，同一个条目在“右页”和“单独的详情页”之间转换。
///
/// 都在 `didChangeMetrics` 里做：它在新尺寸的第一帧之前调用，路由和选中的条目
/// 赶在同一帧里换好，不会先露出一帧别的画面。

/// 合上时由右页变成的详情页，用它当 `extra`：不播推入动画，也不再记一次使用。
const kVaultDetailFolded = 'folded';

DuoForm _formOf(BuildContext context) => DuoLayout.resolve(
      MediaQueryData.fromView(View.of(context)),
      const DuoPosture(),
    ).form;

/// `/vault/:id` 的页面。转场和 `MaterialPage` 一样，只在折叠前后可以跳过动画。
class VaultDetailPage extends MaterialPage<void> {
  final bool skipEnter;

  const VaultDetailPage({
    required super.child,
    required this.skipEnter,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  @override
  Route<void> createRoute(BuildContext context) => _VaultDetailRoute(this);
}

class _VaultDetailRoute extends PageRoute<void>
    with MaterialRouteTransitionMixin<void> {
  _VaultDetailRoute(VaultDetailPage page) : super(settings: page);

  VaultDetailPage get _page => settings as VaultDetailPage;

  @override
  Widget buildContent(BuildContext context) => _page.child;

  @override
  bool get maintainState => _page.maintainState;

  @override
  bool get fullscreenDialog => _page.fullscreenDialog;

  /// 推入、弹出时框架会按下面两个时长重设动画控制器
  bool _instant = false;

  @override
  Duration get transitionDuration =>
      _instant ? Duration.zero : super.transitionDuration;

  @override
  Duration get reverseTransitionDuration =>
      _instant ? Duration.zero : super.reverseTransitionDuration;

  @override
  TickerFuture didPush() {
    _instant = _page.skipEnter;
    final done = super.didPush();
    // 之后点返回仍然有正常的动画
    _instant = false;
    return done;
  }

  void skipExit() => _instant = true;
}

/// 包在详情页外面：展开时，直接压在密码库首页上的详情并进右页，自己关掉。
class VaultDetailFoldSync extends ConsumerStatefulWidget {
  final String itemId;
  final Widget child;
  const VaultDetailFoldSync({
    super.key,
    required this.itemId,
    required this.child,
  });

  @override
  ConsumerState<VaultDetailFoldSync> createState() =>
      _VaultDetailFoldSyncState();
}

class _VaultDetailFoldSyncState extends ConsumerState<VaultDetailFoldSync>
    with WidgetsBindingObserver {
  ModalRoute<Object?>? _route;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// 上面的编辑页、弹窗关掉时也会走到这里
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    if (_formOf(context) != DuoForm.open) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _merge());
  }

  @override
  void didChangeMetrics() => _merge();

  void _merge() {
    if (!mounted || _formOf(context) != DuoForm.open) return;
    final route = _route;
    if (route is! _VaultDetailRoute || !route.isCurrent) return;
    final router = GoRouter.of(context);
    final matches = router.routerDelegate.currentConfiguration.matches;
    // 从健康报告等页面打开的不并，返回时要回到那一页
    if (matches.length != 2 || !_isVaultHome(matches.first)) return;
    ref.read(openedVaultItemProvider.notifier).set(widget.itemId);
    route.skipExit();
    router.pop();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

bool _isVaultHome(RouteMatchBase match) =>
    match is ShellRouteMatch && match.matches.last.matchedLocation == '/vault';

/// 包在带导航的外壳外面：不再是左右两页时，右页里用户点开的条目变成单独的详情页。
class VaultHomeFoldSync extends ConsumerStatefulWidget {
  final Widget child;
  const VaultHomeFoldSync({super.key, required this.child});

  @override
  ConsumerState<VaultHomeFoldSync> createState() => _VaultHomeFoldSyncState();
}

class _VaultHomeFoldSyncState extends ConsumerState<VaultHomeFoldSync>
    with WidgetsBindingObserver {
  ModalRoute<Object?>? _route;
  bool? _wasBook;

  /// 折叠时上面还盖着编辑页或弹窗，等它关掉再打开详情
  bool _pending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    _wasBook ??= _formOf(context) == DuoForm.open;
    if (!_pending) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _split());
  }

  @override
  void didChangeMetrics() {
    if (!mounted) return;
    final book = _formOf(context) == DuoForm.open;
    if (book == _wasBook) return;
    _wasBook = book;
    _pending = !book && ref.read(openedVaultItemProvider) != null;
    _split();
  }

  void _split() {
    if (!mounted || !_pending || _route?.isCurrent != true) return;
    _pending = false;
    final router = GoRouter.of(context);
    final matches = router.routerDelegate.currentConfiguration.matches;
    // 折叠时在别的页签：条目留着，再展开时右页还是它
    if (matches.length != 1 || !_isVaultHome(matches.first)) return;
    final id = ref.read(openedVaultItemProvider);
    final items = ref.read(vaultListProvider).valueOrNull;
    ref.read(openedVaultItemProvider.notifier).set(null);
    if (id == null || !(items?.any((i) => i.id == id) ?? false)) return;
    router.push('/vault/$id', extra: kVaultDetailFolded);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
