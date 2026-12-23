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
const _fairJson = '{"username":"u","password":"kmzrvqtxB7"}';
const _otherStrongJson = '{"username":"u","password":"unique-Pass-word-42!x"}';

/// 记下 getDetail 调了几次：每次扫描会逐条解密，次数变多就是重扫了。
class _CountingRepo extends VaultRepository {
  _CountingRepo({required super.db, required super.fieldKey});

  int detailCalls = 0;

  @override
  Future<VaultItemDetail?> getDetail(String id) {
    detailCalls++;
    return super.getDetail(id);
  }
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  /// [readableJson] 里每一项是一条能解密的登录条目，再加 [unreadable] 条解不开的。
  Future<_CountingRepo> pumpReport(
    WidgetTester tester, {
    List<String> readableJson = const [],
    int unreadable = 0,
    double bottomInset = 0,
  }) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = _CountingRepo(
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
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          // 模拟底部安全区（Home 指示条）
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: EdgeInsets.only(bottom: bottomInset),
            ),
            child: child!,
          ),
          home: const HealthReportScreen(),
        ),
      ),
    );
    await settle(tester);
    return repo;
  }

  /// 头图里的大分数。统计里的个数也可能是 0，不能只按文字找
  String? score(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const ValueKey('health-score'))).data;

  /// 卸载页面并走完 drift 取消 stream 的定时器，否则测试结束时会报 Timer 未完成。
  Future<void> disposeReport(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('全部读不出时不算健康，也不显示一切正常', (tester) async {
    await pumpReport(tester, unreadable: 5);

    expect(score(tester), '0');
    expect(find.text('一切正常'), findsNothing);
    expect(find.text('无法读取'), findsWidgets);

    await disposeReport(tester);
  });

  testWidgets('读不出的条目计入扣分', (tester) async {
    await pumpReport(tester, readableJson: [_weakJson], unreadable: 9);

    expect(score(tester), '0');
    expect(find.text('无法读取'), findsWidgets);

    await disposeReport(tester);
  });

  testWidgets('列表底部留出安全区 + 24，最后一行不会被挡住', (tester) async {
    await pumpReport(tester, readableJson: [_weakJson], bottomInset: 34);

    final list = tester.widget<ListView>(find.byType(ListView));
    expect((list.padding! as EdgeInsets).bottom, 34 + 24);

    await disposeReport(tester);
  });

  testWidgets('条目变动后重新扫描期间继续显示旧报告，滚动位置不丢', (tester) async {
    final repo = await pumpReport(tester, readableJson: [_weakJson]);
    expect(find.byType(ListView), findsOneWidget);
    final callsBefore = repo.detailCalls;

    // 从报告点开条目去改密码，updatedAt 变了，回来时报告重新扫描
    final item = (await tester.runAsync(() => repo.getAll()))!.single;
    await tester.runAsync(() => repo.update(item, _strongJson));
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      expect(find.byType(ListView), findsOneWidget);
    }
    await settle(tester);

    expect(repo.detailCalls, greaterThan(callsBefore));
    expect(score(tester), '100');

    await disposeReport(tester);
  });

  testWidgets('只记录使用（updatedAt 不变）时不重新解密扫描', (tester) async {
    final repo = await pumpReport(tester, readableJson: [_weakJson]);
    final callsBefore = repo.detailCalls;
    expect(callsBefore, greaterThan(0));

    await tester.runAsync(() => repo.recordUsage('x0'));
    await settle(tester);

    // 列表确实收到了新的 lastUsedAt，只是报告没有因此重扫
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HealthReportScreen)),
    );
    expect(
      container.read(vaultListProvider).requireValue.single.lastUsedAt,
      isNotNull,
    );
    expect(repo.detailCalls, callsBefore);
    expect(find.byType(ListView), findsOneWidget);

    await disposeReport(tester);
  });

  testWidgets('全部可读且没有问题时满分，不显示无法读取', (tester) async {
    await pumpReport(tester, readableJson: [_strongJson]);

    expect(score(tester), '100');
    expect(find.text('无法读取'), findsNothing);

    await disposeReport(tester);
  });

  testWidgets('强度“一般”的密码不算弱密码', (tester) async {
    await pumpReport(tester, readableJson: [_fairJson]);

    expect(score(tester), '100');
    expect(find.text('弱密码'), findsNothing);

    await disposeReport(tester);
  });

  testWidgets('重复使用的密码按密码分组显示', (tester) async {
    // 列表按需构建，屏幕够高两组才同时在
    tester.view.physicalSize = const Size(1200, 3600);
    addTearDown(tester.view.reset);
    await pumpReport(
      tester,
      readableJson: [
        _strongJson,
        _otherStrongJson,
        _strongJson,
        _otherStrongJson,
        _strongJson,
      ],
    );

    expect(find.text('3 项使用同一个密码'), findsOneWidget);
    expect(find.text('2 项使用同一个密码'), findsOneWidget);
    // 每组一个标题，组内条目靠下面的位置断言对应
    expect(find.text('重复使用'), findsNWidgets(2));

    // 第一组在第二组上面，组内条目在自己的组标题下面
    final g1 = tester.getTopLeft(find.text('3 项使用同一个密码')).dy;
    final g2 = tester.getTopLeft(find.text('2 项使用同一个密码')).dy;
    expect(g1, lessThan(g2));
    for (final id in ['x0', 'x2', 'x4']) {
      final y = tester.getTopLeft(find.text(id)).dy;
      expect(y, inExclusiveRange(g1, g2));
    }
    for (final id in ['x1', 'x3']) {
      expect(tester.getTopLeft(find.text(id)).dy, greaterThan(g2));
    }

    await disposeReport(tester);
  });
}
