import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/core/crypto/totp.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/clipboard_service.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/core/theme/keys/key_art.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/domain/category_model.dart';
import 'package:password_vault/features/categories/providers/category_provider.dart';
import 'package:password_vault/features/settings/presentation/restore_screen.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/vault_list_screen.dart';
import 'package:password_vault/features/vault/providers/password_health_provider.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/desktop_app.dart';

/// 打开过的密码库坏了：库文件读不到
class _DamagedSession extends FakeSession {
  _DamagedSession() : super(VaultStatus.unlocked);

  final _db = AppDatabase(NativeDatabase.memory());

  @override
  AppDatabase? get database => _db;

  @override
  bool takeDatabaseLost() => true;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    // 剪贴板要能读回写入的内容：清除前会读剪贴板确认是自己复制的
    String? clipboard;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      switch (call.method) {
        case 'Clipboard.setData':
          clipboard = (call.arguments as Map)['text'] as String?;
        case 'Clipboard.getData':
          return clipboard == null ? null : {'text': clipboard};
      }
      return null;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
  });

  // 首页提醒卡片会读密码健康报告，它要把所有登录条目解密一遍；
  // 这里的用例不关心它，给个空报告，免得多出一串异步数据库读取
  final healthOverride = passwordHealthReportProvider
      .overrideWith((ref) => PasswordHealthReport.empty);

  /// 首页的纵向滚动视图（分类标签栏、最近使用是横向的，不算）
  final mainScrollable = find.byWidgetPredicate(
    (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
  );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  testWidgets('长按快速复制会记录使用，否则“最近使用”排序不更新', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = VaultRepository(
      db: db,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
    );
    await tester.runAsync(() async {
      await repo.create(
        const VaultItemModel(
          id: 'a',
          type: VaultItemType.login,
          title: 'GitHub',
          isFavorite: false,
          createdAt: 1,
          updatedAt: 1,
          useCount: 0,
        ),
        '{"username":"me","password":"pw"}',
      );
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vaultRepositoryProvider.overrideWithValue(repo),
          categoryRepositoryProvider.overrideWithValue(
            CategoryRepository(db: db),
          ),
          healthOverride,
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: VaultListScreen(),
        ),
      ),
    );
    await settle(tester);

    await tester.longPress(find.text('GitHub'));
    await settle(tester);
    await tester.tap(find.text('Copy password'));
    await settle(tester);

    await tester.runAsync(() async {
      final row = (await db.getAllVaultItems()).single;
      expect(row.useCount, 1);
      expect(row.lastUsedAt, isNotNull);
    });

    await ClipboardService.clear();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
    await tester.runAsync(db.close);
  });
  group('Android 返回键', () {
    Future<bool> back(DesktopApp app) async {
      final handled = await app.tester.binding.handlePopRoute();
      await app.settle();
      return handled;
    }

    Future<DesktopApp> search(WidgetTester tester) async {
      final app = await pumpDesktopApp(tester, phone: true);
      await tester.tap(find.bySemanticsLabel('搜索'));
      await app.settle();
      await tester.enterText(find.byType(TextField), 'git');
      await app.settle();
      return app;
    }

    testWidgets('搜索时先退出搜索，再按才退出 App', (tester) async {
      final app = await search(tester);
      expect(await back(app), isTrue);
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(VaultListScreen), findsOneWidget);
      expect(app.container.read(vaultSearchQueryProvider), isNull);
      expect(await back(app), isFalse);

      // 再打开搜索，上次的词不在了
      await tester.tap(find.bySemanticsLabel('搜索'));
      await app.settle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
      await app.close();
    });

    testWidgets('从搜索结果打开的详情先关详情，搜索还在', (tester) async {
      final app = await search(tester);
      app.router.push('/vault/github').ignore();
      await app.settle();
      expect(await back(app), isTrue);
      expect(app.path, '/vault');
      expect(app.container.read(vaultSearchQueryProvider), 'git');
      expect(find.byType(TextField), findsOneWidget);
      await app.close();
    });

    testWidgets('搜索开着切到别的页签，返回键不管搜索', (tester) async {
      final app = await search(tester);
      await app.go('/generator');
      expect(await back(app), isFalse);
      expect(app.container.read(vaultSearchQueryProvider), 'git');
      await app.close();
    });

    // Android 16 先看 App 说没说要自己处理返回键，没说就直接退到后台，
    // 上面的 handlePopRoute 根本不会被调用
    testWidgets('搜索时告诉系统返回键归 App 管，切走页签再回来也一样', (tester) async {
      bool? handles;
      final app = await pumpDesktopApp(tester, phone: true);
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
          handles = call.arguments as bool;
        }
        return null;
      });
      // 测试里默认没有生命周期状态，框架这时不通知系统
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.tap(find.bySemanticsLabel('搜索'));
      await app.settle();
      await tester.enterText(find.byType(TextField), 'git');
      await app.settle();
      expect(handles, isTrue);

      await app.go('/settings');
      expect(handles, isFalse, reason: '别的页签上没有要先退的');
      await app.go('/vault');
      expect(app.container.read(vaultSearchQueryProvider), 'git');
      expect(handles, isTrue);

      app.router.push('/vault/github').ignore();
      await app.settle();
      expect(handles, isTrue);
      await back(app);
      expect(handles, isTrue);

      await back(app);
      expect(app.container.read(vaultSearchQueryProvider), isNull);
      expect(handles, isFalse, reason: '不在搜索，返回键交还系统');
      await app.close();
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  });

  testWidgets('密码库损坏时点“去恢复备份”，直接打开恢复页', (tester) async {
    final app = await pumpDesktopApp(
      tester,
      phone: true,
      overrides: [
        sessionManagerProvider.overrideWithValue(_DamagedSession()),
      ],
    );
    final loc = lookupAppLocalizations(const Locale('zh'));
    await tester.tap(find.text(loc.vaultListDbIntegrityRestore));
    await app.settle();
    expect(find.byType(RestoreScreen), findsOneWidget);
    await app.close();
  });
  group('列表状态', () {
    late AppDatabase db;
    late VaultRepository repo;
    late CategoryRepository cats;
    late ProviderContainer container;
    String? clipboardText;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = VaultRepository(
        db: db,
        fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
      );
      cats = CategoryRepository(db: db);
      container = ProviderContainer(
        overrides: [
          vaultRepositoryProvider.overrideWithValue(repo),
          categoryRepositoryProvider.overrideWithValue(cats),
          healthOverride,
        ],
      );
    });

    Future<void> create(
      WidgetTester tester,
      String id,
      String title, {
      String? categoryId,
      String json = '{}',
      bool isFavorite = false,
      VaultItemType type = VaultItemType.login,
    }) =>
        tester.runAsync(() => repo.create(
              VaultItemModel(
                id: id,
                type: type,
                title: title,
                categoryId: categoryId,
                isFavorite: isFavorite,
                createdAt: 1,
                updatedAt: 1,
                useCount: 0,
              ),
              json,
            ));

    /// 列表页挂在 /vault，另有一个 /other 页签和 /restore 页面
    Future<GoRouter> pumpList(WidgetTester tester) async {
      final router = GoRouter(
        initialLocation: '/vault',
        routes: [
          GoRoute(path: '/vault', builder: (_, __) => const VaultListScreen()),
          GoRoute(
            path: '/other',
            builder: (_, __) => const Scaffold(body: Text('other tab')),
          ),
          GoRoute(
            path: '/restore',
            builder: (_, __) => const Scaffold(body: Text('restore page')),
          ),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await settle(tester);
      return router;
    }

    /// 先卸载页面、销毁 container，再走完 drift 取消 stream 的定时器，最后关库。
    /// 顺序反了的话定时器在假时钟里永远不触发，关库会一直等下去。
    Future<void> disposeAll(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    }

    testWidgets('切页签回来，分类筛选、搜索词和滚动位置都还在', (tester) async {
      await tester.runAsync(() => cats.create(const CategoryModel(
            id: 'work',
            name: 'Work',
            sortOrder: 0,
          )));
      for (var i = 0; i < 40; i++) {
        await create(tester, 'w$i', 'Work item $i', categoryId: 'work');
      }
      await create(tester, 'p', 'Personal');
      final router = await pumpList(tester);

      // 选中 Work 分类
      await tester.tap(find.text('Work').first);
      await settle(tester);
      expect(find.text('Personal'), findsNothing);

      // 往下滚一段
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await settle(tester);
      final offset =
          tester.state<ScrollableState>(mainScrollable).position.pixels;
      expect(offset, greaterThan(100));

      router.go('/other');
      await settle(tester);
      router.go('/vault');
      await settle(tester);

      expect(container.read(vaultCategoryFilterProvider), 'work');
      expect(find.text('Personal'), findsNothing);
      expect(
        tester.state<ScrollableState>(mainScrollable).position.pixels,
        offset,
      );
      // 不只是数值对上：最上面的条目确实还在屏幕外
      expect(find.text('Work item 0'), findsNothing);

      // 搜索词也保留
      await tester.tap(find.bySemanticsLabel('Search'));
      await settle(tester);
      await tester.enterText(find.byType(TextField), 'personal');
      await tester.pump(const Duration(milliseconds: 300));
      await settle(tester);
      router.go('/other');
      await settle(tester);
      router.go('/vault');
      await settle(tester);
      expect(find.widgetWithText(TextField, 'personal'), findsOneWidget);
      expect(find.text('Personal'), findsOneWidget);

      await disposeAll(tester);
    });

    testWidgets('搜索后去了别的页，条目在这期间改名、删除，回来看到新结果', (tester) async {
      await create(tester, 'a', 'Bank one');
      await create(tester, 'b', 'Bank two');
      final router = await pumpList(tester);
      await tester.tap(find.bySemanticsLabel('Search'));
      await settle(tester);
      await tester.enterText(find.byType(TextField), 'bank');
      await tester.pump(const Duration(milliseconds: 300));
      await settle(tester);
      expect(find.text('Bank one'), findsOneWidget);

      router.go('/other');
      await settle(tester);
      await tester.runAsync(() async {
        final item = (await repo.getDetail('a'))!;
        await repo.update(item.item.copyWith(title: 'Bank renamed'), '{}');
      });
      // 列表的重查跑在假时钟里，不先走完，下一次写入会一直等它
      await settle(tester);
      await tester.runAsync(() => repo.delete('b'));
      await settle(tester);
      router.go('/vault');
      await settle(tester);

      expect(find.text('Bank renamed'), findsOneWidget);
      expect(find.text('Bank one'), findsNothing);
      expect(find.text('Bank two'), findsNothing);

      await disposeAll(tester);
    });

    testWidgets('条目很多时只构建屏幕附近的行', (tester) async {
      for (var i = 0; i < 200; i++) {
        await create(tester, 'i$i', 'Item ${i.toString().padLeft(3, '0')}');
      }
      container
          .read(vaultSortOrderProvider.notifier)
          .set(VaultSortOrder.alphabetical);
      await pumpList(tester);

      expect(find.text('Item 000'), findsOneWidget);
      expect(find.text('Item 199', skipOffstage: false), findsNothing);

      await disposeAll(tester);
    });

    testWidgets('长按快速复制的是当前验证码，不是密钥', (tester) async {
      String? copied;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        switch (call.method) {
          case 'Clipboard.setData':
            copied = (call.arguments as Map)['text'] as String?;
            clipboardText = copied;
          case 'Clipboard.getData':
            return clipboardText == null ? null : {'text': clipboardText};
        }
        return null;
      });
      const secret = 'JBSWY3DPEHPK3PXP';
      await create(tester, 't', 'Totp item', json: '{"totp":"$secret"}');
      await pumpList(tester);

      await tester.longPress(find.text('Totp item'));
      await settle(tester);
      final loc = lookupAppLocalizations(const Locale('en'));
      expect(find.text(loc.vaultListQuickCopyCopyTotpSecret), findsNothing);
      await tester.tap(find.text(loc.vaultListQuickCopyCopyTotpCode));
      await settle(tester);

      expect(copied, isNot(secret));
      final config = TotpConfig.tryParse(secret)!;
      final now = DateTime.now().millisecondsSinceEpoch;
      expect(
        [config.generate(now), config.generate(now - 30000)],
        contains(copied),
      );

      await ClipboardService.clear();
      await disposeAll(tester);
    });

    testWidgets('空密码库可以去恢复备份', (tester) async {
      await pumpList(tester);
      final loc = lookupAppLocalizations(const Locale('en'));
      await tester.tap(find.text(loc.vaultListEmptyRestoreHint));
      await settle(tester);
      expect(find.text('restore page'), findsOneWidget);
      await disposeAll(tester);
    });

    testWidgets('顶栏图标按钮点击区至少 44，并有读屏标签', (tester) async {
      await create(tester, 'a', 'GitHub');
      await pumpList(tester);
      for (final label in ['Search', 'Sort', 'Lock vault', 'More']) {
        final size = tester.getSize(find.bySemanticsLabel(label));
        expect(size.width, greaterThanOrEqualTo(44), reason: label);
        expect(size.height, greaterThanOrEqualTo(44), reason: label);
      }
      await disposeAll(tester);
    });

    testWidgets('点行内复制按钮复制密码并记录使用', (tester) async {
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        switch (call.method) {
          case 'Clipboard.setData':
            clipboardText = (call.arguments as Map)['text'] as String?;
          case 'Clipboard.getData':
            return clipboardText == null ? null : {'text': clipboardText};
        }
        return null;
      });
      await create(
        tester,
        'a',
        'GitHub',
        json: '{"username":"me","password":"pw-secret"}',
      );
      await create(tester, 'n', 'Note', type: VaultItemType.secureNote);
      await pumpList(tester);
      final loc = lookupAppLocalizations(const Locale('en'));

      // 安全笔记没有复制按钮，只有登录条目这一个；两行都有钥匙方块
      final copyButton =
          find.bySemanticsLabel(loc.vaultA11yCopyPasswordOf('GitHub'));
      expect(copyButton, findsOneWidget);
      expect(
        find.bySemanticsLabel(loc.vaultA11yCopyPasswordOf('Note')),
        findsNothing,
      );
      expect(find.byType(KeyChip), findsNWidgets(2));
      final size = tester.getSize(copyButton);
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));

      await tester.tap(copyButton);
      await settle(tester);

      expect(clipboardText, 'pw-secret');
      expect(
        find.text(loc.vaultListQuickCopyCopied(
          loc.vaultListQuickCopyLabelPassword,
        )),
        findsOneWidget,
      );
      // 没有进详情页，也没有弹长按面板
      expect(find.text(loc.vaultListQuickCopyCopyUsername), findsNothing);
      await tester.runAsync(() async {
        final row =
            (await db.getAllVaultItems()).singleWhere((r) => r.id == 'a');
        expect(row.useCount, 1);
        expect(row.lastUsedAt, isNotNull);
      });

      await ClipboardService.clear();
      await disposeAll(tester);
    });

    testWidgets('收藏筛选只显示收藏条目', (tester) async {
      await create(tester, 'f', 'Starred one', isFavorite: true);
      await create(tester, 'p', 'Plain one');
      await pumpList(tester);
      final loc = lookupAppLocalizations(const Locale('en'));
      expect(find.text('Plain one'), findsOneWidget);

      // 第一个是标签，后面还有同名的分段标题
      await tester.tap(find.text(loc.vaultListFilterFavorites).first);
      await settle(tester);
      expect(find.text('Starred one'), findsOneWidget);
      expect(find.text('Plain one'), findsNothing);
      // 筛选值是哨兵字符串，不是某个分类 id
      expect(container.read(vaultCategoryFilterProvider), isNotNull);

      // 收藏都取消了，筛选自动清掉，列表回到全部
      await tester.runAsync(() async {
        final item = (await repo.getAll()).singleWhere((i) => i.id == 'f');
        await repo.toggleFavorite(item);
      });
      await settle(tester);
      expect(container.read(vaultCategoryFilterProvider), isNull);
      expect(find.text('Plain one'), findsOneWidget);
      expect(find.text('Starred one'), findsOneWidget);

      await disposeAll(tester);
    });
  });
}
