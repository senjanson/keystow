import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/presentation/setup_master_password_screen.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

class _RecordingManager extends SessionManager {
  final setups = <String>[];

  @override
  Future<void> initialize() async {}

  @override
  Future<void> setupMasterPassword(String password) async =>
      setups.add(password);
}

/// B4：弱主密码建库前二次确认、不可找回的警示；B7：「已有备份？去恢复」。
void main() {
  final loc = lookupAppLocalizations(const Locale('zh'));

  late _RecordingManager manager;

  Future<void> pumpSetup(WidgetTester tester) async {
    manager = _RecordingManager();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const SetupMasterPasswordScreen(),
        ),
        GoRoute(
          path: '/restore',
          builder: (_, __) => const Scaffold(body: Text('restore page')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionManagerProvider.overrideWithValue(manager)],
        child: MaterialApp.router(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> enterBoth(WidgetTester tester, String password) async {
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), password);
    await tester.enterText(fields.at(1), password);
    await tester.pump();
  }

  Future<void> tapCreate(WidgetTester tester) async {
    await tester.tap(find.text(loc.authSetupCreateButton));
    await tester.pumpAndSettle();
  }

  testWidgets('弱密码先确认：选「换一个」不建库，选「仍然使用」才建库', (tester) async {
    await pumpSetup(tester);
    await enterBoth(tester, '12345678');

    await tapCreate(tester);
    expect(find.text(loc.setupWeakTitle), findsOneWidget);

    await tester.tap(find.text(loc.setupWeakChange));
    await tester.pumpAndSettle();
    expect(manager.setups, isEmpty);
    expect(find.text(loc.setupWeakTitle), findsNothing);

    await tapCreate(tester);
    await tester.tap(find.text(loc.setupWeakUseAnyway));
    await tester.pumpAndSettle();
    expect(manager.setups, ['12345678']);
  });

  testWidgets('够强的密码不弹确认，直接建库', (tester) async {
    await pumpSetup(tester);
    await enterBoth(tester, 'Correct-Horse-9-Battery');

    await tapCreate(tester);

    expect(find.text(loc.setupWeakTitle), findsNothing);
    expect(manager.setups, ['Correct-Horse-9-Battery']);
  });

  testWidgets('显示主密码无法找回的警示', (tester) async {
    await pumpSetup(tester);

    expect(
      find.text(loc.setupNoRecoveryTitle, skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.text(loc.setupNoRecoveryBody, skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('「已有备份？去恢复」打开恢复页', (tester) async {
    await pumpSetup(tester);

    final link = find.byKey(const ValueKey('setup-restore-link'));
    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(find.text('restore page'), findsOneWidget);
  });

  testWidgets('大字号下不用滑动就能点到「已有备份？去恢复」', (tester) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpSetup(tester);

    expect(tester.takeException(), isNull);
    final link = find.byKey(const ValueKey('setup-restore-link'));
    expect(link.hitTestable(), findsOneWidget);
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(find.text('restore page'), findsOneWidget);
  });

  testWidgets('显隐图标：隐藏时显示「显示密码」', (tester) async {
    await pumpSetup(tester);

    expect(find.byTooltip(loc.lockShowPassword), findsNWidgets(2));
    await tester.tap(find.byIcon(Icons.visibility_outlined).first);
    await tester.pump();
    expect(find.byTooltip(loc.lockHidePassword), findsOneWidget);
  });
}
