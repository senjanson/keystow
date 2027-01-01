import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OffsetLayer;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/platform/autofill_status_service.dart';
import 'package:password_vault/core/platform/screen_security_service.dart';
import 'package:password_vault/core/router/main_shell.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/core/theme/glass.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/settings/data/auto_backup_service.dart';
import 'package:password_vault/features/settings/data/cloud_backup_service.dart';
import 'package:password_vault/features/settings/data/vault_id.dart';
import 'package:password_vault/features/settings/presentation/appearance_screen.dart';
import 'package:password_vault/features/settings/presentation/backup_restore_flow.dart';
import 'package:password_vault/features/settings/presentation/import_progress_dialog.dart';
import 'package:password_vault/features/settings/presentation/settings_duo.dart';
import 'package:password_vault/features/settings/presentation/settings_screen.dart';
import 'package:password_vault/features/settings/presentation/settings_widgets.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';
import 'package:password_vault/core/crypto/key_derivation.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/settings/data/backup_service.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

import '../../../support/biometrics.dart';
import '../../../support/duo.dart';
import '../../../support/shot.dart';

class _Session extends SessionManager {
  final AppDatabase? db;
  _Session(this.db);

  @override
  VaultStatus get status =>
      db == null ? VaultStatus.uninitialized : VaultStatus.unlocked;

  @override
  AppDatabase? get database => db;

  @override
  Uint8List? get fieldKey => Uint8List.fromList(List<int>.filled(32, 5));

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasBiometricKey() async => true;
}

class _Picker extends FilePicker {
  final Uint8List bytes;
  _Picker(this.bytes);

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async =>
      FilePickerResult([
        PlatformFile(name: 'a.pvbak', size: bytes.length, bytes: bytes),
      ]);

  @override
  Future<bool?> clearTemporaryFiles() async => true;
}

/// 设置页和它的二级页在 iPhone Duo 各形态下的样子，以及折叠时不丢东西。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadAppFonts);

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
  const packageInfo = MethodChannel('dev.fluttercommunity.plus/package_info');
  const localAuth = MethodChannel('plugins.flutter.io/local_auth');

  late Directory tmp;
  late AppDatabase db;

  setUp(() async {
    mockAndroidBiometrics();
    AutoBackupService.debugIsMacOverride = false;
    tmp = Directory.systemTemp.createTempSync('settings_duo');
    final backups = Directory('${tmp.path}/PasswordVault Backups')
      ..createSync();
    for (final (time, vault) in [
      ('2026-12-22T09-42', '0123456789ab'),
      ('2026-12-21T21-15', '0123456789ab'),
      ('2026-08-02T18-30', 'ba9876543210'),
    ]) {
      File('${backups.path}/pv_auto_u$time-00-000-0001_$vault.pvbak')
          .writeAsBytesSync(Uint8List(47104));
    }
    SharedPreferences.setMockInitialValues({
      'auto_backup_directory': backups.path,
      'backup_local_last_success': 1785000000000,
    });
    messenger
      ..setMockMethodCallHandler(pathProvider, (_) async => tmp.path)
      ..setMockMethodCallHandler(
        packageInfo,
        (_) async => <String, dynamic>{
          'appName': 'Keystow',
          'packageName': 'x',
          'version': '1.0.0',
          'buildNumber': '1',
        },
      )
      ..setMockMethodCallHandler(
        localAuth,
        (call) async => switch (call.method) {
          'getAvailableBiometrics' => <String>['face'],
          'isDeviceSupported' => true,
          _ => null,
        },
      );
    SettingsScreen.screenSecuritySupported = () => true;
    SettingsScreen.autofillSupported = () => true;
    CloudBackupService.debugGDriveAvailableOverride = true;
    CloudBackupService.debugICloudAvailableOverride = true;
    CloudBackupService.debugICloudUsableOverride = () async => false;
    db = AppDatabase(NativeDatabase.memory());
    await db.setSetting(vaultIdSettingKey, '0123456789ab');
  });

  tearDown(() async {
    AutoBackupService.debugIsMacOverride = null;
    for (final c in [pathProvider, packageInfo, localAuth]) {
      messenger.setMockMethodCallHandler(c, null);
    }
    SettingsScreen.screenSecuritySupported =
        () => ScreenSecurityService.isSupported;
    SettingsScreen.autofillSupported = () => AutofillStatusService.isSupported;
    CloudBackupService.debugGDriveAvailableOverride = null;
    CloudBackupService.debugICloudAvailableOverride = null;
    CloudBackupService.debugICloudUsableOverride = null;
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  final loc = lookupAppLocalizations(const Locale('zh'));

  Future<void> pump(
    WidgetTester tester,
    DuoPose pose, {
    bool dark = false,
    Locale locale = const Locale('zh'),
    double scale = 1,
    TextDirection direction = TextDirection.ltr,
  }) async {
    await setDuoPose(tester, pose);
    final router = GoRouter(
      initialLocation: '/settings',
      routes: [
        ShellRoute(
          builder: (_, __, child) => MainShell(child: child),
          routes: [
            GoRoute(
              path: '/settings',
              builder: (_, __) => const SettingsScreen(),
            ),
          ],
        ),
        for (final p in ['/health', '/categories', '/trash', '/restore'])
          GoRoute(path: p, builder: (_, __) => Text(p)),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionManagerProvider.overrideWithValue(_Session(db))],
        child: MaterialApp.router(
          routerConfig: router,
          debugShowCheckedModeBanner: false,
          theme: shotTheme(dark: dark),
          locale: locale,
          localizationsDelegates: shotLocalizations,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: Directionality(
              textDirection: shotDirection(direction),
              child: duoBuilder(context, child),
            ),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> pose(WidgetTester tester, DuoPose p,
      {double keyboard = 0}) async {
    await setDuoPose(tester, p, keyboard: keyboard);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }

  /// 真机上键盘是逐帧收下去的，弹窗跟着它走
  Future<void> hideKeyboard(WidgetTester tester, DuoPose p, double from) async {
    for (var h = from; h > 0; h -= 20) {
      await setDuoPose(tester, p, keyboard: h);
      await tester.pump(const Duration(milliseconds: 50));
    }
    await pose(tester, p);
  }

  Finder tabAt(int i) => find
      .byWidgetPredicate(
        (w) => w is GlassTapTarget && w.label.contains('\n'),
      )
      .at(i);
  Finder tab(SettingsGroup g) => tabAt(g.index);

  List<String> rowLabels(WidgetTester tester) => [
        for (final r
            in tester.widgetList<SettingsRow>(find.byType(SettingsRow)))
          [r.icon, r.label, r.subtitle, r.detail, r.switchValue].join('|'),
      ];

  testDuo('七种形态', (tester) async {
    for (final p in DuoPose.values) {
      await pump(tester, p);
      await saveShot(tester, 'dset_${p.name}');
      await tester.pumpWidget(const SizedBox());
    }
    await pump(tester, DuoPose.closed, dark: true);
    await saveShot(tester, 'dset_closed_dark');
  });

  testDuo('展开后逐组点一遍，设置项和长列表里的一样多', (tester) async {
    await pump(tester, DuoPose.closed);
    final all = rowLabels(tester);
    expect(all.length, greaterThan(18));

    await pose(tester, DuoPose.open);
    final seen = <String>[];
    for (final g in SettingsGroup.values) {
      await tester.tap(tab(g));
      await tester.pump();
      seen.addAll(rowLabels(tester));
      if (g == SettingsGroup.backup) {
        expect(find.text(loc.settingsRestoreFromBackup), findsOneWidget);
        expect(find.text(loc.settingsBackupLocalGroup), findsWidgets);
        expect(find.text(loc.settingsBackupCloudGroup), findsOneWidget);
      }
      await saveShot(tester, 'dset_group_${g.name}');
    }
    expect(seen, all);
  });

  testDuo('展开：深色、从右往左、英文大字', (tester) async {
    await pump(tester, DuoPose.open, dark: true);
    for (final g in SettingsGroup.values) {
      await tester.tap(tab(g));
      await tester.pump();
      await saveShot(tester, 'dset_dark_${g.name}');
    }
    await tester.pumpWidget(const SizedBox());
    await pump(tester, DuoPose.open, direction: TextDirection.rtl);
    await tester.tap(tab(SettingsGroup.backup));
    await tester.pump();
    await saveShot(tester, 'dset_rtl');
    await tester.pumpWidget(const SizedBox());
    await pump(tester, DuoPose.open, locale: const Locale('en'), scale: 1.3);
    await tester.tap(tab(SettingsGroup.security));
    await tester.pump();
    await saveShot(tester, 'dset_en_large');
  });

  testDuo('换形态时选中的组不变；展开时翻到正在看的那一组', (tester) async {
    bool selected(SettingsGroup g) =>
        tester.widget<GlassTapTarget>(tab(g)).selected!;

    await pump(tester, DuoPose.open);
    expect(selected(SettingsGroup.general), isTrue);
    for (final g in SettingsGroup.values.reversed) {
      await tester.tap(tab(g));
      await tester.pump();
      // 合上：长列表停在这一组
      await pose(tester, DuoPose.closed);
      final title = find.widgetWithText(GlassSectionTitle, g.label(loc));
      expect(title.hitTestable(), findsOneWidget, reason: g.name);
      for (final p in [DuoPose.closedWide, DuoPose.tall, DuoPose.laptop]) {
        await pose(tester, p);
      }
      await pose(tester, DuoPose.book);
      expect(selected(g), isTrue, reason: g.name);
    }

    // 单列里滚到别的组再展开
    await pose(tester, DuoPose.closed);
    double offset() => tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .pixels;
    await tester.ensureVisible(
      find.widgetWithText(GlassSectionTitle, loc.settingsSectionGeneral),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -330));
    await tester.pumpAndSettle();
    final before = offset();
    await pose(tester, DuoPose.open);
    final picked = SettingsGroup.values.singleWhere(selected);
    expect(picked, isNot(SettingsGroup.general));
    // 没换组就合上，回到原来的位置
    await pose(tester, DuoPose.closed);
    expect(offset(), before);
  });

  testDuo('外观页、导入与导出页：展开是封面加内容，折叠时留在这一页', (tester) async {
    await pump(tester, DuoPose.open);
    await tester.tap(find.widgetWithText(SettingsRow, loc.settingsAppearance));
    await tester.pumpAndSettle();
    for (final p in DuoPose.values) {
      await pose(tester, p);
      expect(find.text(loc.appearanceTitle).hitTestable(), findsOneWidget,
          reason: p.name);
      expect(find.text(loc.themeModeDark).hitTestable(), findsOneWidget,
          reason: p.name);
      await saveShot(tester, 'dset_look_${p.name}');
    }
    await pose(tester, DuoPose.open);
    await tester.tap(find.bySemanticsLabel(loc.vaultA11yBack));
    await tester.pumpAndSettle();
    expect(find.byType(AppearanceScreen), findsNothing);

    await tester.tap(tab(SettingsGroup.data));
    await tester.pump();
    await tester
        .tap(find.widgetWithText(SettingsRow, loc.settingsDataTransfer));
    await tester.pumpAndSettle();
    for (final p in DuoPose.values) {
      await pose(tester, p);
      for (final text in [
        loc.settingsExportEncryptedBackup,
        loc.settingsImportBackup,
        loc.settingsImportCsv,
      ]) {
        expect(find.text(text).hitTestable(), findsOneWidget,
            reason: '${p.name} $text');
      }
      for (final text in [loc.settingsExportCsv, loc.settingsExportJson]) {
        await tester.scrollUntilVisible(
          find.text(text),
          120,
          scrollable: find
              .ancestor(
                of: find.text(loc.settingsImportCsv, skipOffstage: false),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(find.text(text), findsOneWidget, reason: '${p.name} $text');
      }
      await tester.drag(find.text(loc.settingsExportCsv), const Offset(0, 900));
      await tester.pumpAndSettle();
      await saveShot(tester, 'dset_transfer_${p.name}');
    }
  });

  testDuo('二级页深色', (tester) async {
    await pump(tester, DuoPose.open, dark: true);
    await tester.tap(find.widgetWithText(SettingsRow, loc.settingsAppearance));
    await tester.pumpAndSettle();
    await saveShot(tester, 'dset_look_dark');
    await tester.tap(find.bySemanticsLabel(loc.vaultA11yBack));
    await tester.pumpAndSettle();
    await tester.tap(tab(SettingsGroup.data));
    await tester.pump();
    await tester
        .tap(find.widgetWithText(SettingsRow, loc.settingsDataTransfer));
    await tester.pumpAndSettle();
    await saveShot(tester, 'dset_transfer_dark');
  });

  testDuo('备份进行到一半折叠：不中断、不重复触发', (tester) async {
    await pump(tester, DuoPose.open);
    await tester.tap(tab(SettingsGroup.backup));
    await tester.pump();
    final dir = Directory('${tmp.path}/PasswordVault Backups');
    final before = dir.listSync().length;
    await tester.tap(find.text(loc.settingsBackupNow));
    await tester.pump();
    for (final p in [DuoPose.closed, DuoPose.tall, DuoPose.open]) {
      await setDuoPose(tester, p);
      expect(find.text(loc.settingsBackupInProgress), findsOneWidget,
          reason: p.name);
      await tester.tap(find.text(loc.settingsBackupInProgress),
          warnIfMissed: false);
      await tester.pump();
    }
    for (var i = 0; i < 100; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      if (find.text(loc.settingsBackupNow).evaluate().isNotEmpty) break;
    }
    expect(find.text(loc.settingsBackupNow), findsOneWidget);
    expect(dir.listSync().length, lessThanOrEqualTo(before + 1));
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  // 键盘高度按系统键盘估的，偏高一点更严
  const keyboards = {
    DuoPose.closed: 300.0,
    DuoPose.closedWide: 230.0,
    DuoPose.closedFlipped: 230.0,
    DuoPose.open: 330.0,
    DuoPose.book: 330.0,
    DuoPose.tall: 350.0,
    DuoPose.laptop: 350.0,
  };

  testDuo('修改主密码填到一半换形态，内容还在，输入框和按钮都点得到', (tester) async {
    await pump(tester, DuoPose.closed);
    final change = find.text(loc.settingsChangeMasterPassword);
    await tester.ensureVisible(change);
    await tester.pumpAndSettle();
    await tester.tap(change);
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'old-password');
    await tester.enterText(fields.at(1), 'Abcd-1234-xyz!');
    for (final p in DuoPose.values) {
      for (final keyboard in [0.0, keyboards[p]!]) {
        await pose(tester, p, keyboard: keyboard);
        final reason = '${p.name} $keyboard';
        expect(tester.takeException(), isNull, reason: reason);
        expect(find.text('old-password'), findsOneWidget, reason: reason);
        expect(find.text('Abcd-1234-xyz!'), findsOneWidget, reason: reason);
        expect(find.text(loc.commonConfirm).hitTestable(), findsOneWidget,
            reason: reason);
        for (var i = 0; i < 3; i++) {
          await tester.ensureVisible(fields.at(i));
          await tester.pump(const Duration(milliseconds: 300));
          expect(fields.at(i).hitTestable(), findsOneWidget,
              reason: '$reason 第 $i 个输入框');
        }
        await saveShot(
            tester, 'dset_pwd_${p.name}${keyboard > 0 ? '_kb' : ''}');
      }
      await hideKeyboard(tester, p, keyboards[p]!);
    }
  });

  testDuo('自动锁定的选择弹层在各形态都能选到最后一项', (tester) async {
    await pump(tester, DuoPose.open);
    await tester.tap(tab(SettingsGroup.security));
    await tester.pump();
    await tester.tap(find.widgetWithText(SettingsRow, loc.settingsAutoLock));
    await tester.pumpAndSettle();
    for (final p in DuoPose.values) {
      await pose(tester, p);
      final last = find.text(loc.settingsTimeoutNever);
      await tester.ensureVisible(last);
      await tester.pumpAndSettle();
      expect(last.hitTestable(), findsOneWidget, reason: p.name);
      await saveShot(tester, 'dset_lock_${p.name}');
    }
    await tester.tap(find.text(loc.settingsTimeoutNever));
    await settle(tester);
    await tester.pumpAndSettle();
    expect(find.text(loc.settingsTimeoutNever), findsOneWidget);
  });

  testDuo('要密码的弹窗、进度框在各形态不溢出', (tester) async {
    await pump(tester, DuoPose.closedWide);
    final context = tester.element(find.byType(SettingsScreen));
    final keyFile = ValueNotifier<PickedKeyFile?>(
      (name: 'my-vault-2026.keyx', bytes: Uint8List(1)),
    );
    showDialog<String>(
      context: context,
      builder: (_) => BackupPasswordDialog(
        title: loc.settingsImportFilePasswordKeePass,
        error: loc.settingsImportKeePassWrongPassword,
        keyFile: keyFile,
        onPickKeyFile: () async {},
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'typed');
    for (final p in DuoPose.values) {
      for (final keyboard in [0.0, keyboards[p]!]) {
        await pose(tester, p, keyboard: keyboard);
        final reason = '${p.name} $keyboard';
        expect(tester.takeException(), isNull, reason: reason);
        expect(find.text('typed'), findsOneWidget, reason: reason);
        expect(find.byType(TextField).hitTestable(), findsOneWidget,
            reason: reason);
        expect(find.text(loc.settingsImportOk).hitTestable(), findsOneWidget,
            reason: reason);
        await saveShot(
            tester, 'dset_file_${p.name}${keyboard > 0 ? '_kb' : ''}');
      }
      await hideKeyboard(tester, p, keyboards[p]!);
    }
    Navigator.of(context, rootNavigator: true).pop();
    await tester.pumpAndSettle();

    final close = showImportProgressDialog(
      context,
      loc,
      progress: ValueNotifier((3, 10)),
    );
    await tester.pump();
    for (final p in DuoPose.values) {
      await pose(tester, p);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(tester.takeException(), isNull, reason: p.name);
    }
    close();
    await tester.pump(const Duration(milliseconds: 400));
  });

  testDuo('从文件恢复：每一步折叠都不中断，弹窗的按钮都点得到', (tester) async {
    FilePicker.platform = _Picker((await tester.runAsync(_makeBackup))!);
    await pump(tester, DuoPose.open);
    await tester.tap(tab(SettingsGroup.data));
    await tester.pump();
    await tester
        .tap(find.widgetWithText(SettingsRow, loc.settingsDataTransfer));
    await tester.pumpAndSettle();

    // 明文导出前的警告
    await tester.tap(find.text(loc.settingsExportJson));
    await tester.pumpAndSettle();
    for (final p in DuoPose.values) {
      await pose(tester, p);
      expect(
          find.text(loc.settingsExportCsvConfirm).hitTestable(), findsOneWidget,
          reason: p.name);
      await saveShot(tester, 'dset_confirm_${p.name}');
    }
    await pose(tester, DuoPose.open);
    await tester.tap(find.text(loc.commonCancel));
    await tester.pumpAndSettle();

    await tester.tap(find.text(loc.settingsImportBackup));
    await _waitFor(tester, find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), _password);
    await pose(tester, DuoPose.closed);
    await tester.tap(find.text(loc.settingsImportOk));
    // 正在解密时折叠
    await tester.pump(const Duration(milliseconds: 400));
    await pose(tester, DuoPose.open);
    await pose(tester, DuoPose.closedWide);
    await _waitFor(tester, find.text(loc.settingsImportModeTitle));
    await tester.pumpAndSettle();
    for (final p in DuoPose.values) {
      await pose(tester, p);
      for (final text in [
        loc.settingsImportModeAppend,
        loc.settingsImportModeOverwrite,
        loc.commonCancel,
      ]) {
        expect(find.text(text).hitTestable(), findsOneWidget,
            reason: '${p.name} $text');
      }
      await saveShot(tester, 'dset_mode_${p.name}');
    }
    await tester.tap(find.text(loc.commonCancel));
    await tester.pumpAndSettle();
  });

  testDuo('开源许可页在各形态能打开', (tester) async {
    await pump(tester, DuoPose.open);
    await tester.tap(tab(SettingsGroup.about));
    await tester.pump();
    await tester.tap(find.text(loc.settingsLicenses));
    await settle(tester);
    await settle(tester);
    for (final p in DuoPose.values) {
      await pose(tester, p);
      expect(tester.takeException(), isNull, reason: p.name);
    }
    await pose(tester, DuoPose.open);
    await _capture(tester, 'dset_license_open');
    // 展开时正文也只在右页
    await tester.tap(find.text('Figtree'));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('Figtree').last).left,
      greaterThan(DuoPose.open.size.width / 2),
    );
    await _capture(tester, 'dset_license_detail');
    await pose(tester, DuoPose.tall);
    await _capture(tester, 'dset_license_tall');
  });
}

/// 开源许可页是系统自带的页面，不查译文，只存图看一眼
Future<void> _capture(WidgetTester tester, String name) async {
  final dir = Platform.environment['SHOT_DIR'];
  if (dir == null) return;
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & tester.view.physicalSize);
    final data = await image.toByteData(format: ImageByteFormat.png);
    File('$dir/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

const _password = 'backup-password';

Future<Uint8List> _makeBackup() async {
  const salt = 'MDEyMzQ1Njc4OWFiY2RlZg==';
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('vault_salt', salt);
  final keys = await KeyDerivationService.deriveKeys(
    password: _password,
    saltBase64: salt,
  );
  final db = AppDatabase(NativeDatabase.memory());
  final repo = VaultRepository(db: db, fieldKey: keys.fieldKey);
  await repo.create(
    const VaultItemModel(
      id: 'a',
      type: VaultItemType.secureNote,
      title: 'Note',
      isFavorite: false,
      createdAt: 1,
      updatedAt: 1,
      useCount: 0,
    ),
    '{"notes":"x"}',
  );
  final bytes = await BackupService.generateBackupBytes(
    repo,
    CategoryRepository(db: db),
    keys.fieldKey,
  );
  await db.close();
  return bytes;
}

Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(finder, findsOneWidget);
}
