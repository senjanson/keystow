import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/providers/category_provider.dart';
import 'package:password_vault/features/vault/presentation/vault_item_edit_screen.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

final _key = Uint8List.fromList(List<int>.filled(32, 5));

class _UnlockedManager extends SessionManager {
  @override
  Uint8List? get fieldKey => _key;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final loc = lookupAppLocalizations(const Locale('zh'));

  testWidgets('锁定前没保存的编辑，重新打开编辑页后原样填回', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [
        sessionManagerProvider.overrideWithValue(_UnlockedManager()),
        categoryRepositoryProvider.overrideWithValue(
          CategoryRepository(db: db),
        ),
      ],
    );
    addTearDown(container.dispose);

    Future<void> pumpEditor() async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const VaultItemEditScreen(),
          ),
        ),
      );
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump(const Duration(milliseconds: 60));
      }
    }

    EditableText fieldWithText(String text) => tester
        .widgetList<EditableText>(find.byType(EditableText))
        .singleWhere((e) => e.controller.text == text);

    await pumpEditor();
    final fields = tester
        .widgetList<EditableText>(find.byType(EditableText))
        .toList();
    // 第一个输入框是标题
    await tester.enterText(find.byWidget(fields.first), 'Draft title');
    await tester.pump();

    // 锁定：VaultStatusNotifier.lock 在清密钥前就是这么调的
    container
        .read(editDraftStoreProvider)
        .captureBeforeLock(container.read(sessionManagerProvider).fieldKey);
    // 锁屏替换掉编辑页
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));

    await pumpEditor();

    expect(fieldWithText('Draft title'), isNotNull);
    expect(find.text(loc.vaultEditDraftRestored), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
    await tester.runAsync(db.close);
  });
}
