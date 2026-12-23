import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/features/categories/domain/category_model.dart';
import 'package:password_vault/features/categories/presentation/category_manage_screen.dart';
import 'package:password_vault/features/categories/providers/category_provider.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/duo.dart';
import '../../../support/shot.dart';

const _names = ['工作', '家庭', '银行卡', '影音', '购物', '旅行', '健康', 'Side projects'];

class _FakeNotifier extends CategoryNotifier {
  _FakeNotifier() : super(null);

  static List<String> saved = [];

  @override
  Future<void> reorder(List<CategoryModel> categories) async =>
      saved = [for (final c in categories) c.id];
}

/// iPhone Duo 各形态的分类管理。
void main() {
  setUpAll(loadAppFonts);
  final zh = lookupAppLocalizations(const Locale('zh'));

  Future<void> pump(
    WidgetTester tester,
    DuoPose pose, {
    bool dark = false,
    int copies = 1,
    bool empty = false,
  }) async {
    await setDuoPose(tester, pose);
    final cats = [
      if (!empty)
        for (var i = 0; i < _names.length * copies; i++)
          CategoryModel(
            id: 'c$i',
            name: copies == 1 ? _names[i] : 'Cat $i',
            icon:
                kCategoryIcons.keys.elementAt((i + 1) % kCategoryIcons.length),
            colorValue: kCategoryColors[i % kCategoryColors.length].toARGB32(),
            sortOrder: i,
          ),
    ];
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          categoryListProvider.overrideWith((_) => Stream.value(cats)),
          vaultListProvider.overrideWith((_) => Stream.value(const [])),
          categoryNotifierProvider.overrideWith((_) => _FakeNotifier()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: shotTheme(dark: dark),
          locale: const Locale('zh'),
          localizationsDelegates: shotLocalizations,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => Directionality(
            textDirection: shotDirection(Directionality.of(context)),
            child: duoBuilder(context, child),
          ),
          home: const CategoryManageScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull, reason: pose.name);
  }

  Future<void> openNew(WidgetTester tester) async {
    final button = find.byIcon(Icons.add_rounded);
    await tester.tap(
      button.evaluate().isEmpty ? find.text(zh.catDialogTitleNew) : button,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  for (final (pose, dark) in [
    for (final p in DuoPose.values) (p, false),
    (DuoPose.open, true),
    (DuoPose.closed, true),
  ]) {
    final tag = '${dark ? 'dark_' : ''}${pose.name}';
    testDuo('分类管理 $tag', (tester) async {
      await pump(tester, pose, dark: dark);
      await saveShot(tester, 'auth_cats_$tag');
      await openNew(tester);
      await saveShot(tester, 'auth_cats_new_$tag');
    });
  }

  testDuo('空态', (tester) async {
    for (final pose in DuoPose.values) {
      await pump(tester, pose, empty: true);
      expect(find.text(zh.catEmptyAddFirst), findsOneWidget);
    }
    await pump(tester, DuoPose.open, empty: true);
    await saveShot(tester, 'auth_cats_empty_open');
  });

  for (final (pose, keyboard) in const [
    (DuoPose.closed, 330.0),
    (DuoPose.closedWide, 230.0),
    (DuoPose.open, 340.0),
    (DuoPose.tall, 340.0),
    (DuoPose.laptop, 340.0),
  ]) {
    testDuo('新建分类弹出键盘：${pose.name}', (tester) async {
      await pump(tester, pose);
      await openNew(tester);
      await setDuoPose(tester, pose, keyboard: keyboard);
      await tester.pump(const Duration(milliseconds: 600));
      for (final f in [find.byType(EditableText), find.text(zh.commonSave)]) {
        final rect = tester.getRect(f);
        expect(rect.top, greaterThanOrEqualTo(0), reason: '$f');
        expect(
          rect.bottom,
          lessThanOrEqualTo(pose.size.height - keyboard),
          reason: '$f',
        );
      }
      // 输入框没被下面的按钮盖住
      expect(find.byType(EditableText).hitTestable(), findsOneWidget);
      await saveShot(tester, 'auth_cats_kb_${pose.name}');
    });
  }

  testDuo('弹层里填到一半，换遍所有形态内容还在', (tester) async {
    await pump(tester, DuoPose.closed);
    await openNew(tester);
    await tester.enterText(find.byType(TextField), '填到一半');
    for (final pose in [...DuoPose.values, DuoPose.closed]) {
      for (final keyboard in [0.0, 240.0]) {
        await setDuoPose(tester, pose, keyboard: keyboard);
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull, reason: pose.name);
        expect(find.text('填到一半'), findsOneWidget, reason: pose.name);
      }
    }
  });

  for (final pose in [DuoPose.open, DuoPose.closedWide, DuoPose.tall]) {
    testDuo('拖动排序：${pose.name}', (tester) async {
      _FakeNotifier.saved = [];
      await pump(tester, pose);
      final row = tester.getTopLeft(find.text(_names[0]));
      final handle =
          tester.getCenter(find.byIcon(Icons.drag_handle_rounded).first);
      final gesture = await tester.startGesture(handle);
      await tester.pump(const Duration(milliseconds: 50));
      // 一行 86 高，挪过两行半
      for (var i = 0; i < 20; i++) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pump(const Duration(milliseconds: 300));
      // 拖着的那一行正好跟着手指走，没有左右偏
      final dragged = tester.getTopLeft(find.text(_names[0]));
      expect(dragged.dx, moreOrLessEquals(row.dx, epsilon: 1));
      expect(dragged.dy, moreOrLessEquals(row.dy + 200, epsilon: 20));
      if (pose == DuoPose.open) await saveShot(tester, 'auth_cats_drag_open');
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_FakeNotifier.saved.take(4), ['c1', 'c2', 'c0', 'c3']);
    });
  }

  testDuo('换遍所有形态，滚动位置还在', (tester) async {
    await pump(tester, DuoPose.closed, copies: 4);
    final list = find.byType(Scrollable).last;
    await tester.drag(list, const Offset(0, -900));
    await tester.pumpAndSettle();
    double offset() => tester
        .state<ScrollableState>(find.byType(Scrollable).last)
        .position
        .pixels;
    final before = offset();
    expect(before, greaterThan(500));
    for (final pose in [...DuoPose.values, DuoPose.closed]) {
      await setDuoPose(tester, pose);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull, reason: pose.name);
      expect(offset(), before, reason: pose.name);
    }
  });
}
