import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/crypto/key_derivation.dart';
import 'package:password_vault/core/router/app_router.dart';
import 'package:password_vault/core/router/main_shell.dart';
import 'package:password_vault/core/theme/key_controls.dart';
import 'package:password_vault/features/categories/providers/category_provider.dart';
import 'package:password_vault/features/settings/data/auto_backup_service.dart';
import 'package:password_vault/features/settings/data/backup_service.dart';
import 'package:password_vault/features/settings/presentation/backup_restore_flow.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/providers/vault_book_provider.dart';
import 'package:password_vault/features/vault/providers/vault_editor_provider.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../support/desktop.dart';
import '../support/desktop_app.dart';
import '../support/shot.dart';

/// 电脑上用键盘操作密码库：搜索快捷键、方向键、输入法选字、编辑页里的复制和粘贴。

final _search = find.byWidgetPredicate(
  (w) => w is TextField && w.autofocus,
);

EditableTextState _field(WidgetTester tester, String text) =>
    tester.state<EditableTextState>(
      find.byWidgetPredicate(
        (w) => w is EditableText && w.controller.text == text,
      ),
    );

bool _searchFocused(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(of: _search, matching: find.byType(EditableText)),
    )
    .focusNode
    .hasFocus;

Future<void> _edit(DesktopApp app, String id) async {
  app.container
      .read(vaultEditingProvider.notifier)
      .open(VaultEditing(existing: await app.detail(id)));
  await app.settle();
}

Future<void> _ctrl(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
}

class _Restore extends ConsumerStatefulWidget {
  final Uint8List bytes;
  const _Restore(this.bytes);

  @override
  ConsumerState<_Restore> createState() => _RestoreState();
}

class _RestoreState extends ConsumerState<_Restore> with BackupRestoreFlow {
  @override
  Widget build(BuildContext context) => Scaffold(
        body: TextButton(
          onPressed: () => restoreBackupBytes(widget.bytes),
          child: const Text('开始恢复'),
        ),
      );
}

void main() {
  setUpAll(loadAppFonts);
  final loc = lookupAppLocalizations(const Locale('zh'));

  group('搜索快捷键', () {
    for (final from in ['/generator', '/settings']) {
      testDesktop('在 $from 按一次就打开搜索，光标在搜索框里', (tester) async {
        final app = await pumpDesktopApp(tester);
        await app.go(from);
        await app.press(LogicalKeyboardKey.keyF, meta: true);
        expect(app.path, '/vault');
        expect(_search, findsOneWidget);
        expect(_searchFocused(tester), isTrue);
        await app.close();
      });
    }

    testDesktop('Linux 上按 Ctrl+F 也一样', platform: TargetPlatform.linux,
        (tester) async {
      final app = await pumpDesktopApp(tester);
      await app.go('/settings');
      await _ctrl(tester, LogicalKeyboardKey.keyF);
      await app.settle();
      expect(app.path, '/vault');
      expect(_search, findsOneWidget);
      await app.close();
    });

    testDesktop('从应用菜单触发也一样', (tester) async {
      final app = await pumpDesktopApp(tester);
      await app.go('/generator');
      unawaited(
        startDesktopSearch(
          app.container,
          app.router,
          app.container.read(shellNavigatorKeyProvider),
        ),
      );
      await app.settle();
      expect(_search, findsOneWidget);
      await app.close();
    });

    testDesktop('搜索开着、光标在密码框时再按一次，光标回到搜索框，搜索词还在', (tester) async {
      final app = await pumpDesktopApp(tester);
      await app.press(LogicalKeyboardKey.keyF, meta: true);
      await tester.enterText(_search, 'git');
      await app.settle();
      await _edit(app, 'github');
      _field(tester, desktopDemoPassword).widget.focusNode.requestFocus();
      await tester.pump();
      expect(_searchFocused(tester), isFalse);

      await app.press(LogicalKeyboardKey.keyF, meta: true);
      expect(_searchFocused(tester), isTrue);
      expect(app.container.read(vaultSearchQueryProvider), 'git');
      await app.close();
    });
  });

  testDesktop('输入法正在选字时，Esc 和上下键留给输入法', (tester) async {
    final app = await pumpDesktopApp(tester);
    await app.press(LogicalKeyboardKey.keyF, meta: true);
    final field = tester.state<EditableTextState>(
      find.descendant(of: _search, matching: find.byType(EditableText)),
    );
    void type(String text, TextRange composing) => field.updateEditingValue(
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length),
            composing: composing,
          ),
        );

    type('lin', const TextRange(start: 0, end: 3));
    await tester.pump(const Duration(milliseconds: 500));
    await app.settle();
    final opened = app.container.read(openedVaultItemProvider);
    await app.press(LogicalKeyboardKey.arrowDown);
    await app.press(LogicalKeyboardKey.arrowDown);
    expect(app.container.read(openedVaultItemProvider), opened);
    await app.press(LogicalKeyboardKey.escape);
    expect(_search, findsOneWidget);
    expect(app.container.read(vaultSearchQueryProvider), 'lin');

    // 选好字以后照常
    type('lin', TextRange.empty);
    await app.settle();
    await app.press(LogicalKeyboardKey.escape);
    expect(_search, findsNothing);
    await app.close();
  });

  testDesktop('按最近使用排序时，一直按向下能走到最后一条；点了才算用过', (tester) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    const names = ['甲', '乙', '丙', '丁'];
    final app = await pumpDesktopApp(
      tester,
      items: [
        for (final (i, name) in names.indexed)
          VaultItemModel(
            id: name,
            type: VaultItemType.login,
            title: name,
            isFavorite: false,
            createdAt: now,
            updatedAt: now,
            useCount: 0,
            lastUsedAt: now - 60000 * (i + 1),
          ),
      ],
    );
    await tester.runAsync(
      () async => app.container
          .read(vaultSortOrderProvider.notifier)
          .set(VaultSortOrder.recentlyUsed),
    );
    await app.settle();

    final seen = <String?>[];
    for (var i = 0; i < 3; i++) {
      await app.press(LogicalKeyboardKey.arrowDown);
      seen.add(app.container.read(openedVaultItemProvider));
    }
    expect(seen, ['乙', '丙', '丁']);
    for (final name in names) {
      expect((await app.detail(name)).item.useCount, 0, reason: name);
    }

    // 用方向键停在这一条，再点它才算打开过；点第二次不重复记
    final row = find.text('丁').first;
    await tester.tap(row);
    await app.settle();
    expect((await app.detail('丁')).item.useCount, 1);
    await tester.tap(find.text('丁').first);
    await app.settle();
    expect((await app.detail('丁')).item.useCount, 1);
    await app.close();
  });

  for (final (id, text) in const [
    ('note', '网络名 LINYI-5G，密码贴在路由器背面。'),
    ('github', '工作账号。恢复代码打印了一份，放在书房抽屉里。'),
  ]) {
    testDesktop('编辑页复制 $id 的备注，30 秒后从剪贴板清掉', platform: TargetPlatform.windows,
        (tester) async {
      final app = await pumpDesktopApp(tester);
      await _edit(app, id);
      final field = _field(tester, text);
      field.widget.focusNode.requestFocus();
      await tester.pump();
      field.selectAll(SelectionChangedCause.keyboard);
      await tester.pump();
      await _ctrl(tester, LogicalKeyboardKey.keyC);
      await app.settle();
      expect(desktopClipboard, text);
      await tester.pump(const Duration(seconds: 31));
      await tester.pump();
      expect(desktopClipboard, isNot(text));
      await app.close();
    });
  }

  testDesktop('密码框粘贴带换行的一整行，不留下回车符，空格不动', platform: TargetPlatform.windows,
      (tester) async {
    final app = await pumpDesktopApp(tester);
    await _edit(app, 'github');
    final field = _field(tester, desktopDemoPassword);
    field.widget.focusNode.requestFocus();
    await tester.pump();
    field.selectAll(SelectionChangedCause.keyboard);
    desktopClipboard = ' secret 1 \r\n';
    await field.pasteText(SelectionChangedCause.keyboard);
    await tester.pump();
    expect(field.textEditingValue.text, ' secret 1 ');
    await app.close();
  });

  testDesktop('新建时用 Tab 走到类型那一排，左右键换类型', (tester) async {
    final app = await pumpDesktopApp(tester);
    await app.press(LogicalKeyboardKey.keyN, meta: true);
    expect(find.text(loc.vaultEditFieldPassword), findsOneWidget);
    bool onTypes() =>
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<KeySegmented<VaultItemType>>() !=
        null;
    for (var i = 0; i < 8 && !onTypes(); i++) {
      await app.press(LogicalKeyboardKey.tab);
    }
    expect(onTypes(), isTrue, reason: '按 Tab 一直没走到类型那一排');
    await app.press(LogicalKeyboardKey.arrowRight);
    expect(find.text(loc.vaultEditFieldCardNumber), findsOneWidget);
    await app.press(LogicalKeyboardKey.arrowLeft);
    expect(find.text(loc.vaultEditFieldPassword), findsOneWidget);
    await app.close();
  });

  testDesktop('覆盖恢复备份后，右边的详情换成恢复回来的内容', (tester) async {
    const salt = 'MDEyMzQ1Njc4OWFiY2RlZg==';
    const password = 'backup-password';
    final app = await pumpDesktopApp(tester);
    final bytes = (await tester.runAsync(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('vault_salt', salt);
      final keys = await KeyDerivationService.deriveKeys(
        password: password,
        saltBase64: salt,
      );
      final bytes = await BackupService.generateBackupBytes(
        app.repo,
        app.container.read(categoryRepositoryProvider)!,
        keys.fieldKey,
      );
      // 备份以后密码又改过
      final detail = (await app.repo.getDetail('github'))!;
      await app.repo.update(
        detail.item,
        jsonEncode({
          ...jsonDecode(detail.toEncryptedJson()) as Map<String, dynamic>,
          'password': '备份后改的',
        }),
      );
      app.container.invalidate(vaultItemDetailProvider);
      return bytes;
    }))!;
    await app.settle();
    String? shown() => app.container
        .read(vaultItemDetailProvider('github'))
        .valueOrNull
        ?.loginData
        ?.password;
    expect(shown(), '备份后改的');

    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 300 && finder.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      expect(finder, findsWidgets);
    }

    final navigator = app.router.routerDelegate.navigatorKey.currentState!;
    unawaited(
      navigator.push(MaterialPageRoute(builder: (_) => _Restore(bytes))),
    );
    await app.settle();
    await tester.tap(find.text('开始恢复'));
    await waitFor(find.text(loc.settingsImportPasswordTitle));
    await app.settle();
    await tester.enterText(find.byType(TextField).last, password);
    await tester.tap(find.text(loc.settingsImportOk));
    await tester.pump();
    await waitFor(find.text(loc.settingsImportModeTitle));
    await app.settle();
    await tester.tap(find.text(loc.settingsImportModeOverwrite));
    await tester.pump();
    await app.settle();
    for (var i = 0; i < 100; i++) {
      final now = await app.detail('github');
      if (now.loginData?.password == desktopDemoPassword) break;
      await app.settle();
    }
    await app.settle();
    navigator.pop();
    await app.settle();
    expect(shown(), desktopDemoPassword);
    AutoBackupService.cancelPendingBackup();
    await app.close();
  });
}
