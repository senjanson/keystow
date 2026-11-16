import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/features/generator/presentation/generator_bottom_sheet.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('复制还没完成就刷新，新密码不显示“已复制”', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final loc = lookupAppLocalizations(const Locale('zh'));

    // 让写剪贴板卡住，直到测试放行
    final pending = <Completer<void>>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          final c = Completer<void>();
          pending.add(c);
          await c.future;
        }
        return null;
      },
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: GeneratorBottomSheet()),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byIcon(Icons.content_copy_rounded));
    await tester.pump();
    expect(pending, hasLength(1));

    await tester.tap(find.byIcon(Icons.refresh_rounded));
    await tester.pump();

    pending.single.complete();
    await tester.pump();
    await tester.pump();

    expect(find.text(loc.genCopiedSnack), findsNothing);
    expect(find.byIcon(Icons.check_rounded), findsNothing);

    // 等自动清空剪贴板的计时器走完
    await tester.pump(const Duration(seconds: 31));
  });
}
