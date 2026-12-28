import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/theme/screen_adapter.dart';

/// 电脑窗口常用的两种大小（系统点数，和界面稿一样）
const kDesktopWindow = Size(1024, 720);
const kDesktopMinWindow = Size(800, 600);

/// 当 macOS（或 [platform]）跑一条测试，平台覆盖在测试体结束前还原（框架会检查）。
void testDesktop(
  String name,
  Future<void> Function(WidgetTester tester) body, {
  TargetPlatform platform = TargetPlatform.macOS,
}) {
  testWidgets(name, (tester) async {
    debugDefaultTargetPlatformOverride = platform;
    try {
      await body(tester);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}

/// 把窗口设成 [size]（系统点数）。缩放和真机一样，出图的比例能直接对照界面稿。
/// 页面外面要包一层 `DuoScope`，写法见 `duoBuilder`。
Future<void> setDesktopWindow(WidgetTester tester, Size size) async {
  tester.view
    ..devicePixelRatio = 2 * ScreenAdapter.desktopScale
    ..physicalSize = size * 2
    ..padding = FakeViewPadding.zero
    ..viewPadding = FakeViewPadding.zero;
  addTearDown(tester.view.reset);
  await tester.pump();
}
