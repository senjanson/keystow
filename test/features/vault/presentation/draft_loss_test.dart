import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/desktop/mac_desktop_host.dart';
import 'package:password_vault/core/desktop/mac_desktop_shell.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/vault/presentation/vault_item_edit_screen.dart';
import 'package:password_vault/features/vault/providers/vault_editor_provider.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/desktop.dart';
import '../../../support/desktop_app.dart';
import '../../../support/shot.dart';

/// 编辑到一半自动锁定，草稿只在内存里：退出前要提醒。Windows、Linux 的见
/// app_desktop_lock_test.dart
void main() {
  setUpAll(loadAppFonts);
  final loc = lookupAppLocalizations(const Locale('zh'));

  Future<DesktopApp> lockWhileEditing(WidgetTester tester) async {
    final app = await pumpDesktopApp(tester);
    app.container
        .read(vaultEditingProvider.notifier)
        .open(VaultEditing(existing: await app.detail('github')));
    await app.settle();
    await tester.enterText(
      find.widgetWithText(TextField, 'GitHub').first,
      '改了一半',
    );
    await app.settle();
    await app.container.read(vaultStatusProvider.notifier).lock(auto: true);
    await app.settle();
    expect(app.container.read(vaultStatusProvider), VaultStatus.locked);
    return app;
  }

  for (final unlocked in [false, true]) {
    testDesktop('Mac：藏起窗口不问，退出才问${unlocked ? '，解锁后还没打开草稿也问' : ''}',
        (tester) async {
      final DesktopApp app;
      if (unlocked) {
        app = await pumpDesktopApp(tester);
        _leaveDraft(app.container);
        await app.settle();
        expect(app.container.read(vaultStatusProvider), VaultStatus.unlocked);
      } else {
        app = await lockWhileEditing(tester);
      }
      final messenger = tester.binding.defaultBinaryMessenger;
      const channel = MacDesktopShell.channel;
      messenger.setMockMethodCallHandler(channel, (_) async => null);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final shell = MacDesktopShell(await SharedPreferences.getInstance());
      await MacDesktopHost(app.container, shell).start();

      Object? answer;
      void leave({required bool quitting}) {
        answer = null;
        unawaited(
          messenger.handlePlatformMessage(
            channel.name,
            channel.codec
                .encodeMethodCall(MethodCall('confirmLeave', quitting)),
            (data) => answer = channel.codec.decodeEnvelope(data!),
          ),
        );
      }

      leave(quitting: false);
      await app.settle();
      expect(answer, isTrue);

      leave(quitting: true);
      await app.settle();
      expect(answer, isNull);
      if (!unlocked) await saveShot(tester, 'draft_loss_desktop');
      await tester.tap(find.text(loc.vaultDraftLossStay));
      await app.settle();
      expect(answer, isFalse);

      leave(quitting: true);
      await app.settle();
      await tester.tap(find.text(loc.vaultDraftLossQuit));
      await app.settle();
      expect(answer, isTrue);
      await app.close();
    });
  }

  Future<void> reopensDeleted(WidgetTester tester,
      {required bool phone}) async {
    final app = await pumpDesktopApp(tester, phone: phone);
    final opened = await app.detail('github');
    if (phone) {
      unawaited(app.router.push('/vault/github/edit', extra: opened));
    } else {
      app.container
          .read(vaultEditingProvider.notifier)
          .open(VaultEditing(existing: opened));
    }
    await app.settle();
    await tester.enterText(
      find.widgetWithText(TextField, 'GitHub').first,
      '改了一半',
    );
    await app.settle();
    final status = app.container.read(vaultStatusProvider.notifier);
    await status.lock(auto: true);
    await app.settle();
    await tester.runAsync(() => app.db.deleteVaultItem('github'));
    await status.setup('x');
    await app.settle();
    await app.settle();

    expect(find.byType(VaultItemEditScreen), findsOneWidget);
    expect(find.widgetWithText(TextField, '改了一半'), findsOneWidget);
    final drafts = app.container.read(editDraftStoreProvider);
    expect(await tester.runAsync(drafts.hasDraft), isFalse);

    await tester.tap(find.text(loc.vaultEditNavSave));
    await app.settle();
    final saved = await app.detail('github');
    expect(saved.item.title, '改了一半');
    expect(saved.item.createdAt, opened.item.createdAt);
    expect(saved.loginData!.password, opened.loginData!.password);
    await app.close();
  }

  // 条目在锁定期间被别的设备彻底删了
  testDesktop('电脑：条目已经没了，草稿照样打开，保存后重新建回', (tester) async {
    await reopensDeleted(tester, phone: false);
  });
  testWidgets('手机：条目已经没了，草稿照样打开，保存后重新建回', (tester) async {
    await reopensDeleted(tester, phone: true);
  });
}

/// 锁定时暂存了一份草稿，编辑页还没把它取走
void _leaveDraft(ProviderContainer container) {
  container.read(editDraftStoreProvider)
    ..register(
      () => (itemId: 'x', form: {'title': '改了一半'}, unsavedIcon: null),
    )
    ..captureBeforeLock(Uint8List.fromList(List.filled(32, 7)));
}
