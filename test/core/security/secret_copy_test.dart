import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/security/secret_copy.dart';

/// 密码类输入框里自己选中再复制、剪切：和“复制”按钮一样到时清除，粘贴不变。
void main() {
  late String? clipboard;
  late TextEditingController text;

  setUp(() {
    clipboard = null;
    text = TextEditingController(text: 'hunter2');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      switch (call.method) {
        case 'Clipboard.setData':
          clipboard = (call.arguments as Map)['text'] as String?;
        case 'Clipboard.getData':
          return clipboard == null ? null : {'text': clipboard};
        case 'Clipboard.hasStrings':
          return {'value': clipboard?.isNotEmpty ?? false};
      }
      return null;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      text.dispose();
    });
  });

  Future<void> pump(
    WidgetTester tester, {
    bool enabled = true,
    bool obscure = false,
    bool systemMenu = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(supportsShowingSystemContextMenu: systemMenu),
          child: child!,
        ),
        home: Scaffold(
          body: SecretCopy(
            enabled: enabled,
            child: TextField(
              controller: text,
              autofocus: true,
              obscureText: obscure,
              contextMenuBuilder: SecretCopy.menu,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    text.selection = const TextSelection(baseOffset: 0, extentOffset: 7);
    await tester.pump();
  }

  Future<void> ctrl(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(key);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
  }

  Future<void> expire(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 31));
    await tester.pump();
  }

  EditableTextState field(WidgetTester tester) =>
      tester.state<EditableTextState>(find.byType(EditableText));

  testWidgets('快捷键复制：到时清除，选中的不变', (tester) async {
    await pump(tester);
    await ctrl(tester, LogicalKeyboardKey.keyC);
    expect(clipboard, 'hunter2');
    expect(text.text, 'hunter2');
    expect(text.selection.isCollapsed, isFalse);
    await expire(tester);
    expect(clipboard, '');
  });

  testWidgets('快捷键剪切：文字拿走，到时清除', (tester) async {
    await pump(tester);
    await ctrl(tester, LogicalKeyboardKey.keyX);
    expect(clipboard, 'hunter2');
    expect(text.text, isEmpty);
    await expire(tester);
    expect(clipboard, '');
  });

  testWidgets('只复制选中的那一段', (tester) async {
    await pump(tester);
    text.selection = const TextSelection(baseOffset: 6, extentOffset: 2);
    await tester.pump();
    await ctrl(tester, LogicalKeyboardKey.keyC);
    expect(clipboard, 'nter');
    await expire(tester);
  });

  for (final (label, left) in [('Copy', 'hunter2'), ('Cut', '')]) {
    testWidgets('长按菜单的 $label：到时清除，菜单收起', (tester) async {
      await pump(tester);
      expect(field(tester).showToolbar(), isTrue);
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(clipboard, 'hunter2');
      expect(text.text, left);
      expect(find.text(label), findsNothing);
      await expire(tester);
      expect(clipboard, '');
    });
  }

  testWidgets('iOS 系统菜单：复制、剪切换成自己的，其他的不变', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await pump(tester, systemMenu: true);
      final context = tester.element(find.byType(TextField));
      final menu = SecretCopy.menu(context, field(tester)) as SystemContextMenu;
      expect(menu.items.whereType<IOSSystemContextMenuItemCopy>(), isEmpty);
      expect(menu.items.whereType<IOSSystemContextMenuItemCut>(), isEmpty);
      final own = menu.items.whereType<IOSSystemContextMenuItemCustom>();
      expect([for (final i in own) i.title], unorderedEquals(['Copy', 'Cut']));

      own.firstWhere((i) => i.title == 'Copy').onPressed();
      await tester.pump();
      expect(clipboard, 'hunter2');
      await expire(tester);
      expect(clipboard, '');
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('遮着时不能复制，菜单里也没有', (tester) async {
    await pump(tester, obscure: true);
    await ctrl(tester, LogicalKeyboardKey.keyC);
    await ctrl(tester, LogicalKeyboardKey.keyX);
    expect(clipboard, isNull);
    expect(text.text, 'hunter2');
    field(tester).showToolbar();
    await tester.pumpAndSettle();
    expect(find.text('Copy'), findsNothing);
    expect(find.text('Cut'), findsNothing);
  });

  testWidgets('粘贴照旧', (tester) async {
    clipboard = 'new';
    await pump(tester);
    await ctrl(tester, LogicalKeyboardKey.keyV);
    await tester.pump();
    expect(text.text, 'new');
    await expire(tester);
    expect(clipboard, 'new');
  });

  testWidgets('没启用时和普通输入框一样，不清', (tester) async {
    await pump(tester, enabled: false);
    await ctrl(tester, LogicalKeyboardKey.keyC);
    expect(clipboard, 'hunter2');
    await expire(tester);
    expect(clipboard, 'hunter2');
  });
}
