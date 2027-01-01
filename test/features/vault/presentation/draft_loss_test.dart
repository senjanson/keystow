import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/desktop/mac_desktop_host.dart';
import 'package:password_vault/core/desktop/mac_desktop_shell.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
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

  testDesktop('Mac：藏起窗口不问，退出才问', (tester) async {
    final app = await lockWhileEditing(tester);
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
          channel.codec.encodeMethodCall(MethodCall('confirmLeave', quitting)),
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
    await saveShot(tester, 'draft_loss_desktop');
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
