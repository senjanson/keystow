import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/theme/app_theme.dart';
import 'package:password_vault/core/theme/glass_dialog.dart';
import 'package:password_vault/core/theme/keywall_skin.dart';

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
    expect(
        tester.getRect(find.text('ok')).bottom, lessThanOrEqualTo(keyboardTop));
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

  Future<void> pumpActions(WidgetTester tester, List<String> labels) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MaterialApp(
        home: GlassDialog(
          headerIcon: const Icon(Icons.info_outline_rounded),
          headerIconBg: Colors.black12,
          title: 'title',
          actions: [
            for (final l in labels)
              GlassDialogAction(
                label: l,
                emphasized: l == labels.last,
                onPressed: () {},
              ),
          ],
        ),
      ),
    );
  }

  testWidgets('两个按钮的文字都短时并排', (tester) async {
    await pumpActions(tester, ['No', 'Yes']);
    final no = tester.getRect(find.byType(GlassDialogAction).first);
    final yes = tester.getRect(find.byType(GlassDialogAction).last);
    expect(no.top, yes.top);
    expect(no.right, lessThan(yes.left));
    expect(no.width, closeTo(yes.width, 0.01));
  });

  testWidgets('文字放不下时上下排，主操作在上，不截断', (tester) async {
    // 相当于德语的“移入废纸篓”，并排时放不下
    const label = 'In den Papierkorb verschieben';
    await pumpActions(tester, ['Abbrechen', label]);
    expect(tester.takeException(), isNull);
    final main = tester.getRect(
      find.ancestor(
        of: find.text(label),
        matching: find.byType(GlassDialogAction),
      ),
    );
    final cancel = tester.getRect(
      find.ancestor(
        of: find.text('Abbrechen'),
        matching: find.byType(GlassDialogAction),
      ),
    );
    expect(main.bottom, lessThan(cancel.top));
    expect(
      tester.renderObject<RenderParagraph>(find.text(label)).didExceedMaxLines,
      isFalse,
    );
  });

  for (final (name, skin) in [
    ('浅色', keywallLight),
    ('深色', keywallDark),
  ]) {
    testWidgets('$name：确认框的遮罩是当前皮肤的 scrim', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.fromSkin(skin),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showGlassConfirm(
                context: context,
                title: 'title',
                content: 'content',
                cancelLabel: 'cancel',
                confirmLabel: 'ok',
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final barriers = tester
          .widgetList<ModalBarrier>(find.byType(ModalBarrier))
          .map((b) => b.color)
          .whereType<Color>()
          .where((c) => c.a > 0);
      expect(barriers, [skin.scrim]);
      expect(tester.takeException(), isNull);
    });
  }
}
