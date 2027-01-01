import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/core/theme/field_tap_target.dart';
import 'package:password_vault/features/auth/presentation/lock_screen.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/biometrics.dart';
import '../../../support/desktop.dart';
import '../../../support/duo.dart';
import '../../../support/shot.dart';

class _FakeSessionManager extends SessionManager {
  int prompts = 0;

  @override
  VaultStatus get status => VaultStatus.locked;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasBiometricKey() async => true;

  @override
  Future<bool> needsPasswordUnlock() async => false;

  @override
  Future<bool> unlockWithBiometrics({required String reason}) async {
    prompts++;
    return false;
  }

  @override
  Future<Duration?> unlockWaitRemaining() async => null;
}

/// 电脑上自动锁定时用户多半在用别的 App，触控 ID 的弹窗要等切回来再出现。
void main() {
  const authChannel = MethodChannel('plugins.flutter.io/local_auth');
  late _FakeSessionManager manager;

  Future<void> pumpLock(WidgetTester tester, {bool desktop = true}) async {
    manager = _FakeSessionManager();
    mockAndroidBiometrics();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      authChannel,
      (call) async => switch (call.method) {
        'getAvailableBiometrics' => <String>['fingerprint'],
        'isDeviceSupported' => true,
        _ => null,
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(authChannel, null),
    );
    if (desktop) await setDesktopWindow(tester, kDesktopWindow);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionManagerProvider.overrideWithValue(manager)],
        child: MaterialApp(
          theme: shotTheme(dark: false),
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: duoBuilder,
          home: const LockScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  void lifecycle(WidgetTester tester, List<AppLifecycleState> states) =>
      states.forEach(tester.binding.handleAppLifecycleStateChanged);

  testDesktop('在前台：打开锁屏就弹触控 ID', (tester) async {
    lifecycle(tester, [AppLifecycleState.resumed]);
    await pumpLock(tester);
    expect(manager.prompts, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testDesktop('不在前台：等切回来才弹，而且只弹一次', (tester) async {
    lifecycle(tester, [AppLifecycleState.resumed, AppLifecycleState.inactive]);
    await pumpLock(tester);
    expect(manager.prompts, 0);

    lifecycle(tester, [AppLifecycleState.resumed]);
    await tester.pump(const Duration(milliseconds: 300));
    expect(manager.prompts, 1);

    lifecycle(tester, [AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await tester.pump(const Duration(milliseconds: 300));
    expect(manager.prompts, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  // 从后台回来超时，在 inactive 就锁上了，这时系统还弹不出面容、指纹的框
  testWidgets('手机上也一样：刚看得见时不弹，拿到焦点才弹，只弹一次', (tester) async {
    lifecycle(tester, [AppLifecycleState.resumed, AppLifecycleState.inactive]);
    await pumpLock(tester, desktop: false);
    expect(manager.prompts, 0);

    lifecycle(tester, [AppLifecycleState.resumed]);
    await tester.pump(const Duration(milliseconds: 300));
    expect(manager.prompts, 1);

    // 弹窗开着和收起时 iOS 会再走一遍 inactive、resumed
    lifecycle(tester, [AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await tester.pump(const Duration(milliseconds: 300));
    expect(manager.prompts, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  },
      variant: const TargetPlatformVariant(
          {TargetPlatform.iOS, TargetPlatform.android}));

  testDesktop('点输入框的上下边缘也能输入，已经在输入时不会丢掉焦点', (tester) async {
    lifecycle(tester, [AppLifecycleState.resumed, AppLifecycleState.inactive]);
    await pumpLock(tester);
    final field = find.byType(TextField);
    final box = tester.getRect(
      find.ancestor(of: field, matching: find.byType(FieldTapTarget)),
    );
    bool focused() => tester
        .state<EditableTextState>(find.byType(EditableText))
        .widget
        .focusNode
        .hasFocus;
    Future<void> click(Offset at) async {
      await tester.tapAt(at, kind: PointerDeviceKind.mouse);
      await tester.pump(const Duration(milliseconds: 400));
    }

    // 打开时光标就在框里，先点别处拿掉
    await click(box.topCenter - const Offset(0, 40));
    expect(focused(), isFalse);
    await click(box.topCenter + const Offset(0, 3));
    expect(focused(), isTrue);
    await tester.enterText(field, 'abc');
    await click(box.bottomCenter - const Offset(0, 3));
    expect(focused(), isTrue);
    // 不能全选，否则接着打的字会把前面的盖掉
    final value = tester.widget<TextField>(field).controller!.value.selection;
    expect(value.isCollapsed, isTrue);

    // 点框外面照旧收起
    await click(box.bottomCenter + const Offset(0, 60));
    expect(focused(), isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
