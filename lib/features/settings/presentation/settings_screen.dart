import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../auth/providers/auth_provider.dart';
import '../../../core/crypto/password_generator.dart';
import '../../../core/desktop/desktop_shell.dart';
import '../../../core/layout/duo_layout.dart';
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
import '../../../core/theme/keys/key_art.dart';
import '../../../core/theme/skin_provider.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/line_break.dart';
import '../../categories/data/category_repository.dart';
import '../../categories/providers/category_provider.dart';
import '../../sync/presentation/sync_strings.dart' show syncTimeText;
import '../../vault/data/vault_repository.dart';
import '../../vault/providers/vault_providers.dart';
import '../data/app_links.dart';
import '../data/auto_backup_service.dart';
import '../data/backup_service.dart';
import '../data/backup_status.dart';
import '../data/bitwarden_importer.dart';
import '../data/cloud_backup_service.dart';
import '../data/csv_exporter.dart';
import '../data/export_file.dart';
import '../data/json_exporter.dart';
import '../data/plaintext_share.dart';
import '../data/third_party_licenses.dart';
import '../providers/backup_health_provider.dart';
import 'appearance_screen.dart';
import 'backup_format.dart';
import 'backup_restore_flow.dart';
import 'hotkey_dialog.dart';
import 'import_progress_dialog.dart';
import 'settings_duo.dart';
import 'settings_widgets.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  /// 测试里替换平台判断（这两项只在 Android 上有）。
  @visibleForTesting
  static bool Function() screenSecuritySupported =
      () => ScreenSecurityService.isSupported;
  @visibleForTesting
  static bool Function() autofillSupported =
      () => AutofillStatusService.isSupported;

  /// 这两行云端备份在哪些平台上显示。Mac 版还没有描述文件和 Google 客户端配置，
  /// 先都不显示；要打开就去掉各自那一行的平台判断。恢复页也按它判断，测试里可以替换。
  static bool Function() iCloudSupported =
      () => !_onMac && CloudBackupService.isICloudAvailable;
  @visibleForTesting
  static bool Function() gDriveSupported =
      () => !_onMac && CloudBackupService.isGDriveAvailable;

  /// 测试跑在 Mac 上，但默认按手机算
  static bool get _onMac => defaultTargetPlatform == TargetPlatform.macOS;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen>
    with BackupRestoreFlow, WidgetsBindingObserver {
  bool _biometricAvailable = false;

  /// 只录入了安全等级低的人脸识别：说明原因，开关不能开
  bool _biometricWeakFace = false;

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

  bool get _showBiometricRow =>
      _biometricAvailable || _biometricShowAnyway || _biometricWeakFace;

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
    BiometricService.isWeakFaceOnly().then(
      (v) => mounted ? setState(() => _biometricWeakFace = v) : null,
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
    // 切回 App 时刷新自动填充和 iCloud 的状态
    if (state == AppLifecycleState.resumed) {
      _loadAutofillStatus();
      if (SettingsScreen.iCloudSupported()) _checkICloudUsable();
      _refreshICloudUpload();
      // 可能刚接上移动硬盘
      if (_autoBackupDirLost) _loadAutoBackupDir();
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
    final iCloud = SettingsScreen.iCloudSupported()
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
    if (SettingsScreen.iCloudSupported()) {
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

  /// “立即备份”（或开启备份后的首次备份）正在进行或在排队的有几个。
  int _backupsRunning = 0;
  bool get _backupBusy => _backupsRunning > 0;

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

  /// 打不开选好的文件夹了，见 [AutoBackupService.backupDirectoryLost]。
  bool _autoBackupDirLost = false;

  /// 每次读取、改动备份目录加一，晚回来的旧结果不能盖掉新选的。
  int _autoBackupDirTurn = 0;

  Future<void> _loadAutoBackupDir() async {
    final turn = ++_autoBackupDirTurn;
    bool stale() => !mounted || turn != _autoBackupDirTurn;
    final dir = await AutoBackupService.getBackupDirectory();
    final defaultDir = await AutoBackupService.getDefaultBackupDirectory();
    final configured = await AutoBackupService.isAutoBackupConfigured();
    if (stale()) return;
    setState(() {
      _autoBackupDir = dir;
      _defaultBackupDir = defaultDir;
      _autoBackupConfigured = configured;
    });
    // 目录在网络共享上时，这两个可能要等很久，不能让上面的跟着等
    final lost = await AutoBackupService.backupDirectoryLost();
    final insideSandbox =
        dir != null ? await AutoBackupService.isInsideSandbox(dir) : false;
    if (stale()) return;
    setState(() {
      _autoBackupDirInsideSandbox = insideSandbox;
      _autoBackupDirLost = lost;
    });
  }

  Future<void> _pickAutoBackupDir() async {
    final loc = AppLocalizations.of(context);
    if (AutoBackupService.isIos) {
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
      _autoBackupDirTurn++;
      final configured = await AutoBackupService.isAutoBackupConfigured();
      if (mounted) {
        setState(() {
          _autoBackupDir = displayName;
          _autoBackupDirInsideSandbox = false;
          _autoBackupDirLost = false;
          _autoBackupConfigured = configured;
        });
      }
      await _runBackupNow(setupMessage: loc.settingsAutoBackupDirSet);
      return;
    }

    final start = _autoBackupDir ?? _defaultBackupDir;
    final picked = await AutoLockHold.during(
      () => pickFolder(
        dialogTitle: stripLineBreakHints(loc.settingsPickFolderDialogTitle),
        // 还没备份过时默认文件夹不存在，Windows 会报错，窗口打不开
        initialDirectory:
            start != null && Directory(start).existsSync() ? start : null,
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
    if (!await AutoBackupService.probeWritable(picked) ||
        !await AutoBackupService.setBackupDirectory(picked)) {
      _showSnack(
        loc.settingsBackupDirNotWritable,
        duration: const Duration(seconds: 5),
      );
      return;
    }
    _autoBackupDirTurn++;

    final configured = await AutoBackupService.isAutoBackupConfigured();
    if (mounted) {
      setState(() {
        _autoBackupDir = picked;
        _autoBackupDirInsideSandbox = insideSandbox;
        _autoBackupDirLost = false;
        _autoBackupConfigured = configured;
      });
    }
    await _runBackupNow(setupMessage: loc.settingsAutoBackupDirSetGeneric);
  }

  Future<void> _clearAutoBackupDir() async {
    final loc = AppLocalizations.of(context);
    final ios = AutoBackupService.isIos;
    if (ios) {
      // iOS 上没有“默认目录”：清掉就是停用本地备份，要先说清楚
      final confirmed = await showGlassConfirm(
        context: context,
        title: loc.settingsIosStopLocalBackupTitle,
        content: _iCloudEnabled || _gDriveEnabled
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
    _autoBackupDirTurn++;
    final configured = await AutoBackupService.isAutoBackupConfigured();
    if (mounted) {
      setState(() {
        _autoBackupDir = null;
        _autoBackupDirInsideSandbox = false;
        _autoBackupDirLost = false;
        _autoBackupConfigured = configured;
      });
    }
    if (ios) {
      _showSnack(
        configured
            ? loc.settingsIosLocalBackupStopped
            : loc.settingsBackupDirCleared,
      );
      return;
    }
    // 和选了新目录一样马上备份一次：默认目录里还没有当前内容的备份，内容不变的话
    // 之后也不会有别的时机去写
    await _runBackupNow(setupMessage: loc.settingsBackupDirClearedGeneric);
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
        headerIconBg: GlassDialogIcon.cloud.bgOf(ctx.skin),
        headerIconRadius: GlassDialogIcon.cloud.radius,
        headerIcon: GlassDialogIcon.cloud.iconOf(ctx.skin),
        title: loc.settingsIosAutoBackupSetupTitle,
        body: Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            '${loc.settingsIosAutoBackupSetupContent}\n\n'
            '${loc.iosBackupWirelessDataNote}',
            style: dialogBodyStyle(ctx.skin),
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
  /// 备份）的提示，和备份结果拼在一起显示。这时已有备份在跑也不能跳过：那一次不知道
  /// 新开的位置，要排在它后面再备份一次。
  Future<void> _runBackupNow({String? setupMessage}) async {
    final loc = AppLocalizations.of(context);
    if (!mounted || (_backupBusy && setupMessage == null)) return;
    final manager = ref.read(sessionManagerProvider);
    final fieldKey = manager.fieldKey;
    final repo = ref.read(vaultRepositoryProvider);
    final categoryRepo = ref.read(categoryRepositoryProvider);
    if (fieldKey == null || repo == null || categoryRepo == null) {
      _showSnack(setupMessage ?? loc.settingsBackupNowUnlockFirst);
      return;
    }
    setState(() => _backupsRunning++);
    final BackupRunResult result;
    try {
      result = await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    } finally {
      if (mounted) setState(() => _backupsRunning--);
    }
    unawaited(_refreshGDriveIssue());
    // 提示里只有“已是最新”要看上传状态，别的情况不等它
    final refreshed = _refreshICloudUpload();
    if (result.upToDate) await refreshed;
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
    if (r.upToDate) {
      // 写进 iCloud 只代表存到了本机，没传上去就不能说“已是最新”
      if (_iCloudUpload
          case ICloudUploadState.quotaExceeded || ICloudUploadState.failed) {
        return _iCloudUploadText(loc)!;
      }
      return loc.settingsBackupUpToDate;
    }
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

  /// 分享面板的锚点。iOS 上必须整个落在屏幕内，超出一点 share_plus 就报错，导出失败。
  /// 导出是从盖在上面的二级页触发的，iOS 转场会把下面的设置页左移三分之一屏，
  /// 所以只取它还在屏幕里的部分。
  Rect _shareOrigin() {
    final view = View.of(context);
    final screen = Offset.zero & (view.physicalSize / view.devicePixelRatio);
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return screen;
    final visible =
        (box.localToGlobal(Offset.zero) & box.size).intersect(screen);
    return visible.isEmpty ? screen : visible;
  }

  Future<void> _showLanguagePicker() async {
    final loc = AppLocalizations.of(context);
    await showSettingsChoiceSheet<AppLocale>(
      context: context,
      title: loc.localeChooseDialogTitle,
      options: [
        for (final option in AppLocale.values)
          (option, _languageDetail(loc, option)),
      ],
      current: ref.read(localeProvider),
      onSelected: (option) => ref.read(localeProvider.notifier).set(option),
    );
  }

  /// 语言用它自己的名字显示，看不懂当前界面语言的人也能找到
  String _languageDetail(AppLocalizations loc, AppLocale value) =>
      value.nativeName ?? loc.localeSystem;

  Future<void> _showTimeoutPicker() async {
    final loc = AppLocalizations.of(context);
    await showSettingsChoiceSheet<String>(
      context: context,
      title: loc.settingsAutoLockPickerTitle,
      options: _timeoutOptions(loc),
      current: _selectedTimeout,
      onSelected: _saveTimeout,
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
      subject: stripLineBreakHints(loc.settingsExportSubject),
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
      subject: stripLineBreakHints(loc.settingsExportJsonSubject),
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

    // 保存窗口开着时可能被锁定，那时本页已销毁，ref 不能再用，先把要用的取出来
    final notice = ref.read(postUnlockNoticeProvider.notifier);
    final manager = ref.read(sessionManagerProvider);
    final db = manager.database;
    try {
      final text = await generate(
        repo,
        categoryRepo: ref.read(categoryRepositoryProvider),
      );
      if (exportsToFile) {
        final saved = await saveExportFile(
          utf8.encode(text),
          fileName: 'keystow_export.$extension',
          dialogTitle: subject,
          stillUnlocked: () => identical(manager.database, db),
        );
        if (saved) _showSnack(loc.commonDone);
        return;
      }
      final dir = await getTemporaryDirectory();
      final ts = DateTime.now().microsecondsSinceEpoch;
      // 生成期间锁定了的话本页已经没了，锚点也取不到
      await sharePlaintextFile(
        File('${dir.path}/passwords_export_$ts.$extension'),
        text,
        mimeType: mimeType,
        subject: subject,
        sharePositionOrigin: mounted ? _shareOrigin() : Rect.zero,
        lockChanges: manager.changes,
        stillUnlocked: () => mounted && identical(manager.database, db),
      );
    } on ExportLockedException {
      _reportImport(
        notice,
        (loc) => loc.settingsExportFailed(loc.shellLocked),
        interrupted: true,
      );
    } catch (e, st) {
      if (mounted) {
        _showSnack(loc.settingsExportFailed(
            userErrorMessage(loc, e, st, 'export $extension')));
      }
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
      final subject = stripLineBreakHints(loc.settingsExportShareSubject);
      if (exportsToFile) {
        final saved = await saveExportFile(
          await BackupService.generateBackupBytes(repo, categoryRepo, fieldKey),
          fileName: 'keystow_backup.pvbak',
          dialogTitle: subject,
          // 备份是加密的，这期间锁定了也可以存
          stillUnlocked: () => true,
        );
        if (saved) _showSnack(loc.settingsBackupSuccess);
        return;
      }
      final inAppFolder = await BackupService.export(
        repo,
        categoryRepo,
        fieldKey,
        shareSubjectPrefix: subject,
        sharePositionOrigin: _shareOrigin(),
      );
      if (!inAppFolder || !mounted) return;
      await showGlassConfirm(
        context: context,
        title: loc.settingsBackupInAppFolderTitle,
        content: loc.settingsBackupInAppFolderContent,
        confirmLabel: loc.settingsBackupInAppFolderOk,
        icon: GlassDialogIcon.warn,
      );
    } catch (e) {
      if (mounted) _showSnack(localizeVaultError(loc, e));
    }
  }

  Future<void> _importBackup() async {
    final loc = AppLocalizations.of(context);
    final file = await pickImportFile(
      dialogTitle: stripLineBreakHints(loc.settingsImportBackup),
    );
    if (file == null) return;

    final bytes = file.bytes;
    if (bytes == null) {
      _showSnack(loc.settingsImportReadFileFailed);
      return;
    }
    if (!mounted) return;
    await restoreBackupBytes(bytes);
  }

  /// 导入、导出结束后给出结果。页面还在就直接提示；途中被锁定时页面已经没了，留到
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
    final file = await pickImportFile(
      dialogTitle: stripLineBreakHints(loc.settingsImportCsv),
      // 手机上 file_picker 会把系统不认识的扩展名（1pux、kdbx）悄悄丢掉：iOS 上解析成
      // dyn. 开头的类型被跳过，Android 上查不到 MIME 类型被忽略，这些文件就会变灰
      // 选不了。格式本来就按文件内容判断，手机上不限制类型
      type:
          Platform.isIOS || Platform.isAndroid ? FileType.any : FileType.custom,
      allowedExtensions: Platform.isIOS || Platform.isAndroid
          ? null
          : const ['csv', 'json', 'xml', 'zip', '1pux', 'kdbx'],
    );
    if (file == null) return;

    final bytes = file.bytes;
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
      untitled: stripLineBreakHints(loc.settingsImportUntitled),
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
    String summary(AppLocalizations loc) {
        final skipped = importResult.skipped > 0
            ? loc.settingsImportSuccessSkipped(importResult.skipped)
            : '';
        final errors = importResult.errors.isNotEmpty
            ? loc.settingsImportSuccessErrors(importResult.errors.length)
            : '';
        return loc.settingsImportBitwardenSuccess(
            importResult.imported, skipped, errors);
    }

    // 用户接下来多半会删掉原来的库，没带过来的东西要说清楚，一闪而过的提示不够
    final lost = _lostInImport(loc, importResult);
    if (lost == null) {
      _reportImport(notice, summary, duration: const Duration(seconds: 4));
    } else if (mounted) {
      await _showImportLoss(summary(loc), lost);
    } else {
      notice.state =
          (loc) => '${summary(loc)}\n${_lostInImport(loc, importResult)}';
    }
  }

  /// 导入时没能带过来的通行密钥和附件；没有时返回 null。
  static String? _lostInImport(AppLocalizations loc, ImportResult result) {
    final lines = [
      if (result.lostPasskeys > 0)
        loc.settingsImportLostPasskeys(result.lostPasskeys),
      if (result.lostAttachments > 0)
        loc.settingsImportLostAttachments(result.lostAttachments),
    ];
    return lines.isEmpty ? null : lines.join('\n\n');
  }

  Future<void> _showImportLoss(String summary, String lost) => showDialog<void>(
        context: context,
        barrierColor: context.skin.scrim,
        builder: (ctx) => GlassDialog(
          headerIconBg: GlassDialogIcon.warn.bgOf(ctx.skin),
          headerIconRadius: GlassDialogIcon.warn.radius,
          headerIcon: GlassDialogIcon.warn.iconOf(ctx.skin),
          title: summary,
          body: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(lost, style: dialogBodyStyle(ctx.skin)),
          ),
          actions: [
            GlassDialogAction(
              label: AppLocalizations.of(ctx).commonDone,
              emphasized: true,
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      );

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
    final loc = AppLocalizations.of(context);
    final file = await pickImportFile(
      dialogTitle: stripLineBreakHints(loc.settingsImportKeyFile),
    );
    if (file == null) return;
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
    // 和其他二级页一样推到根导航器：推在 shell 里会被底部悬浮导航挡住最后几行。
    // 电脑上左边的导航一直在，推到 Shell 里
    Navigator.of(context, rootNavigator: !_desktop).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsLicensesPage(version: _appVersion),
      ),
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
    if (AutoBackupService.isIos && !_autoBackupConfigured) {
      // 直接点“备份文件夹”不经过说明弹窗，提示条里也带上这句
      return '${loc.settingsBannerIosNotConfigured}\n'
          '${loc.iosBackupWirelessDataNote}';
    }
    if (_autoBackupDirLost) return loc.settingsBannerBackupDirLost;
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
      if (AutoBackupService.isIos) {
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

  /// 云端的行。一行都没有时整个分组不显示。
  List<Widget> _cloudRows(AppLocalizations loc, BackupStatus? backupStatus) => [
        // 不能用时也显示并写明原因：直接藏掉，用户不知道是手机设置的问题
        if (SettingsScreen.iCloudSupported())
          SettingsRow(
            icon: _icon(Icons.cloud_outlined),
            label: loc.settingsICloudBackup,
            subtitle: _iCloudEnabled
                ? _iCloudUploadText(loc)
                : _iCloudChecked && !_iCloudUsable
                    ? loc.settingsICloudUnavailableHint
                    : null,
            switchValue: _iCloudEnabled,
            onSwitch: _toggleICloud,
          ),
        if (SettingsScreen.gDriveSupported())
          SettingsRow(
            icon: _icon(Icons.cloud_outlined),
            label: loc.settingsGDriveBackup,
            subtitle: _gDriveIssueText(loc) ?? _gDriveDetail(loc),
            onTap: _gDriveEnabled && (_gDriveIssue?.needsSignIn ?? false)
                ? _reSignInGoogle
                : null,
            switchValue: _gDriveEnabled,
            onSwitch: _toggleGDrive,
          ),
        if (_iCloudEnabled)
          SettingsRow(
            icon: _icon(Icons.history_rounded),
            label: loc.settingsLastBackupICloud,
            subtitle: _lastSuccessDetail(
              loc,
              backupStatus?.iCloud.lastSuccessAt,
            ),
          ),
        if (_gDriveEnabled)
          SettingsRow(
            icon: _icon(Icons.history_rounded),
            label: loc.settingsLastBackupGDrive,
            subtitle: _lastSuccessDetail(
              loc,
              backupStatus?.googleDrive.lastSuccessAt,
            ),
          ),
      ];

  bool get _autoBackupBannerIsWarning =>
      (AutoBackupService.isIos && !_autoBackupConfigured) ||
      _autoBackupDirLost ||
      _failingTargets.isNotEmpty ||
      (_autoBackupDir != null && _autoBackupDirInsideSandbox);

  String _backupDirDetail(AppLocalizations loc) {
    if (_autoBackupDir != null) return _autoBackupDir!;
    if (AutoBackupService.isIos) {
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
    // 电脑上左边的导航一直在，推到 Shell 里
    Navigator.of(context, rootNavigator: !_desktop).push(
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
    // 电脑上左边的导航一直在，推到 Shell 里
    Navigator.of(context, rootNavigator: !_desktop).push(
      MaterialPageRoute<void>(builder: (_) => const AppearanceScreen()),
    );
  }

  bool get _desktop => DuoLayout.of(context).isDesktop;

  /// 电脑上右页的行不带图标（界面稿 D12），图标都在左页的分组上。
  IconData? _icon(IconData icon) => _desktop ? null : icon;

  /// 一组设置的全部内容，不含组名。手机的长列表和展开后的右页用同一份。
  List<Widget> _groupRows(AppLocalizations loc, SettingsGroup group) =>
      switch (group) {
        SettingsGroup.general => [
            SettingsRows(
              children: [
                SettingsRow(
                  icon: _icon(Icons.language_rounded),
                  label: loc.settingsLanguageTitle,
                  detail: _languageDetail(loc, ref.watch(localeProvider)),
                  showChevron: true,
                  onTap: _showLanguagePicker,
                ),
                SettingsRow(
                  icon: _icon(Icons.light_mode_outlined),
                  label: loc.settingsAppearance,
                  detail: themeModeLabel(loc, ref.watch(themeModeProvider)),
                  showChevron: true,
                  onTap: _openAppearance,
                ),
                ..._desktopWindowRows(loc),
              ],
            ),
          ],
        SettingsGroup.security => [
            SettingsRows(
              children: [
                SettingsRow(
                  icon: _icon(Icons.lock_outline_rounded),
                  label: loc.settingsAutoLock,
                  subtitle: _desktop ? loc.desktopAutoLockDetail : null,
                  detail: _desktop ? null : _timeoutLabel(loc),
                  trailing: _desktop ? _DesktopValue(_timeoutLabel(loc)) : null,
                  showChevron: true,
                  onTap: _showTimeoutPicker,
                ),
                if (_desktop)
                  SettingsRow(
                    label: loc.desktopSleepLock,
                    subtitle: loc.desktopSleepLockDetail,
                    trailing: const Icon(
                      Icons.check_rounded,
                      size: 23,
                      color: Color(0xFF2EB872),
                    ),
                  ),
                if (_showBiometricRow)
                  SettingsRow(
                    icon: _icon(Icons.fingerprint_rounded),
                    label: _desktop
                        ? loc.desktopTouchIdUnlock
                        : loc.settingsBiometricUnlock,
                    subtitle: _biometricWeakFace
                        ? loc.settingsBiometricWeakFace
                        : null,
                    switchValue: _biometricEnabled ?? false,
                    switchUnavailable: _biometricWeakFace,
                    onSwitch: _biometricEnabled == null ||
                            _biometricBusy ||
                            _biometricWeakFace
                        ? null
                        : _toggleBiometric,
                  ),
                SettingsRow(
                  icon: _icon(Icons.key_rounded),
                  label: loc.settingsChangeMasterPassword,
                  subtitle: _desktop ? loc.desktopChangePwdDetail : null,
                  showChevron: true,
                  onTap: _showChangeMasterPasswordDialog,
                ),
                ..._desktopSecurityRows(loc),
                if (SettingsScreen.screenSecuritySupported())
                  SettingsRow(
                    icon: _icon(Icons.screenshot_outlined),
                    label: loc.settingsAllowScreenshots,
                    subtitle: loc.settingsAllowScreenshotsDetail,
                    switchValue: _allowScreenshots,
                    onSwitch: _setAllowScreenshots,
                  ),
                if (SettingsScreen.autofillSupported())
                  SettingsRow(
                    icon: _icon(Icons.article_outlined),
                    label: loc.settingsAutofill,
                    detail: switch (_autofillEnabled) {
                      null => null,
                      true => loc.settingsAutofillOn,
                      false => loc.settingsAutofillOff,
                    },
                    showChevron: true,
                    onTap: _showAutofillDialog,
                  ),
                if (SettingsScreen.autofillSupported())
                  SettingsRow(
                    icon: _icon(Icons.timer_outlined),
                    label: loc.settingsAutofillCopyCode,
                    subtitle: loc.settingsAutofillCopyCodeDetail,
                    switchValue: _autofillCopyCode ?? false,
                    onSwitch:
                        _autofillCopyCode == null ? null : _setAutofillCopyCode,
                  ),
              ],
            ),
          ],
        SettingsGroup.vault => [
            SettingsRows(
              children: [
                if (!_desktop)
                  SettingsRow(
                    icon: _icon(Icons.sync_rounded),
                    label: loc.syncTitle,
                    showChevron: true,
                    onTap: () => context.push('/sync'),
                  ),
                SettingsRow(
                  icon: _icon(Icons.health_and_safety_outlined),
                  label: loc.settingsHealthReport,
                  showChevron: true,
                  onTap: () => context.push('/health'),
                ),
                SettingsRow(
                  icon: _icon(Icons.category_outlined),
                  label: loc.catTitle,
                  showChevron: true,
                  onTap: () => context.push('/categories'),
                ),
                SettingsRow(
                  icon: _icon(Icons.delete_outline_rounded),
                  label: loc.vaultTrashTitle,
                  showChevron: true,
                  onTap: () => context.push('/trash'),
                ),
              ],
            ),
          ],
        SettingsGroup.backup =>
          _desktop ? _desktopBackupRows(loc) : _backupRows(loc),
        SettingsGroup.data => [
            SettingsRow(
              icon: _icon(Icons.swap_vert_rounded),
              label: loc.settingsDataTransfer,
              showChevron: true,
              onTap: _openDataTransfer,
            ),
          ],
        SettingsGroup.about => [
            SettingsRows(
              children: [
                SettingsRow(
                  icon: _icon(Icons.info_outline_rounded),
                  label: loc.settingsVersionTitle,
                  detail: _appVersion,
                ),
                SettingsRow(
                  icon: _icon(Icons.mail_outline_rounded),
                  label: loc.settingsFeedback,
                  detail: AppLinks.feedbackUri == null
                      ? loc.settingsComingSoon
                      : null,
                  showChevron: AppLinks.feedbackUri != null,
                  onTap: AppLinks.feedbackUri == null
                      ? null
                      : () => _openLink(AppLinks.feedbackUri!),
                ),
                SettingsRow(
                  icon: _icon(Icons.privacy_tip_outlined),
                  label: loc.settingsPrivacyPolicy,
                  detail: AppLinks.privacyPolicyUri == null
                      ? loc.settingsComingSoon
                      : null,
                  showChevron: AppLinks.privacyPolicyUri != null,
                  onTap: AppLinks.privacyPolicyUri == null
                      ? null
                      : () => _openLink(AppLinks.privacyPolicyUri!),
                ),
                SettingsRow(
                  icon: _icon(Icons.copyright_rounded),
                  label: loc.settingsLicenses,
                  showChevron: true,
                  onTap: _showLicenses,
                ),
              ],
            ),
          ],
      };

  /// 通用里电脑独有的几行，见 [DesktopSettings]
  List<Widget> _desktopWindowRows(AppLocalizations loc) {
    final shell = ref.watch(desktopShellProvider);
    if (!_desktop || shell == null) return const [];
    final settings = ref.watch(desktopSettingsProvider);
    return [
      if (settings.canOpenAtLogin)
        SettingsRow(
          label: loc.desktopOpenAtLogin,
          subtitle: loc.desktopOpenAtLoginDetail,
          switchValue: settings.openAtLogin,
          onSwitch: (v) => _setDesktop(shell.setOpenAtLogin(v)),
        ),
      SettingsRow(
        label: loc.desktopMenuBar,
        subtitle: loc.desktopMenuBarDetail,
        switchValue: settings.showInMenuBar,
        onSwitch: (v) => _setDesktop(shell.setShowInMenuBar(v)),
      ),
      SettingsRow(
        label: loc.desktopHotkey,
        subtitle: settings.hotkeyTaken
            ? loc.desktopHotkeyTaken
            : loc.desktopHotkeyDetail,
        trailing: HotkeyCaps(hotkey: settings.hotkey),
        onTap: () => showHotkeyDialog(context, shell),
      ),
      SettingsRow(
        label: loc.desktopCloseAfterCopy,
        switchValue: settings.closeAfterCopy,
        onSwitch: (v) => _setDesktop(shell.setCloseAfterCopy(v)),
      ),
    ];
  }

  /// 安全里电脑独有的几行
  List<Widget> _desktopSecurityRows(AppLocalizations loc) {
    if (!_desktop) return const [];
    final shell = ref.watch(desktopShellProvider);
    return [
      if (shell != null)
        SettingsRow(
          label: loc.settingsAllowScreenshots,
          subtitle: loc.desktopScreenCaptureDetail,
          switchValue: ref.watch(desktopSettingsProvider).allowScreenCapture,
          onSwitch: (v) => _setDesktop(shell.setAllowScreenCapture(v)),
        ),
      // 时间是固定的，见 ClipboardService.copyWithAutoClear
      SettingsRow(
        label: loc.desktopClipClear,
        subtitle: loc.desktopClipClearDetail,
        trailing: _DesktopValue(loc.settingsTimeout30s),
      ),
    ];
  }

  /// 开关由系统决定成不成（例如登录项被系统拦下），失败时说一声，开关跟着实际状态走。
  Future<void> _setDesktop(Future<void> change) async {
    try {
      await change;
    } catch (e, st) {
      if (!mounted) return;
      _showSnack(
        userErrorMessage(AppLocalizations.of(context), e, st, 'desktop shell'),
      );
    }
  }

  /// 电脑上的备份组（界面稿 D14）
  List<Widget> _desktopBackupRows(AppLocalizations loc) {
    final skin = context.skin;
    final banner = _autoBackupBannerIsWarning ? _autoBackupBanner(loc) : null;
    final status = ref.watch(backupStatusProvider).valueOrNull;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(kHPadding, 8, kHPadding, 8),
        child: Row(
          children: [
            Expanded(
              child: KeyButton(
                label: _backupBusy
                    ? loc.settingsBackupInProgress
                    : loc.settingsBackupNow,
                leading: const Icon(Icons.file_upload_outlined),
                minHeight: 52,
                busy: _backupBusy,
                // 执行中禁用：连点会排一串备份
                onPressed: _backupBusy ? null : _triggerAutoBackupNow,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: KeyButton(
                label: loc.settingsRestoreFromBackup,
                leading: const Icon(Icons.history_rounded),
                style: KeyButtonStyle.quiet,
                minHeight: 52,
                onPressed: () => context.push('/restore'),
              ),
            ),
          ],
        ),
      ),
      if (banner != null) ...[
        const SizedBox(height: 4),
        _BackupBanner(text: banner, warning: true),
      ],
      SettingsRows(
        children: [
          SettingsRow(
            label: loc.settingsBackupFolder,
            subtitle: _backupDirDetail(loc),
            trailing: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: KeyButton(
                label: loc.desktopBackupChange,
                style: KeyButtonStyle.quiet,
                minHeight: kMinTapTarget,
                onPressed: _pickAutoBackupDir,
              ),
            ),
          ),
          if (_autoBackupDir != null)
            SettingsRow(
              label: loc.settingsResetToDefaultFolder,
              showChevron: true,
              onTap: _clearAutoBackupDir,
            ),
          ..._cloudRows(loc, status),
        ],
      ),
      Container(
        margin: const EdgeInsets.fromLTRB(kHPadding, 14, kHPadding, 8),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: skin.noticeFill,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 23,
              color: skin.onNoticeFill,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Text(
                loc.desktopBackupNote,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.45,
                  fontWeight: FontWeight.w700,
                  color: skin.onNoticeFill,
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  /// 最近一次备份成功的时间，例如“今天 09:42 备份过”
  String? _backedUpText(AppLocalizations loc) {
    final status = ref.watch(backupStatusProvider).valueOrNull;
    final times = [
      for (final target in BackupTarget.values)
        if (status?.of(target).lastSuccessAt case final time?) time,
    ];
    if (times.isEmpty) return null;
    final last = times.reduce((a, b) => a.isAfter(b) ? a : b);
    final minutes = DateTime.now().difference(last).inMinutes;
    final time = syncTimeText(context, last);
    return minutes < 60
        ? loc.desktopBackedUpAgo(time)
        : loc.desktopBackedUpAt(time);
  }

  /// 右页标题下面的一句，只有电脑上有
  String _groupSubtitle(AppLocalizations loc, SettingsGroup group) =>
      switch (group) {
        SettingsGroup.general || SettingsGroup.security => loc.desktopOnlyHere,
        SettingsGroup.backup => _backedUpText(loc) ?? '',
        _ => '',
      };

  /// 备份：本机、云端两组，下面是从备份恢复
  List<Widget> _backupRows(AppLocalizations loc) {
    final banner = _autoBackupBanner(loc);
    final backupStatus = ref.watch(backupStatusProvider).valueOrNull;
    final cloudRows = _cloudRows(loc, backupStatus);
    return [
      if (banner != null)
        _BackupBanner(
          text: banner,
          warning: _autoBackupBannerIsWarning,
        ),
      _SubgroupLabel(label: loc.settingsBackupLocalGroup),
      SettingsRows(
        children: [
          if (Platform.isIOS && !_autoBackupConfigured)
            SettingsRow(
              icon: Icons.shield_outlined,
              label: loc.settingsCompleteIosSetup,
              showChevron: true,
              onTap: _showIosAutoBackupSetupDialog,
            ),
          SettingsRow(
            icon: Icons.folder_outlined,
            label: loc.settingsBackupFolder,
            detail: _backupDirDetail(loc),
            detailIsPath: _autoBackupDir != null,
            showChevron: true,
            onTap: _pickAutoBackupDir,
          ),
          SettingsRow(
            icon: Icons.file_upload_outlined,
            label: _backupBusy
                ? loc.settingsBackupInProgress
                : loc.settingsBackupNow,
            showChevron: !_backupBusy,
            trailing: _backupBusy
                ? SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: context.skin.textTertiary,
                    ),
                  )
                : null,
            // 执行中禁用：连点会排一串备份
            onTap: _backupBusy ? null : _triggerAutoBackupNow,
          ),
          if (!Platform.isIOS || _autoBackupDir != null)
            SettingsRow(
              icon: Icons.history_rounded,
              label: loc.settingsLastBackupLocal,
              subtitle: _lastSuccessDetail(
                loc,
                backupStatus?.local.lastSuccessAt,
              ),
            ),
          if (_autoBackupDir != null)
            SettingsRow(
              icon: Platform.isIOS
                  ? Icons.folder_off_outlined
                  : Icons.restart_alt_rounded,
              label: Platform.isIOS
                  ? loc.settingsIosStopLocalBackup
                  : loc.settingsResetToDefaultFolder,
              onTap: _clearAutoBackupDir,
            ),
        ],
      ),
      // 云端：一行都没有时连同小标题都不显示
      if (cloudRows.isNotEmpty) ...[
        _SubgroupLabel(label: loc.settingsBackupCloudGroup),
        SettingsRows(children: cloudRows),
      ],
      _RestoreTile(
        label: loc.settingsRestoreFromBackup,
        onTap: () => context.push('/restore'),
      ),
    ];
  }

  /// 展开后左页每组名字下面的一行说明，用组里现有的文案拼成。
  String _groupSummary(AppLocalizations loc, SettingsGroup group) {
    final parts = switch (group) {
      SettingsGroup.general => [
          loc.settingsLanguageTitle,
          loc.settingsAppearance,
          if (_desktop && ref.watch(desktopShellProvider) != null)
            loc.desktopWindow,
        ],
      SettingsGroup.security => [
          loc.settingsAutoLock,
          if (_showBiometricRow)
            _desktop ? loc.authLockTouchId : loc.settingsBiometricUnlock,
          loc.settingsChangeMasterPassword,
          if (SettingsScreen.autofillSupported()) loc.settingsAutofill,
        ],
      SettingsGroup.vault => [
          loc.settingsHealthReport,
          loc.catTitle,
          loc.vaultTrashTitle,
        ],
      // 要用户处理的先说；正常时列出备份到哪几处
      SettingsGroup.backup when _failingTargets.isNotEmpty => [
          loc.settingsBackupFailed,
        ],
      SettingsGroup.backup when Platform.isIOS && !_autoBackupConfigured => [
          loc.settingsBackupDirDetailNotConfigured,
        ],
      SettingsGroup.backup when _desktop && _backedUpText(loc) != null => [
          _backedUpText(loc)!,
        ],
      SettingsGroup.backup => [
          if (!Platform.isIOS || _autoBackupDir != null)
            loc.settingsBackupLocalGroup,
          if (_iCloudEnabled) 'iCloud Drive',
          if (_gDriveEnabled) 'Google Drive',
        ],
      SettingsGroup.data => [loc.settingsDataTransfer],
      SettingsGroup.about => [
          loc.settingsVersionTitle,
          loc.settingsFeedback,
          loc.settingsPrivacyPolicy,
        ],
    };
    return parts.join(loc.settingsBackupTargetSeparator);
  }

  // ── iPhone Duo ───────────────────────────────────────────────────

  /// 展开时右页显示的组；单列时跟着滚动走，展开就翻到正在看的那一组。
  SettingsGroup _group = SettingsGroup.general;
  final _groupTitleKeys = {
    for (final g in SettingsGroup.values) g: GlobalKey(),
  };

  /// 上次是不是左右两页，null 表示第一次排版。
  bool? _book;

  /// 单列列表的滚动位置，和展开那一刻的组：展开期间没换组，合上后就回到原处。
  double _listOffset = 0;
  SettingsGroup? _listGroup;
  bool _restoringList = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final book = DuoLayout.of(context).isBook;
    if (_book == book) return;
    final first = _book == null;
    _book = book;
    if (first) return;
    if (book) {
      _listGroup = _group;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _restoreList());
    }
  }

  /// 标题滚到列表顶上时的滚动位置
  double _groupOffset(SettingsGroup group) {
    final title = _groupTitleKeys[group]!.currentContext!.findRenderObject()!;
    return RenderAbstractViewport.of(title).getOffsetToReveal(title, 0).offset;
  }

  void _restoreList() {
    final title = _groupTitleKeys[_group]!.currentContext;
    if (!mounted || title == null) return;
    final position = Scrollable.of(title).position;
    final target = _group == _listGroup
        ? _listOffset
        : _group == SettingsGroup.values.first
            ? 0.0
            : _groupOffset(_group);
    // 靠后的组滚不到顶上，不能让滚动通知把选中的组改掉
    _restoringList = true;
    position.jumpTo(
      target.clamp(position.minScrollExtent, position.maxScrollExtent),
    );
    _restoringList = false;
  }

  bool _onListScroll(ScrollUpdateNotification n) {
    if (n.depth != 0) return false;
    _listOffset = n.metrics.pixels;
    if (_restoringList) return false;
    _group = n.metrics.extentAfter < 1
        ? SettingsGroup.values.last
        : SettingsGroup.values.lastWhere(
            (g) => _groupOffset(g) <= n.metrics.pixels + 60,
            orElse: () => SettingsGroup.values.first,
          );
    return false;
  }

  /// 展开横放：左页是分组，右页是选中那组的内容。
  Widget _bookBody(AppLocalizations loc) {
    final skin = context.skin;
    final look = SettingsGroupLook.of(_group);
    return DuoTileStatusBar(
      ink: look.palette.ink,
      child: BookPages(
        startColor: skin.bg,
        endColor: look.groundOf(skin),
        start: SettingsGroupList(
          title: loc.settingsTitle,
          groups: [
            for (final g in SettingsGroup.values)
              (
                g,
                g.label(loc),
                _groupSummary(loc, g),
                g == SettingsGroup.backup && _autoBackupBannerIsWarning,
              ),
          ],
          current: _group,
          onSelected: (g) => setState(() => _group = g),
        ),
        end: SettingsGroupPage(
          // 换一组从头看起
          key: ValueKey(_group),
          title: _group.label(loc),
          subtitle: _groupSubtitle(loc, _group),
          look: look,
          children: _groupRows(loc, _group),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // paddingOf：键盘动画不触发重建。MainShell 已经把底部导航的高度算进去了
    final bottomPad = MediaQuery.paddingOf(context).bottom + 16;
    final loc = AppLocalizations.of(context);
    final duo = DuoLayout.of(context);

    final Widget body;
    if (duo.isBook) {
      body = _bookBody(loc);
    } else {
      final list = CustomScrollView(
        slivers: [
          GlassSliverLargeTitle(title: loc.settingsTitle),
          if (duo.isDuo)
            // 一次排好全部分组，才能知道每组在哪、合上时直接回到选中的那组
            SliverToBoxAdapter(
              child: SettingsReadingColumn(
                children: [
                  for (final g in SettingsGroup.values) ...[
                    KeyedSubtree(
                      key: _groupTitleKeys[g],
                      child: GlassSectionTitle(label: g.label(loc)),
                    ),
                    ..._groupRows(loc, g),
                  ],
                ],
              ),
            )
          else
            SliverList.list(
              children: [
                for (final g in SettingsGroup.values) ...[
                  GlassSectionTitle(label: g.label(loc)),
                  ..._groupRows(loc, g),
                ],
              ],
            ),
          SliverPadding(padding: EdgeInsets.only(bottom: bottomPad)),
        ],
      );
      body = SafeArea(
        bottom: false,
        child: duo.isDuo
            ? NotificationListener<ScrollUpdateNotification>(
                onNotification: _onListScroll,
                child: DuoCentered(child: list),
              )
            : list,
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      body: GlassBackground(child: body),
    );
  }
}

/// 有说明的行，当前值对着整行居中，不和标题排在一行
class _DesktopValue extends StatelessWidget {
  final String text;
  const _DesktopValue(this.text);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 170),
        child: Text(
          text,
          textAlign: TextAlign.end,
          style: TextStyle(
            fontSize: 15,
            height: 1.35,
            fontWeight: FontWeight.w600,
            color: context.skin.textTertiary,
          ),
        ),
      );
}

/// 同一分组里的小号次级标题（「备份与同步」下的本机 / 云端）。
/// 故意不用 [GlassSectionTitle]：那样看起来像两个独立分组。
class _SubgroupLabel extends StatelessWidget {
  final String label;

  const _SubgroupLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding, 8, kHPadding, 2),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13.5,
          height: 1.35,
          fontWeight: FontWeight.w700,
          color: context.skin.textTertiary,
        ),
      ),
    );
  }
}

/// 自动备份的说明。要用户处理的（没配置、失败）垫黄底，其余只是一段小字。
class _BackupBanner extends StatelessWidget {
  final String text;
  final bool warning;

  const _BackupBanner({required this.text, required this.warning});

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Container(
      margin: const EdgeInsets.fromLTRB(kHPadding, 0, kHPadding, 6),
      padding: warning
          ? const EdgeInsets.symmetric(horizontal: 16, vertical: 12)
          : null,
      decoration: warning
          ? BoxDecoration(
              color: skin.noticeFill,
              borderRadius: BorderRadius.circular(18),
            )
          : null,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13.5,
          height: 1.45,
          fontWeight: warning ? FontWeight.w600 : FontWeight.w500,
          color: warning ? skin.onNoticeFill : skin.textTertiary,
        ),
      ),
    );
  }
}

/// 「从备份恢复」：备份组的收尾，用整块蓝底和普通设置行分开。
class _RestoreTile extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _RestoreTile({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ink = KeyPalette.blue.ink;
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding, 8, kHPadding, 0),
      child: Material(
        color: context.skin.isDark
            ? const Color(0xFF9DBFF2)
            : KeyPalette.blue.ground,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 58),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: Row(
              children: [
                Icon(Icons.settings_backup_restore_rounded,
                    size: 22, color: ink),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.35,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded, size: 22, color: ink),
              ],
            ),
          ),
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
    final form = DuoLayout.of(context).form;
    // 够宽时两个大色块并排，合上横放时一屏能看到更多
    final paired = form == DuoForm.closedWide || form == DuoForm.tall;
    _TransferTile tile(
      IconData icon,
      String title,
      String subtitle,
      KeyPalette palette,
      VoidCallback onTap,
      EdgeInsetsGeometry margin,
    ) =>
        _TransferTile(
          icon: icon,
          title: title,
          subtitle: subtitle,
          fill: palette.ground,
          ink: palette.ink,
          onTap: onTap,
          margin: paired ? margin : _TransferTile.defaultMargin,
        );
    final backup = tile(
      Icons.file_upload_outlined,
      loc.settingsExportEncryptedBackup,
      loc.settingsExportBackupHint,
      KeyPalette.yellow,
      onExportBackup,
      const EdgeInsetsDirectional.only(start: kHPadding, end: 5),
    );
    final restore = tile(
      Icons.file_download_outlined,
      loc.settingsImportBackup,
      loc.settingsImportBackupHint,
      KeyPalette.blue,
      onImportBackup,
      const EdgeInsetsDirectional.only(start: 5, end: kHPadding),
    );
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SettingsSubPage(
          title: loc.settingsDataTransfer,
          group: SettingsGroup.data,
          header: ScrollingPageHeader(
            title: loc.settingsDataTransfer,
            // 这一页不是 go_router 的路由，直接退本导航器
            onBack: () => Navigator.of(context).maybePop(),
          ),
          children: [
            const SizedBox(height: 6),
            if (paired)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: backup),
                    Expanded(child: restore),
                  ],
                ),
              )
            else ...[
              backup,
              const SizedBox(height: 10),
              restore,
            ],
            const SizedBox(height: 10),
            _TransferTile(
              title: loc.settingsImportCsv,
              subtitle: loc.settingsImportCsvSources,
              onTap: onImportCsv,
            ),
            const SizedBox(height: 8),
            SettingsRows(
              children: [
                SettingsRow(
                  icon: Icons.table_rows_outlined,
                  label: loc.settingsExportCsv,
                  showChevron: true,
                  onTap: onExportCsv,
                ),
                SettingsRow(
                  icon: Icons.data_object_rounded,
                  label: loc.settingsExportJson,
                  subtitle: loc.settingsExportJsonSubtitle,
                  showChevron: true,
                  onTap: onExportJson,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 「导入与导出」里的大色块。不给 [fill] 时用浅底、不带图标、矮一些。
class _TransferTile extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String subtitle;
  final Color? fill;
  final Color? ink;
  final VoidCallback onTap;
  final EdgeInsetsGeometry margin;

  static const defaultMargin = EdgeInsets.symmetric(horizontal: kHPadding);

  const _TransferTile({
    this.icon,
    required this.title,
    required this.subtitle,
    this.fill,
    this.ink,
    required this.onTap,
    this.margin = defaultMargin,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Padding(
      padding: margin,
      child: Semantics(
        button: true,
        child: Material(
          color: fill ?? skin.fillSubtle,
          borderRadius: BorderRadius.circular(28),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: BoxConstraints(minHeight: icon == null ? 0 : 138),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (icon != null) ...[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Icon(icon, size: 26, color: ink),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    title,
                    style: context.appTitle(
                      icon == null ? 19 : 21,
                      color: ink ?? skin.textPrimary,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.45,
                      fontWeight:
                          icon == null ? FontWeight.w500 : FontWeight.w600,
                      color: ink ?? skin.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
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
        headerIconBg: GlassDialogIcon.lock.bgOf(skin),
        headerIconRadius: GlassDialogIcon.lock.radius,
        headerIcon: Icon(Icons.key_rounded, size: 22, color: skin.textPrimary),
        title: loc.settingsChangePwdTitle,
        body: Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DialogPasswordField(
                label: loc.settingsChangePwdCurrentLabel,
                hint: loc.settingsChangePwdInputHint,
                controller: _oldCtrl,
                autofocus: true,
              ),
              const SizedBox(height: 8),
              DialogPasswordField(
                label: loc.settingsChangePwdNewLabel,
                hint: loc.settingsChangePwdInputHint,
                controller: _newCtrl,
              ),
              const SizedBox(height: 8),
              DialogPasswordField(
                label: loc.settingsChangePwdConfirmLabel,
                hint: loc.settingsChangePwdInputHint,
                controller: _confirmCtrl,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 12, 2, 6),
                child: _PwdStrengthMeter(password: _newCtrl.text),
              ),
            ],
          ),
        ),
        // 放在 footer：键盘弹起时 body 只露出一部分，错误写在 body 末尾会被裁掉
        footer: _error == null ? null : DialogErrorText(_error!),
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
                ? SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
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
      null => (loc.authSetupStrengthUnknown, skin.textTertiary),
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
        for (var i = 0; i < 5; i++)
          Container(
            width: 18,
            height: 6,
            margin: const EdgeInsetsDirectional.only(end: 4),
            decoration: BoxDecoration(
              color: i < filled ? color : skin.fillStrong,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
