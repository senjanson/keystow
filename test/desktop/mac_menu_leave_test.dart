import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/desktop/mac_desktop_host.dart';
import 'package:password_vault/core/desktop/mac_desktop_shell.dart';
import 'package:password_vault/features/vault/presentation/vault_item_detail_screen.dart';
import 'package:password_vault/features/vault/providers/vault_editor_provider.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../support/desktop.dart';
import '../support/desktop_app.dart';
import '../support/shot.dart';

/// 编辑到一半时，从 Mac 的系统菜单和小窗离开也要先问，和点左边的导航一样。
void main() {
  setUpAll(loadAppFonts);
  final loc = lookupAppLocalizations(const Locale('zh'));
  const channel = MacDesktopShell.channel;

  Future<void> native(DesktopApp app, String method, Object? args) async {
    unawaited(
      app.tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        channel.name,
        channel.codec.encodeMethodCall(MethodCall(method, args)),
        (_) {},
      ),
    );
    await app.settle();
  }

  Future<void> run(
    WidgetTester tester,
    Future<void> Function(DesktopApp app) body,
  ) async {
    final app = await pumpDesktopApp(tester);
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      channel,
      (call) async => call.method == 'start' ? <String, Object?>{} : null,
    );
    final shell = MacDesktopShell(await SharedPreferences.getInstance());
    final host = MacDesktopHost(app.container, shell);
    await tester.runAsync(host.start);
    await app.settle();
    await body(app);
    WidgetsBinding.instance.removeObserver(host);
    messenger.setMockMethodCallHandler(channel, null);
    channel.setMethodCallHandler(null);
    await app.close();
  }

  Future<void> edit(DesktopApp app) async {
    app.container
        .read(vaultEditingProvider.notifier)
        .open(VaultEditing(existing: await app.detail('github')));
    await app.settle();
    await app.tester
        .enterText(find.widgetWithText(TextField, 'GitHub').first, '改了一半');
    await app.settle();
    expect(app.container.read(unsavedEditsProvider).hasUnsaved, isTrue);
  }

  final ask = find.text(loc.vaultEditDiscardConfirm);

  for (final (name, method, args) in <(String, String, Object)>[
    ('设置', 'menu', 'settings'),
    ('新建', 'menu', 'newItem'),
    ('小窗里打开备注', 'activate', {'id': 'note', 'secondary': false}),
  ]) {
    testDesktop('$name：先问，继续编辑时内容还在，放弃才走', (tester) async {
      await run(tester, (app) async {
        await edit(app);
        await native(app, method, args);
        expect(ask, findsOneWidget);
        expect(app.path, '/vault');
        await tester.tap(find.text(loc.vaultEditDiscardKeepEditing));
        await app.settle();
        expect(find.text('改了一半'), findsWidgets);
        expect(app.path, '/vault');

        await native(app, method, args);
        await tester.tap(ask);
        await app.settle();
        expect(find.text('改了一半'), findsNothing);
        expect(app.container.read(unsavedEditsProvider).hasUnsaved, isFalse);
        expect(app.path, name == '设置' ? '/settings' : '/vault');
        final editing = app.container.read(vaultEditingProvider);
        expect(editing != null, name == '新建');
        if (name == '小窗里打开备注') {
          expect(
            tester.widget<VaultItemPane>(find.byType(VaultItemPane)).item.id,
            'note',
          );
        }
      });
    });
  }

  testDesktop('查找：只在左边搜，不问，正在编辑的不动', (tester) async {
    await run(tester, (app) async {
      await edit(app);
      await native(app, 'menu', 'find');
      expect(ask, findsNothing);
      expect(find.text('改了一半'), findsWidgets);
      expect(app.container.read(unsavedEditsProvider).hasUnsaved, isTrue);
    });
  });

  testDesktop('没在编辑时直接走，不问', (tester) async {
    await run(tester, (app) async {
      await native(app, 'menu', 'settings');
      expect(ask, findsNothing);
      expect(app.path, '/settings');
      await native(app, 'menu', 'newItem');
      expect(ask, findsNothing);
      expect(app.path, '/vault');
      expect(app.container.read(vaultEditingProvider), isNotNull);
    });
  });
}
