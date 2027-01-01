import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/router/app_router.dart';
import 'package:password_vault/core/router/main_shell.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/core/theme/glass.dart';
import 'package:password_vault/features/auth/presentation/lock_screen.dart';
import 'package:password_vault/features/auth/presentation/setup_master_password_screen.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/settings/presentation/restore_screen.dart';
import 'package:password_vault/features/vault/presentation/trash_screen.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

/// 只提供路由关心的状态，不碰存储和数据库。
class _FakeSessionManager implements SessionManager {
  _FakeSessionManager(this.status);

  @override
  VaultStatus status;

  @override
  AppDatabase? get database => null;

  @override
  Uint8List? get fieldKey => null;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> unlockWithPassword(String password) async {
    status = VaultStatus.unlocked;
    return true;
  }

  @override
  Future<void> setupMasterPassword(String password) async {
    status = VaultStatus.unlocked;
  }

  @override
  Future<void> lock() async {
    status = VaultStatus.locked;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('redirect', () {
    late ProviderContainer container;

    String location() => container
        .read(routerProvider)
        .routerDelegate
        .currentConfiguration
        .uri
        .path;

    Future<void> pumpRouter(WidgetTester tester, VaultStatus initial) async {
      container = ProviderContainer(
        overrides: [
          sessionManagerProvider
              .overrideWithValue(_FakeSessionManager(initial)),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: container.read(routerProvider),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pump();
    }

    /// 状态变化后路由要两帧才落到树上：先解析地址，再构建页面。
    Future<void> pumpRoute(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));
    }

    /// 等页面转场结束。密码库页没有数据时一直在转圈，不能用 pumpAndSettle。
    Future<void> pumpTransition(WidgetTester tester) async {
      await pumpRoute(tester);
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('未初始化只能进入 setup，设置完进入密码库', (tester) async {
      await pumpRouter(tester, VaultStatus.uninitialized);
      expect(location(), '/setup');
      expect(find.byType(SetupMasterPasswordScreen), findsOneWidget);

      container.read(routerProvider).go('/vault');
      await tester.pump();
      expect(location(), '/setup');

      await container.read(vaultStatusProvider.notifier).setup('password');
      await tester.pump();
      expect(location(), '/vault');
    });

    testWidgets('恢复页下面没有上一页时，系统返回和页面上的返回箭头走同一条路', (tester) async {
      await pumpRouter(tester, VaultStatus.uninitialized);
      // 首次恢复：设好主密码后路由直接换成恢复页
      container.read(routerProvider).go('/restore');
      await pumpTransition(tester);

      expect(await tester.binding.handlePopRoute(), isTrue);
      await pumpTransition(tester);
      expect(location(), '/setup');

      // 从建库页推进来的照常退回去
      container.read(routerProvider).push('/restore');
      await pumpTransition(tester);
      expect(await tester.binding.handlePopRoute(), isTrue);
      await pumpTransition(tester);
      expect(find.byType(RestoreScreen), findsNothing);
      expect(find.byType(SetupMasterPasswordScreen), findsOneWidget);
    });

    testWidgets('未初始化时可以打开恢复页，页面说明先建库并能回到建库页', (tester) async {
      await pumpRouter(tester, VaultStatus.uninitialized);
      final loc = lookupAppLocalizations(const Locale('en'));

      // 建库页用 push 打开，返回时回到建库页
      container.read(routerProvider).push('/restore');
      await pumpTransition(tester);
      expect(find.byType(RestoreScreen), findsOneWidget);
      await tester.tap(find.descendant(
        of: find.byType(RestoreScreen),
        matching: find.byIcon(Icons.arrow_back_rounded),
      ));
      await pumpTransition(tester);
      expect(find.byType(RestoreScreen), findsNothing);
      expect(find.byType(SetupMasterPasswordScreen), findsOneWidget);

      container.read(routerProvider).go('/restore');
      await pumpTransition(tester);
      expect(location(), '/restore');
      expect(find.byType(RestoreScreen), findsOneWidget);
      expect(find.text(loc.restoreNoVaultTitle), findsOneWidget);

      await tester.tap(find.text(loc.restoreNoVaultAction));
      await pumpTransition(tester);
      expect(location(), '/setup');
      expect(find.byType(SetupMasterPasswordScreen), findsOneWidget);
    });

    testWidgets('锁定时恢复页也回到锁屏', (tester) async {
      await pumpRouter(tester, VaultStatus.locked);
      container.read(routerProvider).go('/restore');
      await tester.pump();
      expect(location(), '/lock');
    });

    testWidgets('锁定时任何地址都回到锁屏', (tester) async {
      await pumpRouter(tester, VaultStatus.locked);
      expect(location(), '/lock');
      expect(find.byType(LockScreen), findsOneWidget);

      for (final path in const [
        '/vault',
        '/settings',
        '/health',
        '/trash',
        '/vault/abc'
      ]) {
        container.read(routerProvider).go(path);
        await tester.pump();
        expect(location(), '/lock', reason: path);
      }
    });

    testWidgets('解锁后离开锁屏，锁定时丢掉 push 出来的页面', (tester) async {
      await pumpRouter(tester, VaultStatus.locked);

      final notifier = container.read(vaultStatusProvider.notifier);
      await notifier.unlockWithPassword('password');
      await pumpTransition(tester);
      expect(location(), '/vault');
      expect(find.byType(MainShell), findsOneWidget);

      final router = container.read(routerProvider);
      router.push('/categories');
      await pumpTransition(tester);
      router.push('/trash');
      await pumpTransition(tester);
      expect(find.byType(TrashScreen), findsOneWidget);

      await notifier.lock();
      await pumpTransition(tester);

      expect(location(), '/lock');
      expect(router.routerDelegate.currentConfiguration.matches, hasLength(1));
      expect(find.byType(LockScreen), findsOneWidget);
    });

    // 回前台时超时锁定也走这里：带转场的话，已解锁的页面还会露几百毫秒。
    for (final pushed in const [false, true]) {
      testWidgets('锁定后锁屏立刻盖住已解锁的页面，pushed=$pushed', (tester) async {
        await pumpRouter(tester, VaultStatus.locked);
        final notifier = container.read(vaultStatusProvider.notifier);
        await notifier.unlockWithPassword('password');
        await pumpTransition(tester);

        if (pushed) {
          container.read(routerProvider).push('/trash');
          await pumpTransition(tester);
          expect(find.byType(TrashScreen), findsOneWidget);
        } else {
          expect(find.byType(MainShell), findsOneWidget);
        }

        await notifier.lock();
        await pumpRoute(tester);

        expect(find.byType(LockScreen), findsOneWidget);
        expect(find.byType(MainShell), findsNothing);
        expect(find.byType(TrashScreen), findsNothing);
      });
    }

    // 底部导航栏叠在页面上面，弹层放错层会被它盖住，最后几项看不见也点不到
    for (final path in const ['/vault', '/settings']) {
      testWidgets('$path 的底部弹层不会被导航栏盖住', (tester) async {
        await pumpRouter(tester, VaultStatus.locked);
        await container
            .read(vaultStatusProvider.notifier)
            .unlockWithPassword('password');
        await pumpTransition(tester);
        container.read(routerProvider).go(path);
        await pumpTransition(tester);

        final loc = AppLocalizations.of(tester.element(find.byType(MainShell)));
        await tester.tap(
          path == '/vault'
              ? find.byIcon(Icons.more_horiz_rounded)
              : find.text(loc.settingsLanguageTitle),
        );
        await pumpTransition(tester);

        final sheet = find.byType(KeySheet);
        expect(sheet, findsOneWidget);
        // 语言有 15 项，面板要滚动：逐项滚到可见处，确认没被导航栏盖住
        final rows = find.descendant(of: sheet, matching: find.byType(InkWell));
        final count = rows.evaluate().length;
        for (var i = 0; i < count; i++) {
          await tester.ensureVisible(rows.at(i));
          await tester.pump();
          expect(rows.at(i).hitTestable(), findsOneWidget, reason: '第 ${i + 1} 项');
        }
        if (path == '/settings') expect(count, 15);
      });
    }

    testWidgets('提示条停在导航栏上面，不挡页签', (tester) async {
      await pumpRouter(tester, VaultStatus.locked);
      await container
          .read(vaultStatusProvider.notifier)
          .unlockWithPassword('password');
      await pumpTransition(tester);
      container.read(routerProvider).go('/generator');
      await pumpTransition(tester);

      final context = tester.element(find.byType(MainShell));
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('copied')));
      await pumpTransition(tester);

      final loc = AppLocalizations.of(context);
      final snack = find.ancestor(
        of: find.text('copied'),
        matching: find.byType(Material),
      );
      final tab = find.text(loc.navSettings);
      expect(tab.hitTestable(), findsOneWidget);
      expect(
        tester.getRect(snack.first).bottom,
        lessThan(tester.getRect(find.byIcon(Icons.tune_rounded)).top),
      );
    });

    testWidgets('锁定时盖在上面的弹窗和底部面板一起消失', (tester) async {
      await pumpRouter(tester, VaultStatus.locked);
      final notifier = container.read(vaultStatusProvider.notifier);
      await notifier.unlockWithPassword('password');
      await pumpTransition(tester);

      final context = tester.element(find.byType(MainShell));
      showDialog<void>(
        context: context,
        builder: (_) => const Text('dialog-secret'),
      );
      showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        builder: (_) => const Text('sheet-secret'),
      );
      await pumpTransition(tester);
      expect(find.text('sheet-secret'), findsOneWidget);

      await notifier.lock();
      await pumpRoute(tester);

      expect(find.text('dialog-secret'), findsNothing);
      expect(find.text('sheet-secret'), findsNothing);
      expect(find.byType(LockScreen), findsOneWidget);
    });
  });

  group('MainShell 高亮', () {
    late GoRouter router;

    /// 底部导航所有页签都显示文字，高亮看 [GlassTapTarget.selected]。
    Future<void> pumpShell(WidgetTester tester) async {
      Widget page(String name) => Scaffold(body: Text('page:$name'));
      router = GoRouter(
        initialLocation: '/vault',
        routes: [
          GoRoute(path: '/vault/edit', builder: (_, __) => page('edit')),
          GoRoute(path: '/health', builder: (_, __) => page('health')),
          ShellRoute(
            builder: (_, __, child) => MainShell(child: child),
            routes: [
              GoRoute(path: '/vault', builder: (_, __) => page('vault')),
              GoRoute(
                  path: '/generator', builder: (_, __) => page('generator')),
              GoRoute(path: '/settings', builder: (_, __) => page('settings')),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );
      await tester.pumpAndSettle();
    }

    /// 当前选中的页签文字；没有可见的底部导航时为 null。
    String? selectedTab(WidgetTester tester) {
      final selected = tester
          .widgetList<GlassTapTarget>(find.byType(GlassTapTarget))
          .where((w) => w.selected == true)
          .map((w) => w.label)
          .toList();
      expect(selected.length, lessThanOrEqualTo(1));
      return selected.isEmpty ? null : selected.single;
    }

    testWidgets('切 tab 后高亮跟随', (tester) async {
      await pumpShell(tester);
      expect(selectedTab(tester), 'Vault');

      router.go('/generator');
      await tester.pumpAndSettle();
      expect(selectedTab(tester), 'Gen');
    });

    testWidgets('在 Shell 内 push 兄弟路由时高亮跟随，pop 后恢复', (tester) async {
      await pumpShell(tester);

      router.go('/settings');
      await tester.pumpAndSettle();
      expect(selectedTab(tester), 'Settings');

      router.push('/generator');
      await tester.pumpAndSettle();
      expect(find.text('page:generator'), findsOneWidget);
      expect(selectedTab(tester), 'Gen');

      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('page:settings'), findsOneWidget);
      expect(selectedTab(tester), 'Settings');
    });

    testWidgets('健康页是顶级二级页：不显示底部导航，pop 回原来的页签', (tester) async {
      await pumpShell(tester);

      router.go('/settings');
      await tester.pumpAndSettle();

      router.push('/health');
      await tester.pumpAndSettle();
      expect(find.text('page:health'), findsOneWidget);
      expect(find.byType(MainShell), findsNothing);
      expect(find.text('Settings'), findsNothing);
      expect(find.bySemanticsLabel('New item'), findsNothing);

      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('page:settings'), findsOneWidget);
      expect(find.byType(MainShell), findsOneWidget);
      expect(selectedTab(tester), 'Settings');
    });

    testWidgets('push 到 Shell 外的页面不改变高亮', (tester) async {
      await pumpShell(tester);

      router.go('/generator');
      await tester.pumpAndSettle();

      router.push('/vault/edit');
      await tester.pumpAndSettle();
      expect(find.text('page:edit'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      expect(selectedTab(tester), 'Gen');
    });
  });
}
