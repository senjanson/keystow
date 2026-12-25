import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/theme/key_controls.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/providers/category_provider.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/presentation/vault_item_edit_screen.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/duo.dart';
import '../../../support/label_fit.dart';
import '../../../support/shot.dart';

/// 新建条目页在 14 种语言、iPhone 和 Duo 各形态下：类型切换不缩到看不清，
/// 标题提示（“Например, GitHub”）不被截断，“分类”这类行标签不从词中间拆开。

/// 类型切换的字号是 15，最多缩到 85%
const _segmentFloor = .85;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadAppFonts);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> pumpNew(
    WidgetTester tester,
    AppDatabase db,
    Locale locale,
  ) async {
    final router = GoRouter(
      initialLocation: '/page',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const SizedBox(),
          routes: [
            GoRoute(
              path: 'page',
              builder: (_, __) => const VaultItemEditScreen(),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
      // 换语言时整页重建
      key: ValueKey(locale),
      overrides: [
        vaultRepositoryProvider.overrideWithValue(VaultRepository(
          db: db,
          fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
        )),
        categoryRepositoryProvider.overrideWithValue(CategoryRepository(db: db)),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: labelTheme(locale),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: duoBuilder,
      ),
    ));
    await settle(tester);
  }

  Future<void> check(WidgetTester tester, String form) async {
    final db = AppDatabase(NativeDatabase.memory());
    final problems = <String>[];
    try {
      for (final locale in AppLocalizations.supportedLocales) {
        await pumpNew(tester, db, locale);
        final tag = '$form ${locale.toLanguageTag()}';
        final loc = lookupAppLocalizations(locale);

        // 类型切换：单页时是 KeySegmented，展开后左页色块上是另一个同样子的控件
        final types = find.ancestor(
          of: find.text(loc.vaultEditTypeLogin),
          matching: find.byWidgetPredicate(
            (w) =>
                w is KeySegmented ||
                w.runtimeType.toString() == '_CoverTypes',
          ),
        );
        expect(types, findsOneWidget, reason: tag);
        for (final label in [
          loc.vaultEditTypeLogin,
          loc.vaultEditTypeCard,
          loc.vaultEditTypeIdentity,
          loc.vaultEditTypeNote,
        ]) {
          final shown = shownLabel(
            tester,
            find.descendant(of: types, matching: find.text(label)),
            15,
          );
          if (shown.scale < _segmentFloor - 1e-6 || shown.clipped) {
            problems.add('$tag 类型“$label” 缩到 '
                '${shown.scale.toStringAsFixed(2)}'
                '${shown.clipped ? '，被截断' : ''}');
          }
        }

        // 标题输入框的提示整句显示
        final hints = find.text(loc.vaultEditFieldTitleHint);
        expect(hints, findsWidgets, reason: tag);
        for (final e in hints.evaluate()) {
          final p = e.renderObject! as RenderParagraph;
          if (p.didExceedMaxLines ||
              p.getMaxIntrinsicWidth(double.infinity) > p.size.width + .5) {
            problems.add('$tag 标题提示“${loc.vaultEditFieldTitleHint}”被截断'
                '（宽 ${p.size.width.toStringAsFixed(1)}）');
          }
        }

        // 行标签不从词中间拆开
        for (final label in [
          loc.vaultEditFieldCategory,
          loc.vaultEditFieldFavorite,
        ]) {
          final f = find.text(label);
          if (f.evaluate().isEmpty) continue;
          final p = tester.renderObject<RenderParagraph>(f.first);
          if (brokenWord(p) case final w?) {
            problems.add('$tag 行标签“$label”被拆开：$w');
          }
          final shown = shownLabel(tester, f.first, 16);
          if (shown.scale < .85 - 1e-6) {
            problems.add('$tag 行标签“$label”缩到 '
                '${shown.scale.toStringAsFixed(2)}');
          }
        }
      }
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 6));
      await tester.runAsync(db.close);
    }
    expect(problems, isEmpty);
    expect(tester.takeException(), isNull);
  }

  testWidgets('iPhone（402×874）', (tester) async {
    useDesignScreen(tester);
    await check(tester, 'iPhone');
  });

  for (final pose in [
    DuoPose.closed,
    DuoPose.closedWide,
    DuoPose.open,
    DuoPose.tall,
  ]) {
    testDuo('Duo ${pose.name}', (tester) async {
      await setDuoPose(tester, pose);
      await check(tester, pose.name);
    });
  }
}
