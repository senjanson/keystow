import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/domain/category_model.dart';
import 'package:password_vault/features/categories/presentation/category_manage_screen.dart';
import 'package:password_vault/features/categories/providers/category_provider.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('从密码库进入时，返回按钮回到密码库', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final router = GoRouter(
      initialLocation: '/categories',
      routes: [
        GoRoute(
          path: '/vault',
          builder: (_, __) => const Scaffold(body: Text('vault page')),
        ),
        GoRoute(
          path: '/categories',
          builder: (_, __) => const CategoryManageScreen(),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          categoryRepositoryProvider.overrideWithValue(
            CategoryRepository(db: db),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pump();

    // 分类管理只有密码库的“更多”菜单一个入口
    expect(find.text('Settings'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('vault page'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });

  Future<(AppDatabase, CategoryRepository)> pumpWithCategories(
    WidgetTester tester,
    List<String> names,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final repo = CategoryRepository(db: db);
    await tester.runAsync(() async {
      for (final (i, name) in names.indexed) {
        await repo.create(
          CategoryModel(
            id: '',
            name: name,
            icon: 'work',
            colorValue: 0xFF007AFF,
            parentId: null,
            sortOrder: i,
          ),
        );
      }
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          categoryRepositoryProvider.overrideWithValue(repo),
          vaultRepositoryProvider.overrideWithValue(
            VaultRepository(
              db: db,
              fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
            ),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CategoryManageScreen(),
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }
    return (db, repo);
  }

  Future<void> disposeAll(WidgetTester tester, AppDatabase db) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  }

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.more_horiz_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('分类行的更多、拖动有读屏标签，点击区至少 44；菜单里能编辑和删除', (tester) async {
    final (db, repo) = await pumpWithCategories(tester, ['工作']);

    for (final finder in [
      find.byTooltip('更多 工作'),
      find.bySemanticsLabel('拖动排序'),
    ]) {
      expect(finder, findsOneWidget);
      final size = tester.getSize(finder);
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
    }

    // 点图标旁边的留白也能打开菜单
    final glyph = tester.getCenter(find.byIcon(Icons.more_horiz_rounded));
    await tester.tapAt(glyph + const Offset(0, 19));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    for (final label in ['编辑分类', '删除分类']) {
      expect(find.text(label), findsOneWidget);
      expect(
        tester
            .getSize(find.ancestor(
              of: find.text(label),
              matching: find.byType(InkWell),
            ))
            .height,
        greaterThanOrEqualTo(44),
      );
    }

    await tester.tap(find.text('编辑分类'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '工作',
    );
    await tester.tap(find.text('取消'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    await openMenu(tester);
    await tester.tap(find.text('删除分类'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('删除'));
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }
    late List<CategoryModel> left;
    await tester.runAsync(() async => left = await repo.getAll());
    expect(left, isEmpty);
    expect(find.text('暂无分类'), findsOneWidget);

    await disposeAll(tester, db);
  });

  testWidgets('新建分类：空名和重名有提示，选的图标和原来的颜色值存进数据库', (tester) async {
    final (db, repo) = await pumpWithCategories(tester, ['工作']);

    await tester.tap(find.bySemanticsLabel('新建分类'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    await tester.tap(find.text('保存'));
    await tester.pump();
    expect(find.text('请输入分类名称'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '工作');
    await tester.pump();
    expect(find.text('请输入分类名称'), findsNothing);
    await tester.tap(find.text('保存'));
    await tester.pump();
    expect(find.text('已有同名分类'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '旅行');
    await tester.tap(find.bySemanticsLabel('图标 8'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('颜色 8'));
    await tester.pump();
    await tester.tap(find.text('保存'));
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }

    late List<CategoryModel> all;
    await tester.runAsync(() async => all = await repo.getAll());
    expect(all.map((c) => c.name), ['工作', '旅行']);
    expect(all.last.icon, 'travel');
    expect(all.last.colorValue, 0xFF00C7BE);
    expect(find.byType(TextField), findsNothing);

    await disposeAll(tester, db);
  });

  testWidgets('拖动把第一个分类移到最后，顺序存进数据库', (tester) async {
    final (db, repo) = await pumpWithCategories(tester, ['甲', '乙', '丙']);

    final rowHeight = tester.getTopLeft(find.text('乙')).dy -
        tester.getTopLeft(find.text('甲')).dy;
    final handle = find.bySemanticsLabel('拖动排序').first;
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 50));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(Offset(0, rowHeight * 2.6 / 10));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 500));
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }

    late List<String> names;
    await tester.runAsync(() async {
      names = (await repo.getAll()).map((c) => c.name).toList();
    });
    expect(names, ['乙', '丙', '甲']);

    await disposeAll(tester, db);
  });
}
