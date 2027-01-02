import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/desktop/mac_desktop_host.dart';
import 'package:password_vault/core/desktop/mac_desktop_shell.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/presentation/lock_screen.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';

import '../../support/desktop.dart';
import '../../support/desktop_app.dart';
import '../../support/shot.dart';

void main() {
  setUpAll(loadAppFonts);

  testDesktop('主窗口解锁途中系统锁了屏：又锁上之后，还能再输主密码解锁', (tester) async {
    final app = await pumpDesktopApp(
      tester,
      status: VaultStatus.locked,
      biometric: false,
    );
    final messenger = tester.binding.defaultBinaryMessenger;
    const channel = MacDesktopShell.channel;
    messenger.setMockMethodCallHandler(channel, (_) async => null);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final shell = MacDesktopShell(await SharedPreferences.getInstance());
    await MacDesktopHost(app.container, shell).start();
    Future<void> native(String method) async {
      unawaited(
        messenger.handlePlatformMessage(
          channel.name,
          channel.codec.encodeMethodCall(MethodCall(method)),
          (_) {},
        ),
      );
      await app.settle();
    }

    Future<void> submit() async {
      await tester.enterText(find.byType(TextField).first, '主密码');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await app.settle();
    }

    final unlocking = app.session.unlocking = Completer();
    await submit();
    await native('systemLocked');
    unlocking.complete();
    await app.settle();
    expect(app.container.read(vaultStatusProvider), VaultStatus.locked);
    expect(find.byType(LockScreen), findsOneWidget);

    await native('systemUnlocked');
    await submit();
    expect(app.container.read(vaultStatusProvider), VaultStatus.unlocked);
    await app.close();
  });
}
