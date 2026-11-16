import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/features/generator/presentation/generator_screen.dart';
import 'package:password_vault/features/generator/providers/generator_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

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
}
