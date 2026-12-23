import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/generator/presentation/generator_bottom_sheet.dart';
import 'package:password_vault/features/generator/presentation/generator_screen.dart';
import 'package:password_vault/features/generator/presentation/widgets/generator_card.dart';
import 'package:password_vault/features/generator/providers/generator_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../support/shot.dart';

/// 生成器页签和弹窗在深浅色、语言、字号和方向下都能画出来、不溢出。
/// 设了 `SHOT_DIR` 时顺便存图，见 `test/support/shot.dart`。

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

  Future<AppLocalizations> pump(
    WidgetTester tester, {
    bool dark = false,
    Locale locale = const Locale('zh'),
    double scale = 1,
    Size size = kDesignSize,
    bool rtl = false,
    bool sheet = false,
  }) async {
    useDesignScreen(tester, size: size);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          generatorHistoryProvider.overrideWith((_) => _FixedHistory()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: shotTheme(dark: dark),
          locale: locale,
          localizationsDelegates: shotLocalizations,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
            ),
            child: Directionality(
              textDirection:
                  shotDirection(rtl ? TextDirection.rtl : TextDirection.ltr),
              child: child!,
            ),
          ),
          home: sheet
              ? Builder(
                  builder: (context) => Scaffold(
                    body: Center(
                      child: TextButton(
                        onPressed: () => GeneratorBottomSheet.show(context),
                        child: const Text('open'),
                      ),
                    ),
                  ),
                )
              : const GeneratorScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    if (sheet) {
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
    }
    expect(tester.takeException(), isNull);
    return lookupAppLocalizations(locale);
  }

  Future<void> choose(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  }

  for (final dark in [false, true]) {
    final tag = dark ? 'dark' : 'light';
    testWidgets('页签三种模式：$tag', (tester) async {
      final loc = await pump(tester, dark: dark);
      await saveShot(tester, 'gen_random_$tag');
      await choose(tester, loc.genModePassphrase);
      await saveShot(tester, 'gen_words_$tag');
      await choose(tester, loc.genModePin);
      await saveShot(tester, 'gen_pin_$tag');
    });

    testWidgets('弹窗三种模式：$tag', (tester) async {
      final loc = await pump(tester, dark: dark, sheet: true);
      await saveShot(tester, 'gensheet_random_$tag');
      await choose(tester, loc.genModePassphrase);
      await saveShot(tester, 'gensheet_words_$tag');
      await choose(tester, loc.genModePin);
      await saveShot(tester, 'gensheet_pin_$tag');
    });
  }

  testWidgets('最长的随机密码和历史', (tester) async {
    await pump(tester);
    await tester.drag(find.byType(Slider), const Offset(400, 0));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    await saveShot(tester, 'gen_long');

    await tester.tap(find.byIcon(Icons.history));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    // 打开历史会滚过去，标题在屏幕里
    expect(find.text('最近生成 · 3').hitTestable(), findsOneWidget);
    await saveShot(tester, 'gen_history');
  });

  testWidgets('弹窗里复制后写着“已复制”，卡片不变高', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (_) async => null,
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));
    final loc = await pump(tester, sheet: true);
    final before = tester.getRect(find.byType(GeneratorCard));

    await tester.tap(find.text(loc.commonCopy));
    await tester.pump();
    await tester.pump();

    expect(find.text(loc.genCopiedSnack), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(tester.getRect(find.byType(GeneratorCard)), before);
    await saveShot(tester, 'gensheet_copied');
    // 等自动清空剪贴板的计时器走完
    await tester.pump(const Duration(seconds: 31));
  });

  for (final sheet in [false, true]) {
    final name = sheet ? 'gensheet' : 'gen';
    testWidgets('$name：英文 1.3 倍字号、375 宽', (tester) async {
      final loc = await pump(
        tester,
        locale: const Locale('en'),
        scale: 1.3,
        size: const Size(375, 812),
        sheet: sheet,
      );
      await saveShot(tester, '${name}_en_large');
      await choose(tester, loc.genModePassphrase);
      await saveShot(tester, '${name}_en_large_words');
      await choose(tester, loc.genModePin);
    });

    testWidgets('$name：从右往左', (tester) async {
      await pump(tester, rtl: true, sheet: sheet);
      await saveShot(tester, '${name}_rtl');
    });

    testWidgets('$name：横屏', (tester) async {
      await pump(tester, size: const Size(874, 402), sheet: sheet);
    });
  }
}
