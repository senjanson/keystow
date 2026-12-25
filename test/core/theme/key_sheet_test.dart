import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/theme/app_theme.dart';
import 'package:password_vault/core/theme/keywall_skin.dart';
import 'package:password_vault/features/settings/presentation/settings_widgets.dart';

void main() {
  // 弹层里的 MediaQuery 没有顶部安全区，曾让 15 项的语言列表把标题顶到灵动岛上
  testWidgets('选项很多时，弹层标题不进状态栏，列表能滚到最后一项', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 62, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(tester.view.reset);

    late BuildContext page;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.fromSkin(keywallLight),
      home: Builder(builder: (c) {
        page = c;
        return const Scaffold();
      }),
    ));
    showSettingsChoiceSheet<int>(
      context: page,
      title: 'Choose language',
      options: [for (var i = 0; i < 15; i++) (i, 'Language $i')],
      current: 0,
      onSelected: (_) {},
    );
    await tester.pumpAndSettle();

    expect(tester.getRect(find.text('Choose language')).top,
        greaterThanOrEqualTo(62));
    await tester.scrollUntilVisible(find.text('Language 14'), 100);
    expect(tester.getRect(find.text('Language 14')).bottom,
        lessThanOrEqualTo(874 - 10));
  });
}
