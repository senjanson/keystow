import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/features/settings/data/app_links.dart';
import 'package:password_vault/core/crypto/key_derivation.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/platform/autofill_status_service.dart';
import 'package:password_vault/core/platform/screen_security_service.dart';
import 'package:password_vault/core/router/main_shell.dart';
import 'package:password_vault/core/security/auto_lock_hold.dart';
import 'package:password_vault/core/security/post_unlock_notice.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/core/theme/app_theme.dart';
import 'package:password_vault/core/theme/glass.dart';
import 'package:password_vault/core/theme/keywall_skin.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/settings/data/auto_backup_service.dart';
import 'package:password_vault/features/settings/data/backup_service.dart';
import 'package:password_vault/features/settings/data/backup_status.dart';
import 'package:password_vault/features/settings/data/cloud_backup_service.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/settings/presentation/appearance_screen.dart';
import 'package:password_vault/features/settings/presentation/settings_duo.dart';
import 'package:password_vault/features/settings/presentation/settings_screen.dart';
import 'package:password_vault/features/settings/presentation/settings_widgets.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/biometrics.dart';

const _pathProvider = MethodChannel('plugins.flutter.io/path_provider');
const _packageInfo = MethodChannel('dev.fluttercommunity.plus/package_info');
const _share = MethodChannel('dev.fluttercommunity.plus/share');
const _googleSignIn = MethodChannel('plugins.flutter.io/google_sign_in');

class _UnlockedManager extends SessionManager {
  final AppDatabase db;
  final Uint8List key = Uint8List.fromList(List<int>.filled(32, 5));
  Completer<void>? changePassword;
  bool biometricKey = false;
  bool locked = false;
  final lockChanges = ValueNotifier(0);
  int disableBiometricsCalls = 0;

  _UnlockedManager(this.db);

  @override
  Listenable get changes => lockChanges;

  @override
  Future<bool> hasBiometricKey() async => biometricKey;

  @override
  Future<void> disableBiometrics() async {
    disableBiometricsCalls++;
    biometricKey = false;
  }

  @override
  VaultStatus get status => VaultStatus.unlocked;

  @override
  AppDatabase? get database => locked ? null : db;

  @override
  Uint8List? get fieldKey => key;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> changeMasterPassword(String oldPassword, String newPassword) =>
      changePassword?.future ?? Future.value();
}

class _FakeFilePicker extends FilePicker {
  final Uint8List bytes;
  int clearCalls = 0;
  int clearCallsWhenPicked = 0;

  _FakeFilePicker(this.bytes);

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
  }) async {
    clearCallsWhenPicked = clearCalls;
    if (pickError case final e?) throw e;
    return FilePickerResult([
      PlatformFile(name: 'export.csv', size: bytes.length, bytes: bytes),
    ]);
  }

  Exception? pickError;
  String? saveTo;
  void Function()? onSave;

  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async {
    onSave?.call();
    return saveTo;
  }

  @override
  Future<bool?> clearTemporaryFiles() async {
    clearCalls++;
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  // 测试字体的字符是方块，英文标签会被算宽而溢出，用中文更接近真实宽度
  final loc = lookupAppLocalizations(const Locale('zh'));

  late Directory tmp;
  late AppDatabase db;
  late _UnlockedManager manager;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('settings_screen_test');
    SharedPreferences.setMockInitialValues({'app_locale': 'zh'});
    messenger.setMockMethodCallHandler(_pathProvider, (_) async => tmp.path);
    messenger.setMockMethodCallHandler(_packageInfo, (_) async {
      return <String, dynamic>{
        'appName': 'x',
        'packageName': 'x',
        'version': '1',
        'buildNumber': '1',
      };
    });
    db = AppDatabase(NativeDatabase.memory());
    manager = _UnlockedManager(db);
    CloudBackupService.debugICloudAvailableOverride = true;
  });

  tearDown(() async {
    messenger.setMockMethodCallHandler(_pathProvider, null);
    messenger.setMockMethodCallHandler(_packageInfo, null);
    messenger.setMockMethodCallHandler(_googleSignIn, null);
    CloudBackupService.debugGDriveAvailableOverride = null;
    CloudBackupService.debugICloudAvailableOverride = null;
    CloudBackupService.debugResetGoogleSignIn();
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  Future<void> pumpSettings(
    WidgetTester tester, {
    AppSkin? skin,
    Size size = const Size(800, 2400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionManagerProvider.overrideWithValue(manager)],
        child: MaterialApp(
          theme: skin == null ? null : AppTheme.fromSkin(skin),
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }

  /// 导入导出四项在「导入与导出」二级页里，先点进去。
  Future<void> openDataTransfer(WidgetTester tester) async {
    await tester.tap(find.text(loc.settingsDataTransfer));
    await tester.pumpAndSettle();
    expect(find.text(loc.settingsDataTransfer), findsOneWidget);
  }

  /// 跑真实的异步（文件、isolate 里的密钥派生），直到 [finder] 出现。
  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 300; i++) {
      if (finder.evaluate().isNotEmpty) return;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    fail('没等到 $finder');
  }

  testWidgets('修改主密码提交后，系统返回键不能关掉对话框', (tester) async {
    await pumpSettings(tester);
    manager.changePassword = Completer<void>();

    await tester.tap(find.text(loc.settingsChangeMasterPassword));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'old-password');
    await tester.enterText(fields.at(1), 'new-password');
    await tester.enterText(fields.at(2), 'new-password');
    await tester.pump();
    await tester.tap(find.text(loc.commonConfirm));
    await tester.pump();

    // 提交中有转圈动画，不能用 pumpAndSettle；第一帧才开始计时退场动画
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.text(loc.settingsChangePwdCurrentLabel), findsOneWidget);

    manager.changePassword!.complete();
    await tester.pumpAndSettle();

    expect(find.text(loc.settingsChangePwdCurrentLabel), findsNothing);
    // 提醒旧备份仍要用旧密码（B9）
    expect(find.text(loc.settingsChangePwdSuccessOldBackups), findsOneWidget);
    // 改完密码会排一次自动备份，这里不需要它
    AutoBackupService.cancelPendingBackup();
  });

  testWidgets('修改主密码时输错太多次：弹窗里说明还要等多久', (tester) async {
    await pumpSettings(tester);
    manager.changePassword = Completer<void>();

    await tester.tap(find.text(loc.settingsChangeMasterPassword));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'wrong');
    await tester.enterText(fields.at(1), 'new-password');
    await tester.enterText(fields.at(2), 'new-password');
    await tester.pump();
    await tester.tap(find.text(loc.commonConfirm));
    await tester.pump();
    manager.changePassword!.completeError(
      const UnlockThrottledException(Duration(milliseconds: 29500)),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(loc.authLockThrottled(loc.authLockWaitSeconds(30))),
      findsOneWidget,
    );
  });

  testWidgets('还没提交时系统返回键可以关掉修改主密码对话框', (tester) async {
    await pumpSettings(tester);

    await tester.tap(find.text(loc.settingsChangeMasterPassword));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(loc.settingsChangePwdCurrentLabel), findsNothing);
  });

  testWidgets('导入 Bitwarden CSV 后清掉 file_picker 留在缓存里的明文副本', (tester) async {
    final picker = _FakeFilePicker(
      Uint8List.fromList(
        utf8.encode(
          'folder,favorite,type,name,notes,fields,reprompt,login_uri,'
          'login_username,login_password,login_totp\n'
          ',0,login,GitHub,,,0,,me,pw,',
        ),
      ),
    );
    FilePicker.platform = picker;
    await pumpSettings(tester);
    await openDataTransfer(tester);

    await tester.tap(find.text(loc.settingsImportCsv));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(picker.clearCallsWhenPicked, 0);
    expect(picker.clearCalls, 1);
    expect(await tester.runAsync(db.getAllVaultItems), hasLength(1));
    // 导入成功会排一次自动备份，这里不需要它
    AutoBackupService.cancelPendingBackup();
    await tester.pumpAndSettle();
  });

  testWidgets('最近一次备份失败时显示警告', (tester) async {
    SharedPreferences.setMockInitialValues({
      'app_locale': 'zh',
      'auto_backup_last_failed': true,
    });

    await pumpSettings(tester);

    expect(find.text(loc.settingsBannerLastBackupFailed('本地')), findsOneWidget);
  });

  testWidgets('备份正常时不显示失败警告', (tester) async {
    await pumpSettings(tester);

    expect(find.textContaining('最近一次备份失败'), findsNothing);
  });

  testWidgets('一个云成功一个失败：提示里只有失败的那个，成功时间各显示各的', (tester) async {
    SharedPreferences.setMockInitialValues({
      'app_locale': 'zh',
      'cloud_icloud_enabled': true,
      'cloud_gdrive_enabled': true,
      'cloud_gdrive_issue': 'quotaExceeded',
      'backup_local_last_success': 1000,
      'backup_cloud_last_success': 1000,
      'backup_gdrive_fail_count': 1,
    });
    messenger.setMockMethodCallHandler(
      _googleSignIn,
      (call) async => call.method == 'signInSilently'
          ? {'email': 'a@example.com', 'id': '1'}
          : null,
    );
    CloudBackupService.debugGDriveAvailableOverride = true;

    await pumpSettings(tester);
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }

    expect(
      find.text(loc.settingsBannerLastBackupFailed('Google Drive')),
      findsOneWidget,
    );
    expect(find.text(loc.settingsGDriveQuotaExceeded), findsOneWidget);
    expect(find.text(loc.settingsLastBackupICloud), findsOneWidget);
    expect(find.text(loc.settingsLastBackupGDrive), findsOneWidget);
    expect(find.text(loc.settingsLastBackupNever), findsOneWidget);
  });

  testWidgets('立即备份执行中禁用并显示加载态，完成后显示上次成功时间', (tester) async {
    await pumpSettings(tester);
    expect(find.text(loc.settingsLastBackupNever), findsOneWidget);

    await tester.tap(find.text(loc.settingsBackupNow));
    await tester.pump();

    expect(find.text(loc.settingsBackupInProgress), findsOneWidget);
    expect(find.text(loc.settingsBackupNow), findsNothing);
    // 执行中再点不会再排一次
    await tester.tap(find.text(loc.settingsBackupInProgress));
    await tester.pump();

    for (var i = 0; i < 100; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      if (find.text(loc.settingsBackupNow).evaluate().isNotEmpty) break;
    }
    // 状态 provider 收到通知后重新读一次
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }

    expect(find.text(loc.settingsBackupNow), findsOneWidget);
    expect(find.text(loc.settingsBackupSuccess), findsOneWidget);
    expect(find.text(loc.settingsLastBackupNever), findsNothing);
    final files = Directory('${tmp.path}/PasswordVault Backups')
        .listSync()
        .where((f) => f.path.endsWith('.pvbak'));
    expect(files, hasLength(1));
    await tester.pumpAndSettle(const Duration(seconds: 4));
  });

  testWidgets('备份正在跑时打开 iCloud，排在后面再备份一次', (tester) async {
    const channel = MethodChannel('com.sen.password_vault/backup_storage');
    SharedPreferences.setMockInitialValues({
      'app_locale': 'zh',
      'vault_salt': 'MDEyMzQ1Njc4OWFiY2RlZg==',
    });
    final written = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'iosICloudWriteBackup') {
        written.add((call.arguments as Map)['fileName'] as String);
        return true;
      }
      return null;
    });
    messenger.setMockMethodCallHandler(
      const MethodChannel('icloud_storage'),
      (_) async => [],
    );
    CloudBackupService.debugNativeICloudOverride = true;
    CloudBackupService.debugICloudUsableOverride = () async => true;
    addTearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
      messenger.setMockMethodCallHandler(
          const MethodChannel('icloud_storage'), null);
      CloudBackupService.debugNativeICloudOverride = null;
      CloudBackupService.debugICloudUsableOverride = null;
    });
    await pumpSettings(tester);

    // 第一次备份卡在取缓存目录这一步时，打开 iCloud
    final gate = Completer<void>();
    messenger.setMockMethodCallHandler(_pathProvider, (_) async {
      await gate.future;
      return tmp.path;
    });
    await tester.tap(find.text(loc.settingsBackupNow));
    await tester.pump();
    expect(find.text(loc.settingsBackupInProgress), findsOneWidget);
    final row = find.ancestor(
      of: find.text(loc.settingsICloudBackup),
      matching: find.byType(SettingsRow),
    );
    await tester
        .tap(find.descendant(of: row, matching: find.byType(GlassSwitch)));
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    gate.complete();
    for (var i = 0; i < 100 && written.isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }

    expect(written, hasLength(1));
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    expect(find.text(loc.settingsBackupNow), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 4));
  });

  testWidgets('Mac 上打不开备份文件夹时提示重新选', (tester) async {
    const channel = MethodChannel('com.sen.password_vault/backup_storage');
    SharedPreferences.setMockInitialValues({
      'app_locale': 'zh',
      'auto_backup_directory': '/Volumes/Gone',
      'auto_backup_last_failed': true,
    });
    AutoBackupService.debugIsMacOverride = true;
    messenger.setMockMethodCallHandler(channel, (_) async => null);
    addTearDown(() {
      AutoBackupService.debugIsMacOverride = null;
      messenger.setMockMethodCallHandler(channel, null);
    });

    await pumpSettings(tester);

    expect(find.text(loc.settingsBannerBackupDirLost), findsOneWidget);
    expect(find.textContaining('最近一次备份失败'), findsNothing);
  });

  testWidgets('电脑上保存窗口开着时密码库锁定了，不写出明文，解锁后说明', (tester) async {
    final target = File('${tmp.path}/out.csv');
    final picker = _FakeFilePicker(Uint8List(0))
      ..saveTo = target.path
      ..onSave = () => manager.locked = true;
    FilePicker.platform = picker;
    await pumpSettings(tester);
    await openDataTransfer(tester);

    await tester.tap(find.text(loc.settingsExportCsv));
    await tester.pumpAndSettle();
    await tester.tap(find.text(loc.settingsExportCsvConfirm));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SettingsScreen, skipOffstage: false)),
    );
    String? message() => container.read(postUnlockNoticeProvider)?.call(loc);
    for (var i = 0; i < 50 && message() == null; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }

    expect(target.existsSync(), isFalse);
    expect(message(), loc.settingsExportFailed(loc.shellLocked));
    await tester.pumpAndSettle(const Duration(seconds: 5));
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('恢复默认备份目录后，马上在那里备份一次', (tester) async {
    final custom = Directory('${tmp.path}/custom')..createSync();
    SharedPreferences.setMockInitialValues({
      'app_locale': 'zh',
      'auto_backup_directory': custom.path,
      'backup_local_last_success': 1000,
    });
    AutoBackupService.debugIsMacOverride = false;
    addTearDown(() => AutoBackupService.debugIsMacOverride = null);
    await pumpSettings(tester);

    await tester.tap(find.text(loc.settingsResetToDefaultFolder));
    await waitFor(
      tester,
      find.text(
        loc.settingsBackupAfterSetup(
          loc.settingsBackupDirClearedGeneric,
          loc.settingsBackupSuccess,
        ),
      ),
    );

    final files = Directory('${tmp.path}/PasswordVault Backups').listSync();
    expect(files.where((f) => f.path.endsWith('.pvbak')), hasLength(1));
    expect(custom.listSync(), isEmpty);
    await tester.pumpAndSettle(const Duration(seconds: 4));
  });

  for (final cloud in [true, false]) {
    testWidgets('iOS 停用本地备份，${cloud ? '还有 Drive 备份' : '没有云备份'}时说的话',
        (tester) async {
      const channel = MethodChannel('com.sen.password_vault/backup_storage');
      SharedPreferences.setMockInitialValues({
        'app_locale': 'zh',
        if (cloud) 'cloud_gdrive_enabled': true,
        if (cloud) 'cloud_gdrive_issue': 'offline',
      });
      var configured = true;
      messenger.setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'iosHasBackupDirectory':
            return configured;
          case 'iosGetBackupDirectoryDisplayName':
            return configured ? '备份' : null;
          case 'iosClearBackupDirectory':
            configured = false;
            return true;
        }
        return null;
      });
      messenger.setMockMethodCallHandler(_googleSignIn, (_) async => null);
      CloudBackupService.debugGDriveAvailableOverride = true;
      AutoBackupService.debugIsIosOverride = true;
      AutoBackupService.debugIsMacOverride = false;
      addTearDown(() {
        AutoBackupService.debugIsMacOverride = null;
        AutoBackupService.debugIsIosOverride = null;
        messenger.setMockMethodCallHandler(channel, null);
      });
      await pumpSettings(tester);

      // 界面上的平台判断按运行测试的电脑算，这一行写的还是“恢复默认”
      await waitFor(tester, find.text(loc.settingsResetToDefaultFolder));
      await tester.tap(find.text(loc.settingsResetToDefaultFolder));
      await tester.pumpAndSettle();
      expect(
        find.textContaining(loc.settingsIosStopLocalBackupNoCloud),
        cloud ? findsNothing : findsOneWidget,
      );
      await tester.tap(find.text(loc.settingsIosStopLocalBackupConfirm));
      await waitFor(
        tester,
        find.text(
          cloud
              ? loc.settingsIosLocalBackupStopped
              : loc.settingsBackupDirCleared,
        ),
      );
      expect(configured, isFalse);
      await tester.pumpAndSettle(const Duration(seconds: 4));
    });
  }

  group('iOS 备份目录', () {
    const channel = MethodChannel('com.sen.password_vault/backup_storage');
    late String dir;
    late Completer<bool> unavailable;

    setUp(() {
      dir = '旧目录';
      unavailable = Completer();
      messenger.setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'iosHasBackupDirectory':
            return true;
          case 'iosGetBackupDirectoryDisplayName':
            return dir;
          case 'iosIsBackupDirectoryUnavailable':
            return unavailable.future;
          case 'iosPickBackupDirectory':
            dir = '新目录';
            return {'displayName': dir};
          case 'iosWriteBackupFile':
            return true;
        }
        return null;
      });
      AutoBackupService.debugIsIosOverride = true;
      AutoBackupService.debugIsMacOverride = false;
    });
    tearDown(() {
      AutoBackupService.debugIsMacOverride = null;
      AutoBackupService.debugIsIosOverride = null;
      messenger.setMockMethodCallHandler(channel, null);
    });

    Future<void> pickNew(WidgetTester tester) async {
      await tester.tap(find.text('旧目录'));
      await waitFor(tester, find.text('新目录'));
      await waitFor(tester, find.byType(SnackBar));
      await tester.pumpAndSettle();
      await tester.pumpAndSettle(const Duration(seconds: 6));
    }

    testWidgets('打不开时重新选了一个，警告马上消失', (tester) async {
      unavailable.complete(true);
      await pumpSettings(tester);
      await waitFor(tester, find.text(loc.settingsBannerBackupDirLost));
      await pickNew(tester);
      expect(find.text(loc.settingsBannerBackupDirLost), findsNothing);
    });

    testWidgets('检查很慢时先显示目录名；等的时候选了新的，旧结果不能盖掉它', (tester) async {
      await pumpSettings(tester);
      await waitFor(tester, find.text('旧目录'));
      await pickNew(tester);
      unavailable.complete(true);
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      expect(find.text('新目录'), findsOneWidget);
      expect(find.text(loc.settingsBannerBackupDirLost), findsNothing);
    });
  });

  for (final (state, message) in [
    ('quotaExceeded', loc.settingsICloudQuotaExceeded),
    ('failed', loc.settingsICloudUploadFailed),
    ('uploaded', loc.settingsBackupUpToDate),
  ]) {
    testWidgets('内容没变时点立即备份，iCloud 是 $state 就照实说', (tester) async {
      const channel = MethodChannel('com.sen.password_vault/backup_storage');
      SharedPreferences.setMockInitialValues({
        'app_locale': 'zh',
        'cloud_icloud_enabled': true,
      });
      messenger.setMockMethodCallHandler(
        channel,
        (call) async => switch (call.method) {
          'iosICloudWriteBackup' => true,
          'iosICloudUploadState' => state,
          _ => null,
        },
      );
      messenger.setMockMethodCallHandler(
        const MethodChannel('icloud_storage'),
        (_) async => [],
      );
      CloudBackupService.debugNativeICloudOverride = true;
      CloudBackupService.debugICloudUsableOverride = () async => true;
      addTearDown(() {
        messenger.setMockMethodCallHandler(channel, null);
        messenger.setMockMethodCallHandler(
            const MethodChannel('icloud_storage'), null);
        CloudBackupService.debugNativeICloudOverride = null;
        CloudBackupService.debugICloudUsableOverride = null;
      });
      await pumpSettings(tester);

      await tester.tap(find.text(loc.settingsBackupNow));
      await waitFor(tester, find.text(loc.settingsBackupSuccess));
      // 提示条完全出来后才开始计时，等它消失，不然下一条要排队
      await tester.pumpAndSettle();
      await tester.pumpAndSettle(const Duration(seconds: 4));
      expect(find.byType(SnackBar), findsNothing);
      await tester.tap(find.text(loc.settingsBackupNow));
      final snack = find.descendant(
        of: find.byType(SnackBar),
        matching: find.text(message),
      );
      await waitFor(tester, snack);
      expect(snack, findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 4));
    });
  }

  testWidgets('选导入文件时出错，提示读取失败', (tester) async {
    FilePicker.platform = _FakeFilePicker(Uint8List(0))
      ..pickError = PlatformException(code: 'file_picker_error');
    await pumpSettings(tester);
    await openDataTransfer(tester);
    await tester.tap(find.text(loc.settingsImportCsv));
    await waitFor(tester, find.text(loc.settingsImportReadFileFailed));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle(const Duration(seconds: 4));
  });

  testWidgets('导入丢了通行密钥：弹窗说明，要点“完成”才关', (tester) async {
    FilePicker.platform = _FakeFilePicker(
      utf8.encode(jsonEncode({
        'encrypted': false,
        'items': [
          {
            'type': 1,
            'name': 'GitHub',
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
    await pumpSettings(tester);
    await openDataTransfer(tester);
    await tester.tap(find.text(loc.settingsImportCsv));
    await waitFor(tester, find.text(loc.settingsImportLostPasskeys(1)));
    await tester.pump(const Duration(seconds: 10));
    expect(
      find.text(loc.settingsImportBitwardenSuccess(1, '', '')),
      findsOneWidget,
    );
    await tester.tap(find.text(loc.commonDone));
    await tester.pumpAndSettle();
    expect(find.text(loc.settingsImportLostPasskeys(1)), findsNothing);
    AutoBackupService.cancelPendingBackup();
  });

  testWidgets('手机上分享明文时密码库锁定了：关掉分享面板，解锁后说明', (tester) async {
    const channel = MethodChannel('com.sen.password_vault/backup_storage');
    final native = <String>[];
    final sheet = Completer<Object?>();
    var opened = false;
    messenger.setMockMethodCallHandler(_share, (_) {
      opened = true;
      return sheet.future;
    });
    messenger.setMockMethodCallHandler(channel, (call) async {
      native.add(call.method);
      return true;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(_share, null);
      messenger.setMockMethodCallHandler(channel, null);
    });
    bool leftover() => tmp
        .listSync()
        .any((f) => f.path.contains('passwords_export_'));
    await pumpSettings(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SettingsScreen)),
    );
    await openDataTransfer(tester);
    await tester.tap(find.text(loc.settingsExportCsv));
    await tester.pumpAndSettle();
    await tester.tap(find.text(loc.settingsExportCsvConfirm));
    Future<void> until(bool Function() done) async {
      for (var i = 0; i < 100 && !done(); i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
      expect(done(), isTrue);
    }

    await until(() => opened);
    expect(leftover(), isTrue);

    manager.locked = true;
    manager.lockChanges.value++;
    await until(() => container.read(postUnlockNoticeProvider) != null);
    expect(native, contains('dismissShareSheet'));
    expect(leftover(), isFalse);
    expect(
      container.read(postUnlockNoticeProvider)!(loc),
      loc.settingsExportFailed(loc.shellLocked),
    );
    await tester.pumpAndSettle(const Duration(seconds: 4));
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('Google 登录已失效时不再显示“已连接”', (tester) async {
    SharedPreferences.setMockInitialValues({
      'app_locale': 'zh',
      'cloud_gdrive_enabled': true,
    });
    messenger.setMockMethodCallHandler(_googleSignIn, (_) async => null);
    // 测试跑在 macOS 上，那里不提供 Google Drive 入口
    CloudBackupService.debugGDriveAvailableOverride = true;

    await pumpSettings(tester);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();

    expect(find.text(loc.settingsGDriveConnected), findsNothing);
    expect(find.text(loc.settingsGDriveSessionExpired), findsOneWidget);
  });

  testWidgets('连不上 Google 时提示检查网络，不说登录失效', (tester) async {
    SharedPreferences.setMockInitialValues({
      'app_locale': 'zh',
      'cloud_gdrive_enabled': true,
    });
    messenger.setMockMethodCallHandler(
      _googleSignIn,
      (call) async => call.method == 'signInSilently'
          ? throw PlatformException(code: 'network_error')
          : null,
    );
    CloudBackupService.debugGDriveAvailableOverride = true;

    await pumpSettings(tester);
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }

    expect(find.text(loc.settingsGDriveOffline), findsOneWidget);
    expect(find.text(loc.settingsGDriveSessionExpired), findsNothing);
    expect(find.text(loc.settingsGDriveConnected), findsNothing);
  });

  testWidgets('停在设置页时自动备份有了结果，Google 那一行跟着更新', (tester) async {
    SharedPreferences.setMockInitialValues({
      'app_locale': 'zh',
      'cloud_gdrive_enabled': true,
      'cloud_gdrive_issue': 'offline',
    });
    messenger.setMockMethodCallHandler(
      _googleSignIn,
      (call) async => call.method == 'signInSilently'
          ? {'email': 'a@example.com', 'id': '1'}
          : null,
    );
    CloudBackupService.debugGDriveAvailableOverride = true;

    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
    }

    await pumpSettings(tester);
    await settle();
    expect(find.text(loc.settingsGDriveOffline), findsOneWidget);

    // 恢复联网后，自动备份在后台上传成功
    await tester.runAsync(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('cloud_gdrive_issue');
      await BackupStatusStore.record(
        BackupTarget.googleDrive,
        BackupTargetOutcome.success,
      );
    });
    await settle();
    expect(find.text(loc.settingsGDriveOffline), findsNothing);
    expect(find.text(loc.settingsGDriveConnected), findsOneWidget);

    // 反过来也一样：自动备份失败后不能还写着“已连接”
    await tester.runAsync(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cloud_gdrive_issue', 'offline');
      await BackupStatusStore.record(
        BackupTarget.googleDrive,
        BackupTargetOutcome.failed,
      );
    });
    await settle();
    expect(find.text(loc.settingsGDriveOffline), findsOneWidget);
    expect(find.text(loc.settingsGDriveConnected), findsNothing);
  });

  testWidgets('有说明文字的行，箭头和开关也靠右对齐', (tester) async {
    SharedPreferences.setMockInitialValues({
      'app_locale': 'zh',
      'cloud_gdrive_enabled': true,
    });
    messenger.setMockMethodCallHandler(
      _googleSignIn,
      (call) async => call.method == 'signInSilently'
          ? {'email': 'a@example.com', 'id': '1'}
          : null,
    );
    CloudBackupService.debugGDriveAvailableOverride = true;
    CloudBackupService.debugICloudUsableOverride = () async => true;
    addTearDown(() => CloudBackupService.debugICloudUsableOverride = null);

    await pumpSettings(tester);
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }

    expect(find.text(loc.settingsGDriveConnected), findsOneWidget);
    for (final type in [GlassSwitch, Icon]) {
      final rights = <double>{
        // “从备份恢复”是整块色块，箭头在块内缩进，不参与对齐
        for (final e in find
            .descendant(
              of: find.byType(SettingsRow),
              matching: find.byType(type),
            )
            .evaluate())
          if (type == GlassSwitch ||
              (e.widget as Icon).icon == Icons.chevron_right_rounded)
            tester.getTopRight(find.byWidget(e.widget)).dx.roundToDouble(),
      };
      expect(rights, hasLength(1), reason: '$type 的右边缘：$rights');
    }
  });

  testWidgets('iCloud 不能用时也显示这一行并说明原因，回到 App 后重新检查', (tester) async {
    var usable = false;
    CloudBackupService.debugICloudUsableOverride = () async => usable;
    addTearDown(() => CloudBackupService.debugICloudUsableOverride = null);

    await pumpSettings(tester);
    await tester.pumpAndSettle();
    expect(find.text(loc.settingsICloudBackup), findsOneWidget);
    expect(find.text(loc.settingsICloudUnavailableHint), findsOneWidget);

    usable = true;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.text(loc.settingsICloudBackup), findsOneWidget);
    expect(find.text(loc.settingsICloudUnavailableHint), findsNothing);
  });

  testWidgets('iCloud 备份还没传上去时说明在等待，传完后自动更新', (tester) async {
    const channel = MethodChannel('com.sen.password_vault/backup_storage');
    SharedPreferences.setMockInitialValues({
      'app_locale': 'zh',
      'cloud_icloud_enabled': true,
      'cloud_icloud_last_file': 'a.pvbak',
    });
    var state = 'uploading';
    messenger.setMockMethodCallHandler(
      channel,
      (call) async => call.method == 'iosICloudUploadState' ? state : null,
    );
    CloudBackupService.debugNativeICloudOverride = true;
    CloudBackupService.debugICloudUsableOverride = () async => true;
    addTearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
      CloudBackupService.debugNativeICloudOverride = null;
      CloudBackupService.debugICloudUsableOverride = null;
    });

    await pumpSettings(tester);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    expect(find.text(loc.settingsICloudUploading), findsOneWidget);
    expect(find.text(loc.settingsICloudUploaded), findsNothing);

    state = 'uploaded';
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(find.text(loc.settingsICloudUploaded), findsOneWidget);
  });

  testWidgets('停在设置页时自动备份写了新的 iCloud 备份，不再说已在 iCloud', (tester) async {
    const channel = MethodChannel('com.sen.password_vault/backup_storage');
    SharedPreferences.setMockInitialValues({
      'app_locale': 'zh',
      'cloud_icloud_enabled': true,
      'cloud_icloud_last_file': 'old.pvbak',
    });
    // 旧的那份传完了，新的还在等
    messenger.setMockMethodCallHandler(
      channel,
      (call) async => call.method == 'iosICloudUploadState'
          ? ((call.arguments as Map)['fileName'] == 'old.pvbak'
              ? 'uploaded'
              : 'uploading')
          : null,
    );
    CloudBackupService.debugNativeICloudOverride = true;
    CloudBackupService.debugICloudUsableOverride = () async => true;
    addTearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
      CloudBackupService.debugNativeICloudOverride = null;
      CloudBackupService.debugICloudUsableOverride = null;
    });

    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
    }

    await pumpSettings(tester);
    await settle();
    expect(find.text(loc.settingsICloudUploaded), findsOneWidget);

    await tester.runAsync(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cloud_icloud_last_file', 'new.pvbak');
      await BackupStatusStore.record(
        BackupTarget.iCloud,
        BackupTargetOutcome.success,
      );
    });
    await settle();
    expect(find.text(loc.settingsICloudUploaded), findsNothing);
    expect(find.text(loc.settingsICloudUploading), findsOneWidget);
  });

  testWidgets('恢复备份：密码输错可以直接重输，选模式前显示时间和条数', (tester) async {
    const salt = 'MDEyMzQ1Njc4OWFiY2RlZg==';
    const password = 'backup-password';
    final backup = (await tester.runAsync(() async {
      SharedPreferences.setMockInitialValues({'vault_salt': salt});
      final keys = await KeyDerivationService.deriveKeys(
        password: password,
        saltBase64: salt,
      );
      final sourceDb = AppDatabase(NativeDatabase.memory());
      final sourceRepo = VaultRepository(db: sourceDb, fieldKey: keys.fieldKey);
      await sourceRepo.create(
        const VaultItemModel(
          id: 'restored',
          type: VaultItemType.secureNote,
          title: 'Restored note',
          isFavorite: false,
          createdAt: 1,
          updatedAt: 1,
          useCount: 0,
        ),
        '{"notes":"x"}',
      );
      final bytes = await BackupService.generateBackupBytes(
        sourceRepo,
        CategoryRepository(db: sourceDb),
        keys.fieldKey,
      );
      await sourceDb.close();
      SharedPreferences.setMockInitialValues({'app_locale': 'zh'});
      return bytes;
    }))!;
    FilePicker.platform = _FakeFilePicker(backup);
    await pumpSettings(tester);
    await openDataTransfer(tester);

    await tester.tap(find.text(loc.settingsImportBackup));
    await waitFor(tester, find.text(loc.settingsImportPasswordTitle));
    await tester.enterText(find.byType(TextField), 'wrong');
    await tester.tap(find.text(loc.settingsImportOk));
    await tester.pump();

    // 密码错：回到输入框并提示，不用重新选文件
    await waitFor(tester, find.text(loc.restoreWrongPasswordRetry));
    expect(find.text(loc.settingsImportPasswordTitle), findsOneWidget);
    await tester.enterText(find.byType(TextField), password);
    await tester.tap(find.text(loc.settingsImportOk));
    await tester.pump();

    await waitFor(tester, find.text(loc.settingsImportModeTitle));
    expect(find.textContaining('共 1 条'), findsOneWidget);
    await tester.tap(find.text(loc.settingsImportModeAppend));
    await tester.pump();

    await waitFor(
      tester,
      find.text(loc.settingsImportSuccess(1, '', '', '')),
    );
    expect(await tester.runAsync(db.getAllVaultItems), hasLength(1));
    AutoBackupService.cancelPendingBackup();
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });
  testWidgets('改密弹窗的字段标签走本地化，不再混着英文', (tester) async {
    await pumpSettings(tester);

    await tester.tap(find.text(loc.settingsChangeMasterPassword));
    await tester.pumpAndSettle();

    expect(find.text('CURRENT'), findsNothing);
    expect(find.text('NEW'), findsNothing);
    expect(find.text('CONFIRM'), findsNothing);
    expect(find.text(loc.settingsChangePwdCurrentLabel), findsOneWidget);
    expect(find.text(loc.settingsChangePwdNewLabel), findsOneWidget);
    expect(find.text(loc.settingsChangePwdConfirmLabel), findsOneWidget);
  });

  testWidgets('自动锁定可以选“立即”，存成 -1', (tester) async {
    await pumpSettings(tester);

    await tester.tap(find.text(loc.settingsAutoLock));
    await tester.pumpAndSettle();
    await tester.tap(find.text(loc.settingsTimeoutImmediate));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(await tester.runAsync(() => db.getSetting('lockTimeout')), '-1');
    expect(find.text(loc.settingsTimeoutImmediate), findsOneWidget);
  });

  testWidgets('生物识别是开关：显示已开启，关闭时删掉密钥', (tester) async {
    manager.biometricKey = true;
    await pumpSettings(tester);

    final row = find.ancestor(
      of: find.text(loc.settingsBiometricUnlock),
      matching: find.byType(SettingsRow),
    );
    final toggle = find.descendant(of: row, matching: find.byType(GlassSwitch));
    expect(tester.widget<GlassSwitch>(toggle).value, isTrue);

    await tester.tap(toggle);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();

    expect(manager.disableBiometricsCalls, 1);
    expect(tester.widget<GlassSwitch>(toggle).value, isFalse);
    expect(find.text(loc.settingsBiometricDisabled), findsOneWidget);
  });

  group('生物识别开关的显示规则', () {
    const localAuth = MethodChannel('plugins.flutter.io/local_auth');
    tearDown(() => messenger.setMockMethodCallHandler(localAuth, null));

    // local_auth 的约定：getAvailableBiometrics 返回 'undefined' 表示有硬件但没录入；
    // isDeviceSupported 在 iOS 要求设了锁屏密码。
    for (final (name, biometrics, supported, shown) in [
      ('有硬件但没录入、设了锁屏：显示开关（点了由系统提示去录入）', ['undefined'], true, true),
      ('已录入：显示开关', ['fingerprint'], true, true),
      ('没设安全锁屏：不显示（这时系统也不让录入生物识别）', ['undefined'], false, false),
      ('没有硬件：不显示', <String>[], true, false),
    ]) {
      testWidgets(
        'iPhone $name',
        (tester) async {
          messenger.setMockMethodCallHandler(
            localAuth,
            (call) async => switch (call.method) {
              'getAvailableBiometrics' => biometrics,
              'isDeviceSupported' => supported,
              _ => null,
            },
          );
          await pumpSettings(tester);
          expect(
            find.text(loc.settingsBiometricUnlock),
            shown ? findsOneWidget : findsNothing,
          );
        },
        variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      );
    }

    for (final (level, shown) in [
      ('STRONG', true),
      ('NOT_ENROLLED', true),
      ('NONE', false),
    ]) {
      testWidgets('Android $level：${shown ? '显示' : '不显示'}', (tester) async {
        mockAndroidBiometrics(level: level);
        await pumpSettings(tester);
        expect(
          find.text(loc.settingsBiometricUnlock),
          shown ? findsOneWidget : findsNothing,
        );
        expect(find.text(loc.settingsBiometricWeakFace), findsNothing);
      });
    }

    testWidgets('Android 只录入了低等级的人脸：说明原因，开关不能开', (tester) async {
      mockAndroidBiometrics(level: 'WEAK_ONLY');
      await pumpSettings(tester);
      expect(find.text(loc.settingsBiometricWeakFace), findsOneWidget);
      final row = tester.widget<SettingsRow>(
        find.ancestor(
          of: find.text(loc.settingsBiometricWeakFace),
          matching: find.byType(SettingsRow),
        ),
      );
      expect(row.switchValue, isFalse);
      expect(row.onSwitch, isNull);
      expect(row.switchUnavailable, isTrue);
    });

    testWidgets('已开启但现在不可用：仍显示，好让用户关掉', (tester) async {
      manager.biometricKey = true;
      mockAndroidBiometrics(level: 'NONE');
      await pumpSettings(tester);
      expect(find.text(loc.settingsBiometricUnlock), findsOneWidget);
    });
  });

  group('只有 Android 有的入口', () {
    tearDown(() {
      SettingsScreen.screenSecuritySupported =
          () => ScreenSecurityService.isSupported;
      SettingsScreen.autofillSupported =
          () => AutofillStatusService.isSupported;
    });

    testWidgets('平台不支持时不显示截屏和自动填充', (tester) async {
      SettingsScreen.screenSecuritySupported = () => false;
      SettingsScreen.autofillSupported = () => false;
      await pumpSettings(tester);

      expect(find.text(loc.settingsAllowScreenshots), findsNothing);
      expect(find.text(loc.settingsAutofill), findsNothing);
      expect(find.text(loc.settingsAutofillCopyCode), findsNothing);
    });

    testWidgets('“允许截屏”开关读写设置', (tester) async {
      SettingsScreen.screenSecuritySupported = () => true;
      await tester.runAsync(() => db.setSetting('allowScreenshots', 'false'));
      await pumpSettings(tester);

      final row = find.ancestor(
        of: find.text(loc.settingsAllowScreenshots),
        matching: find.byType(SettingsRow),
      );
      final toggle =
          find.descendant(of: row, matching: find.byType(GlassSwitch));
      expect(tester.widget<GlassSwitch>(toggle).value, isFalse);

      await tester.tap(toggle);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();

      expect(tester.widget<GlassSwitch>(toggle).value, isTrue);
      expect(
        await tester.runAsync(() => db.getSetting('allowScreenshots')),
        'true',
      );
    });

    testWidgets('“同时复制验证码”默认关闭，打开后写进选项文件', (tester) async {
      SettingsScreen.autofillSupported = () => true;
      final dir = Directory.systemTemp.createTempSync('pv_settings_autofill');
      addTearDown(() => dir.deleteSync(recursive: true));
      const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(pathChannel, (_) async => dir.path);
      addTearDown(() => messenger.setMockMethodCallHandler(pathChannel, null));
      final file = File('${dir.path}/vault.db.autofill');
      await pumpSettings(tester);

      final toggle = find.descendant(
        of: find.ancestor(
          of: find.text(loc.settingsAutofillCopyCode),
          matching: find.byType(SettingsRow),
        ),
        matching: find.byType(GlassSwitch),
      );
      GlassSwitch current() => tester.widget<GlassSwitch>(toggle);
      Future<void> waitUntil(bool Function() done) async {
        for (var i = 0; i < 100 && !done(); i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump();
        }
      }

      await waitUntil(() => current().onChanged != null);
      expect(current().value, isFalse);

      await tester.ensureVisible(toggle);
      await tester.pump();
      await tester.tap(toggle);
      await waitUntil(file.existsSync);
      expect(current().value, isTrue);
      expect(file.readAsStringSync(), '{"copyOneTimeCode":true}');
    });

    testWidgets('自动填充入口显示状态并列出前提', (tester) async {
      SettingsScreen.autofillSupported = () => true;
      await pumpSettings(tester);

      expect(find.text(loc.settingsAutofill), findsOneWidget);
      expect(find.text(loc.settingsAutofillOff), findsOneWidget);

      await tester.tap(find.text(loc.settingsAutofill));
      await tester.pumpAndSettle();
      expect(find.textContaining('androidapp://'), findsOneWidget);
      expect(find.text(loc.settingsAutofillOpenSettings), findsOneWidget);
      await tester.tap(find.text(loc.commonCancel));
      await tester.pumpAndSettle();
    });
  });

  testWidgets('导出加密备份前说明用当前主密码保护，取消就不导出', (tester) async {
    await pumpSettings(tester);
    await openDataTransfer(tester);

    await tester.tap(find.text(loc.settingsExportEncryptedBackup));
    await tester.pumpAndSettle();

    expect(find.text(loc.settingsExportBackupNote), findsOneWidget);
    await tester.tap(find.text(loc.commonCancel));
    await tester.pumpAndSettle();
    expect(find.text(loc.settingsExportBackupNote), findsNothing);
  });

  testWidgets('认不出的 CSV 给出明确提示，什么也不导入', (tester) async {
    FilePicker.platform = _FakeFilePicker(
      Uint8List.fromList(utf8.encode('a,b,c\n1,2,3')),
    );
    await pumpSettings(tester);
    await openDataTransfer(tester);

    await tester.tap(find.text(loc.settingsImportCsv));
    await waitFor(tester, find.text(loc.settingsImportCsvUnrecognized));

    expect(await tester.runAsync(db.getAllVaultItems), isEmpty);
    await tester.pumpAndSettle(const Duration(seconds: 7));
  });

  testWidgets('设了文件密码的 Bitwarden 导出：输错可以直接重输，输对后导入', (tester) async {
    FilePicker.platform = _FakeFilePicker(
      File('test/fixtures/bitwarden/password_protected_pbkdf2.json')
          .readAsBytesSync(),
    );
    await pumpSettings(tester);
    await openDataTransfer(tester);

    await tester.tap(find.text(loc.settingsImportCsv));
    await waitFor(tester, find.text(loc.settingsImportFilePasswordBitwarden));
    expect(find.text(loc.settingsImportFilePasswordLabel), findsOneWidget);
    // Bitwarden 没有密钥文件
    expect(find.text(loc.settingsImportKeyFile), findsNothing);
    await tester.enterText(find.byType(TextField), 'wrong');
    await tester.tap(find.text(loc.settingsImportOk));
    await tester.pump();

    await waitFor(tester, find.text(loc.settingsImportFileWrongPassword));
    expect(await tester.runAsync(db.getAllVaultItems), isEmpty);
    await tester.enterText(find.byType(TextField), 'correct horse 电池');
    await tester.tap(find.text(loc.settingsImportOk));
    await tester.pump();

    await waitFor(
      tester,
      find.text(loc.settingsImportBitwardenSuccess(2, '', '')),
    );
    expect(await tester.runAsync(db.getAllVaultItems), hasLength(2));
    AutoBackupService.cancelPendingBackup();
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('KeePass 的 .kdbx：弹框带可选的密钥文件，主密码错了提示重输', (tester) async {
    FilePicker.platform = _FakeFilePicker(
      File('test/fixtures/kdbx/KDBX4.1.kdbx').readAsBytesSync(),
    );
    await pumpSettings(tester);
    await openDataTransfer(tester);

    await tester.tap(find.text(loc.settingsImportCsv));
    await waitFor(tester, find.text(loc.settingsImportFilePasswordKeePass));
    expect(find.text(loc.settingsImportKeyFile), findsOneWidget);
    expect(find.text(loc.settingsImportKeyFileNone), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'wrong');
    await tester.tap(find.text(loc.settingsImportOk));
    await tester.pump();

    await waitFor(tester, find.text(loc.settingsImportKeePassWrongPassword));
    await tester.enterText(find.byType(TextField), 'test');
    await tester.tap(find.text(loc.settingsImportOk));
    await tester.pump();

    await waitFor(
      tester,
      find.text(loc.settingsImportBitwardenSuccess(3, '', '')),
    );
    expect(await tester.runAsync(db.getAllVaultItems), hasLength(3));
    AutoBackupService.cancelPendingBackup();
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('分组顺序：健康报告在密码库组，两组备份合成“备份”', (tester) async {
    await pumpSettings(tester);

    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    final titles = [
      loc.settingsSectionGeneral,
      loc.settingsSectionSecurity,
      loc.settingsSectionVault,
      loc.desktopSectionBackup,
      loc.settingsSectionData,
      loc.settingsSectionAbout,
    ];
    for (var i = 1; i < titles.length; i++) {
      expect(top(titles[i]), greaterThan(top(titles[i - 1])),
          reason: titles[i]);
    }
    // 健康报告从安全组移到密码库组
    expect(top(loc.settingsHealthReport),
        greaterThan(top(loc.settingsSectionVault)));
    expect(top(loc.settingsHealthReport),
        lessThan(top(loc.desktopSectionBackup)));
    // 本机卡在前；从备份恢复从数据组移到备份与同步的最后
    expect(find.text(loc.settingsBackupLocalGroup), findsOneWidget);
    expect(top(loc.settingsBackupFolder),
        greaterThan(top(loc.settingsBackupLocalGroup)));
    expect(top(loc.settingsRestoreFromBackup),
        greaterThan(top(loc.settingsBackupNow)));
    expect(top(loc.settingsRestoreFromBackup),
        lessThan(top(loc.settingsSectionData)));
    // 导入导出四项不在设置首页，收进二级页
    expect(find.text(loc.settingsDataTransfer), findsOneWidget);
    expect(find.text(loc.settingsImportCsv), findsNothing);
    expect(find.text(loc.settingsExportEncryptedBackup), findsNothing);
  });

  testWidgets('密码库组：健康报告、分类管理、废纸篓跳到对应路由', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/settings',
      routes: [
        GoRoute(
          path: '/settings',
          builder: (_, __) => const SettingsScreen(),
        ),
        for (final path in ['/health', '/categories', '/trash'])
          GoRoute(
            path: path,
            builder: (_, __) => Scaffold(body: Text('route:$path')),
          ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionManagerProvider.overrideWithValue(manager)],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();

    for (final (label, path) in [
      (loc.settingsHealthReport, '/health'),
      (loc.catTitle, '/categories'),
      (loc.vaultTrashTitle, '/trash'),
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.text('route:$path'), findsOneWidget, reason: label);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text(label), findsOneWidget);
    }
  });

  // iOS 上设置页被二级页盖住时会左移一截，直接拿它的位置当分享面板的锚点会超出屏幕，
  // share_plus 要求锚点整个在屏幕内，否则报错，导出就全部失败
  for (final name in ['CSV', 'JSON', '加密备份']) {
    testWidgets('从导入与导出页导出$name，分享面板的锚点在屏幕内', (tester) async {
      const size = Size(402, 2400);
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(_share, (call) async {
        calls.add(call);
        return 'dev.fluttercommunity.plus/share/unavailable';
      });
      addTearDown(() => messenger.setMockMethodCallHandler(_share, null));
      final (item, confirm) = switch (name) {
        'CSV' => (loc.settingsExportCsv, loc.settingsExportCsvConfirm),
        'JSON' => (loc.settingsExportJson, loc.settingsExportCsvConfirm),
        _ => (
            loc.settingsExportEncryptedBackup,
            loc.settingsExportBackupContinue
          ),
      };

      await pumpSettings(tester, size: size);
      await openDataTransfer(tester);
      await tester.tap(find.text(item));
      await tester.pumpAndSettle();
      await tester.tap(find.text(confirm));
      // 写临时文件是真的读写磁盘，要让出真实时间
      for (var i = 0; i < 100 && calls.isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }

      expect(calls, hasLength(1));
      final args = calls.single.arguments as Map;
      final origin = Rect.fromLTWH(
        args['originX'] as double,
        args['originY'] as double,
        args['originWidth'] as double,
        args['originHeight'] as double,
      );
      expect(origin.isEmpty, isFalse);
      expect(origin.left, greaterThanOrEqualTo(0));
      expect(origin.top, greaterThanOrEqualTo(0));
      expect(origin.right, lessThanOrEqualTo(size.width));
      expect(origin.bottom, lessThanOrEqualTo(size.height));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }

  for (final inAppFolder in [true, false]) {
    testWidgets('加密备份存${inAppFolder ? '进 Keystow 文件夹：提醒卸载会一起删掉' : '到别处：不提醒'}',
        (tester) async {
      messenger.setMockMethodCallHandler(_share, (call) async {
        // 在“文件”里找位置很容易超过 30 秒，锁了就弹不出提醒
        expect(AutoLockHold.active, isTrue);
        final path = ((call.arguments as Map)['paths'] as List).single as String;
        if (inAppFolder) {
          // 用户在分享面板里选了“存储到文件”，还改了名字
          final docs = await getApplicationDocumentsDirectory();
          final sub = Directory(p.join(docs.path, '我的备份'));
          await sub.create(recursive: true);
          await File(path).copy(p.join(sub.path, '改了名.pvbak'));
        }
        return 'com.apple.DocumentManagerUICore.SaveToFiles';
      });
      addTearDown(() => messenger.setMockMethodCallHandler(_share, null));

      await pumpSettings(tester, size: const Size(402, 2400));
      await openDataTransfer(tester);
      await tester.tap(find.text(loc.settingsExportEncryptedBackup));
      await tester.pumpAndSettle();
      await tester.tap(find.text(loc.settingsExportBackupContinue));
      final title = find.text(loc.settingsBackupInAppFolderTitle);
      for (var i = 0; i < 60 && title.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pumpAndSettle();
      expect(title, inAppFolder ? findsOneWidget : findsNothing);
      if (inAppFolder) {
        await tester.tap(find.text(loc.settingsBackupInAppFolderOk));
        await tester.pumpAndSettle();
        expect(title, findsNothing);
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }

  testWidgets('导入与导出二级页列出四项，返回回到设置页', (tester) async {
    await pumpSettings(tester);
    await openDataTransfer(tester);

    expect(find.text(loc.settingsExportEncryptedBackup), findsOneWidget);
    expect(find.text(loc.settingsImportBackup), findsOneWidget);
    expect(find.text(loc.settingsImportCsv), findsOneWidget);
    expect(find.text(loc.settingsExportCsv), findsOneWidget);
    expect(find.text(loc.settingsExportJson), findsOneWidget);
    // 盖住了设置页
    expect(find.text(loc.settingsSectionAbout), findsNothing);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.text(loc.settingsImportCsv), findsNothing);
    expect(find.text(loc.settingsSectionAbout), findsOneWidget);
  });

  testWidgets('关于：反馈和隐私政策已提供，不显示“即将提供”，可以打开开源许可', (tester) async {
    await pumpSettings(tester);

    expect(find.text(loc.settingsFeedback), findsOneWidget);
    expect(find.text(loc.settingsPrivacyPolicy), findsOneWidget);
    expect(find.text(loc.settingsComingSoon), findsNothing);
    expect(AppLinks.privacyPolicyUri?.host, 'senjanson.github.io');
    expect(AppLinks.feedbackUri?.path, '/senjanson/keystow-support/issues');

    await tester.tap(find.text(loc.settingsLicenses));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsLicensesPage), findsOneWidget);
    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('开源许可页盖住底部悬浮导航，最后几行不被挡住', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionManagerProvider.overrideWithValue(manager)],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    // 设置页上能看到导航的“+”
    expect(find.bySemanticsLabel(loc.vaultA11yNewItem), findsOneWidget);

    await tester.tap(find.text(loc.settingsLicenses));
    // 许可列表在加载时转圈，pumpAndSettle 等不到停；只等转场动画走完
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final page = find.byType(LicensePage);
    expect(page, findsOneWidget);
    // 推在根导航器上，不在 Shell 里面，导航整个被盖住
    expect(
      find.ancestor(of: page, matching: find.byType(MainShell)),
      findsNothing,
    );
    expect(find.bySemanticsLabel(loc.vaultA11yNewItem), findsNothing);
    expect(find.bySemanticsLabel(loc.navSettings), findsNothing);
    // 页面铺到屏幕底，下边没有给导航留的空当，也没有东西压在上面
    expect(tester.getBottomLeft(page).dy, 2400);
  });

  testWidgets('阿拉伯语下开源许可页从左往右排，下划线开头的包名不被挪位', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SettingsLicensesPage(version: '1.2.0+12'),
      ),
    );
    await tester.pump();

    final page = find.byType(LicensePage);
    expect(page, findsOneWidget);
    // 外面的 App 是从右往左
    expect(
      Directionality.of(tester.element(find.byType(SettingsLicensesPage))),
      TextDirection.rtl,
    );
    // 许可页里面（包名列表、许可正文）从左往右
    expect(Directionality.of(tester.element(page)), TextDirection.ltr);
  });

  testWidgets('通用组有外观入口，显示当前明暗，点了打开外观页', (tester) async {
    await pumpSettings(tester);

    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    // 语言下面、安全组上面；detail 是当前明暗（默认跟随系统）
    expect(top(loc.settingsAppearance),
        greaterThan(top(loc.settingsLanguageTitle)));
    expect(top(loc.settingsAppearance),
        lessThan(top(loc.settingsSectionSecurity)));
    final row = find.widgetWithText(SettingsRow, loc.settingsAppearance);
    expect(tester.widget<SettingsRow>(row).detail, loc.themeModeSystem);

    await tester.tap(find.text(loc.settingsAppearance));
    await tester.pumpAndSettle();
    expect(find.byType(AppearanceScreen), findsOneWidget);
    expect(find.text(loc.appearanceTitle), findsOneWidget);
    // 盖住了设置页
    expect(find.text(loc.settingsSectionAbout), findsNothing);

    // 外观页里改成深色，回到设置页 detail 跟着变
    await tester.tap(find.text(loc.themeModeDark));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(AppearanceScreen), findsNothing);
    expect(find.text(loc.settingsSectionAbout), findsOneWidget);
    expect(tester.widget<SettingsRow>(row).detail, loc.themeModeDark);
  });

  for (final (name, skin) in [
    ('浅色', keywallLight),
    ('深色', keywallDark),
  ]) {
    testWidgets('$name 下设置页、导入与导出页、外观页 375 宽不溢出', (tester) async {
      await pumpSettings(tester, skin: skin, size: const Size(375, 2400));
      expect(tester.takeException(), isNull);
      expect(
        tester.element(find.byType(SettingsScreen)).skin.bg,
        skin.bg,
      );

      await openDataTransfer(tester);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      await tester.tap(find.text(loc.settingsAppearance));
      await tester.pumpAndSettle();
      expect(find.byType(AppearanceScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
