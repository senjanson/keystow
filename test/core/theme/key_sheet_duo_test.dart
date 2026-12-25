import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/layout/duo_layout.dart';
import 'package:password_vault/core/theme/app_theme.dart';
import 'package:password_vault/core/theme/key_controls.dart';
import 'package:password_vault/core/theme/keywall_skin.dart';

import '../../support/duo.dart';

void main() {
  /// 打开一个很高的弹层，返回它的上边缘
  Future<double> sheetTop(
    WidgetTester tester,
    DuoPose pose, {
    bool useSafeArea = false,
  }) async {
    await setDuoPose(tester, pose);
    late BuildContext page;
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        theme: AppTheme.fromSkin(keywallLight),
        builder: (_, child) => DuoScope(child: child!),
        home: Builder(builder: (c) {
          page = c;
          return const Scaffold();
        }),
      ),
    ));
    showModalBottomSheet<void>(
      context: page,
      isScrollControlled: true,
      useSafeArea: useSafeArea,
      backgroundColor: Colors.transparent,
      builder: (_) => const KeySheet(
        child: SingleChildScrollView(
          child: SizedBox(key: ValueKey('body'), height: 2000, width: 300),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return tester
        .getRect(find
            .descendant(
              of: find.byType(KeySheet),
              matching: find.byType(Material),
            )
            .first)
        .top;
  }

  for (final pose in [
    DuoPose.closed,
    DuoPose.closedWide,
    DuoPose.closedFlipped,
    DuoPose.open,
    DuoPose.book,
  ]) {
    testDuo('${pose.name}：状态栏在侧边，高弹层排到顶，不多空', (tester) async {
      expect(await sheetTop(tester, pose), 10);
    });
  }

  testDuo('竖放：状态栏在右上角，高弹层不压住它', (tester) async {
    expect(await sheetTop(tester, DuoPose.tall), DuoPose.tall.padding.top + 10);
  });

  testDuo('竖放、用 useSafeArea 打开：不重复让开', (tester) async {
    expect(await sheetTop(tester, DuoPose.tall, useSafeArea: true),
        lessThanOrEqualTo(DuoPose.tall.padding.top + 20));
  });
}
