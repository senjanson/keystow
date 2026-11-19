import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/vault_item_detail_screen.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  testWidgets('卡号显示过后再删掉卡号，CVV 仍然遮挡', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = VaultRepository(
      db: db,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
    );
    const item = VaultItemModel(
      id: 'card',
      type: VaultItemType.card,
      title: 'card',
      isFavorite: false,
      createdAt: 1,
      updatedAt: 1,
      useCount: 0,
    );
    await tester.runAsync(() => repo.create(
          item,
          jsonEncode(
            const CardData(number: '4111111111111111', cvv: '987').toJson(),
          ),
        ));

    final container = ProviderContainer(
      overrides: [vaultRepositoryProvider.overrideWithValue(repo)],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const VaultItemDetailScreen(itemId: 'card'),
        ),
      ),
    );
    await settle(tester);

    // 显示卡号
    await tester.tap(find.byIcon(Icons.visibility_outlined).first);
    await tester.pump();
    expect(find.text('4111 1111 1111 1111'), findsOneWidget);

    // 编辑后去掉卡号，详情页刷新
    await tester.runAsync(() => repo.update(
          item,
          jsonEncode(const CardData(cvv: '987').toJson()),
        ));
    container.invalidate(vaultItemDetailProvider('card'));
    await settle(tester);

    expect(find.text('987'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    container.dispose();
    await tester.runAsync(db.close);
  });
  testWidgets('隐藏的自定义字段可以切换显示', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = VaultRepository(
      db: db,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
    );
    const item = VaultItemModel(
      id: 'login',
      type: VaultItemType.login,
      title: 'login',
      isFavorite: false,
      createdAt: 1,
      updatedAt: 1,
      useCount: 0,
    );
    await tester.runAsync(() => repo.create(
          item,
          jsonEncode(const LoginData(customFields: [
            CustomField(name: 'PIN', value: '24680', hidden: true),
            CustomField(name: 'Plain', value: 'visible-text'),
          ]).toJson()),
        ));

    final container = ProviderContainer(
      overrides: [vaultRepositoryProvider.overrideWithValue(repo)],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const VaultItemDetailScreen(itemId: 'login'),
        ),
      ),
    );
    await settle(tester);

    expect(find.text('24680'), findsNothing);
    expect(find.text('visible-text'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_outlined).first);
    await tester.pump();
    expect(find.text('24680'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    container.dispose();
    await tester.runAsync(db.close);
  });
  testWidgets('密码历史默认收起，展开后能显示旧密码', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = VaultRepository(
      db: db,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
    );
    await tester.runAsync(() => repo.create(
          const VaultItemModel(
            id: 'login',
            type: VaultItemType.login,
            title: 'login',
            isFavorite: false,
            createdAt: 1,
            updatedAt: 1,
            useCount: 0,
          ),
          jsonEncode(const LoginData(
            password: 'current',
            passwordHistory: [
              PasswordHistoryEntry(password: 'old-one', changedAt: 2),
              PasswordHistoryEntry(password: 'old-two', changedAt: 1),
            ],
          ).toJson()),
        ));

    final container = ProviderContainer(
      overrides: [vaultRepositoryProvider.overrideWithValue(repo)],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const VaultItemDetailScreen(itemId: 'login'),
        ),
      ),
    );
    await settle(tester);
    final loc = lookupAppLocalizations(const Locale('zh'));

    await tester.scrollUntilVisible(
      find.text(loc.vaultDetailPasswordHistoryShow(2)),
      100,
    );
    await tester.tap(find.text(loc.vaultDetailPasswordHistoryShow(2)));
    await tester.pump();
    expect(find.text(loc.vaultDetailPasswordHistoryHide), findsOneWidget);
    expect(find.text('old-one'), findsNothing);

    final reveal = find.bySemanticsLabel(RegExp('^${loc.vaultA11yShow} '));
    // 第一个是当前密码，第二个是最近一条历史
    await tester.tap(reveal.at(1));
    await tester.pump();
    expect(find.text('old-one'), findsOneWidget);
    expect(find.text('old-two'), findsNothing);
    expect(find.text('current'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    container.dispose();
    await tester.runAsync(db.close);
  });
}
