import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/app.dart';
import 'package:password_vault/core/layout/duo_layout.dart';
import 'package:password_vault/core/router/main_shell.dart';
import 'package:password_vault/core/theme/glass_dialog.dart';
import 'package:password_vault/core/theme/key_controls.dart';
import 'package:password_vault/core/theme/screen_adapter.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../support/duo.dart';
import '../../support/shot.dart';

/// 有输入框的两页页面，用来看折叠时填的内容还在不在。
class _Page extends StatelessWidget {
  const _Page();

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFFBFAF8),
        body: DuoLayout.of(context).isBook
            ? BookPages(
                endColor: const Color(0xFFB8A2EC),
                start: _info('start', context),
                end: _info('end', context),
              )
            : _info('only', context),
      );

  Widget _info(String name, BuildContext context) => SafeArea(
        child: SizedBox.expand(
          key: ValueKey(name),
          child: Align(alignment: Alignment.topLeft, child: Text(name)),
        ),
      );
}

void main() {
  setUpAll(loadAppFonts);

  // 之前启动时整个 App 锁竖屏，Duo 展开横过来永远看不到左右两页
  testDuo('普通手机锁竖屏，Duo 不锁', (tester) async {
    final calls = <List<Object?>>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemChrome.setPreferredOrientations') {
        calls.add(call.arguments as List<Object?>);
      }
      return null;
    });
    addTearDown(() =>
        messenger.setMockMethodCallHandler(SystemChannels.platform, null));
    addTearDown(tester.view.reset);

    Future<void> pumpScope() => tester.pumpWidget(ProviderScope(
          key: UniqueKey(),
          child: const MaterialApp(builder: duoBuilder, home: SizedBox()),
        ));
    const portrait = ['DeviceOrientation.portraitUp'];

    tester.view
      ..devicePixelRatio = 3
      ..physicalSize = const Size(1206, 2622);
    await ScreenAdapter.lockOrientation();
    await pumpScope();
    expect(calls, [portrait]);

    // 启动时大小还没报上来：先锁，第一帧认出 Duo 后放开
    await tester.pumpWidget(const SizedBox());
    calls.clear();
    tester.view.physicalSize = Size.zero;
    await ScreenAdapter.lockOrientation();
    await setDuoPose(tester, DuoPose.closed);
    await pumpScope();
    expect(calls, [portrait, isEmpty]);

    calls.clear();
    await ScreenAdapter.lockOrientation();
    expect(calls, [isEmpty]);
  });

  // 模拟器上折叠时出现过：弹窗已经关了，键盘又自己弹回来，收不掉
  testDuo('没有输入框在编辑时，键盘自己冒出来会被收掉', (tester) async {
    await setDuoPose(tester, DuoPose.open);
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(
        builder: duoBuilder,
        home: Scaffold(body: TextField()),
      ),
    ));
    int hides() => tester.testTextInput.log
        .where((c) => c.method == 'TextInput.hide')
        .length;

    // 正在输入时换形态，不能收
    await tester.showKeyboard(find.byType(TextField));
    await setDuoPose(tester, DuoPose.closed, keyboard: 305);
    await tester.pump(const Duration(seconds: 1));
    expect(hides(), 0);

    FocusManager.instance.primaryFocus!.unfocus();
    await setDuoPose(tester, DuoPose.open);
    await tester.pump(const Duration(seconds: 1));
    final before = hides();
    await setDuoPose(tester, DuoPose.closed, keyboard: 305);
    expect(hides(), before);
    await tester.pump(const Duration(milliseconds: 500));
    expect(hides(), before + 1);
  });

  late BuildContext pageContext;
  Future<void> pump(WidgetTester tester, DuoPose pose,
      {bool dark = false,
      Locale locale = const Locale('zh'),
      TransitionBuilder builder = duoBuilder}) async {
    await setDuoPose(tester, pose);
    final router = GoRouter(
      initialLocation: '/vault',
      routes: [
        ShellRoute(
          builder: (_, __, child) => MainShell(child: child),
          routes: [
            GoRoute(
              path: '/vault',
              builder: (_, __) => Builder(builder: (c) {
                pageContext = c;
                return const _Page();
              }),
            ),
            GoRoute(path: '/generator', builder: (_, __) => const TextField()),
            GoRoute(path: '/settings', builder: (_, __) => const Text('set')),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
          debugShowCheckedModeBanner: false,
          theme: shotTheme(dark: dark),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: shotLocalizations,
          builder: builder,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  test('只有 iOS 上短边够宽、接近方形的窗口才算 Duo', () {
    expect(ScreenAdapter.isFoldable(const Size(466, 678)), isFalse);
  });

  testDuo('Duo 不放大界面，普通 iPhone 照旧按宽度缩放', (tester) async {
    for (final pose in DuoPose.values) {
      expect(ScreenAdapter.scaleForSize(pose.size), 1, reason: pose.name);
    }
    for (final (w, h) in [(375.0, 667.0), (402.0, 874.0), (440.0, 956.0)]) {
      expect(ScreenAdapter.isFoldable(Size(w, h)), isFalse);
      expect(ScreenAdapter.isFoldable(Size(h, w)), isFalse);
      expect(ScreenAdapter.scaleForSize(Size(w, h)), ScreenAdapter.scaleFor(w));
    }
  });

  testDuo('每种形态：导航完整露出，不碰状态栏、折痕和内容', (tester) async {
    for (final pose in DuoPose.values) {
      await pump(tester, pose);
      expect(tester.takeException(), isNull, reason: pose.name);
      final window = Offset.zero & pose.size;
      for (final label in ['密码库', '生成器', '设置', '新建条目']) {
        final rect = tester.getRect(find.bySemanticsLabel(label));
        expect(window.contains(rect.topLeft), isTrue, reason: '$pose $label');
        expect(
          rect.bottom,
          lessThanOrEqualTo(pose.size.height - 14),
          reason: '$pose $label',
        );
        expect(rect.shortestSide, greaterThanOrEqualTo(44), reason: '$pose');
        for (final r in [...pose.covered, if (pose.fold case final f?) f]) {
          expect(rect.overlaps(r), isFalse, reason: '$pose $label');
        }
      }
      await saveShot(tester, 'duo_shell_${pose.name}');
    }
  });

  testDuo('展开时左右两页以折痕为界，各自有自己的安全区', (tester) async {
    await pump(tester, DuoPose.open);
    expect(tester.getRect(find.byKey(const ValueKey('start'))).right, 475.5);
    final end = tester.getRect(find.byKey(const ValueKey('end')));
    expect(end.left, 475.5);
    expect(end.right, 951 - 84);

    await pump(tester, DuoPose.book);
    expect(tester.getRect(find.byKey(const ValueKey('start'))).right, 455.5);
    expect(tester.getRect(find.byKey(const ValueKey('end'))).left, 495.5);
  });

  testDuo('弹窗、弹层、提示不跨折痕，点另一页能关掉弹层', (tester) async {
    for (final pose in [DuoPose.open, DuoPose.book, DuoPose.laptop]) {
      await pump(tester, pose);
      final area = switch (pose) {
        DuoPose.open => const Rect.fromLTRB(475.5, 0, 867, 669),
        DuoPose.book => const Rect.fromLTRB(495.5, 0, 867, 669),
        _ => const Rect.fromLTRB(0, 495.5, 669, 951),
      };
      void inside(Finder f, String what) {
        final r = tester.getRect(f);
        expect(
          area.expandToInclude(r),
          area,
          reason: '${pose.name} $what $r',
        );
      }

      showGlassConfirm(
        context: pageContext,
        title: '删除',
        content: '内容',
        cancelLabel: '取消',
        confirmLabel: '好',
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      inside(
        find
            .descendant(
              of: find.byType(GlassDialog),
              matching: find.byWidgetPredicate(
                (w) => w is Material && w.type != MaterialType.transparency,
              ),
            )
            .first,
        '弹窗',
      );
      await tester.tap(find.text('取消'));
      await tester.pump(const Duration(seconds: 1));

      showModalBottomSheet<void>(
        context: pageContext,
        useRootNavigator: true,
        isScrollControlled: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        builder: (_) => const KeySheet(
          child: SizedBox(
            key: ValueKey('sheet'),
            height: 200,
            width: double.infinity,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      inside(find.byKey(const ValueKey('sheet')), '弹层');
      final sheet = tester.getRect(find.byKey(const ValueKey('sheet')));
      await tester.tapAt(Offset(12, sheet.center.dy));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const ValueKey('sheet')), findsNothing);
    }

    await pump(tester, DuoPose.open);
    ScaffoldMessenger.of(pageContext)
        .showSnackBar(const SnackBar(content: Text('已复制')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final bar = tester.getRect(
      find
          .ancestor(of: find.text('已复制'), matching: find.byType(Material))
          .first,
    );
    expect(bar.left, greaterThan(475.5));
    expect(bar.right, lessThanOrEqualTo(867));
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
  });

  // 俄语、越南语换字体时多包的一层主题曾盖掉 DuoScope 的弹层设置，
  // 弹层被限成 640 宽再按右页缩进，只剩一条竖线
  testDuo('换正文字体的语言，展开时弹层照样占满右页', (tester) async {
    for (final code in ['en', 'ru', 'vi']) {
      await pump(tester, DuoPose.open,
          locale: Locale(code), builder: appFrame);
      showModalBottomSheet<void>(
        context: pageContext,
        useRootNavigator: true,
        isScrollControlled: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        builder: (_) => const KeySheet(
          child: SizedBox(
            key: ValueKey('sheet'),
            height: 200,
            width: double.infinity,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final r = tester.getRect(find.byKey(const ValueKey('sheet')));
      expect(r.left, greaterThan(475.5), reason: code);
      expect(r.right, lessThanOrEqualTo(867), reason: code);
      expect(r.width, greaterThan(300), reason: '$code $r');
      Navigator.of(pageContext, rootNavigator: true).pop();
      await tester.pump(const Duration(seconds: 1));
    }
  });

  testDuo('半开立着弹出键盘时，弹窗和弹层挪到上半屏', (tester) async {
    await pump(tester, DuoPose.laptop);
    showModalBottomSheet<void>(
      context: pageContext,
      useRootNavigator: true,
      isScrollControlled: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      builder: (_) => const KeySheet(
        child: SizedBox(
          key: ValueKey('sheet'),
          height: 260,
          width: double.infinity,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    showGlassConfirm(
      context: pageContext,
      title: '标题',
      content: '内容',
      cancelLabel: '取消',
      confirmLabel: '好',
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await setDuoPose(tester, DuoPose.laptop, keyboard: 496);
    await tester.pump(const Duration(seconds: 1));
    for (final f in [find.byKey(const ValueKey('sheet')), find.text('好')]) {
      final r = tester.getRect(f);
      expect(r.top, greaterThanOrEqualTo(82), reason: '$f $r');
      expect(r.bottom, lessThanOrEqualTo(455.5), reason: '$f $r');
      if (f.evaluate().single.widget is SizedBox) expect(r.height, 260);
    }
  });

  testDuo('横放弹出键盘时，弹窗里的输入框、提示和按钮都露着，焦点不丢', (tester) async {
    await pump(tester, DuoPose.closedWide);
    final focus = FocusNode();
    addTearDown(focus.dispose);
    showDialog<void>(
      context: pageContext,
      builder: (_) => GlassDialog(
        headerIcon: const Icon(Icons.lock),
        headerIconBg: Colors.white,
        title: '修改主密码',
        body: TextField(focusNode: focus),
        footer: const Text('密码不对'),
        actions: [
          GlassDialogAction(label: '取消', onPressed: () {}),
          GlassDialogAction(label: '好', emphasized: true, onPressed: () {}),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.enterText(find.byType(TextField), 'abc');
    for (final pose in [
      DuoPose.closedWide,
      DuoPose.closedFlipped,
      DuoPose.closed,
      DuoPose.open,
      DuoPose.laptop,
    ]) {
      await setDuoPose(tester, pose, keyboard: 230);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull, reason: pose.name);
      expect(focus.hasFocus, isTrue, reason: pose.name);
      expect(find.text('abc'), findsOneWidget);
      for (final f in [
        find.byType(TextField),
        find.text('密码不对'),
        find.text('取消'),
        find.text('好'),
      ]) {
        expect(f.hitTestable(), findsOneWidget, reason: '${pose.name} $f');
      }
    }
  });

  testDuo('折叠、展开时页面状态不丢', (tester) async {
    await pump(tester, DuoPose.closed);
    await tester.tap(find.bySemanticsLabel('生成器'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.enterText(find.byType(TextField), 'abc');
    for (final pose in DuoPose.values) {
      await setDuoPose(tester, pose);
      expect(find.text('abc'), findsOneWidget, reason: pose.name);
    }
  });
}
