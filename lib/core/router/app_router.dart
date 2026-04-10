import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/lock_screen.dart';
import '../../features/auth/presentation/setup_master_password_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/vault/domain/vault_item_model.dart';
import '../../features/vault/presentation/vault_item_detail_screen.dart';
import '../../features/vault/presentation/vault_item_edit_screen.dart';
import '../../features/vault/presentation/vault_list_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/generator/presentation/generator_screen.dart';
import '../../features/categories/presentation/category_manage_screen.dart';
import '../../features/vault/presentation/health_report_screen.dart';
import '../../features/vault/presentation/trash_screen.dart';
import '../../core/security/session_manager.dart';
import 'main_shell.dart';

/// 桥接 Riverpod → GoRouter 的 ChangeNotifier
/// GoRouter 的 refreshListenable 需要 ChangeNotifier，
/// 而 StateNotifier 不是 ChangeNotifier，所以用此类桥接。
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen(vaultStatusProvider, (_, __) => notifyListeners());
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final vaultStatus = ref.read(vaultStatusProvider);
      switch (vaultStatus) {
        case VaultStatus.uninitialized:
          if (state.matchedLocation != '/setup') return '/setup';
          return null;
        case VaultStatus.locked:
          if (state.matchedLocation != '/lock') return '/lock';
          return null;

        case VaultStatus.unlocked:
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
        builder: (_, __) => const SetupMasterPasswordScreen(),
      ),
      GoRoute(
        path: '/lock',
        builder: (_, __) => const LockScreen(),
      ),
      // 全屏页面（不带底部导航）
      GoRoute(
        path: '/vault/edit',
        builder: (_, __) => const VaultItemEditScreen(),
      ),
      GoRoute(
        path: '/vault/:id',
        builder: (_, state) => VaultItemDetailScreen(
          itemId: state.pathParameters['id']!,
        ),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, state) {
              final detail = state.extra as VaultItemDetail?;
              return VaultItemEditScreen(existing: detail);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/categories',
        builder: (_, __) => const CategoryManageScreen(),
      ),
      GoRoute(
        path: '/health',
        builder: (_, __) => const HealthReportScreen(),
      ),
      GoRoute(
        path: '/trash',
        builder: (_, __) => const TrashScreen(),
      ),
      // 带底部导航的 Shell
      ShellRoute(
        builder: (_, __, child) => MainShell(child: child),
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
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('页面不存在: ${state.error}')),
    ),
  );
});
