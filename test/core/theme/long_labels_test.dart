import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/core/crypto/password_generator.dart';
import 'package:password_vault/core/router/main_shell.dart';
import 'package:password_vault/core/theme/glass_dialog.dart';
import 'package:password_vault/core/theme/key_controls.dart';
import 'package:password_vault/core/theme/keywall_skin.dart';
import 'package:password_vault/features/generator/presentation/widgets/generator_options.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../support/duo.dart';
import '../../support/label_fit.dart';
import '../../support/shot.dart';

/// 长译文（西、俄、德、意、越……）在分段按钮、导航页签里不能被缩到看不清，也不能截断；
/// 说明很长的弹窗要看得出还能往下滚。用真实字体和 14 种语言的真实译文量。

/// 分段按钮的字号是 15，最多缩到 85%
const _segmentFloor = .85;

/// 导航页签的字号是 12（展开竖放时 14），最多缩到 10 号字
const _navFloor = 10 / 12;

void main() {
  setUpAll(loadAppFonts);

  final locales = AppLocalizations.supportedLocales;

  Widget app(Locale locale, Widget home) => MaterialApp(
        theme: labelTheme(locale),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: home,
      );

  group('分段按钮', () {
    // iPhone 页面里 402-20×2；Duo 合上时生成器弹层里最窄，382-10×2-16×2
    for (final width in [362.0, 330.0]) {
      testWidgets('宽 $width：条目类型、生成器模式在 14 种语言下都不缩太小、不截断', (tester) async {
        useDesignScreen(tester);
        final problems = <String>[];
        for (final locale in locales) {
          final loc = lookupAppLocalizations(locale);
          for (final options in [
            [
              loc.vaultEditTypeLogin,
              loc.vaultEditTypeCard,
              loc.vaultEditTypeIdentity,
              loc.vaultEditTypeNote,
            ],
            [loc.genModeRandom, loc.genModePassphrase, loc.genModePin],
            [loc.genModePassword, loc.genModePassphrase, loc.genModePin],
            [loc.vaultIconTabBrands, loc.vaultIconTabUpload],
          ]) {
            await tester.pumpWidget(app(
              locale,
              Scaffold(
                body: Center(
                  child: SizedBox(
                    width: width,
                    child: KeySegmented<int>(
                      options: [for (final (i, o) in options.indexed) (i, o)],
                      value: 0,
                      onChanged: (_) {},
                    ),
                  ),
                ),
              ),
            ));
            final heights = <double>{};
            for (final o in options) {
              final f = find.descendant(
                of: find.byType(KeySegmented<int>),
                matching: find.text(o),
              );
              final shown = shownLabel(tester, f, 15);
              if (shown.scale < _segmentFloor - 1e-6 || shown.clipped) {
                problems.add('${locale.toLanguageTag()} “$o” '
                    '缩到 ${shown.scale.toStringAsFixed(2)}'
                    '${shown.clipped ? '，被截断' : ''}');
              }
              heights.add(tester
                  .getSize(find.ancestor(
                    of: f,
                    matching: find.byType(AnimatedContainer),
                  ))
                  .height);
            }
            // 有一项折成两行时，同排各项还是一样高
            if (heights.length != 1) {
              problems.add('${locale.toLanguageTag()} $options 各项不一样高');
            }
          }
        }
        expect(problems, isEmpty);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('导航页签', () {
    Future<void> pumpShell(WidgetTester tester, Locale locale) async {
      final router = GoRouter(
        initialLocation: '/settings',
        routes: [
          ShellRoute(
            builder: (_, __, child) => MainShell(child: child),
            routes: [
              for (final path in ['/vault', '/generator', '/settings'])
                GoRoute(path: path, builder: (_, __) => const SizedBox()),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
          theme: labelTheme(locale),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: duoBuilder,
        ),
      ));
      await tester.pump(const Duration(seconds: 1));
    }

    Future<void> check(
      WidgetTester tester,
      String form, {
      double base = 12,
    }) async {
      final problems = <String>[];
      for (final locale in locales) {
        await pumpShell(tester, locale);
        final loc = lookupAppLocalizations(locale);
        for (final label in [loc.navVault, loc.navGenerator, loc.navSettings]) {
          final shown = shownLabel(tester, find.text(label), base);
          if (shown.scale < _navFloor - 1e-6 || shown.clipped) {
            problems.add('$form ${locale.toLanguageTag()} “$label” '
                '缩到 ${shown.scale.toStringAsFixed(2)}'
                '${shown.clipped ? '，被截断' : ''}');
          }
        }
        // 图标不跟着文字一起缩
        for (final icon in [Icons.key_rounded, Icons.tune_rounded]) {
          final size = tester.getRect(find.byIcon(icon));
          if (size.width < 21 - .01) {
            problems.add('$form ${locale.toLanguageTag()} 图标缩成 ${size.width}');
          }
        }
      }
      expect(problems, isEmpty);
      expect(tester.takeException(), isNull);
    }

    testWidgets('iPhone 底部导航', (tester) async {
      useDesignScreen(tester);
      await check(tester, 'iPhone');
    });

    for (final pose in [DuoPose.closed, DuoPose.open, DuoPose.closedWide]) {
      testDuo('Duo ${pose.name}：状态条里的竖排导航', (tester) async {
        await setDuoPose(tester, pose);
        await check(tester, pose.name);
      });
    }

    testDuo('Duo 展开竖放：图标和文字并排的底部导航', (tester) async {
      await setDuoPose(tester, DuoPose.tall);
      await check(tester, 'tall', base: 14);
    });
  });

  group('系统字号 1.3 倍', () {
    Widget scaled(Locale locale, double width, Widget child) => app(
          locale,
          MediaQuery.withClampedTextScaling(
            minScaleFactor: 1.3,
            maxScaleFactor: 1.3,
            child: Scaffold(
              body: Center(child: SizedBox(width: width, child: child)),
            ),
          ),
        );

    /// 实际字号不小于 [minPx]，没有被截断、单词没有被拆开
    void expectLegible(
      WidgetTester tester,
      List<String> problems,
      String tag,
      String text,
      double base,
      double minPx,
    ) {
      final shown = shownLabel(tester, find.text(text), base);
      if (shown.scale * base < minPx - 1e-6 || shown.clipped) {
        problems.add('$tag “$text” ${(shown.scale * base).toStringAsFixed(1)} 号'
            '${shown.clipped ? '，被截断或拆开' : ''}');
      }
    }

    testWidgets('弹层底部并排的“取消”按钮（“Abbrechen”“Отменить”）', (tester) async {
      useDesignScreen(tester, size: const Size(375, 812));
      final problems = <String>[];
      for (final locale in locales) {
        final loc = lookupAppLocalizations(locale);
        // 375 宽的弹层里，“取消”和“保存”按 100:135 分，取消约 102 宽
        await tester.pumpWidget(scaled(
          locale,
          101.8,
          KeyButton(
            label: loc.commonCancel,
            style: KeyButtonStyle.quiet,
            onPressed: () {},
          ),
        ));
        expectLegible(
            tester, problems, locale.toLanguageTag(), loc.commonCancel, 17, 13);
      }
      expect(problems, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('生成器的字符类型、分隔符选项', (tester) async {
      useDesignScreen(tester, size: const Size(375, 812));
      final problems = <String>[];
      for (final locale in locales) {
        final loc = lookupAppLocalizations(locale);
        // 375 宽的弹层：两边各 10 + 16，两格中间 8
        await tester.pumpWidget(scaled(
          locale,
          375 - 52,
          Column(
            children: [
              GeneratorCharsetGrid(
                opts: const PasswordOptions(),
                onChanged: (_) {},
              ),
              GeneratorSeparatorGrid(value: '-', onChanged: (_) {}),
            ],
          ),
        ));
        for (final label in [
          loc.genUppercase,
          loc.genLowercase,
          loc.genDigits,
          loc.genSymbols,
          loc.genSepHyphen,
          loc.genSepUnderscore,
          loc.genSepDot,
          loc.genSepSpace,
        ]) {
          expectLegible(
              tester, problems, locale.toLanguageTag(), label, 13, 11);
        }
      }
      expect(problems, isEmpty);
      expect(tester.takeException(), isNull);
    });
  });

  group('说明很长的弹窗', () {
    testWidgets('俄语“完成 iOS 设置”：说明能滚到底，没滚到底时下沿淡出、有滚动条', (tester) async {
      useDesignScreen(tester);
      const ru = Locale('ru');
      final loc = lookupAppLocalizations(ru);
      final content = '${loc.settingsIosAutoBackupSetupContent}\n\n'
          '${loc.iosBackupWirelessDataNote}';
      // 和设置页一样用 showDialog 打开（会让开安全区）
      await tester.pumpWidget(app(
        ru,
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (ctx) => GlassDialog(
                    headerIconBg: GlassDialogIcon.cloud.bgOf(keywallLight),
                    headerIconRadius: GlassDialogIcon.cloud.radius,
                    headerIcon: GlassDialogIcon.cloud.iconOf(keywallLight),
                    title: loc.settingsIosAutoBackupSetupTitle,
                    body: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        content,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    actions: [
                      GlassDialogAction(
                        label: loc.settingsIosAutoBackupSetupEnableIcloud,
                        emphasized: true,
                        onPressed: () {},
                      ),
                      GlassDialogAction(
                        label: loc.settingsIosAutoBackupSetupChooseFolder,
                        onPressed: () {},
                      ),
                      GlassDialogAction(
                        label: loc.commonNotNow,
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final scrollable = tester.state<ScrollableState>(find.descendant(
        of: find.byType(GlassDialog),
        matching: find.byType(Scrollable),
      ));
      final position = scrollable.position;
      // 屏幕放不下整段说明，要能滚
      expect(position.maxScrollExtent, greaterThan(0));

      // 没滚到底时：看得出下面还有内容
      expect(find.byKey(GlassDialog.moreBelowKey), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(GlassDialog),
          matching: find.byType(Scrollbar),
        ),
        findsOneWidget,
      );

      // 滚到底：最后一行在按钮上面，淡出去掉
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      final text = tester.getRect(find.text(content));
      final firstButton =
          tester.getRect(find.text(loc.settingsIosAutoBackupSetupEnableIcloud));
      expect(text.bottom, lessThanOrEqualTo(firstButton.top));
      expect(find.byKey(GlassDialog.moreBelowKey), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
