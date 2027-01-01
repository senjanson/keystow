import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/desktop/system_lock_host.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/presentation/away_clear.dart';
import 'package:password_vault/features/auth/presentation/lock_screen.dart';
import 'package:password_vault/features/auth/presentation/setup_master_password_screen.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/desktop.dart';

class _FakeSessionManager extends SessionManager {
  _FakeSessionManager(this._fixedStatus);

  final VaultStatus _fixedStatus;
  final setups = <String>[];

  @override
  VaultStatus get status => _fixedStatus;
  @override
  Future<void> initialize() async {}
  @override
  Future<bool> hasBiometricKey() async => false;
  @override
  Future<Duration?> unlockWaitRemaining() async => null;
  @override
  Future<void> setupMasterPassword(String password) async =>
      setups.add(password);
}

const _background = [
  AppLifecycleState.inactive,
  AppLifecycleState.hidden,
  AppLifecycleState.paused,
];
const _foreground = [
  AppLifecycleState.hidden,
  AppLifecycleState.inactive,
  AppLifecycleState.resumed,
];

/// 主密码输了一半就离开
void main() {
  final loc = lookupAppLocalizations(const Locale('zh'));
  late _FakeSessionManager manager;
  late ProviderContainer container;

  Future<void> pump(WidgetTester tester, Widget page) async {
    manager = _FakeSessionManager(
      page is LockScreen ? VaultStatus.locked : VaultStatus.uninitialized,
    );
    container = ProviderContainer(
      overrides: [sessionManagerProvider.overrideWithValue(manager)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: page,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  void go(WidgetTester tester, List<AppLifecycleState> states) =>
      states.forEach(tester.binding.handleAppLifecycleStateChanged);

  List<String> texts(WidgetTester tester) => [
        for (final field
            in tester.widgetList<EditableText>(find.byType(EditableText)))
          field.controller.text,
      ];

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox.shrink());

  testWidgets('锁屏页：进过后台就清空，面容弹窗那样的短暂失焦不清', (tester) async {
    await pump(tester, const LockScreen());
    await tester.enterText(find.byType(TextField), 'half-typed');

    go(tester, [AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await tester.pump(const Duration(minutes: 2));
    expect(texts(tester), ['half-typed']);

    go(tester, _background);
    go(tester, _foreground);
    await tester.pump();
    expect(texts(tester), ['']);
    await close(tester);
  });

  testWidgets('建库页：两个输入框一起清空', (tester) async {
    await pump(tester, const SetupMasterPasswordScreen());
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), 'half-typed');
    await tester.enterText(fields.at(1), 'half-typed');

    go(tester, _background);
    go(tester, _foreground);
    await tester.pump();
    expect(texts(tester), ['', '']);
    await close(tester);
  });

  testWidgets('建库页：弱密码确认框开着时切走再回来，仍用提交时的密码', (tester) async {
    await pump(tester, const SetupMasterPasswordScreen());
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), '12345678');
    await tester.enterText(fields.at(1), '12345678');
    await tester.pump();
    await tester.tap(find.text(loc.authSetupCreateButton));
    await tester.pumpAndSettle();

    go(tester, _background);
    go(tester, _foreground);
    await tester.pumpAndSettle();
    await tester.tap(find.text(loc.setupWeakUseAnyway));
    await tester.pumpAndSettle();

    expect(manager.setups, ['12345678']);
    await close(tester);
  });

  for (final platform in [
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
  ]) {
    testDesktop('${platform.name}：切到别的窗口一会儿不清，久了才清', platform: platform,
        (tester) async {
      await pump(tester, const LockScreen());
      await tester.enterText(find.byType(TextField), 'half-typed');

      go(tester, [AppLifecycleState.inactive]);
      await tester.pump(AwayClear.desktopGrace ~/ 2);
      go(tester, [AppLifecycleState.resumed]);
      await tester.pump(AwayClear.desktopGrace);
      expect(texts(tester), ['half-typed']);

      // 先失焦再最小化，从失焦算起
      go(tester, [AppLifecycleState.inactive]);
      await tester.pump(AwayClear.desktopGrace ~/ 2);
      go(tester, [AppLifecycleState.hidden]);
      await tester.pump(AwayClear.desktopGrace ~/ 2);
      go(tester, [AppLifecycleState.inactive, AppLifecycleState.resumed]);
      await tester.pump();
      expect(texts(tester), ['']);
      await close(tester);
    });
  }

  /// 清空后撤销，密码不能回来；之后还能接着输入
  Future<void> expectNoUndo(
    WidgetTester tester,
    Future<void> Function() undo,
  ) async {
    final count = texts(tester).length;
    final last = find.byType(EditableText).last;
    await tester.showKeyboard(last);
    // 输入框隔 500 毫秒才写一次撤销记录，刚打完就清空时那一次还没写
    for (final typedAgo in const [
      Duration(seconds: 1),
      Duration(milliseconds: 100),
    ]) {
      await tester.enterText(last, 'my-master-password');
      await tester.pump(typedAgo);
      AwayClear.systemLocks.value++;
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await undo();
      await tester.pump();
      expect(texts(tester), List.filled(count, ''));
      expect(
        tester.state<EditableTextState>(last).widget.focusNode.hasFocus,
        isTrue,
      );

      await tester.enterText(last, 'x');
      await tester.pump(const Duration(seconds: 1));
      await undo();
      await tester.pump();
      expect(texts(tester).last, isNot(contains('master')));
    }
    await tester.enterText(last, 'again');
    await tester.pump();
    expect(texts(tester).last, 'again');
  }

  for (final page in [const LockScreen(), const SetupMasterPasswordScreen()]) {
    for (final platform in [
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    ]) {
      testDesktop('${platform.name}：$page 清空后按撤销，主密码不会回来', platform: platform,
          (tester) async {
        tester.view
          ..physicalSize = const Size(1200, 1600)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await pump(tester, page);
        if (page is SetupMasterPasswordScreen &&
            find.byType(EditableText).evaluate().isEmpty) {
          await tester.tap(find.text(loc.desktopEntryNew).first);
          await tester.pump(const Duration(seconds: 1));
        }
        await expectNoUndo(tester, () async {
          final mod = platform == TargetPlatform.macOS
              ? LogicalKeyboardKey.metaLeft
              : LogicalKeyboardKey.controlLeft;
          await tester.sendKeyDownEvent(mod);
          await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
          await tester.sendKeyUpEvent(mod);
        });
        await close(tester);
      });
    }

    testWidgets(
      'iPhone：$page 清空后摇一摇撤销，主密码不会回来',
      (tester) async {
        await pump(tester, page);
        await expectNoUndo(
          tester,
          () async =>
              UndoManager.client?.handlePlatformUndo(UndoDirection.undo),
        );
        await close(tester);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    testWidgets('$page 的主密码框不参加系统自动填充', (tester) async {
      await pump(tester, page);
      for (final field
          in tester.widgetList<EditableText>(find.byType(EditableText))) {
        expect(field.autofillHints, isNull);
      }
      await close(tester);
    });
  }

  testDesktop('电脑锁屏、睡眠时马上清，这时密码库本来就锁着', platform: TargetPlatform.windows,
      (tester) async {
    await pump(tester, const LockScreen());
    await tester.enterText(find.byType(TextField), 'half-typed');

    SystemLockHost(container).onAway(SystemAway.lock, true);
    await tester.pump();
    expect(texts(tester), ['']);
    await close(tester);
  });
}
