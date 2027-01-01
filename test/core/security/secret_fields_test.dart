import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/presentation/lock_screen.dart';
import 'package:password_vault/features/auth/presentation/setup_master_password_screen.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/generator/presentation/generator_bottom_sheet.dart';
import 'package:password_vault/features/vault/presentation/vault_item_edit_screen.dart';
import 'package:password_vault/features/vault/providers/vault_editor_provider.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../support/desktop.dart';
import '../../support/desktop_app.dart';
import '../../support/shot.dart';

class _Locked extends SessionManager {
  @override
  VaultStatus get status => VaultStatus.locked;
  @override
  Future<void> initialize() async {}
  @override
  Future<bool> hasBiometricKey() async => false;
  @override
  Future<Duration?> unlockWaitRemaining() async => null;
}

/// 各页的密码框都接上了：选中后用快捷键复制，30 秒后剪贴板里没有了。
void main() {
  setUpAll(loadAppFonts);

  /// 选中 [text] 所在的那个框并复制，确认到时清除（[kept] 为真时确认不清）
  Future<void> check(
    WidgetTester tester,
    String text, {
    bool kept = false,
  }) async {
    final field = find.byWidgetPredicate(
      (w) => w is EditableText && w.controller.text == text,
    );
    expect(field, findsOneWidget);
    final state = tester.state<EditableTextState>(field);
    expect(state.widget.obscureText, isFalse, reason: '要先显示明文');
    state.widget.focusNode.requestFocus();
    await tester.pump();
    state.userUpdateTextEditingValue(
      state.textEditingValue.copyWith(
        selection: TextSelection(baseOffset: 0, extentOffset: text.length),
      ),
      SelectionChangedCause.keyboard,
    );
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(desktopClipboard, text);
    await tester.pump(const Duration(seconds: 31));
    await tester.pump();
    expect(desktopClipboard, kept ? text : '');
  }

  Future<void> pumpPage(WidgetTester tester, Widget page) async {
    SharedPreferences.setMockInitialValues({});
    desktopClipboard = null;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        desktopClipboard = (call.arguments as Map)['text'] as String?;
      }
      return call.method == 'Clipboard.getData'
          ? {'text': desktopClipboard}
          : null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    tester.view
      ..physicalSize = const Size(1200, 2700)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionManagerProvider.overrideWithValue(_Locked())],
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: page,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('锁屏', (tester) async {
    await pumpPage(tester, const LockScreen());
    await tester.enterText(find.byType(TextField), 'my-master-password');
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    await check(tester, 'my-master-password');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('建库', (tester) async {
    await pumpPage(tester, const SetupMasterPasswordScreen());
    await tester.enterText(find.byType(TextField).first, 'my-master-password');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.visibility_outlined).first);
    await tester.pump();
    await check(tester, 'my-master-password');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('生成器', (tester) async {
    await pumpPage(tester, const Scaffold(body: GeneratorBottomSheet()));
    final shown = tester
        .widgetList<EditableText>(find.byType(EditableText))
        .firstWhere((w) => w.readOnly)
        .controller
        .text;
    await check(tester, shown);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  Future<void> reveal(DesktopApp app) async {
    final eye = find.byIcon(Icons.visibility_outlined).first;
    await app.tester.ensureVisible(eye);
    await app.settle();
    await app.tester.tap(eye);
    await app.settle();
  }

  testDesktop('电脑版编辑页：密码和验证码密钥清，用户名不清', (tester) async {
    final app = await pumpDesktopApp(tester);
    await app.settle();
    app.container
        .read(vaultEditingProvider.notifier)
        .open(VaultEditing(existing: await app.detail('github')));
    await app.settle();
    await reveal(app);
    await check(tester, desktopDemoPassword);
    // 验证码密钥也默认遮着，它的眼睛是剩下的第一个
    await reveal(app);
    await check(tester, 'JBSWY3DPEHPK3PXP');
    await check(tester, 'linyi@example.com', kept: true);
    await app.close();
  }, platform: TargetPlatform.windows);

  testWidgets('手机版编辑页：密码清，用户名不清', (tester) async {
    final app = await pumpDesktopApp(tester, phone: true);
    await app.settle();
    app.router.push('/vault/github/edit', extra: await app.detail('github'));
    await app.settle();
    expect(find.byType(VaultItemEditScreen), findsOneWidget);
    await reveal(app);
    await check(tester, desktopDemoPassword);
    await check(tester, 'linyi@example.com', kept: true);
    await app.close();
  });
}
