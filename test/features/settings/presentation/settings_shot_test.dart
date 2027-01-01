import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/crypto/key_derivation.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/platform/autofill_status_service.dart';
import 'package:password_vault/core/platform/screen_security_service.dart';
import 'package:password_vault/core/security/biometric_service.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/core/theme/glass_dialog.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/settings/data/auto_backup_service.dart';
import 'package:password_vault/features/settings/data/backup_service.dart';
import 'package:password_vault/features/settings/data/cloud_backup_service.dart';
import 'package:password_vault/features/settings/data/vault_id.dart';
import 'package:password_vault/features/settings/presentation/backup_restore_flow.dart';
import 'package:password_vault/features/settings/presentation/import_progress_dialog.dart';
import 'package:password_vault/features/settings/presentation/restore_screen.dart';
import 'package:password_vault/features/settings/presentation/settings_screen.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/biometrics.dart';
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
  Future<bool> hasBiometricKey() async =>
      !await BiometricService.isWeakFaceOnly();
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

/// 截图的几种环境：名字后缀、深色、语言、字号、宽度、方向。
const _variants = [
  ('light', false, Locale('zh'), 1.0, 402.0, TextDirection.ltr),
  ('dark', true, Locale('zh'), 1.0, 402.0, TextDirection.ltr),
  ('en_large', false, Locale('en'), 1.3, 375.0, TextDirection.ltr),
  ('rtl', false, Locale('zh'), 1.0, 402.0, TextDirection.rtl),
];

/// 设置和恢复相关页面的截图；不设 SHOT_DIR 时只检查不溢出、关键内容都在。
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
    tmp = Directory.systemTemp.createTempSync('settings_shot');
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

  for (final (name, dark, locale, scale, width, direction) in _variants) {
    final loc = lookupAppLocalizations(locale);

    Future<void> pump(WidgetTester tester, Widget home, {bool vault = true}) {
      useDesignScreen(tester, size: Size(width, width == 402 ? 874 : 812));
      return tester.pumpWidget(
        ProviderScope(
          overrides: [
            sessionManagerProvider.overrideWithValue(
              _Session(vault ? db : null),
            ),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: shotTheme(dark: dark),
            locale: locale,
            localizationsDelegates: shotLocalizations,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: Directionality(
                  textDirection: shotDirection(direction), child: child!),
            ),
            home: home,
          ),
        ),
      );
    }

    Future<void> shot(WidgetTester tester, String page) async {
      expect(tester.takeException(), isNull);
      await saveShot(tester, 'settings_${page}_$name');
    }

    group(name, () {
      testWidgets('设置页上半、下半', (tester) async {
        await pump(tester, const SettingsScreen());
        await settle(tester);
        expect(find.text(loc.settingsBiometricUnlock), findsOneWidget);
        await shot(tester, 'top');

        final list = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.text(loc.desktopSectionBackup),
          200,
          scrollable: list,
        );
        await Scrollable.ensureVisible(
          tester.element(find.text(loc.desktopSectionBackup)),
          alignment: .1,
        );
        await tester.pumpAndSettle();
        await shot(tester, 'middle');
        await tester.drag(list, const Offset(0, -3000));
        await tester.pumpAndSettle();
        expect(find.text(loc.settingsLicenses).hitTestable(), findsOneWidget);
        await shot(tester, 'bottom');
      });

      testWidgets('只录入了低等级的人脸', (tester) async {
        mockAndroidBiometrics(level: 'WEAK_ONLY');
        await pump(tester, const SettingsScreen());
        await settle(tester);
        expect(find.text(loc.settingsBiometricWeakFace), findsOneWidget);
        await shot(tester, 'weak_face');
      });

      testWidgets('自动锁定、语言、修改主密码', (tester) async {
        await pump(tester, const SettingsScreen());
        await settle(tester);
        await tester.tap(find.text(loc.settingsAutoLock));
        await tester.pumpAndSettle();
        expect(
            find.text(loc.settingsTimeoutNever).hitTestable(), findsOneWidget);
        await shot(tester, 'autolock');
        await tester.tap(find.text(loc.settingsTimeoutNever));
        await settle(tester);
        await tester.pumpAndSettle();

        await tester.tap(find.text(loc.settingsLanguageTitle));
        await tester.pumpAndSettle();
        await shot(tester, 'language');
        Navigator.of(tester.element(find.text(loc.localeChooseDialogTitle)))
            .pop();
        await tester.pumpAndSettle();

        final change = find.text(loc.settingsChangeMasterPassword);
        await tester.ensureVisible(change);
        await tester.pumpAndSettle();
        await tester.tap(change);
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).at(1), 'Abcd-1234-xyz!');
        await tester.pump();
        await shot(tester, 'change_password');

        // 键盘弹起
        tester.view.viewInsets = const FakeViewPadding(bottom: 336 * 2);
        await tester.pumpAndSettle();
        expect(find.text(loc.commonConfirm).hitTestable(), findsOneWidget);
        await shot(tester, 'change_password_keyboard');
        tester.view.resetViewInsets();
      });

      testWidgets('导入与导出', (tester) async {
        await pump(tester, const SettingsScreen());
        await settle(tester);
        final entry = find.text(loc.settingsDataTransfer);
        await tester.scrollUntilVisible(
          entry,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(entry);
        await tester.pump();
        await tester.tap(entry);
        await tester.pumpAndSettle();
        await shot(tester, 'transfer');
      });

      testWidgets('恢复列表', (tester) async {
        await pump(tester, const RestoreScreen());
        await settle(tester);
        expect(find.textContaining(loc.restoreOtherVault), findsOneWidget);
        // 返回、标题、来源名和行各读各的，不合并成一项
        for (final label in [
          loc.vaultA11yBack,
          loc.restoreTitle,
          'Google Drive',
          loc.restoreGoogleSignIn,
        ]) {
          expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
        }
        await shot(tester, 'restore');
      });

      testWidgets('恢复页登录了别的 Google 账号，问要不要以后也备份到它', (tester) async {
        SharedPreferences.setMockInitialValues({
          'cloud_gdrive_enabled': true,
          'cloud_gdrive_account': '1',
          'cloud_gdrive_issue': 'signInRequired',
        });
        const google = MethodChannel('plugins.flutter.io/google_sign_in');
        messenger.setMockMethodCallHandler(
          google,
          (call) async => switch (call.method) {
            'signIn' => {'email': 'alexandra.w@example.com', 'id': '2'},
            'requestScopes' => true,
            _ => null,
          },
        );
        CloudBackupService.debugResetGoogleSignIn();
        addTearDown(() {
          messenger.setMockMethodCallHandler(google, null);
          CloudBackupService.debugResetGoogleSignIn();
        });
        await pump(tester, const RestoreScreen());
        await settle(tester);
        final signIn = find.text(loc.restoreTapToSignIn);
        await tester.ensureVisible(signIn);
        await tester.pumpAndSettle();
        await tester.tap(signIn);
        await settle(tester);
        expect(find.byType(GlassDialog), findsOneWidget);
        await shot(tester, 'restore_switch_account');
        // 离开页面时要登出，等它做完
        await tester.pumpWidget(const SizedBox());
        await settle(tester);
        AutoBackupService.cancelPendingBackup();
      });

      testWidgets('导入丢了通行密钥的说明', (tester) async {
        FilePicker.platform = _Picker(
          utf8.encode(jsonEncode({
            'encrypted': false,
            'items': [
              for (var i = 0; i < 2; i++)
                {
                  'type': 1,
                  'name': 'item $i',
                  'login': {
                    'username': 'me',
                    'fido2Credentials': [
                      {'credentialId': 'x'},
                    ],
                  },
                },
            ],
          })),
        );
        await pump(tester, const SettingsScreen());
        await settle(tester);
        final entry = find.text(loc.settingsDataTransfer);
        await tester.scrollUntilVisible(
          entry,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(entry);
        await tester.pump();
        await tester.tap(entry);
        await tester.pumpAndSettle();
        await tester.tap(find.text(loc.settingsImportCsv));
        final lost = find.byType(GlassDialog);
        for (var i = 0; i < 40 && lost.evaluate().isEmpty; i++) {
          await settle(tester);
        }
        await tester.pumpAndSettle();
        expect(lost, findsOneWidget);
        await shot(tester, 'import_lost');
        AutoBackupService.cancelPendingBackup();
      });

      testWidgets('还没有密码库时的恢复页', (tester) async {
        await pump(tester, const RestoreScreen(), vault: false);
        await tester.pump();
        expect(find.bySemanticsLabel(loc.vaultA11yBack), findsOneWidget);
        await shot(tester, 'restore_no_vault');
      });

      testWidgets('文件密码框和导入进度框', (tester) async {
        await pump(tester, const Scaffold(body: SizedBox.expand()));
        final context = tester.element(find.byType(Scaffold));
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
        await shot(tester, 'file_password');
        Navigator.of(context).pop();
        await tester.pumpAndSettle();

        final close = showImportProgressDialog(
          context,
          loc,
          progress: ValueNotifier((3, 10)),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await shot(tester, 'progress');
        close();
        await tester.pump(const Duration(milliseconds: 400));

        final closeReading =
            showImportProgressDialog(context, loc, onCancel: () {});
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await shot(tester, 'progress_cancel');
        closeReading();
        await tester.pump(const Duration(milliseconds: 400));
      });

      testWidgets('Mac 上备份文件夹打不开', (tester) async {
        const channel = MethodChannel('com.sen.password_vault/backup_storage');
        AutoBackupService.debugIsMacOverride = true;
        messenger.setMockMethodCallHandler(channel, (_) async => null);
        addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
        await pump(tester, const SettingsScreen());
        await settle(tester);
        final banner = find.text(loc.settingsBannerBackupDirLost);
        await tester.scrollUntilVisible(
          banner,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await Scrollable.ensureVisible(tester.element(banner), alignment: .3);
        await tester.pumpAndSettle();
        await shot(tester, 'backup_dir_lost');
      });

      testWidgets('选择导入方式', (tester) async {
        final bytes = (await tester.runAsync(_makeBackup))!;
        FilePicker.platform = _Picker(bytes);
        await pump(tester, const RestoreScreen());
        await settle(tester);
        await tester.tap(find.text(loc.restorePickFile));
        await _waitFor(tester, find.byType(TextField));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), _password);
        await tester.tap(find.text(loc.settingsImportOk));
        await _waitFor(tester, find.text(loc.settingsImportModeTitle));
        await tester.pumpAndSettle();
        await shot(tester, 'import_mode');
      });
    });
  }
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
