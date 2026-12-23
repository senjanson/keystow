import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/layout/duo_layout.dart';

/// iPhone Duo 的几种形态，数字是在模拟器上量的（iOS 27.2）。
enum DuoPose {
  closed(
    Size(466, 678),
    EdgeInsets.only(right: 84, bottom: 34),
    covered: [Rect.fromLTWH(382, 0, 84, 174)],
  ),
  closedWide(
    Size(678, 466),
    EdgeInsets.only(left: 84, bottom: 34),
    covered: [Rect.fromLTWH(0, 0, 84, 82)],
  ),

  /// 往另一边横放：摄像头和状态栏到了右下角
  closedFlipped(
    Size(678, 466),
    EdgeInsets.only(right: 84, bottom: 34),
    covered: [Rect.fromLTWH(594, 384, 84, 82)],
  ),
  open(
    Size(951, 669),
    EdgeInsets.only(right: 84, bottom: 34),
    covered: [Rect.fromLTWH(867, 0, 84, 124)],
  ),

  /// 半开，折痕是竖的，像书
  book(
    Size(951, 669),
    EdgeInsets.only(right: 84, bottom: 34),
    fold: Rect.fromLTWH(455.5, 0, 40, 669),
    covered: [Rect.fromLTWH(867, 0, 84, 124)],
  ),
  tall(
    Size(669, 951),
    EdgeInsets.only(top: 82, bottom: 34),
    covered: [Rect.fromLTWH(525, 0, 144, 82)],
  ),

  /// 半开，折痕是横的，像笔记本电脑
  laptop(
    Size(669, 951),
    EdgeInsets.only(top: 82, bottom: 34),
    fold: Rect.fromLTWH(0, 455.5, 669, 40),
    covered: [Rect.fromLTWH(525, 0, 144, 82)],
  );

  const DuoPose(this.size, this.padding, {this.fold, this.covered = const []});

  final Size size;
  final EdgeInsets padding;
  final Rect? fold;
  final List<Rect> covered;
}

/// 当 iOS 跑一条测试，平台覆盖在测试体结束前还原（框架会检查）。
/// Duo 的形态只在 iOS 上认，所以 Duo 的测试都用它代替 `testWidgets`。
void testDuo(String name, Future<void> Function(WidgetTester tester) body) {
  testWidgets(name, (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await body(tester);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}

/// 把窗口换成 [pose]。页面外面要包一层 `DuoScope`（放在 `MaterialApp.builder` 里）。
///
/// 中途再调一次就是折叠、展开或转屏；[keyboard] 是键盘高度。
Future<void> setDuoPose(
  WidgetTester tester,
  DuoPose pose, {
  double keyboard = 0,
}) async {
  const ratio = 2.0;
  FakeViewPadding pad(EdgeInsets e) => FakeViewPadding(
        left: e.left * ratio,
        top: e.top * ratio,
        right: e.right * ratio,
        bottom: e.bottom * ratio,
      );
  List<double> box(Rect r) => [r.left, r.top, r.width, r.height];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    DuoPostureNotifier.channel,
    (call) async => {
      'covered': [for (final r in pose.covered) box(r)],
      if (pose.fold case final f?) 'fold': box(f),
    },
  );
  addTearDown(
    () => messenger.setMockMethodCallHandler(DuoPostureNotifier.channel, null),
  );
  tester.view
    ..devicePixelRatio = ratio
    ..physicalSize = pose.size * ratio
    ..viewPadding = pad(pose.padding)
    ..padding =
        pad(keyboard > 0 ? pose.padding.copyWith(bottom: 0) : pose.padding)
    ..viewInsets = FakeViewPadding(bottom: keyboard * ratio);
  addTearDown(tester.view.reset);
  await tester.pump();
  await tester.pump();
}

/// `MaterialApp(builder: duoBuilder)`，外面要有 `ProviderScope`。
Widget duoBuilder(BuildContext context, Widget? child) =>
    DuoScope(child: child ?? const SizedBox.shrink());
