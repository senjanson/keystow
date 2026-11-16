import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/theme/glass_dialog.dart';

void main() {
  Future<void> pumpDialog(WidgetTester tester, {required double keyboard}) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(390, 844),
            viewInsets: EdgeInsets.only(bottom: keyboard),
          ),
          child: GlassDialog(
            headerIcon: const Icon(Icons.lock_outline_rounded),
            headerIconBg: Colors.black12,
            title: 'title',
            body: Column(
              children: [
                for (var i = 0; i < 12; i++)
                  SizedBox(height: 48, child: Text('row $i')),
              ],
            ),
            footer: const Text('wrong password'),
            actions: [
              GlassDialogAction(label: 'cancel', onPressed: () {}),
              GlassDialogAction(label: 'ok', onPressed: () {}),
            ],
          ),
        ),
      ),
    );
  }

  testWidgets('键盘弹起、内容放不下时，footer 里的错误提示仍然看得见', (tester) async {
    await pumpDialog(tester, keyboard: 336);

    // body 被压成可滚动区域，按钮和 footer 都要留在键盘上方
    const keyboardTop = 844 - 336;
    expect(tester.getRect(find.text('ok')).bottom, lessThanOrEqualTo(keyboardTop));
    expect(find.byType(SingleChildScrollView), findsOneWidget);

    final footerRect = tester.getRect(find.text('wrong password'));
    expect(footerRect.bottom, lessThanOrEqualTo(keyboardTop));
    expect(footerRect.top, greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('键盘弹起时收起头部图标，收起后恢复', (tester) async {
    await pumpDialog(tester, keyboard: 336);
    expect(find.byIcon(Icons.lock_outline_rounded), findsNothing);

    await pumpDialog(tester, keyboard: 0);
    expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
  });
}
