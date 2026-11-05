import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/health_report_screen.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

const _weakJson = '{"username":"u","password":"123"}';
const _strongJson = '{"username":"u","password":"correct-Horse-battery-9-staple!"}';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  /// [readableJson] 里每一项是一条能解密的登录条目，再加 [unreadable] 条解不开的。
  Future<void> pumpReport(
    WidgetTester tester, {
    List<String> readableJson = const [],
    int unreadable = 0,
  }) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = VaultRepository(
      db: db,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
    );
    final total = readableJson.length + unreadable;
    await tester.runAsync(() async {
      for (var i = 0; i < total; i++) {
        await repo.create(
          VaultItemModel(
            id: 'x$i',
            type: VaultItemType.login,
            title: 'x$i',
            isFavorite: false,
            createdAt: 1,
            updatedAt: 1,
            useCount: 0,
          ),
          i < readableJson.length ? readableJson[i] : _weakJson,
        );
        if (i >= readableJson.length) {
          await (db.update(db.vaultItems)..where((t) => t.id.equals('x$i')))
              .write(
            const VaultItemsCompanion(
              encryptedData: Value('not-a-valid-ciphertext'),
            ),
          );
        }
      }
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [vaultRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(
          locale: Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HealthReportScreen(),
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// 卸载页面并走完 drift 取消 stream 的定时器，否则测试结束时会报 Timer 未完成。
  Future<void> disposeReport(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('全部读不出时不算健康，也不显示一切正常', (tester) async {
    await pumpReport(tester, unreadable: 5);

    expect(find.text('0'), findsOneWidget);
    expect(find.text('一切正常'), findsNothing);
    expect(find.text('无法读取'), findsWidgets);

    await disposeReport(tester);
  });

  testWidgets('读不出的条目计入扣分', (tester) async {
    await pumpReport(tester, readableJson: [_weakJson], unreadable: 9);

    expect(find.text('0'), findsOneWidget);
    expect(find.text('无法读取'), findsWidgets);

    await disposeReport(tester);
  });

  testWidgets('全部可读且没有问题时满分，不显示无法读取', (tester) async {
    await pumpReport(tester, readableJson: [_strongJson]);

    expect(find.text('100'), findsOneWidget);
    expect(find.text('无法读取'), findsNothing);

    await disposeReport(tester);
  });
}
