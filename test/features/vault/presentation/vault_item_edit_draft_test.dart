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
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/vault_item_edit_screen.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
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
    final fields =
        tester.widgetList<EditableText>(find.byType(EditableText)).toList();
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

  for (final (name, draft) in [
    ('锁定期间条目被改过，恢复草稿后保存不会盖掉', 'Draft title'),
    ('改了又改回去，恢复草稿后保存不算改过', 'old'),
  ]) {
    testWidgets(name, (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    final repo = VaultRepository(db: db, fieldKey: _key);
    late VaultItemDetail opened;
    await tester.runAsync(() async {
      await repo.create(
        const VaultItemModel(
          id: 'a',
          type: VaultItemType.login,
          title: 'old',
          isFavorite: false,
          createdAt: 1,
          updatedAt: 1,
          useCount: 0,
        ),
        '{"password":"old","customFields":'
        '[{"name":"n","value":"v","hidden":false,"kind":"x"}]}',
      );
      opened = (await repo.getDetail('a'))!;
    });
    final container = ProviderContainer(
      overrides: [
        sessionManagerProvider.overrideWithValue(_UnlockedManager()),
        vaultRepositoryProvider.overrideWithValue(repo),
        categoryRepositoryProvider.overrideWithValue(
          CategoryRepository(db: db),
        ),
      ],
    );
    addTearDown(container.dispose);

    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump(const Duration(milliseconds: 60));
      }
    }

    Future<void> pumpEditor(VaultItemDetail existing) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: VaultItemEditScreen(existing: existing, onClose: (_) {}),
            ),
          ),
        ),
      );
      await settle();
    }

    await pumpEditor(opened);
    await tester.enterText(find.byType(TextFormField).first, 'Draft title');
    await tester.enterText(find.byType(TextFormField).first, draft);
    Finder box(String text) => find.byWidgetPredicate(
          (w) => w is EditableText && w.controller.text == text,
          skipOffstage: false,
        );
    if (draft != 'old') {
      // 名称和值都改了，保存时对不上原来那一个
      tester.widget<EditableText>(box('n')).controller.text = 'n2';
      tester.widget<EditableText>(box('v')).controller.text = 'v2';
    }
    await tester.pump();
    container.read(editDraftStoreProvider).captureBeforeLock(_key);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));

    late VaultItemDetail reopened;
    await tester.runAsync(() async {
      await repo.update(
        opened.item,
        opened.toEncryptedJson().replaceFirst('"old"', '"NEW"'),
      );
      reopened = (await repo.getDetail('a'))!;
    });
    await pumpEditor(reopened);
    expect(find.text(loc.vaultEditDraftRestored), findsOneWidget);
    await tester.tap(find.text(loc.vaultEditNavSave));
    await settle();

    await tester.runAsync(() async {
      final after = (await repo.getDetail('a'))!;
      expect(after.item.title, draft);
      expect(
        after.item.updatedAt,
        draft == 'old'
            ? reopened.item.updatedAt
            : greaterThan(reopened.item.updatedAt),
      );
      expect(after.loginData!.password, 'NEW');
      final field = after.loginData!.customFields.single;
      expect(field.name, draft == 'old' ? 'n' : 'n2');
      expect(field.extra, {'kind': 'x'});
    });
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
    await tester.runAsync(db.close);
  });
  }
}
