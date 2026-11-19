import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/crypto/key_derivation.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/settings/data/auto_backup_service.dart';
import 'package:password_vault/features/settings/data/backup_service.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/settings/presentation/settings_screen.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

const _pathProvider = MethodChannel('plugins.flutter.io/path_provider');
const _packageInfo = MethodChannel('dev.fluttercommunity.plus/package_info');
const _googleSignIn = MethodChannel('plugins.flutter.io/google_sign_in');

class _UnlockedManager extends SessionManager {
  final AppDatabase db;
  final Uint8List key = Uint8List.fromList(List<int>.filled(32, 5));
  Completer<void>? changePassword;

  _UnlockedManager(this.db);

  @override
  VaultStatus get status => VaultStatus.unlocked;

  @override
  AppDatabase? get database => db;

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
    return FilePickerResult([
      PlatformFile(name: 'export.csv', size: bytes.length, bytes: bytes),
    ]);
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
  });

  tearDown(() async {
    messenger.setMockMethodCallHandler(_pathProvider, null);
    messenger.setMockMethodCallHandler(_packageInfo, null);
    messenger.setMockMethodCallHandler(_googleSignIn, null);
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  Future<void> pumpSettings(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionManagerProvider.overrideWithValue(manager)],
        child: const MaterialApp(
          locale: Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SettingsScreen(),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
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

    expect(find.text(loc.settingsChangePwdSubtitle), findsOneWidget);

    manager.changePassword!.complete();
    await tester.pumpAndSettle();

    expect(find.text(loc.settingsChangePwdSubtitle), findsNothing);
    expect(find.text(loc.settingsChangePwdSuccess), findsOneWidget);
    // 改完密码会排一次自动备份，这里不需要它
    AutoBackupService.cancelPendingBackup();
  });

  testWidgets('还没提交时系统返回键可以关掉修改主密码对话框', (tester) async {
    await pumpSettings(tester);

    await tester.tap(find.text(loc.settingsChangeMasterPassword));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(loc.settingsChangePwdSubtitle), findsNothing);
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

    await tester.tap(find.text(loc.settingsImportBitwarden));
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

    expect(find.text(loc.settingsBannerLastBackupFailed), findsOneWidget);
  });

  testWidgets('备份正常时不显示失败警告', (tester) async {
    await pumpSettings(tester);

    expect(find.text(loc.settingsBannerLastBackupFailed), findsNothing);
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

  testWidgets('Google 登录已失效时不再显示“已连接”', (tester) async {
    SharedPreferences.setMockInitialValues({
      'app_locale': 'zh',
      'cloud_gdrive_enabled': true,
    });
    messenger.setMockMethodCallHandler(_googleSignIn, (_) async => null);

    await pumpSettings(tester);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();

    expect(find.text(loc.settingsGDriveConnected), findsNothing);
    expect(find.text(loc.settingsGDriveSessionExpired), findsOneWidget);
  });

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
}
