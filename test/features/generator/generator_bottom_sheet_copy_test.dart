import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/generator/presentation/generator_bottom_sheet.dart';
import 'package:password_vault/features/generator/providers/generator_providers.dart';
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

  testWidgets('复制的密码也写进生成历史', (tester) async {
    SharedPreferences.setMockInitialValues({});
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
    await tester.pumpWidget(
      ProviderScope(
        overrides: [generatorHistoryProvider.overrideWith((_) => history)],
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
    await tester.pump();

    expect(copied, hasLength(1));
    expect(history.added, copied);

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
  final added = <String>[];

  _RecordingHistory() : super(_NoSession());

  @override
  Future<void> add(String password) async => added.add(password);
}
