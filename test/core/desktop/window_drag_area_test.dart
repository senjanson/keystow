import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/desktop/mac_desktop_shell.dart';
import 'package:password_vault/core/desktop/window_drag_area.dart';

import '../../support/desktop.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String> calls;
  late int pressed;

  Future<void> pump(WidgetTester tester) async {
    calls = [];
    pressed = 0;
    messenger.setMockMethodCallHandler(MacDesktopShell.channel, (call) async {
      calls.add(call.method);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(MacDesktopShell.channel, null),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: WindowDragArea(
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 100,
              height: 40,
              child: GestureDetector(
                onTap: () => pressed++,
                child: const ColoredBox(color: Colors.red),
              ),
            ),
          ),
        ),
      ),
    );
  }

  const blank = Offset(400, 20);
  const mouse = PointerDeviceKind.mouse;

  testDesktop('拖顶部空白处移动窗口，下面的不管', (tester) async {
    await pump(tester);
    await tester.dragFrom(blank, const Offset(60, 0), kind: mouse);
    expect(calls, ['dragWindow']);

    calls.clear();
    await tester.dragFrom(const Offset(400, 300), const Offset(60, 0),
        kind: mouse);
    expect(calls, isEmpty);
  });

  // 用系统的标题栏，原生端也没有这个通道
  for (final platform in [TargetPlatform.windows, TargetPlatform.linux]) {
    testDesktop('${platform.name} 上不管', platform: platform, (tester) async {
      await pump(tester);
      await tester.dragFrom(blank, const Offset(60, 0), kind: mouse);
      expect(calls, isEmpty);
    });
  }

  testDesktop('双击空白处缩放，隔久了不算', (tester) async {
    await pump(tester);
    final gesture = await tester.createGesture(kind: mouse);
    Future<void> tapAt(int ms) async {
      await gesture.down(blank, timeStamp: Duration(milliseconds: ms));
      await gesture.up(timeStamp: Duration(milliseconds: ms + 50));
    }

    await tapAt(1000);
    await tapAt(1150);
    expect(calls, ['zoomWindow']);

    calls.clear();
    await tapAt(3000);
    await tapAt(4000);
    expect(calls, isEmpty);
  });

  testDesktop('顶部的按钮照常点，不用等双击，也不会缩放窗口', (tester) async {
    await pump(tester);
    await tester.tapAt(const Offset(20, 20), kind: mouse);
    expect(pressed, 1);
    await tester.tapAt(const Offset(20, 20), kind: mouse);
    expect(pressed, 2);
    expect(calls, isEmpty);
  });
}
