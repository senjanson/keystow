import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/router/main_shell.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/core/theme/key_controls.dart';
import 'package:password_vault/features/generator/presentation/generator_bottom_sheet.dart';
import 'package:password_vault/features/generator/presentation/generator_screen.dart';
import 'package:password_vault/features/generator/presentation/widgets/generator_card.dart';
import 'package:password_vault/features/generator/providers/generator_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../support/duo.dart';
import '../../support/shot.dart';

/// 生成器页和弹层在 iPhone Duo 各形态下的排法。

class _NoSession implements SessionManager {
  @override
  AppDatabase? get database => null;

  @override
  Uint8List? get fieldKey => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FixedHistory extends GeneratorHistoryNotifier {
  _FixedHistory() : super(_NoSession()) {
    state = const [
      'Vn8\$kTq2!wRz6-Hc3p',
      'harbor-velvet-crisp-lantern-moss-orbit',
      '482913',
    ];
  }
}

void main() {
  setUpAll(loadAppFonts);

  final loc = lookupAppLocalizations(const Locale('zh'));

  Future<void> pump(
    WidgetTester tester,
    DuoPose pose, {
    bool dark = false,
    bool sheet = false,
  }) async {
    await setDuoPose(tester, pose);
    final router = GoRouter(
      initialLocation: sheet ? '/edit' : '/generator',
      routes: [
        // 弹层是从壳外的编辑页打开的
        GoRoute(
          path: '/edit',
          builder: (_, __) => Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => GeneratorBottomSheet.show(context),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
        ShellRoute(
          builder: (_, __, child) => MainShell(child: child),
          routes: [
            GoRoute(
              path: '/generator',
              builder: (_, __) => const GeneratorScreen(),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          generatorHistoryProvider.overrideWith((_) => _FixedHistory()),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          debugShowCheckedModeBanner: false,
          theme: shotTheme(dark: dark),
          locale: const Locale('zh'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: shotLocalizations,
          builder: (context, child) => duoBuilder(
            context,
            Directionality(
              textDirection: shotDirection(TextDirection.ltr),
              child: child!,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    if (sheet) {
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
    }
    expect(tester.takeException(), isNull);
  }

  Future<void> choose(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  }

  String result(WidgetTester tester) => tester
      .widget<SelectableText>(find.byType(SelectableText))
      .textSpan!
      .toPlainText();

  Rect copyButton(WidgetTester tester) => tester.getRect(
        find.widgetWithText(KeyButton, loc.commonCopy),
      );

  for (final pose in DuoPose.values) {
    testDuo('页签：${pose.name}', (tester) async {
      await pump(tester, pose);
      final size = pose.size;
      // 首屏就看得到结果和按钮，不压折痕
      final password = tester.getRect(find.byType(SelectableText));
      final copy = copyButton(tester);
      expect(password.top, greaterThan(0));
      expect(password.bottom, lessThan(size.height));
      expect(copy.bottom, lessThan(size.height - pose.padding.bottom + .1));
      expect(find.text(loc.commonCopy).hitTestable(), findsOneWidget);
      if (pose.fold case final fold?) {
        expect(fold.overlaps(password), isFalse);
        expect(fold.overlaps(copy), isFalse);
      }
      await saveShot(tester, 'ge_gen_${pose.name}');

      // 最长的结果也放得下
      await choose(tester, loc.genModePassphrase);
      await tester.drag(find.byType(Slider), const Offset(600, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(loc.commonCopy).hitTestable(), findsOneWidget);
      await saveShot(tester, 'ge_words_${pose.name}');
      await choose(tester, loc.genModePin);
    });

    testDuo('弹层：${pose.name}', (tester) async {
      await pump(tester, pose, sheet: true);
      expect(find.text(loc.genUsePassword).hitTestable(), findsOneWidget);
      expect(find.text(loc.commonCancel).hitTestable(), findsOneWidget);
      expect(find.text(loc.commonCopy).hitTestable(), findsOneWidget);
      await saveShot(tester, 'ge_sheet_${pose.name}');
      // 最后一格滚得到
      await tester.dragUntilVisible(
        find.text(loc.genSymbols),
        find.byType(ListView),
        const Offset(0, -60),
      );
      await tester.pump();
      expect(find.text(loc.genSymbols).hitTestable(), findsOneWidget);
    });
  }

  for (final pose in [DuoPose.closed, DuoPose.open, DuoPose.laptop]) {
    testDuo('深色：${pose.name}', (tester) async {
      await pump(tester, pose, dark: true);
      await saveShot(tester, 'ge_gen_${pose.name}_dark');
    });

    testDuo('64 位和历史：${pose.name}', (tester) async {
      await pump(tester, pose);
      await tester.drag(find.byType(Slider), const Offset(800, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(result(tester).length, 64);
      await tester.tap(find.byIcon(Icons.history));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.text(loc.genHistoryTitle(3)).hitTestable(),
        findsOneWidget,
      );
      await saveShot(tester, 'ge_long_${pose.name}');
    });
  }

  testDuo('换遍形态：结果、选项和打开的历史不变，不重新生成', (tester) async {
    await pump(tester, DuoPose.closed);
    await choose(tester, loc.genModePassphrase);
    await tester.ensureVisible(find.text(loc.genSepDot));
    await choose(tester, loc.genSepDot);
    await tester.drag(find.byType(Slider), const Offset(60, 0));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.history));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final before = result(tester);
    final words =
        tester.widget<Slider>(find.byType(Slider, skipOffstage: false)).value;
    expect(before, contains('.'));

    for (final pose in [...DuoPose.values, ...DuoPose.values.reversed]) {
      await setDuoPose(tester, pose);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: pose.name);
      expect(result(tester), before, reason: pose.name);
      expect(
        tester.widget<Slider>(find.byType(Slider, skipOffstage: false)).value,
        words,
      );
      expect(
        find.text(loc.genHistoryTitle(3), skipOffstage: false),
        findsOneWidget,
        reason: pose.name,
      );
    }
  });

  testDuo('弹层换遍形态：结果和模式不变', (tester) async {
    await pump(tester, DuoPose.open, sheet: true);
    await choose(tester, loc.genModePin);
    final before = result(tester);
    for (final pose in DuoPose.values) {
      await setDuoPose(tester, pose);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: pose.name);
      expect(result(tester), before, reason: pose.name);
      expect(find.byType(GeneratorCard), findsOneWidget);
      expect(find.text(loc.genUsePassword).hitTestable(), findsOneWidget);
    }
  });
}
