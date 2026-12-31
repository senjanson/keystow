import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/settings/data/auto_backup_service.dart';
import 'package:password_vault/features/settings/data/vault_id.dart';
import 'package:password_vault/features/settings/presentation/restore_screen.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/duo.dart';
import '../../../support/shot.dart';

class _Manager extends SessionManager {
  final AppDatabase db;
  final bool unlocked;
  _Manager(this.db, {required this.unlocked});

  @override
  VaultStatus get status =>
      unlocked ? VaultStatus.unlocked : VaultStatus.uninitialized;

  @override
  AppDatabase? get database => unlocked ? db : null;

  @override
  Future<void> initialize() async {}
}

/// iPhone Duo 各形态的恢复页。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadAppFonts);
  final zh = lookupAppLocalizations(const Locale('zh'));
  const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late Directory tmp;
  late Directory backupDir;
  late AppDatabase db;

  setUp(() async {
    AutoBackupService.debugIsMacOverride = false;
    tmp = Directory.systemTemp.createTempSync('restore_duo_test');
    backupDir = Directory('${tmp.path}/backups')..createSync();
    SharedPreferences.setMockInitialValues({
      'auto_backup_directory': backupDir.path,
    });
    messenger.setMockMethodCallHandler(pathProvider, (_) async => tmp.path);
    db = AppDatabase(NativeDatabase.memory());
  });
  tearDown(() async {
    AutoBackupService.debugIsMacOverride = null;
    messenger.setMockMethodCallHandler(pathProvider, null);
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  Future<void> pump(
    WidgetTester tester,
    DuoPose pose, {
    int files = 5,
    bool unlocked = true,
    bool dark = false,
    double textScale = 1,
  }) async {
    await setDuoPose(tester, pose);
    await tester.runAsync(() async {
      await db.setSetting(vaultIdSettingKey, '0123456789ab');
      for (var i = 0; i < files; i++) {
        final day = '${i + 1}'.padLeft(2, '0');
        final id = i.isEven ? '0123456789ab' : 'ba9876543210';
        File('${backupDir.path}/'
                'pv_auto_u2026-11-${day}T08-00-00-000-0001_$id.pvbak')
            .writeAsStringSync('x' * 4000);
      }
    });
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          sessionManagerProvider
              .overrideWithValue(_Manager(db, unlocked: unlocked)),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: shotTheme(dark: dark),
          locale: const Locale('zh'),
          localizationsDelegates: shotLocalizations,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: Directionality(
              textDirection: shotDirection(Directionality.of(context)),
              child: duoBuilder(context, child),
            ),
          ),
          home: const RestoreScreen(),
        ),
      ),
    );
    for (var i = 0; i < 60; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      if (!unlocked ||
          find.textContaining(zh.restoreThisVault).evaluate().isNotEmpty) {
        break;
      }
    }
    await tester.pump();
    expect(tester.takeException(), isNull, reason: pose.name);
  }

  for (final (pose, dark) in [
    for (final p in DuoPose.values) (p, false),
    (DuoPose.open, true),
    (DuoPose.closed, true),
  ]) {
    final tag = '${dark ? 'dark_' : ''}${pose.name}';
    testDuo('恢复页 $tag', (tester) async {
      await pump(tester, pose, dark: dark);
      expect(find.text(zh.restoreSectionLocal), findsOneWidget);
      final pick = tester.getRect(find.text(zh.restorePickFile));
      expect(pick.bottom, lessThanOrEqualTo(pose.size.height));
      for (final c in [...pose.covered, if (pose.fold != null) pose.fold!]) {
        expect(pick.overlaps(c), isFalse);
      }
      await saveShot(tester, 'auth_restore_$tag');
    });
  }

  testDuo('还没有密码库', (tester) async {
    for (final pose in DuoPose.values) {
      await pump(tester, pose, unlocked: false);
      expect(find.text(zh.restoreNoVaultAction).hitTestable(), findsOneWidget);
      if (pose == DuoPose.open || pose == DuoPose.closedWide) {
        await saveShot(tester, 'auth_restore_novault_${pose.name}');
      }
    }
  });

  testDuo('大字号不溢出', (tester) async {
    for (final pose in DuoPose.values) {
      await pump(tester, pose, textScale: 1.6);
    }
  });

  testDuo('换遍所有形态：列表不重新加载，滚动位置还在', (tester) async {
    await pump(tester, DuoPose.closed, files: 24);
    final position =
        tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    position.jumpTo(700);
    await tester.pump();
    // 重新加载的话会读到空目录，条目就没了
    await tester.runAsync(() async {
      for (final f in backupDir.listSync()) {
        f.deleteSync();
      }
    });
    double offset() => tester
        .stateList<ScrollableState>(find.byType(Scrollable))
        .last
        .position
        .pixels;
    for (final pose in [...DuoPose.values, DuoPose.closed]) {
      await setDuoPose(tester, pose);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull, reason: pose.name);
      expect(offset(), greaterThan(350), reason: pose.name);
      expect(find.text(zh.restoreEmpty), findsNothing, reason: pose.name);
    }
    expect(offset(), moreOrLessEquals(700, epsilon: 1));
  });
}
