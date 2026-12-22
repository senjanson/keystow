import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../auth/providers/auth_provider.dart';
import '../../../core/crypto/password_generator.dart';
import '../../../core/locale/locale_provider.dart';
import '../../../core/locale/user_error.dart';
import '../../../core/locale/vault_error_translator.dart';
import '../../../core/platform/autofill_status_service.dart';
import '../../../core/storage/autofill_options_store.dart';
import '../../../core/platform/screen_security_service.dart';
import '../../../core/security/auto_lock_hold.dart';
import '../../../core/security/lock_timeout.dart';
import '../../../core/security/post_unlock_notice.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../core/theme/skin_provider.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../categories/data/category_repository.dart';
import '../../categories/providers/category_provider.dart';
import '../../vault/data/vault_repository.dart';
import '../../vault/providers/vault_providers.dart';
import '../data/app_links.dart';
import '../data/auto_backup_service.dart';
import '../data/backup_service.dart';
import '../data/backup_status.dart';
import '../data/bitwarden_importer.dart';
import '../data/cloud_backup_service.dart';
import '../data/csv_exporter.dart';
import '../data/json_exporter.dart';
import '../data/third_party_licenses.dart';
import '../providers/backup_health_provider.dart';
import 'appearance_screen.dart';
import 'backup_format.dart';
import 'backup_restore_flow.dart';
import 'import_progress_dialog.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  /// 测试里替换平台判断（这两项只在 Android 上有）。
  @visibleForTesting
  static bool Function() screenSecuritySupported =
      () => ScreenSecurityService.isSupported;
  @visibleForTesting
  static bool Function() autofillSupported =
      () => AutofillStatusService.isSupported;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen>
    with BackupRestoreFlow, WidgetsBindingObserver {
  bool _biometricAvailable = false;

  /// 生物识别解锁是否开启（保存了密钥）。null 表示还在读。
  bool? _biometricEnabled;
  bool _biometricBusy = false;

  /// 进页面时已开启：即使设备现在报告识别不可用（例如删了指纹）也显示开关，
  /// 否则关不掉；关掉后也不让这一行当场消失。
  bool _biometricShowAnyway = false;

  bool _allowScreenshots = false;
  bool? _autofillEnabled;

  /// 填密码时顺便复制验证码。null 表示还在读。
  bool? _autofillCopyCode;

  /// iCloud 现在能不能用；不能用时不显示 iCloud 入口（A6）。
  bool _iCloudUsable = false;

  /// 探测过一次了。还没探测完时不说“不能用”。
  bool _iCloudChecked = false;

  String _selectedTimeout = '$kDefaultLockTimeoutSeconds';
  String? _autoBackupDir;
  bool _iCloudEnabled = false;
  bool _gDriveEnabled = false;
  bool _autoBackupConfigured = !Platform.isIOS;
  String _appVersion = '…';

  List<(String, String)> _timeoutOptions(AppLocalizations loc) => [
        ('$kLockTimeoutImmediate', loc.settingsTimeoutImmediate),
        ('30', loc.settingsTimeout30s),
        ('60', loc.settingsTimeout1m),
        ('300', loc.settingsTimeout5m),
        ('900', loc.settingsTimeout15m),
        ('$kLockTimeoutNever', loc.settingsTimeoutNever),
      ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // 自动备份在后台跑完时，两个云端那一行都要跟着更新
    BackupStatusStore.revision.addListener(_refreshGDriveIssue);
    BackupStatusStore.revision.addListener(_refreshICloudUpload);
    BiometricService.isAvailable().then(
      (v) => mounted ? setState(() => _biometricAvailable = v) : null,
    );
    _loadBiometricEnabled();
    _loadScreenshotSetting();
    _loadAutofillStatus();
    _loadAutofillCopyCode();
    PackageInfo.fromPlatform().then(
      (info) => mounted
          ? setState(() => _appVersion = '${info.version}+${info.buildNumber}')
          : null,
    );
    _loadTimeout();
    _loadAutoBackupDir();
    _loadCloudSettings();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    BackupStatusStore.revision.removeListener(_refreshGDriveIssue);
    BackupStatusStore.revision.removeListener(_refreshICloudUpload);
    _iCloudUploadTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 从系统设置回来时刷新自动填充和 iCloud 的状态
    if (state == AppLifecycleState.resumed) {
      _loadAutofillStatus();
      if (CloudBackupService.isICloudAvailable) _checkICloudUsable();
      _refreshICloudUpload();
    }
  }

  // ── 业务逻辑（保持不变） ──────────────────────────────────────────

  Future<void> _loadBiometricEnabled() async {
    try {
      final enabled =
          await ref.read(vaultStatusProvider.notifier).hasBiometricKey();
      if (mounted) {
        setState(() {
          _biometricEnabled = enabled;
          if (enabled) _biometricShowAnyway = true;
        });
      }
    } catch (e) {
      debugPrint('Read biometric state failed: ${e.runtimeType}');
      if (mounted) setState(() => _biometricEnabled = false);
    }
  }

  Future<void> _loadScreenshotSetting() async {
    if (!SettingsScreen.screenSecuritySupported()) return;
    final db = ref.read(sessionManagerProvider).database;
    if (db == null) return;
    final allow = await ScreenSecurityService.readAllowScreenshots(db);
    if (mounted) setState(() => _allowScreenshots = allow);
  }

  Future<void> _setAllowScreenshots(bool value) async {
    final db = ref.read(sessionManagerProvider).database;
    if (db == null) return;
    setState(() => _allowScreenshots = value);
    try {
      await ScreenSecurityService.setAllowScreenshots(db, value);
    } catch (e, st) {
      if (!mounted) return;
      setState(() => _allowScreenshots = !value);
      _showSnack(userErrorMessage(
          AppLocalizations.of(context), e, st, 'allow screenshots'));
    }
  }

  Future<void> _loadAutofillStatus() async {
    if (!SettingsScreen.autofillSupported()) return;
    try {
      final enabled = await AutofillStatusService.isEnabled();
      if (mounted) setState(() => _autofillEnabled = enabled);
    } catch (e) {
      debugPrint('Read autofill state failed: ${e.runtimeType}');
    }
  }

  Future<void> _loadAutofillCopyCode() async {
    if (!SettingsScreen.autofillSupported()) return;
    final copy = await readAutofillCopyOneTimeCode();
    if (mounted) setState(() => _autofillCopyCode = copy);
  }

  Future<void> _setAutofillCopyCode(bool value) async {
    setState(() => _autofillCopyCode = value);
    try {
      await writeAutofillCopyOneTimeCode(value);
    } catch (e, st) {
      if (!mounted) return;
      setState(() => _autofillCopyCode = !value);
      _showSnack(userErrorMessage(
          AppLocalizations.of(context), e, st, 'autofill copy code'));
    }
  }

  Future<void> _showAutofillDialog() async {
    final loc = AppLocalizations.of(context);
    final ios = Platform.isIOS;
    final enabled = _autofillEnabled == true;
    final status = ios
        ? (enabled
            ? loc.settingsAutofillStatusOnIos
            : loc.settingsAutofillStatusOffIos)
        : (enabled
            ? loc.settingsAutofillStatusOn
            : loc.settingsAutofillStatusOff);
    final requirements = ios
        ? loc.settingsAutofillRequirementsIos
        : loc.settingsAutofillRequirements;
    final open = await showGlassConfirm(
      context: context,
      title: loc.settingsAutofillDialogTitle,
      content: '$status\n\n$requirements',
      cancelLabel: loc.commonCancel,
      confirmLabel: loc.settingsAutofillOpenSettings,
    );
    if (!open) return;
    try {
      await AutofillStatusService.openSystemSettings();
    } catch (e, st) {
      if (mounted) {
        _showSnack(userErrorMessage(loc, e, st, 'open autofill settings'));
      }
    }
  }

  Future<void> _loadCloudSettings() async {
    final iCloud = CloudBackupService.isICloudAvailable
        ? await CloudBackupService.isICloudEnabled()
        : false;
    final gDrive = await CloudBackupService.isGDriveEnabled();
    final configured = await AutoBackupService.isAutoBackupConfigured();
    if (mounted) {
      setState(() {
        _iCloudEnabled = iCloud;
        _gDriveEnabled = gDrive;
        _autoBackupConfigured = configured;
      });
    }
    if (CloudBackupService.isICloudAvailable) {
      await _checkICloudUsable();
      await _refreshICloudUpload();
    }
    await _refreshGDriveIssue();
  }

  Future<void> _checkICloudUsable() async {
    final usable = await CloudBackupService.isICloudUsable();
    if (!mounted) return;
    setState(() {
      _iCloudUsable = usable;
      _iCloudChecked = true;
    });
  }

  /// 用户可能在系统设置或网页上退出了登录、token 也可能过期：静默查一次，用不了
  /// 就不能再显示“已连接”。
  Future<void> _refreshGDriveIssue() async {
    if (!_gDriveEnabled) return;
    final issue = await CloudBackupService.gDriveIssue();
    if (!mounted) return;
    setState(() {
      _gDriveChecked = true;
      _gDriveIssue = issue;
    });
  }

  /// 上次写进 iCloud 的备份有没有传到云端；null 表示没有可显示的。
  ICloudUploadState? _iCloudUpload;
  Timer? _iCloudUploadTimer;

  /// 查一次上传状态。还在排队时过几秒再查，最多查 [retries] 次：没网时会一直排队，
  /// 不能一直查下去，回到前台或再备份一次时会重新开始。
  Future<void> _refreshICloudUpload({int retries = 24}) async {
    _iCloudUploadTimer?.cancel();
    final state = await CloudBackupService.iCloudUploadState();
    if (!mounted) return;
    if (state != _iCloudUpload) setState(() => _iCloudUpload = state);
    _iCloudUploadTimer?.cancel();
    if (state == ICloudUploadState.uploading && retries > 0) {
      _iCloudUploadTimer = Timer(
        const Duration(seconds: 5),
        () => _refreshICloudUpload(retries: retries - 1),
      );
    }
  }

  String? _iCloudUploadText(AppLocalizations loc) => switch (_iCloudUpload) {
        null => null,
        ICloudUploadState.uploaded => loc.settingsICloudUploaded,
        ICloudUploadState.uploading => loc.settingsICloudUploading,
        ICloudUploadState.quotaExceeded => loc.settingsICloudQuotaExceeded,
        ICloudUploadState.failed => loc.settingsICloudUploadFailed,
        ICloudUploadState.missing => loc.settingsICloudBackupMissing,
      };

  /// 查过一次 Google Drive 的状态了，之前显示“正在检查”。
  bool _gDriveChecked = false;
  GDriveIssue? _gDriveIssue;

  /// “立即备份”（或开启备份后的首次备份）正在进行。
  bool _backupBusy = false;

  Future<void> _reSignInGoogle() async {
    final loc = AppLocalizations.of(context);
    final outcome = await CloudBackupService.signInGoogle();
    if (!mounted) return;
    if (outcome != GoogleSignInOutcome.success) {
      _showSnack(googleSignInMessage(loc, outcome));
      return;
    }
    setState(() => _gDriveIssue = null);
    await _runBackupNow(setupMessage: loc.settingsGDriveEnabled);
  }

  Future<void> _toggleICloud(bool value) async {
    final loc = AppLocalizations.of(context);
    if (value) {
      final ok = await CloudBackupService.isICloudUsable();
      if (!ok) {
        if (mounted) {
          _showSnack(loc.settingsICloudUnavailable);
        }
        return;
      }
    }
    await CloudBackupService.setICloudEnabled(value);
    final configured = await AutoBackupService.isAutoBackupConfigured();
    if (mounted) {
      setState(() {
        _iCloudEnabled = value;
        if (!value) _iCloudUpload = null;
        _autoBackupConfigured = configured;
      });
      if (value) {
        // 开启后马上备份一次，让用户当场看到能不能用
        await _runBackupNow(setupMessage: loc.settingsICloudEnabled);
        return;
      }
      _showSnack(
        Platform.isIOS && !configured
            ? loc.settingsICloudDisabledIosWarning
            : loc.settingsICloudDisabled,
      );
    }
  }

  Future<void> _toggleGDrive(bool value) async {
    final loc = AppLocalizations.of(context);
    if (value) {
      final outcome = await CloudBackupService.signInGoogle();
      if (outcome != GoogleSignInOutcome.success) {
        if (mounted) _showSnack(googleSignInMessage(loc, outcome));
        return;
      }
    } else {
      await CloudBackupService.signOutGoogle();
    }
    await CloudBackupService.setGDriveEnabled(value);
    final configured = await AutoBackupService.isAutoBackupConfigured();
    if (mounted) {
      setState(() {
        _gDriveEnabled = value;
        _gDriveChecked = value;
        _gDriveIssue = null;
        _autoBackupConfigured = configured;
      });
      if (value) {
        await _runBackupNow(setupMessage: loc.settingsGDriveEnabled);
        return;
      }
      _showSnack(
        Platform.isIOS && !configured
            ? loc.settingsGDriveDisabledIosWarning
            : loc.settingsGDriveDisabled,
      );
    }
  }

  String? _defaultBackupDir;
  bool _autoBackupDirInsideSandbox = false;

  Future<void> _loadAutoBackupDir() async {
    final dir = await AutoBackupService.getBackupDirectory();
    final defaultDir = await AutoBackupService.getDefaultBackupDirectory();
    final insideSandbox =
        dir != null ? await AutoBackupService.isInsideSandbox(dir) : false;
    final configured = await AutoBackupService.isAutoBackupConfigured();
    if (mounted) {
      setState(() {
        _autoBackupDir = dir;
        _defaultBackupDir = defaultDir;
        _autoBackupDirInsideSandbox = insideSandbox;
        _autoBackupConfigured = configured;
      });
    }
  }

  Future<void> _pickAutoBackupDir() async {
    final loc = AppLocalizations.of(context);
    if (Platform.isIOS) {
      final String? displayName;
      try {
        displayName = await AutoLockHold.during(
          AutoBackupService.iosPickBackupDirectory,
        );
      } on BackupDirInsideAppException {
        _showSnack(
          loc.settingsBackupDirInsideApp,
          duration: const Duration(seconds: 6),
        );
        return;
      }
      if (displayName == null) return;
      final configured = await AutoBackupService.isAutoBackupConfigured();
      if (mounted) {
        setState(() {
          _autoBackupDir = displayName;
          _autoBackupDirInsideSandbox = false;
          _autoBackupConfigured = configured;
        });
      }
      await _runBackupNow(setupMessage: loc.settingsAutoBackupDirSet);
      return;
    }

    final picked = await AutoLockHold.during(
      () => FilePicker.platform.getDirectoryPath(
        dialogTitle: loc.settingsPickFolderDialogTitle,
        initialDirectory: _autoBackupDir ?? _defaultBackupDir,
      ),
    );
    if (picked == null) return;

    final insideSandbox = await AutoBackupService.isInsideSandbox(picked);
    if (insideSandbox && mounted) {
      final confirmed = await showGlassConfirm(
        context: context,
        title: loc.settingsSandboxWarningTitle,
        content: loc.settingsSandboxWarningContent,
        cancelLabel: loc.commonCancel,
        confirmLabel: loc.settingsSandboxWarningUseAnyway,
        icon: GlassDialogIcon.warn,
      );
      if (!confirmed) return;
    }

    // 当场试写：写不进去的目录不能提示“已设置”，否则之后每次备份都静默失败
    if (!await AutoBackupService.probeWritable(picked)) {
      _showSnack(
        loc.settingsBackupDirNotWritable,
        duration: const Duration(seconds: 5),
      );
      return;
    }

    await AutoBackupService.setBackupDirectory(picked);
    final configured = await AutoBackupService.isAutoBackupConfigured();
    if (mounted) {
      setState(() {
        _autoBackupDir = picked;
        _autoBackupDirInsideSandbox = insideSandbox;
        _autoBackupConfigured = configured;
      });
    }
    await _runBackupNow(setupMessage: loc.settingsAutoBackupDirSetGeneric);
  }

  Future<void> _clearAutoBackupDir() async {
    final loc = AppLocalizations.of(context);
    if (Platform.isIOS) {
      // iOS 上没有“默认目录”：清掉就是停用本地备份，要先说清楚
      final confirmed = await showGlassConfirm(
        context: context,
        title: loc.settingsIosStopLocalBackupTitle,
        content: _iCloudEnabled
            ? loc.settingsIosStopLocalBackupContent
            : '${loc.settingsIosStopLocalBackupContent}\n\n'
                '${loc.settingsIosStopLocalBackupNoCloud}',
        cancelLabel: loc.commonCancel,
        confirmLabel: loc.settingsIosStopLocalBackupConfirm,
        destructive: true,
      );
      if (!confirmed || !mounted) return;
    }
    await AutoBackupService.setBackupDirectory(null);
    final configured = await AutoBackupService.isAutoBackupConfigured();
    if (mounted) {
      setState(() {
        _autoBackupDir = null;
        _autoBackupDirInsideSandbox = false;
        _autoBackupConfigured = configured;
      });
    }
    _showSnack(
      Platform.isIOS && !configured
          ? loc.settingsBackupDirCleared
          : loc.settingsBackupDirClearedGeneric,
    );
  }

  Future<void> _showIosAutoBackupSetupDialog() async {
    if (!Platform.isIOS) return;
    final loc = AppLocalizations.of(context);
    // 刚进设置页时探测可能还没返回，这里再确认一次
    final iCloudUsable =
        _iCloudUsable || await CloudBackupService.isICloudUsable();
    if (!mounted) return;
    final action = await showDialog<String>(
      context: context,
      barrierColor: context.skin.scrim,
      builder: (ctx) => GlassDialog(
        maxWidth: 290,
        radius: 20,
        headerIconBg: GlassDialogIcon.cloud.bgOf(ctx.skin),
        headerIconRadius: GlassDialogIcon.cloud.radius,
        headerIcon: GlassDialogIcon.cloud.iconOf(ctx.skin),
        title: loc.settingsIosAutoBackupSetupTitle,
        body: Padding(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 14),
          child: Text(
            '${loc.settingsIosAutoBackupSetupContent}\n\n'
            '${loc.iosBackupWirelessDataNote}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: ctx.skin.textSecondary,
            ),
          ),
        ),
        actions: [
          // iCloud 不能用时只留“选择文件夹”（A6）
          if (iCloudUsable)
            GlassDialogAction(
              label: loc.settingsIosAutoBackupSetupEnableIcloud,
              emphasized: true,
              onPressed: () => Navigator.pop(ctx, 'icloud'),
            ),
          GlassDialogAction(
            label: loc.settingsIosAutoBackupSetupChooseFolder,
            emphasized: !iCloudUsable,
            onPressed: () => Navigator.pop(ctx, 'dir'),
          ),
          GlassDialogAction(
            label: loc.commonNotNow,
            onPressed: () => Navigator.pop(ctx),
          ),
        ],
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'icloud') {
      await _toggleICloud(true);
      return;
    }
    await _pickAutoBackupDir();
  }

  Future<void> _triggerAutoBackupNow() async {
    if (Platform.isIOS && !_autoBackupConfigured) {
      await _showIosAutoBackupSetupDialog();
      return;
    }
    await _runBackupNow();
  }

  /// 立即备份一次并提示结果。[setupMessage] 是刚完成的设置（选好目录、开启云
  /// 备份）的提示，和备份结果拼在一起显示。
  Future<void> _runBackupNow({String? setupMessage}) async {
    final loc = AppLocalizations.of(context);
    if (!mounted || _backupBusy) return;
    final manager = ref.read(sessionManagerProvider);
    final fieldKey = manager.fieldKey;
    final repo = ref.read(vaultRepositoryProvider);
    final categoryRepo = ref.read(categoryRepositoryProvider);
    if (fieldKey == null || repo == null || categoryRepo == null) {
      _showSnack(setupMessage ?? loc.settingsBackupNowUnlockFirst);
      return;
    }
    setState(() => _backupBusy = true);
    final BackupRunResult result;
    try {
      result = await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    } finally {
      if (mounted) setState(() => _backupBusy = false);
    }
    unawaited(_refreshICloudUpload());
    unawaited(_refreshGDriveIssue());
    if (!mounted) return;
    final message = _backupResultMessage(loc, result);
    _showSnack(
      setupMessage == null
          ? message
          : loc.settingsBackupAfterSetup(setupMessage, message),
      duration: result.anyFailed ? const Duration(seconds: 5) : null,
    );
  }

  String _backupResultMessage(AppLocalizations loc, BackupRunResult r) {
    final failed = r.failed;
    if (r.nothingConfigured ||
        (failed.length > 1 && failed.length == r.configured.length)) {
      return loc.settingsBackupFailed;
    }
    if (failed.isNotEmpty) {
      return [
        for (final target in failed)
          switch (target) {
            BackupTarget.local => loc.settingsBackupLocalFailed,
            BackupTarget.iCloud => loc.settingsBackupICloudFailed,
            BackupTarget.googleDrive => loc.settingsBackupGDriveFailed,
          },
      ].join('\n');
    }
    if (r.upToDate) return loc.settingsBackupUpToDate;
    return loc.settingsBackupSuccess;
  }

  Future<void> _loadTimeout() async {
    final db = ref.read(sessionManagerProvider).database;
    if (db == null) return;
    final value = await db.getSetting('lockTimeout');
    if (mounted) setState(() => _selectedTimeout = value ?? '30');
  }

  Future<void> _saveTimeout(String value) async {
    final db = ref.read(sessionManagerProvider).database;
    if (db == null) return;
    await db.setSetting('lockTimeout', value);
    if (mounted) setState(() => _selectedTimeout = value);
  }

  /// iPad 分享弹窗的锚点，iPad 上不传会直接报错
  Rect? _shareOrigin() {
    final box = context.findRenderObject() as RenderBox?;
    return box == null ? null : box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _showLanguagePicker() async {
    final loc = AppLocalizations.of(context);
    final current = ref.read(localeProvider);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(kHPadding, 8, kHPadding, 12),
          child: GlassCard(
            margin: EdgeInsets.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      loc.localeChooseDialogTitle,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                        color: ctx.skin.textTertiary,
                      ),
                    ),
                  ),
                ),
                for (final option in AppLocale.values)
                  GlassRow(
                    label: switch (option) {
                      AppLocale.system => loc.localeSystem,
                      AppLocale.zh => loc.localeZh,
                      AppLocale.en => loc.localeEn,
                    },
                    isLast: option == AppLocale.values.last,
                    trailing: current == option
                        ? Icon(Icons.check_rounded,
                            size: 18, color: ctx.skin.accent)
                        : null,
                    onTap: () {
                      ref.read(localeProvider.notifier).set(option);
                      Navigator.pop(ctx);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _languageDetail(AppLocalizations loc, AppLocale value) =>
      switch (value) {
        AppLocale.system => loc.localeSystem,
        AppLocale.zh => loc.localeZh,
        AppLocale.en => loc.localeEn,
      };

  Future<void> _showTimeoutPicker() async {
    final loc = AppLocalizations.of(context);
    final options = _timeoutOptions(loc);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(kHPadding, 8, kHPadding, 12),
          child: GlassCard(
            margin: EdgeInsets.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      loc.settingsAutoLockPickerTitle.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                        color: ctx.skin.textTertiary,
                      ),
                    ),
                  ),
                ),
                for (var i = 0; i < options.length; i++)
                  GlassRow(
                    label: options[i].$2,
                    isLast: i == options.length - 1,
                    trailing: _selectedTimeout == options[i].$1
                        ? Icon(Icons.check_rounded,
                            size: 18, color: ctx.skin.accent)
                        : null,
                    onTap: () {
                      _saveTimeout(options[i].$1);
                      Navigator.pop(ctx);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showChangeMasterPasswordDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: context.skin.scrim,
      builder: (ctx) => _ChangeMasterPasswordDialog(
        onSubmit: (oldPwd, newPwd) async {
          await ref
              .read(vaultStatusProvider.notifier)
              .changeMasterPassword(oldPwd, newPwd);
          // 旧备份只能用旧密码解开，立刻排一次新备份
          ref.read(vaultRepositoryProvider)?.onChanged?.call();
        },
        onSuccess: () {
          final loc = AppLocalizations.of(context);
          ScaffoldMessenger.of(context).showSnackBar(
            // 旧备份文件用旧密码加密，改密不会动它们，要提醒一下（B9）
            SnackBar(
              content: Text(loc.settingsChangePwdSuccessOldBackups),
              duration: const Duration(seconds: 6),
            ),
          );
        },
      ),
    );
  }

  Future<void> _exportCsv() {
    final loc = AppLocalizations.of(context);
    return _exportPlaintext(
      title: loc.settingsExportCsvTitle,
      // 不说的话，用 CSV 迁移的用户会以为银行卡和身份信息也导出了
      content:
          '${loc.settingsExportCsvContent}\n\n${loc.settingsExportCsvNotIncluded}',
      subject: loc.settingsExportSubject,
      extension: 'csv',
      mimeType: 'text/csv',
      generate: CsvExporter.generate,
    );
  }

  /// 四种条目类型都有的明文导出（Bitwarden JSON），CSV 里放不下银行卡和身份信息。
  Future<void> _exportJson() {
    final loc = AppLocalizations.of(context);
    return _exportPlaintext(
      title: loc.settingsExportJson,
      content:
          '${loc.settingsExportJsonContent}\n\n${loc.settingsExportJsonNotIncluded}',
      subject: loc.settingsExportJsonSubject,
      extension: 'json',
      mimeType: 'application/json',
      generate: JsonExporter.generate,
    );
  }

  /// 明文导出：先警告，再生成文件交给系统分享，分享完删掉临时文件。
  ///
  /// 文件名固定以 `passwords_export_` 开头：进程中途被杀时，启动清理
  /// （AutoBackupService.cleanupStaleTempFiles）靠它认出残留的明文文件。
  Future<void> _exportPlaintext({
    required String title,
    required String content,
    required String subject,
    required String extension,
    required String mimeType,
    required Future<String> Function(
      VaultRepository repo, {
      CategoryRepository? categoryRepo,
    }) generate,
  }) async {
    final loc = AppLocalizations.of(context);
    final repo = ref.read(vaultRepositoryProvider);
    if (repo == null) {
      _showSnack(loc.settingsImportUnlockFirst);
      return;
    }

    final confirmed = await showGlassConfirm(
      context: context,
      title: title,
      content: content,
      cancelLabel: loc.commonCancel,
      confirmLabel: loc.settingsExportCsvConfirm,
      icon: GlassDialogIcon.warn,
    );
    if (!confirmed) return;

    File? file;
    try {
      final text = await generate(
        repo,
        categoryRepo: ref.read(categoryRepositoryProvider),
      );
      final dir = await getTemporaryDirectory();
      final ts = DateTime.now().microsecondsSinceEpoch;
      file = File('${dir.path}/passwords_export_$ts.$extension');
      await file.writeAsString(text);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: mimeType)],
        subject: subject,
        sharePositionOrigin: _shareOrigin(),
      );
    } catch (e, st) {
      if (mounted) {
        _showSnack(loc.settingsExportFailed(
            userErrorMessage(loc, e, st, 'export $extension')));
      }
    } finally {
      if (file != null) {
        if (Platform.isAndroid) CsvExporter.scheduleShareCopyCleanup(file.path);
        if (await file.exists()) {
          try {
            await file.delete();
          } catch (_) {}
        }
      }
    }
  }

  /// file_picker 把选中的文件复制到 App 缓存目录（Android cache/file_picker，iOS tmp），
  /// 不会自己清。Bitwarden CSV 是明文，字节读进内存后就要删。
  Future<void> _clearPickerCache() async {
    try {
      await FilePicker.platform.clearTemporaryFiles();
    } catch (e) {
      // 桌面端没有实现这个方法，也不会产生副本
      debugPrint('Clearing file picker cache failed: $e');
    }
  }

  Future<void> _exportBackup() async {
    final loc = AppLocalizations.of(context);
    final manager = ref.read(sessionManagerProvider);
    final fieldKey = manager.fieldKey;
    final repo = ref.read(vaultRepositoryProvider);
    final categoryRepo = ref.read(categoryRepositoryProvider);

    if (fieldKey == null || repo == null || categoryRepo == null) {
      _showSnack(loc.settingsImportUnlockFirst);
      return;
    }

    // 先说清楚用什么保护：用户常以为改了主密码，旧备份也跟着换密码（B9）
    final confirmed = await showGlassConfirm(
      context: context,
      title: loc.settingsExportEncryptedBackup,
      content: loc.settingsExportBackupNote,
      cancelLabel: loc.commonCancel,
      confirmLabel: loc.settingsExportBackupContinue,
      icon: GlassDialogIcon.lock,
    );
    if (!confirmed || !mounted) return;

    try {
      await BackupService.export(
        repo,
        categoryRepo,
        fieldKey,
        shareSubjectPrefix: loc.settingsExportShareSubject,
        sharePositionOrigin: _shareOrigin(),
      );
    } catch (e) {
      if (mounted) _showSnack(localizeVaultError(loc, e));
    }
  }

  Future<void> _importBackup() async {
    final loc = AppLocalizations.of(context);
    final result = await AutoLockHold.during(
      () => FilePicker.platform.pickFiles(type: FileType.any, withData: true),
    );
    if (result == null || result.files.isEmpty) return;

    final bytes = result.files.first.bytes;
    await _clearPickerCache();
    if (bytes == null) {
      _showSnack(loc.settingsImportReadFileFailed);
      return;
    }
    if (!mounted) return;
    await restoreBackupBytes(bytes);
  }

  /// 导入结束后给出结果。页面还在就直接提示；途中被锁定时页面已经没了，留到
  /// 解锁后由密码库列表页提示，否则用户不知道导入只做了一半。
  void _reportImport(
    StateController<PostUnlockNotice?> notice,
    PostUnlockNotice message, {
    bool interrupted = false,
    Duration? duration,
  }) {
    if (mounted && !interrupted) {
      _showSnack(message(AppLocalizations.of(context)), duration: duration);
    } else {
      notice.state = message;
    }
  }

  Future<void> _importBitwardenCsv() async {
    final loc = AppLocalizations.of(context);
    final result = await AutoLockHold.during(
      () => FilePicker.platform.pickFiles(
        // 手机上 file_picker 会把系统不认识的扩展名（1pux、kdbx）悄悄丢掉：iOS 上解析成
        // dyn. 开头的类型被跳过，Android 上查不到 MIME 类型被忽略，这些文件就会变灰
        // 选不了。格式本来就按文件内容判断，手机上不限制类型
        type: Platform.isIOS || Platform.isAndroid
            ? FileType.any
            : FileType.custom,
        allowedExtensions: Platform.isIOS || Platform.isAndroid
            ? null
            : const ['csv', 'json', 'xml', 'zip', '1pux', 'kdbx'],
        withData: true,
      ),
    );
    if (result == null || result.files.isEmpty) return;

    final bytes = result.files.first.bytes;
    await _clearPickerCache();
    if (bytes == null) {
      _showSnack(loc.settingsImportReadFileFailed);
      return;
    }

    ImportBatch? batch;
    try {
      switch (BwImporter.openFile(bytes)) {
        case ReadyImportFile(batch: final ready):
          batch = ready;
        case final LockedImportFile locked:
          batch = await _unlockImportFile(locked);
      }
    } on CsvFormatNotRecognizedException {
      _showSnack(
        loc.settingsImportCsvUnrecognized,
        duration: const Duration(seconds: 6),
      );
      return;
    } on EncryptedImportFileException {
      _showSnack(
        loc.settingsImportEncryptedFile,
        duration: const Duration(seconds: 6),
      );
      return;
    } on UnsupportedImportFileException catch (e) {
      _showSnack(
        loc.settingsImportUnsupportedFile(e.detail),
        duration: const Duration(seconds: 6),
      );
      return;
    } on FormatException {
      // 编码不对或文件损坏。不用 allowMalformed：替换字符会悄悄改掉密码
      _showSnack(loc.settingsImportReadFileFailed);
      return;
    } catch (e, st) {
      if (mounted) {
        _showSnack(loc.settingsImportBitwardenFailed(
            userErrorMessage(loc, e, st, 'open import file')));
      }
      return;
    }
    if (batch == null || !mounted) return;

    final repo = ref.read(vaultRepositoryProvider);
    if (repo == null) {
      _showSnack(loc.settingsImportUnlockFirst);
      return;
    }

    final progress = ValueNotifier<(int, int)>((0, 0));
    // 导入途中被锁定时本页已销毁，ref 不能再用，先把要用的取出来
    final notice = ref.read(postUnlockNoticeProvider.notifier);
    final manager = ref.read(sessionManagerProvider);

    final importFuture = BwImporter.importBatch(
      batch,
      repo,
      categoryRepo: ref.read(categoryRepositoryProvider),
      onProgress: (cur, tot) => progress.value = (cur, tot),
      shouldStop: () => !identical(manager.database, repo.db),
    );

    final closeDialog = mounted
        ? showImportProgressDialog(context, loc, progress: progress)
        : null;

    ImportResult importResult;
    try {
      importResult = await importFuture;
    } catch (e, st) {
      closeDialog?.call();
      progress.dispose();
      if (mounted) {
        _showSnack(loc.settingsImportBitwardenFailed(
            userErrorMessage(loc, e, st, 'import csv')));
      }
      return;
    }

    closeDialog?.call();
    progress.dispose();

    if (importResult.interrupted) {
      _reportImport(
        notice,
        (loc) => loc.settingsImportInterrupted(
          importResult.imported,
          importResult.total,
        ),
        interrupted: true,
      );
      return;
    }
    _reportImport(
      notice,
      (loc) {
        final skipped = importResult.skipped > 0
            ? loc.settingsImportSuccessSkipped(importResult.skipped)
            : '';
        final errors = importResult.errors.isNotEmpty
            ? loc.settingsImportSuccessErrors(importResult.errors.length)
            : '';
        return loc.settingsImportBitwardenSuccess(
            importResult.imported, skipped, errors);
      },
      duration: const Duration(seconds: 4),
    );
  }

  /// 要密码的导出（Bitwarden 设了文件密码的 JSON、KeePass 的 .kdbx）：和恢复备份
  /// 一样，输错了留在这一步带着提示重输。用户取消时返回 null。
  Future<ImportBatch?> _unlockImportFile(LockedImportFile file) async {
    final loc = AppLocalizations.of(context);
    final keePass = file.kind == LockedImportKind.keePass;
    // 不 dispose：取消时对话框的退场动画还在监听它，提前 dispose 会报
    // “used after being disposed”。它只是个普通对象，没有要释放的资源
    final keyFile =
        file.acceptsKeyFile ? ValueNotifier<PickedKeyFile?>(null) : null;
    String? passwordError;
    while (true) {
      if (!mounted) return null;
      final password = await showDialog<String>(
        context: context,
        barrierColor: context.skin.scrim,
        builder: (_) => BackupPasswordDialog(
          title: keePass
              ? loc.settingsImportFilePasswordKeePass
              : loc.settingsImportFilePasswordBitwarden,
          label: keePass ? null : loc.settingsImportFilePasswordLabel,
          error: passwordError,
          keyFile: keyFile,
          onPickKeyFile: keyFile == null ? null : () => _pickKeyFile(keyFile),
        ),
      );
      // KeePass 的数据库可以没有密码（只用密钥文件），也可以就是空密码，空的也要试
      if (password == null || !mounted) return null;
      if (password.isEmpty && !keePass) {
        passwordError = loc.settingsImportFileWrongPassword;
        continue;
      }

      // 派生密钥要跑好几秒，没有进度提示的话用户会以为没反应，重复点击
      final closeDialog = showImportProgressDialog(context, loc);
      try {
        final batch = await file.unlock(
          password,
          keyFile: keyFile?.value?.bytes,
        );
        closeDialog();
        return batch;
      } on ImportWrongPasswordException {
        closeDialog();
        passwordError = keePass
            ? loc.settingsImportKeePassWrongPassword
            : loc.settingsImportFileWrongPassword;
      } catch (_) {
        closeDialog();
        rethrow;
      }
    }
  }

  Future<void> _pickKeyFile(ValueNotifier<PickedKeyFile?> keyFile) async {
    final result = await AutoLockHold.during(
      () => FilePicker.platform.pickFiles(type: FileType.any, withData: true),
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    await _clearPickerCache();
    final bytes = file.bytes;
    if (bytes == null) {
      if (mounted) {
        _showSnack(AppLocalizations.of(context).settingsImportReadFileFailed);
      }
      return;
    }
    keyFile.value = (name: file.name, bytes: bytes);
  }

  /// 生物识别开关（B2）：打开走原来的绑定流程，关闭时删掉保存的密钥。
  Future<void> _toggleBiometric(bool value) async {
    if (_biometricBusy) return;
    final loc = AppLocalizations.of(context);
    setState(() => _biometricBusy = true);
    try {
      if (value) {
        final bound = await _bindBiometric();
        if (!mounted) return;
        setState(() => _biometricEnabled = bound);
        // 识别失败或取消时也要说一声，否则用户分不清是绑上了还是没绑上
        _showSnack(
          bound ? loc.settingsBiometricEnabled : loc.authSetupBiometricSkipped,
        );
      } else {
        try {
          await ref.read(sessionManagerProvider).disableBiometrics();
        } catch (e, st) {
          if (mounted) {
            _showSnack(userErrorMessage(loc, e, st, 'disable biometrics'));
          }
          await _loadBiometricEnabled();
          return;
        }
        if (!mounted) return;
        setState(() => _biometricEnabled = false);
        _showSnack(loc.settingsBiometricDisabled);
      }
    } finally {
      if (mounted) setState(() => _biometricBusy = false);
    }
  }

  Future<bool> _bindBiometric() async {
    final loc = AppLocalizations.of(context);
    final ok = await BiometricService.authenticate(
      reason: loc.authSetupBiometricReason,
    );
    if (!ok) return false;
    try {
      await ref.read(vaultStatusProvider.notifier).saveBiometricKey();
      return true;
    } catch (e) {
      debugPrint('Save biometric key failed: ${e.runtimeType}');
      return false;
    }
  }

  Future<void> _openLink(Uri uri) async {
    final loc = AppLocalizations.of(context);
    var ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Open link failed: ${e.runtimeType}');
    }
    if (!ok && mounted) _showSnack(loc.settingsOpenLinkFailed);
  }

  void _showLicenses() {
    ThirdPartyLicenses.ensureRegistered();
    showLicensePage(
      context: context,
      applicationVersion: _appVersion,
    );
  }

  void _showSnack(String msg, {Duration? duration}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: duration ?? const Duration(seconds: 3),
      ),
    );
  }

  // ── UI ───────────────────────────────────────────────────────────

  String _timeoutLabel(AppLocalizations loc) {
    final options = _timeoutOptions(loc);
    return options
        .firstWhere(
          (e) => e.$1 == _selectedTimeout,
          orElse: () => options.first,
        )
        .$2;
  }

  /// 上次备份失败的目标。
  List<BackupTarget> get _failingTargets =>
      ref.watch(backupStatusProvider).valueOrNull?.failing ?? const [];

  String _lastSuccessDetail(AppLocalizations loc, DateTime? time) =>
      time == null
          ? loc.settingsLastBackupNever
          : formatBackupTime(context, time);

  String? _autoBackupBanner(AppLocalizations loc) {
    if (Platform.isIOS && !_autoBackupConfigured) {
      // 直接点“备份文件夹”不经过说明弹窗，提示条里也带上这句
      return '${loc.settingsBannerIosNotConfigured}\n'
          '${loc.iosBackupWirelessDataNote}';
    }
    final failing = _failingTargets;
    if (failing.isNotEmpty) {
      return loc.settingsBannerLastBackupFailed([
        for (final target in failing)
          switch (target) {
            BackupTarget.local => loc.settingsBackupTargetLocal,
            BackupTarget.iCloud => 'iCloud',
            BackupTarget.googleDrive => 'Google Drive',
          },
      ].join(loc.settingsBackupTargetSeparator));
    }
    if (_autoBackupDir == null) {
      if (Platform.isAndroid) {
        return loc.settingsBannerAndroidDefault;
      }
      if (Platform.isIOS) {
        return loc.settingsBannerIosCloudOnly;
      }
      return loc.settingsBannerDefault;
    }
    if (_autoBackupDirInsideSandbox) {
      return loc.settingsBannerSandboxWarning;
    }
    return null;
  }

  String? _gDriveDetail(AppLocalizations loc) {
    if (!_gDriveEnabled) return loc.settingsGDriveSignInRequired;
    if (!_gDriveChecked) return loc.settingsGDriveChecking;
    return _gDriveIssue == null ? loc.settingsGDriveConnected : null;
  }

  String? _gDriveIssueText(AppLocalizations loc) => switch (_gDriveIssue) {
        null => null,
        GDriveIssue.signInRequired => loc.settingsGDriveSessionExpired,
        GDriveIssue.permissionMissing => loc.settingsGDrivePermissionMissing,
        GDriveIssue.quotaExceeded => loc.settingsGDriveQuotaExceeded,
        GDriveIssue.offline => loc.settingsGDriveOffline,
        GDriveIssue.other => loc.settingsGDriveUploadFailed,
      };

  /// 卡片里的行：最后一行不画分割线。条件行用 `if` 加进列表，不再用占位的
  /// SizedBox（那样前一行仍然以为自己不是最后一行，多出一条线）。
  Widget _glassRows(List<GlassRow Function(bool isLast)> rows) => Column(
        children: [
          for (var i = 0; i < rows.length; i++) rows[i](i == rows.length - 1),
        ],
      );

  /// 云备份卡片的行。一行都没有时整个分组不显示。
  List<GlassRow Function(bool isLast)> _cloudRows(
    AppLocalizations loc,
    BackupStatus? backupStatus,
  ) =>
      [
        // 不能用时也显示并写明原因：直接藏掉，用户不知道是手机设置的问题
        if (CloudBackupService.isICloudAvailable)
          (last) => GlassRow(
                icon: Icons.cloud_outlined,
                label: loc.settingsICloudBackup,
                subtitle: _iCloudEnabled
                    ? _iCloudUploadText(loc)
                    : _iCloudChecked && !_iCloudUsable
                        ? loc.settingsICloudUnavailableHint
                        : null,
                isLast: last,
                trailing: GlassSwitch(
                  value: _iCloudEnabled,
                  onChanged: _toggleICloud,
                ),
              ),
        if (CloudBackupService.isGDriveAvailable)
          (last) => GlassRow(
                icon: Icons.add_to_drive_outlined,
                label: loc.settingsGDriveBackup,
                subtitle: _gDriveIssueText(loc) ?? _gDriveDetail(loc),
                isLast: last,
                onTap: _gDriveEnabled && (_gDriveIssue?.needsSignIn ?? false)
                    ? _reSignInGoogle
                    : null,
                trailing: GlassSwitch(
                  value: _gDriveEnabled,
                  onChanged: _toggleGDrive,
                ),
              ),
        if (_iCloudEnabled)
          (last) => GlassRow(
                icon: Icons.history_rounded,
                label: loc.settingsLastBackupICloud,
                subtitle: _lastSuccessDetail(
                  loc,
                  backupStatus?.iCloud.lastSuccessAt,
                ),
                isLast: last,
              ),
        if (_gDriveEnabled)
          (last) => GlassRow(
                icon: Icons.history_rounded,
                label: loc.settingsLastBackupGDrive,
                subtitle: _lastSuccessDetail(
                  loc,
                  backupStatus?.googleDrive.lastSuccessAt,
                ),
                isLast: last,
              ),
      ];

  bool get _autoBackupBannerIsWarning =>
      (Platform.isIOS && !_autoBackupConfigured) ||
      _failingTargets.isNotEmpty ||
      (_autoBackupDir != null && _autoBackupDirInsideSandbox);

  String _backupDirDetail(AppLocalizations loc) {
    if (_autoBackupDir != null) return _autoBackupDir!;
    if (Platform.isIOS) {
      return _autoBackupConfigured
          ? loc.settingsBackupDirDetailNoLocalFolder
          : loc.settingsBackupDirDetailNotConfigured;
    }
    return _defaultBackupDir != null
        ? loc.settingsBackupDirDetailDefault
        : loc.settingsBackupDirDetailLoading;
  }

  /// 「导入与导出」二级页：只是一个列表，点了调用本页原有的方法。用根导航器
  /// push，盖住底部导航。弹窗、进度框都弹在根导航器上，会盖在二级页上面；
  /// 提示条走同一个 ScaffoldMessenger，二级页有自己的 Scaffold，能看到。
  void _openDataTransfer() {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => _DataTransferPage(
          onExportBackup: _exportBackup,
          onImportBackup: _importBackup,
          onImportCsv: _importBitwardenCsv,
          onExportCsv: _exportCsv,
          onExportJson: _exportJson,
        ),
      ),
    );
  }

  /// 「外观」二级页：和「导入与导出」一样用根导航器 push，盖住底部导航。
  void _openAppearance() {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(builder: (_) => const AppearanceScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // paddingOf：键盘动画不触发重建。MainShell 已经把底部导航的高度算进去了
    final bottomPad = MediaQuery.paddingOf(context).bottom + 16;
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final currentLocale = ref.watch(localeProvider);
    final currentSkin = ref.watch(skinProvider);
    final banner = _autoBackupBanner(loc);
    final backupStatus = ref.watch(backupStatusProvider).valueOrNull;
    final cloudRows = _cloudRows(loc, backupStatus);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      body: GlassBackground(
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            slivers: [
              GlassSliverLargeTitle(title: loc.settingsTitle),
              SliverList.list(
                children: [
                  // 通用
                  GlassSectionTitle(label: loc.settingsSectionGeneral),
                  GlassCard(
                    child: _glassRows([
                      (last) => GlassRow(
                            icon: Icons.language_rounded,
                            label: loc.settingsLanguageTitle,
                            detail: _languageDetail(loc, currentLocale),
                            showChevron: true,
                            isLast: last,
                            onTap: _showLanguagePicker,
                          ),
                      (last) => GlassRow(
                            icon: Icons.palette_outlined,
                            label: loc.settingsAppearance,
                            detail: appSkinName(loc, currentSkin),
                            showChevron: true,
                            isLast: last,
                            onTap: _openAppearance,
                          ),
                    ]),
                  ),

                  // 安全
                  GlassSectionTitle(label: loc.settingsSectionSecurity),
                  GlassCard(
                    child: _glassRows([
                      (last) => GlassRow(
                            icon: Icons.lock_clock_outlined,
                            label: loc.settingsAutoLock,
                            detail: _timeoutLabel(loc),
                            showChevron: true,
                            isLast: last,
                            onTap: _showTimeoutPicker,
                          ),
                      if (_biometricAvailable || _biometricShowAnyway)
                        (last) => GlassRow(
                              icon: Icons.fingerprint_rounded,
                              label: loc.settingsBiometricUnlock,
                              isLast: last,
                              trailing: GlassSwitch(
                                value: _biometricEnabled ?? false,
                                onChanged:
                                    _biometricEnabled == null || _biometricBusy
                                        ? null
                                        : _toggleBiometric,
                              ),
                            ),
                      (last) => GlassRow(
                            icon: Icons.password_rounded,
                            label: loc.settingsChangeMasterPassword,
                            showChevron: true,
                            isLast: last,
                            onTap: _showChangeMasterPasswordDialog,
                          ),
                      if (SettingsScreen.screenSecuritySupported())
                        (last) => GlassRow(
                              icon: Icons.screenshot_outlined,
                              label: loc.settingsAllowScreenshots,
                              subtitle: loc.settingsAllowScreenshotsDetail,
                              isLast: last,
                              trailing: GlassSwitch(
                                value: _allowScreenshots,
                                onChanged: _setAllowScreenshots,
                              ),
                            ),
                      if (SettingsScreen.autofillSupported())
                        (last) => GlassRow(
                              icon: Icons.password_outlined,
                              label: loc.settingsAutofill,
                              detail: switch (_autofillEnabled) {
                                null => null,
                                true => loc.settingsAutofillOn,
                                false => loc.settingsAutofillOff,
                              },
                              showChevron: true,
                              isLast: last,
                              onTap: _showAutofillDialog,
                            ),
                      if (SettingsScreen.autofillSupported())
                        (last) => GlassRow(
                              icon: Icons.timer_outlined,
                              label: loc.settingsAutofillCopyCode,
                              subtitle: loc.settingsAutofillCopyCodeDetail,
                              isLast: last,
                              trailing: GlassSwitch(
                                value: _autofillCopyCode ?? false,
                                onChanged: _autofillCopyCode == null
                                    ? null
                                    : _setAutofillCopyCode,
                              ),
                            ),
                    ]),
                  ),

                  // 密码库
                  GlassSectionTitle(label: loc.settingsSectionVault),
                  GlassCard(
                    child: _glassRows([
                      (last) => GlassRow(
                            icon: Icons.health_and_safety_outlined,
                            label: loc.settingsHealthReport,
                            showChevron: true,
                            isLast: last,
                            onTap: () => context.push('/health'),
                          ),
                      (last) => GlassRow(
                            icon: Icons.category_outlined,
                            label: loc.catTitle,
                            showChevron: true,
                            isLast: last,
                            onTap: () => context.push('/categories'),
                          ),
                      (last) => GlassRow(
                            icon: Icons.delete_outline_rounded,
                            label: loc.vaultTrashTitle,
                            showChevron: true,
                            isLast: last,
                            onTap: () => context.push('/trash'),
                          ),
                    ]),
                  ),

                  // 备份与同步：本机、云端两张卡，下面是从备份恢复
                  GlassSectionTitle(label: loc.settingsSectionBackupSync),
                  if (banner != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                          kHPadding + 4, 0, kHPadding + 4, 8),
                      child: Text(
                        banner,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: _autoBackupBannerIsWarning
                              ? skin.warning
                              : skin.textTertiary,
                        ),
                      ),
                    ),
                  _SubgroupLabel(label: loc.settingsBackupLocalGroup),
                  GlassCard(
                    child: _glassRows([
                      if (Platform.isIOS && !_autoBackupConfigured)
                        (last) => GlassRow(
                              icon: Icons.shield_outlined,
                              label: loc.settingsCompleteIosSetup,
                              showChevron: true,
                              isLast: last,
                              onTap: _showIosAutoBackupSetupDialog,
                            ),
                      (last) => GlassRow(
                            icon: Icons.folder_outlined,
                            label: loc.settingsBackupFolder,
                            detail: _backupDirDetail(loc),
                            showChevron: true,
                            isLast: last,
                            onTap: _pickAutoBackupDir,
                          ),
                      (last) => GlassRow(
                            icon: Icons.backup_outlined,
                            label: _backupBusy
                                ? loc.settingsBackupInProgress
                                : loc.settingsBackupNow,
                            showChevron: !_backupBusy,
                            isLast: last,
                            trailing: _backupBusy
                                ? SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: skin.textTertiary,
                                    ),
                                  )
                                : null,
                            // 执行中禁用：连点会排一串备份
                            onTap: _backupBusy ? null : _triggerAutoBackupNow,
                          ),
                      if (!Platform.isIOS || _autoBackupDir != null)
                        (last) => GlassRow(
                              icon: Icons.history_rounded,
                              label: loc.settingsLastBackupLocal,
                              subtitle: _lastSuccessDetail(
                                loc,
                                backupStatus?.local.lastSuccessAt,
                              ),
                              isLast: last,
                            ),
                      if (_autoBackupDir != null)
                        (last) => GlassRow(
                              icon: Platform.isIOS
                                  ? Icons.folder_off_outlined
                                  : Icons.restart_alt_rounded,
                              label: Platform.isIOS
                                  ? loc.settingsIosStopLocalBackup
                                  : loc.settingsResetToDefaultFolder,
                              isLast: last,
                              onTap: _clearAutoBackupDir,
                            ),
                    ]),
                  ),
                  // 云端：一行都没有时整张卡连同小标题都不显示
                  if (cloudRows.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _SubgroupLabel(label: loc.settingsBackupCloudGroup),
                    GlassCard(child: _glassRows(cloudRows)),
                  ],
                  const SizedBox(height: 14),
                  GlassCard(
                    child: GlassRow(
                      icon: Icons.settings_backup_restore_rounded,
                      label: loc.settingsRestoreFromBackup,
                      showChevron: true,
                      isLast: true,
                      onTap: () => context.push('/restore'),
                    ),
                  ),

                  // 数据
                  GlassSectionTitle(label: loc.settingsSectionData),
                  GlassCard(
                    child: GlassRow(
                      icon: Icons.import_export_rounded,
                      label: loc.settingsDataTransfer,
                      showChevron: true,
                      isLast: true,
                      onTap: _openDataTransfer,
                    ),
                  ),

                  // 关于
                  GlassSectionTitle(label: loc.settingsSectionAbout),
                  GlassCard(
                    child: _glassRows([
                      (last) => GlassRow(
                            icon: Icons.info_outline_rounded,
                            label: loc.settingsVersionTitle,
                            detail: _appVersion,
                            isLast: last,
                          ),
                      (last) => GlassRow(
                            icon: Icons.mail_outline_rounded,
                            label: loc.settingsFeedback,
                            detail: AppLinks.feedbackUri == null
                                ? loc.settingsComingSoon
                                : null,
                            showChevron: AppLinks.feedbackUri != null,
                            isLast: last,
                            onTap: AppLinks.feedbackUri == null
                                ? null
                                : () => _openLink(AppLinks.feedbackUri!),
                          ),
                      (last) => GlassRow(
                            icon: Icons.privacy_tip_outlined,
                            label: loc.settingsPrivacyPolicy,
                            detail: AppLinks.privacyPolicyUri == null
                                ? loc.settingsComingSoon
                                : null,
                            showChevron: AppLinks.privacyPolicyUri != null,
                            isLast: last,
                            onTap: AppLinks.privacyPolicyUri == null
                                ? null
                                : () => _openLink(AppLinks.privacyPolicyUri!),
                          ),
                      (last) => GlassRow(
                            icon: Icons.description_outlined,
                            label: loc.settingsLicenses,
                            showChevron: true,
                            isLast: last,
                            onTap: _showLicenses,
                          ),
                    ]),
                  ),
                ],
              ),
              SliverPadding(padding: EdgeInsets.only(bottom: bottomPad)),
            ],
          ),
        ),
      ),
    );
  }
}

/// 同一分组里区分几张卡的小号次级标题（「备份与同步」下的本机 / 云端）。
/// 故意不用 [GlassSectionTitle]：那样看起来像两个独立分组。
class _SubgroupLabel extends StatelessWidget {
  final String label;

  const _SubgroupLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding + 4, 0, kHPadding + 4, 6),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: context.skin.textTertiary,
        ),
      ),
    );
  }
}

/// 「导入与导出」二级页。业务逻辑仍在 `_SettingsScreenState`，这里只摆几行，
/// 点了调用传进来的回调（ADR-10）。
class _DataTransferPage extends StatelessWidget {
  final Future<void> Function() onExportBackup;
  final Future<void> Function() onImportBackup;
  final Future<void> Function() onImportCsv;
  final Future<void> Function() onExportCsv;
  final Future<void> Function() onExportJson;

  const _DataTransferPage({
    required this.onExportBackup,
    required this.onImportBackup,
    required this.onImportCsv,
    required this.onExportCsv,
    required this.onExportJson,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    // 根导航器上的页面不在 MainShell 里，拿到的是真实安全区
    final bottomPad = MediaQuery.paddingOf(context).bottom + 16;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              GlassPageHeader(
                title: loc.settingsDataTransfer,
                // 这一页不是 go_router 的路由，直接退本导航器
                onBack: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(0, 8, 0, bottomPad),
                  children: [
                    GlassCard(
                      child: Column(
                        children: [
                          GlassRow(
                            icon: Icons.backup_outlined,
                            label: loc.settingsExportEncryptedBackup,
                            showChevron: true,
                            onTap: onExportBackup,
                          ),
                          GlassRow(
                            icon: Icons.restore_outlined,
                            label: loc.settingsImportBackup,
                            showChevron: true,
                            onTap: onImportBackup,
                          ),
                          GlassRow(
                            icon: Icons.upload_file_outlined,
                            label: loc.settingsImportCsv,
                            subtitle: loc.settingsImportCsvSources,
                            showChevron: true,
                            onTap: onImportCsv,
                          ),
                          GlassRow(
                            icon: Icons.table_rows_outlined,
                            label: loc.settingsExportCsv,
                            showChevron: true,
                            onTap: onExportCsv,
                          ),
                          GlassRow(
                            icon: Icons.data_object_rounded,
                            label: loc.settingsExportJson,
                            subtitle: loc.settingsExportJsonSubtitle,
                            showChevron: true,
                            isLast: true,
                            onTap: onExportJson,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChangeMasterPasswordDialog extends StatefulWidget {
  final Future<void> Function(String oldPwd, String newPwd) onSubmit;
  final VoidCallback onSuccess;

  const _ChangeMasterPasswordDialog({
    required this.onSubmit,
    required this.onSuccess,
  });

  @override
  State<_ChangeMasterPasswordDialog> createState() =>
      _ChangeMasterPasswordDialogState();
}

class _ChangeMasterPasswordDialogState
    extends State<_ChangeMasterPasswordDialog> {
  final _oldCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _newCtrl.addListener(_onInputChanged);
    _oldCtrl.addListener(_onInputChanged);
    _confirmCtrl.addListener(_onInputChanged);
  }

  /// 改了输入之后上一次的错误就不再成立，留着会让人以为新输入也不对。
  void _onInputChanged() {
    setState(() {
      if (!_submitting) _error = null;
    });
  }

  @override
  void dispose() {
    _oldCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      !_submitting &&
      _oldCtrl.text.isNotEmpty &&
      _newCtrl.text.length >= 8 &&
      _confirmCtrl.text == _newCtrl.text;

  Future<void> _handleSubmit() async {
    final loc = AppLocalizations.of(context);
    if (_oldCtrl.text.isEmpty) {
      setState(() => _error = loc.settingsChangePwdCurrentRequired);
      return;
    }
    if (_newCtrl.text.length < 8) {
      setState(() => _error = loc.authSetupPasswordTooShort);
      return;
    }
    if (_confirmCtrl.text != _newCtrl.text) {
      setState(() => _error = loc.authSetupPasswordMismatch);
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await widget.onSubmit(_oldCtrl.text, _newCtrl.text);
      if (mounted) {
        Navigator.of(context).pop();
        widget.onSuccess();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = localizeVaultError(loc, e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    // 取消按钮提交时已禁用，系统返回键也要拦住：修改还在后台进行，用户却以为取消了，
    // 结果成败都看不到提示。
    return PopScope(
      canPop: !_submitting,
      child: GlassDialog(
        maxWidth: 320,
        headerIconBg: skin.fillSubtle,
        headerIconRadius: 12,
        headerIcon: Icon(
          Icons.lock_outline_rounded,
          size: 20,
          color: skin.textPrimary,
        ),
        title: loc.settingsChangePwdTitle,
        subtitle: loc.settingsChangePwdSubtitle,
        body: Padding(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PwdFieldCard(
                label: loc.settingsChangePwdCurrentLabel,
                hint: loc.settingsChangePwdInputHint,
                controller: _oldCtrl,
                autofocus: true,
              ),
              const SizedBox(height: 6),
              _PwdFieldCard(
                label: loc.settingsChangePwdNewLabel,
                hint: loc.settingsChangePwdInputHint,
                controller: _newCtrl,
              ),
              const SizedBox(height: 6),
              _PwdFieldCard(
                label: loc.settingsChangePwdConfirmLabel,
                hint: loc.settingsChangePwdInputHint,
                controller: _confirmCtrl,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 10, 2, 12),
                child: _PwdStrengthMeter(password: _newCtrl.text),
              ),
            ],
          ),
        ),
        // 放在 footer：键盘弹起时 body 只露出一部分，错误写在 body 末尾会被裁掉
        footer: _error == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: skin.warning,
                  ),
                ),
              ),
        actions: [
          GlassDialogAction(
            label: loc.commonCancel,
            onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          ),
          GlassDialogAction(
            label: loc.commonConfirm,
            emphasized: true,
            onPressed: _canSubmit ? _handleSubmit : null,
            leading: _submitting
                ? SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: skin.textPrimary,
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

class _PwdFieldCard extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool autofocus;

  const _PwdFieldCard({
    required this.label,
    required this.hint,
    required this.controller,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
      decoration: BoxDecoration(
        color: skin.fillSubtle,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 以前是写死的英文 CURRENT / NEW / CONFIRM 加一行本地化小字，
          // 中文界面里混着英文（B27）
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: skin.textTertiary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 1),
          TextField(
            controller: controller,
            obscureText: true,
            autofocus: autofocus,
            autocorrect: false,
            enableSuggestions: false,
            style: TextStyle(
              fontSize: 14,
              color: skin.textPrimary,
              letterSpacing: 0.5,
              fontFamily: kMonoFamily,
            ),
            cursorColor: skin.textPrimary,
            decoration: InputDecoration(
              isDense: true,
              filled: false,
              fillColor: Colors.transparent,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              hintText: hint,
              hintStyle: TextStyle(
                fontSize: 14,
                color: skin.textDisabled,
                letterSpacing: 0.5,
                fontFamily: kMonoFamily,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PwdStrengthMeter extends StatelessWidget {
  final String password;

  const _PwdStrengthMeter({required this.password});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final strength =
        password.isEmpty ? null : PasswordGenerator.evaluate(password);
    final filled = switch (strength) {
      null => 0,
      PasswordStrength.weak => 1,
      PasswordStrength.fair => 3,
      PasswordStrength.strong => 4,
      PasswordStrength.veryStrong => 5,
    };
    final skin = context.skin;
    // 配色和详情页的强度条一致：弱 danger、一般 warning、强 success
    final (label, color) = switch (strength) {
      null => (loc.authSetupStrengthUnknown, skin.textDisabled),
      PasswordStrength.weak => (loc.authSetupStrengthWeak, skin.danger),
      PasswordStrength.fair => (loc.authSetupStrengthFair, skin.warning),
      PasswordStrength.strong => (loc.authSetupStrengthStrong, skin.success),
      PasswordStrength.veryStrong => (
          loc.authSetupStrengthVeryStrong,
          skin.success
        ),
    };

    return Row(
      children: [
        Expanded(
          child: Row(
            children: List.generate(5, (i) {
              final on = i < filled;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i == 4 ? 0 : 3),
                  child: Container(
                    height: 3,
                    decoration: BoxDecoration(
                      color: on ? color : skin.fillSubtle,
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: strength == null ? FontWeight.w400 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
