import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/lock_screen.dart';
import '../../features/auth/presentation/setup_master_password_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/vault/domain/vault_item_model.dart';
import '../../features/vault/presentation/vault_item_detail_screen.dart';
import '../../features/vault/presentation/vault_item_edit_screen.dart';
import '../../features/vault/presentation/widgets/vault_fold_sync.dart';
import '../../features/vault/presentation/widgets/vault_search_back.dart';
import '../../features/vault/providers/vault_editor_provider.dart';
import '../../features/vault/providers/vault_providers.dart';
import '../../features/vault/presentation/vault_list_screen.dart';
import '../../features/settings/presentation/restore_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/generator/presentation/generator_screen.dart';
import '../../features/categories/presentation/category_manage_screen.dart';
import '../../features/vault/presentation/health_report_screen.dart';
import '../../features/vault/presentation/trash_screen.dart';
import '../../features/sync/presentation/conflict/conflicts_screen.dart';
import '../../features/sync/presentation/desktop/devices_screen.dart';
import '../../features/sync/presentation/mobile/clipboard_screen.dart';
import '../../features/sync/presentation/mobile/sync_screen.dart';
import '../../core/layout/duo_layout.dart';
import '../../core/security/edit_draft_store.dart';
import '../../core/security/session_manager.dart';
import '../../core/theme/screen_adapter.dart';
import '../../l10n/generated/app_localizations.dart';
import 'main_shell.dart';

/// 桥接 Riverpod → GoRouter 的 ChangeNotifier
/// GoRouter 的 refreshListenable 需要 ChangeNotifier，
/// 而 StateNotifier 不是 ChangeNotifier，所以用此类桥接。
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen(vaultStatusProvider, (_, __) => notifyListeners());
  }
}

/// 条目在锁定期间被别的设备彻底删了、但有它没保存的草稿时，用草稿里记的原样打开，
/// 保存后重新建回；否则草稿再也打不开。
Future<VaultItemDetail?> _itemFromDraft(
  EditDraftStore drafts,
  String id,
  Uint8List? fieldKey,
) async {
  final form = await drafts.peek(id, fieldKey);
  return form == null ? null : vaultItemFromDraft(id, form);
}

final _editTargetProvider = FutureProvider.autoDispose
    .family<VaultItemDetail?, String>((ref, id) async {
  final drafts = ref.read(editDraftStoreProvider);
  final session = ref.read(sessionManagerProvider);
  return await ref.watch(vaultItemDetailProvider(id).future) ??
      await _itemFromDraft(drafts, id, session.fieldKey);
});

/// extra 丢失时按 id 异步加载详情，再交给 [VaultItemEditScreen]
class _EditScreenLoader extends ConsumerStatefulWidget {
  final String itemId;
  const _EditScreenLoader({required this.itemId});

  @override
  ConsumerState<_EditScreenLoader> createState() => _EditScreenLoaderState();
}

class _EditScreenLoaderState extends ConsumerState<_EditScreenLoader> {
  /// 打开后就不再换：草稿已经取走，重新加载会变成“条目不存在”
  VaultItemDetail? _opened;

  @override
  Widget build(BuildContext context) {
    if (_opened case final opened?) {
      return VaultItemEditScreen(existing: opened);
    }
    final detailAsync = ref.watch(_editTargetProvider(widget.itemId));
    return detailAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(
          child:
              Text(AppLocalizations.of(context).routerLoadFailed(e.toString())),
        ),
      ),
      data: (detail) {
        if (detail == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Text(AppLocalizations.of(context).routerItemNotFound),
            ),
          );
        }
        return VaultItemEditScreen(existing: _opened = detail);
      },
    );
  }
}

/// 电脑上编辑在密码库的右页里进行。解锁后恢复草稿仍然打开编辑页的路径，由它转过去，
/// 自己不显示内容。
class _DesktopEditOpener extends ConsumerStatefulWidget {
  /// 为空是新建
  final String? itemId;
  const _DesktopEditOpener({this.itemId});

  @override
  ConsumerState<_DesktopEditOpener> createState() => _DesktopEditOpenerState();
}

class _DesktopEditOpenerState extends ConsumerState<_DesktopEditOpener> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  Future<void> _open() async {
    final id = widget.itemId;
    VaultItemDetail? detail;
    if (id != null) {
      try {
        final drafts = ref.read(editDraftStoreProvider);
        final session = ref.read(sessionManagerProvider);
        detail = await ref.read(vaultRepositoryProvider)?.getDetail(id) ??
            await _itemFromDraft(drafts, id, session.fieldKey);
      } catch (e) {
        debugPrint('Open item for editing failed: ${e.runtimeType}');
      }
      if (!mounted) return;
      if (detail == null) return context.go('/vault');
    }
    await startVaultEdit(context, ref, existing: detail);
    // 正在编辑别的，用户选了继续编辑
    if (mounted) context.go('/vault');
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

/// 不带底部导航的页面。电脑上左边的导航一直在，这些页面放进 Shell 里。
List<RouteBase> _pages() => [
      GoRoute(
        path: '/vault/edit',
        builder: (_, __) => ScreenAdapter.isDesktop
            ? const _DesktopEditOpener()
            : const VaultItemEditScreen(),
      ),
      GoRoute(
        path: '/vault/:id',
        pageBuilder: (_, state) {
          final id = state.pathParameters['id']!;
          final folded = state.extra == kVaultDetailFolded;
          return VaultDetailPage(
            key: state.pageKey,
            name: state.name ?? state.path,
            arguments: {...state.pathParameters, ...state.uri.queryParameters},
            restorationId: state.pageKey.value,
            skipEnter: folded,
            child: VaultDetailFoldSync(
              itemId: id,
              child: VaultItemDetailScreen(itemId: id, resumed: folded),
            ),
          );
        },
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, state) {
              if (ScreenAdapter.isDesktop) {
                return _DesktopEditOpener(itemId: state.pathParameters['id']);
              }
              final detail = state.extra as VaultItemDetail?;
              if (detail != null) {
                return VaultItemEditScreen(existing: detail);
              }
              // 深链 / 进程恢复时 extra 丢失，按路径 id 异步加载
              return _EditScreenLoader(itemId: state.pathParameters['id']!);
            },
          ),
        ],
      ),
      // 手机上的“设备与同步”，电脑上是导航里的“设备”
      if (!ScreenAdapter.isDesktop)
        GoRoute(
          path: '/sync',
          builder: (_, __) => const SyncScreen(),
          routes: [
            GoRoute(
              path: 'clipboard',
              builder: (_, __) => const ClipboardScreen(),
            ),
          ],
        ),
      // 两边都改过的条目，手机和电脑共用
      GoRoute(
        path: '/conflicts',
        builder: (_, __) => const ConflictsScreen(),
      ),
      GoRoute(
        path: '/categories',
        builder: (_, __) => const CategoryManageScreen(),
      ),
      GoRoute(
        path: '/trash',
        builder: (_, __) => const TrashScreen(),
      ),
      // 健康报告从设置页 push 进来，是不带底部导航的二级页
      GoRoute(
        path: '/health',
        builder: (_, __) => const HealthReportScreen(),
      ),
    ];

/// 带导航的页面所在的导航器
final shellNavigatorKeyProvider =
    Provider((_) => GlobalKey<NavigatorState>());

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  final shellKey = ref.watch(shellNavigatorKeyProvider);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final vaultStatus = ref.read(vaultStatusProvider);
      switch (vaultStatus) {
        case VaultStatus.uninitialized:
          // 建库页的“已有备份？去恢复”链到恢复页：那里说明要先建库再恢复
          if (state.matchedLocation == '/restore') return null;
          if (state.matchedLocation != '/setup') return '/setup';
          return null;
        case VaultStatus.locked:
          if (state.matchedLocation != '/lock') return '/lock';
          return null;

        case VaultStatus.unlocked:
          // 电脑上第一次打开选了“从其他设备同步”，建好主密码后直接配对
          if (state.matchedLocation == '/setup' &&
              state.uri.queryParameters['next'] == 'sync') {
            return '/devices?pair=1';
          }
          // 第一次打开选了“从备份恢复”，建好主密码后接着恢复
          if (state.matchedLocation == '/setup' &&
              state.uri.queryParameters['next'] == 'restore') {
            return '/restore';
          }
          if (state.matchedLocation == '/lock' ||
              state.matchedLocation == '/setup' ||
              state.matchedLocation == '/') {
            return '/vault';
          }
          return null;
      }
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => const SizedBox.shrink(),
      ),
      GoRoute(
        path: '/setup',
        builder: (_, state) => SetupMasterPasswordScreen(
          forSync: state.uri.queryParameters['next'] == 'sync',
          forRestore: state.uri.queryParameters['next'] == 'restore',
        ),
      ),
      GoRoute(
        path: '/lock',
        // 带转场时旧页面要等动画结束才移除，已解锁的内容会在锁屏下面再露几百毫秒。
        pageBuilder: (_, state) => NoTransitionPage(
          key: state.pageKey,
          child: const LockScreen(),
        ),
      ),
      if (!ScreenAdapter.isDesktop) ..._pages(),
      GoRoute(
        path: '/restore',
        builder: (_, __) => const DesktopWithoutRail(child: RestoreScreen()),
      ),
      // 带底部导航的 Shell
      ShellRoute(
        navigatorKey: shellKey,
        builder: (_, __, child) => VaultHomeFoldSync(
          child: VaultSearchBack(
            child: MainShell(navigatorKey: shellKey, child: child),
          ),
        ),
        routes: [
          GoRoute(
            path: '/vault',
            builder: (_, __) => const VaultListScreen(),
          ),
          GoRoute(
            path: '/generator',
            builder: (_, __) => const GeneratorScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (_, __) => const SettingsScreen(),
          ),
          if (ScreenAdapter.isDesktop) ...[
            GoRoute(
              path: '/devices',
              builder: (_, state) => DevicesScreen(
                startPairing: state.uri.queryParameters['pair'] == '1',
              ),
            ),
            ..._pages(),
          ],
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text(
          AppLocalizations.of(context)
              .routerPageNotFound(state.error.toString()),
        ),
      ),
    ),
  );
});
