import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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

void main() {
  final loc = lookupAppLocalizations(const Locale('zh'));

  testWidgets('矮屏开着键盘时确认密码滚出屏幕，也照样校验，不会直接建库', (tester) async {
    // 横屏手机，键盘占掉大半
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.reset);

    final manager = _RecordingManager();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionManagerProvider.overrideWithValue(manager)],
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SetupMasterPasswordScreen(),
        ),
      ),
    );
    await tester.pump();

    final master = find.byType(EditableText).first;
    await tester.enterText(master, 'correct horse battery staple');
    await tester.pump();

    await tester.tap(find.text(loc.authSetupCreateButton));
    await tester.pump();

    expect(manager.setups, isEmpty);
    // 确认框一直挂在树上，报错能显示出来
    expect(find.byType(EditableText), findsNWidgets(2));
    expect(
      find.text(loc.authSetupPasswordMismatch, skipOffstage: false),
      findsOneWidget,
    );
  });
}
