import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/vault_item_detail_screen.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const locale = Locale('zh');
  final loc = lookupAppLocalizations(locale);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> expectCanGoBack(WidgetTester tester, String itemId) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = VaultRepository(
      db: db,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
    );
    await tester.runAsync(() async {
      await repo.create(
        const VaultItemModel(
          id: 'broken',
          type: VaultItemType.login,
          title: 'broken',
          isFavorite: false,
          createdAt: 1,
          updatedAt: 1,
          useCount: 0,
        ),
        '{}',
      );
      await (db.update(db.vaultItems)..where((t) => t.id.equals('broken')))
          .write(
        const VaultItemsCompanion(
          encryptedData: Value('not-a-valid-ciphertext'),
        ),
      );
    });

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const Scaffold(body: Text('home')),
        ),
        GoRoute(
          path: '/vault/:id',
          builder: (_, state) => VaultItemDetailScreen(
            itemId: state.pathParameters['id']!,
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [vaultRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp.router(
          routerConfig: router,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pump();
    router.push('/vault/$itemId');
    await settle(tester);
    expect(find.byType(VaultItemDetailScreen), findsOneWidget);

    await tester.tap(find.text(loc.navVault));
    await settle(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(VaultItemDetailScreen), findsNothing);
    expect(find.text('home'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  }

  testWidgets('读不出的条目（健康报告可以点进来）错误页有返回按钮', (tester) async {
    await expectCanGoBack(tester, 'broken');
  });

  testWidgets('条目不存在时也有返回按钮', (tester) async {
    await expectCanGoBack(tester, 'missing');
  });
}
