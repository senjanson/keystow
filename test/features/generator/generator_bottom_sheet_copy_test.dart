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

    await tester.tap(find.text('复制'));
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

  testWidgets('选中整个密码再复制也写进生成历史，只选一段不写', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (_) async => null,
    );
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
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
    final field = tester
        .stateList<EditableTextState>(find.byType(EditableText))
        .firstWhere((s) => s.widget.readOnly);
    field.widget.focusNode.requestFocus();
    await tester.pump();

    Future<void> copy(int end) async {
      field.userUpdateTextEditingValue(
        field.textEditingValue.copyWith(
          selection: TextSelection(baseOffset: 0, extentOffset: end),
        ),
        SelectionChangedCause.keyboard,
      );
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
    }

    await copy(3);
    expect(history.added, isEmpty);
    final password = field.textEditingValue.text;
    await copy(password.length);
    expect(history.added, [password]);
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

    await tester.tap(find.text('复制'));
    await tester.pump();
    await tester.pump();

    expect(copied, hasLength(1));
    expect(history.added, copied);

    await tester.pump(const Duration(seconds: 31));
  });

  group('点“使用”后历史还没写完', () {
    final loc = lookupAppLocalizations(const Locale('zh'));

    Future<(_SlowHistory, List<String?>)> pumpSheet(WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view
        ..physicalSize = const Size(1200, 2700)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final history = _SlowHistory();
      final results = <String?>[];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [generatorHistoryProvider.overrideWith((_) => history)],
          child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (home) => TextButton(
                onPressed: () => Navigator.of(home).push(
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: const Text('编辑页')),
                      body: Builder(
                        builder: (context) => TextButton(
                          onPressed: () async => results.add(
                            await showModalBottomSheet<String>(
                              context: context,
                              isScrollControlled: true,
                              builder: (_) => const GeneratorBottomSheet(),
                            ),
                          ),
                          child: const Text('打开生成器'),
                        ),
                      ),
                    ),
                  ),
                ),
                child: const Text('打开编辑页'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('打开编辑页'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('打开生成器'));
      await tester.pumpAndSettle();
      return (history, results);
    }

    for (final (name, next) in [
      ('刷新', find.byIcon(Icons.refresh_rounded)),
      ('取消', find.text(loc.commonCancel)),
      ('再点一次使用', find.text(loc.genUsePassword)),
    ]) {
      testWidgets('$name：表单拿到的还是历史里那个，编辑页还在', (tester) async {
        final (history, results) = await pumpSheet(tester);
        await tester.tap(find.text(loc.genUsePassword));
        await tester.pump();
        await tester.tap(next, warnIfMissed: false);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        history.gate.complete();
        await tester.pumpAndSettle();
        expect(history.added, hasLength(1));
        expect(results, history.added);
        expect(find.text('编辑页'), findsOneWidget);
      });
    }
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

class _SlowHistory extends _RecordingHistory {
  final gate = Completer<void>();

  @override
  Future<void> add(String password) {
    added.add(password);
    return gate.future;
  }
}

class _RecordingHistory extends GeneratorHistoryNotifier {
  final added = <String>[];

  _RecordingHistory() : super(_NoSession());

  @override
  Future<void> add(String password) async => added.add(password);
}
