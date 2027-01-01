import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/theme/key_controls.dart';

import '../../support/desktop.dart';
import '../../support/shot.dart';

void main() {
  setUpAll(loadAppFonts);

  late List<int> picked;

  Future<void> pump(WidgetTester tester, {bool rtl = false}) async {
    picked = [];
    var value = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: shotTheme(dark: false),
        home: Directionality(
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                children: [
                  TextButton(
                    autofocus: true,
                    onPressed: () {},
                    child: const Text('前面'),
                  ),
                  StatefulBuilder(
                    builder: (context, setState) => KeySegmented<int>(
                      options: const [(0, '登录'), (1, '银行卡'), (2, '身份')],
                      value: value,
                      onChanged: (v) => setState(() {
                        value = v;
                        picked.add(v);
                      }),
                    ),
                  ),
                  TextButton(onPressed: () {}, child: const Text('后面')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump(const Duration(milliseconds: 300));
  }

  bool focused(WidgetTester tester, String text) => Focus.of(
        tester.element(find.text(text)),
      ).hasPrimaryFocus;

  testDesktop('电脑上 Tab 停一次，左右键换，到头不绕回去', (tester) async {
    await pump(tester);
    await press(tester, LogicalKeyboardKey.tab);
    await saveShot(tester, 'segmented_focused');
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(picked, isEmpty);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(picked, [1, 2]);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(picked, [1, 2, 1]);
    await press(tester, LogicalKeyboardKey.tab);
    expect(focused(tester, '后面'), isTrue);
  });

  testDesktop('从右往左的语言里，左键是下一个', (tester) async {
    await pump(tester, rtl: true);
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(picked, [1]);
  });

  testDesktop('上下键不换选项，照常移动焦点', (tester) async {
    await pump(tester);
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(picked, [1]);
    expect(focused(tester, '后面'), isTrue);
    await press(tester, LogicalKeyboardKey.arrowUp);
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(picked, [1]);
    expect(focused(tester, '前面'), isTrue);
  });

  testWidgets('手机上不占焦点：输入框的“下一项”不会停在这里', (tester) async {
    await pump(tester);
    await press(tester, LogicalKeyboardKey.tab);
    expect(focused(tester, '后面'), isTrue);
  });
}
