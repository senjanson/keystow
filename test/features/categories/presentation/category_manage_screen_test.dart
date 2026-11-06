import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/presentation/category_manage_screen.dart';
import 'package:password_vault/features/categories/providers/category_provider.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('从密码库进入时，返回按钮写的是密码库，并回到密码库', (tester) async {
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
    await tester.tap(find.text('Vault'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('vault page'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });
}
