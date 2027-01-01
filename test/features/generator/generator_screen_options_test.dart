import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/core/theme/glass.dart';
import 'package:password_vault/core/theme/keys/key_art.dart';
import 'package:password_vault/features/generator/presentation/generator_screen.dart';
import 'package:password_vault/features/generator/presentation/widgets/generator_card.dart';
import 'package:password_vault/features/generator/providers/generator_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../support/shot.dart';

void main() {
  /// 页签上显示的密码（按字符上色，拼回整串）
  String shownPassword(WidgetTester tester) {
    final text = tester.widget<SelectableText>(find.byType(SelectableText));
    return text.textSpan!.toPlainText();
  }

  testWidgets('别处改了共用的生成选项，页签上的密码跟着重新生成', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const GeneratorScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(shownPassword(tester), hasLength(16));

    // 编辑页的生成器弹窗改的就是这份共用选项
    final opts = container.read(generatorOptionsProvider);
    container.read(generatorOptionsProvider.notifier).state =
        opts.copyWith(length: 32);
    await tester.pump();
    await tester.pump();

    expect(shownPassword(tester), hasLength(32));
  });

  Future<void> pumpScreen(WidgetTester tester,
      {List<Override> overrides = const []}) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const GeneratorScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('页头没有刷新按钮；卡片里复制是整宽主按钮，刷新是右侧方形按钮', (tester) async {
    await pumpScreen(tester);

    // 刷新只剩卡片里那一个，页头里没有
    expect(find.byIcon(Icons.refresh_rounded), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(GlassSliverLargeTitle),
        matching: find.byIcon(Icons.refresh_rounded),
      ),
      findsNothing,
    );
    expect(find.bySemanticsLabel('刷新'), findsOneWidget);

    final card = tester.getRect(find.ancestor(
      of: find.byType(SelectableText),
      matching: find.byType(GeneratorCard),
    ));
    final copy = tester.getRect(find.ancestor(
      of: find.text('复制'),
      matching: find.byType(InkWell),
    ));
    final refresh = tester.getRect(find.ancestor(
      of: find.byIcon(Icons.refresh_rounded),
      matching: find.byType(InkWell),
    ));

    // 卡片内左右留白 14；复制占满刷新左边的整行
    final innerLeft = card.left + 14;
    final innerRight = card.right - 14;
    expect(copy.left, closeTo(innerLeft, 0.5));
    expect(copy.width, closeTo(innerRight - innerLeft - 54 - 8, 0.5));
    expect(copy.height, 54);
    expect(refresh.size, const Size(54, 54));
    expect(refresh.right, closeTo(innerRight, 0.5));
    expect(refresh.left, greaterThan(copy.right));
  });

  testWidgets('窄屏 + 大字号不溢出', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpScreen(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('复制'), findsOneWidget);
  });

  testWidgets('字符类点一下关掉，最后一类关不掉', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpScreen(tester);

    for (final label in ['大写字母', '小写字母', '符号', '数字']) {
      await tester.tap(find.text(label));
      await tester.pump();
      await tester.pump();
    }
    expect(shownPassword(tester), matches(RegExp(r'^[0-9]{16}$')));
  });

  testWidgets('拖长度滑块时卡片不变高，滑块留在手指下面', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpScreen(tester);
    final slider = find.byType(Slider);
    final before = tester.getTopLeft(slider);
    final height = tester.getSize(find.byType(GeneratorCard)).height;

    await tester.drag(slider, const Offset(400, 0));
    await tester.pump();
    await tester.pump();

    expect(shownPassword(tester), hasLength(64));
    expect(tester.getSize(find.byType(GeneratorCard)).height, height);
    expect(tester.getTopLeft(slider), before);
  });

  testWidgets('符号多的长密码会在标点后多折几行，卡片也不变高', (tester) async {
    await tester.runAsync(loadAppFonts);
    tester.view.physicalSize = const Size(320, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final heights = <double>{};
    for (final password in [
      'abcdefgh12345678',
      r'0)[EceRI:;D]]pi(6+dj,_}D,WS$RHSLkN<@F)k]xL14J_@|fGy{o(r5p^*fL6D4',
      'ITSL-z|wdZ*Ie8G;wV+s.Ac[fa}s.LCL=7-Y1PW8qMVKkooIsA8eDFXs?C90WAW4',
    ]) {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: GeneratorCard(
                  password: password,
                  look: GeneratorCardLook.random(64),
                  onCopy: () {},
                  onRefresh: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      heights.add(tester.getSize(find.byType(GeneratorCard)).height);
    }
    expect(heights, hasLength(1));
  });

  testWidgets('卡片上的钥匙只跟模式和长度有关，换密码不变', (tester) async {
    await pumpScreen(tester);
    KeyShape shape() => tester
        .widget<KeyArt>(
          find.descendant(
            of: find.byType(GeneratorCard),
            matching: find.byType(KeyArt),
          ),
        )
        .shape;
    final before = shape();
    final password = shownPassword(tester);

    await tester.tap(find.byIcon(Icons.refresh_rounded));
    await tester.pump();

    expect(shownPassword(tester), isNot(password));
    expect(shape(), same(before));
  });

  testWidgets('点卡片里的刷新换一个新密码', (tester) async {
    await pumpScreen(tester);
    final before = shownPassword(tester);

    await tester.tap(find.byIcon(Icons.refresh_rounded));
    await tester.pump();

    expect(shownPassword(tester), hasLength(16));
    expect(shownPassword(tester), isNot(before));
  });

  testWidgets('复制写进生成历史，页头出现历史按钮，点开能看到历史', (tester) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          final text = (call.arguments as Map)['text'] as String?;
          if (text != null && text.isNotEmpty) copied.add(text);
        }
        return null;
      },
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));

    final history = _RecordingHistory();
    await pumpScreen(
      tester,
      overrides: [generatorHistoryProvider.overrideWith((_) => history)],
    );
    // 没有历史时页头不放历史按钮
    expect(find.byIcon(Icons.history), findsNothing);

    final password = shownPassword(tester);
    await tester.tap(find.text('复制'));
    await tester.pump();
    await tester.pump();

    expect(copied, [password]);
    expect(history.state, [password]);

    final historyButton = find.bySemanticsLabel('生成历史');
    expect(historyButton, findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(GlassSliverLargeTitle),
        matching: find.byIcon(Icons.history),
      ),
      findsOneWidget,
    );

    // 先换一个新密码，再从历史里「使用」刚才那个
    await tester.tap(find.byIcon(Icons.refresh_rounded));
    await tester.pump();
    expect(shownPassword(tester), isNot(password));

    await tester.tap(find.byIcon(Icons.history));
    await tester.pump();
    // 历史卡在选项卡下面，先滚过去
    await tester.scrollUntilVisible(
      find.byIcon(Icons.arrow_upward_rounded),
      200,
      scrollable: find
          .ancestor(
            of: find.byType(GlassSliverLargeTitle),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('最近生成 · 1'), findsOneWidget);

    // 「使用」把历史里的密码放回卡片，历史收起
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pump();
    expect(shownPassword(tester), password);
    expect(find.byIcon(Icons.arrow_upward_rounded), findsNothing);

    // 等自动清空剪贴板的计时器走完
    await tester.pump(const Duration(seconds: 31));
  });
}

class _NoSession implements SessionManager {
  @override
  AppDatabase? get database => null;

  @override
  Uint8List? get fieldKey => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _RecordingHistory extends GeneratorHistoryNotifier {
  _RecordingHistory() : super(_NoSession());

  @override
  Future<void> add(String password) async => state = [password, ...state];
}
