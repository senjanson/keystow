import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../auth/providers/auth_provider.dart';
import '../../../core/crypto/password_generator.dart';
import '../../../core/locale/locale_provider.dart';
import '../../../core/locale/vault_error_translator.dart';
import '../../../core/security/post_unlock_notice.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../categories/providers/category_provider.dart';
import '../../vault/providers/vault_providers.dart';
import '../data/auto_backup_service.dart';
import '../data/backup_service.dart';
import '../data/backup_status.dart';
import '../data/bitwarden_importer.dart';
import '../data/cloud_backup_service.dart';
import '../data/csv_exporter.dart';
import '../providers/backup_health_provider.dart';
import 'backup_format.dart';
import 'import_progress_dialog.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _biometricAvailable = false;
  String _selectedTimeout = '30';
  String? _autoBackupDir;
  bool _iCloudEnabled = false;
  bool _gDriveEnabled = false;
  bool _autoBackupConfigured = !Platform.isIOS;
  String _appVersion = '…';

  List<(String, String)> _timeoutOptions(AppLocalizations loc) => [
        ('30', loc.settingsTimeout30s),
        ('60', loc.settingsTimeout1m),
        ('300', loc.settingsTimeout5m),
        ('900', loc.settingsTimeout15m),
        ('0', loc.settingsTimeoutNever),
      ];

  @override
  void initState() {
    super.initState();
    BiometricService.isAvailable().then(
      (v) => mounted ? setState(() => _biometricAvailable = v) : null,
    );
    PackageInfo.fromPlatform().then(
      (info) => mounted
          ? setState(() => _appVersion = '${info.version}+${info.buildNumber}')
          : null,
    );
    _loadTimeout();
    _loadAutoBackupDir();
    _loadCloudSettings();
  }

  // ── 业务逻辑（保持不变） ──────────────────────────────────────────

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
    if (gDrive && CloudBackupService.isGDriveAvailable) {
      // 用户可能在系统设置或网页上退出了登录、token 也可能过期：静默查一次，
      // 掉了登录就不能再显示“已连接”
      final valid = await CloudBackupService.verifyGoogleSession();
      if (mounted) setState(() => _gDriveSessionValid = valid);
    }
  }

  /// Google 登录态：null 表示还在检查。
  bool? _gDriveSessionValid;

  /// “立即备份”（或开启备份后的首次备份）正在进行。
  bool _backupBusy = false;

  Future<void> _reSignInGoogle() async {
    final loc = AppLocalizations.of(context);
    final ok = await CloudBackupService.signInGoogle();
    if (!mounted) return;
    setState(() => _gDriveSessionValid = ok);
    if (!ok) {
      _showSnack(loc.settingsGDriveSignInFailed);
      return;
    }
    await _runBackupNow(setupMessage: loc.settingsGDriveEnabled);
  }

  Future<void> _toggleICloud(bool value) async {
    final loc = AppLocalizations.of(context);
    if (value) {
      final ok = await CloudBackupService.verifyICloudAvailable();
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
      final ok = await CloudBackupService.signInGoogle();
      if (!ok) {
        if (mounted) _showSnack(loc.settingsGDriveSignInFailed);
        return;
      }
    } else {
      await CloudBackupService.signOutGoogle();
    }
    await CloudBackupService.setGDriveEnabled(value);
    if (mounted) {
      setState(() {
        _gDriveEnabled = value;
        _gDriveSessionValid = value ? true : null;
      });
      if (value) {
        await _runBackupNow(setupMessage: loc.settingsGDriveEnabled);
        return;
      }
      _showSnack(loc.settingsGDriveDisabled);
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
        displayName = await AutoBackupService.iosPickBackupDirectory();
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

    final picked = await FilePicker.platform.getDirectoryPath(
      dialogTitle: loc.settingsPickFolderDialogTitle,
      initialDirectory: _autoBackupDir ?? _defaultBackupDir,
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
    final action = await showDialog<String>(
      context: context,
      barrierColor: const Color(0x52141416),
      builder: (ctx) => GlassDialog(
        maxWidth: 290,
        radius: 20,
        headerIconBg: GlassDialogIcon.cloud.bg,
        headerIconRadius: GlassDialogIcon.cloud.radius,
        headerIcon: Icon(
          GlassDialogIcon.cloud.icon,
          size: GlassDialogIcon.cloud.size,
          color: GlassDialogIcon.cloud.color,
        ),
        title: loc.settingsIosAutoBackupSetupTitle,
        body: Padding(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 14),
          child: Text(
            loc.settingsIosAutoBackupSetupContent,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: GlassColors.ink55,
            ),
          ),
        ),
        actions: [
          GlassDialogAction(
            label: loc.settingsIosAutoBackupSetupEnableIcloud,
            emphasized: true,
            onPressed: () => Navigator.pop(ctx, 'icloud'),
          ),
          GlassDialogAction(
            label: loc.settingsIosAutoBackupSetupChooseFolder,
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
    final localFailed = r.local == BackupTargetOutcome.failed;
    final cloudFailed = r.cloud == BackupTargetOutcome.failed;
    if (r.nothingConfigured || (localFailed && cloudFailed)) {
      return loc.settingsBackupFailed;
    }
    if (localFailed) return loc.settingsBackupLocalFailed;
    if (cloudFailed) return loc.settingsBackupCloudFailed;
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
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                        color: GlassColors.ink40,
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
                        ? const Icon(Icons.check_rounded,
                            size: 18, color: GlassColors.ink)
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
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                        color: GlassColors.ink40,
                      ),
                    ),
                  ),
                ),
                for (var i = 0; i < options.length; i++)
                  GlassRow(
                    label: options[i].$2,
                    isLast: i == options.length - 1,
                    trailing: _selectedTimeout == options[i].$1
                        ? const Icon(Icons.check_rounded,
                            size: 18, color: GlassColors.ink)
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
      barrierColor: const Color(0x52141416),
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
            SnackBar(content: Text(loc.settingsChangePwdSuccess)),
          );
        },
      ),
    );
  }

  Future<void> _exportCsv() async {
    final loc = AppLocalizations.of(context);
    final repo = ref.read(vaultRepositoryProvider);
    if (repo == null) {
      _showSnack(loc.settingsImportUnlockFirst);
      return;
    }

    final confirmed = await showGlassConfirm(
      context: context,
      title: loc.settingsExportCsvTitle,
      // 不说的话，用 CSV 迁移的用户会以为银行卡和身份信息也导出了
      content:
          '${loc.settingsExportCsvContent}\n\n${loc.settingsExportCsvNotIncluded}',
      cancelLabel: loc.commonCancel,
      confirmLabel: loc.settingsExportCsvConfirm,
      icon: GlassDialogIcon.warn,
    );
    if (!confirmed) return;

    File? file;
    try {
      final csv = await CsvExporter.generate(repo);
      final dir = await getTemporaryDirectory();
      final ts = DateTime.now().microsecondsSinceEpoch;
      file = File('${dir.path}/passwords_export_$ts.csv');
      await file.writeAsString(csv);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'text/csv')],
        subject: loc.settingsExportSubject,
        sharePositionOrigin: _shareOrigin(),
      );
    } catch (e) {
      if (mounted) _showSnack(loc.settingsExportFailed(e.toString()));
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
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;

    final bytes = result.files.first.bytes;
    await _clearPickerCache();
    if (bytes == null) {
      _showSnack(loc.settingsImportReadFileFailed);
      return;
    }

    if (!mounted) return;
    final mode = await showDialog<BackupImportMode>(
      context: context,
      barrierColor: const Color(0x52141416),
      builder: (ctx) => GlassDialog(
        maxWidth: 290,
        radius: 20,
        headerIconBg: GlassDialogIcon.info.bg,
        headerIconRadius: GlassDialogIcon.info.radius,
        headerIcon: Icon(
          GlassDialogIcon.info.icon,
          size: GlassDialogIcon.info.size,
          color: GlassDialogIcon.info.color,
        ),
        title: loc.settingsImportModeTitle,
        body: Padding(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 14),
          child: Text(
            loc.settingsImportModeContent,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: GlassColors.ink55,
            ),
          ),
        ),
        actions: [
          GlassDialogAction(
            label: loc.settingsImportModeAppend,
            emphasized: true,
            onPressed: () => Navigator.pop(ctx, BackupImportMode.merge),
          ),
          GlassDialogAction(
            label: loc.settingsImportModeOverwrite,
            color: GlassColors.warn,
            onPressed: () => Navigator.pop(ctx, BackupImportMode.overwrite),
          ),
          GlassDialogAction(
            label: loc.commonCancel,
            onPressed: () => Navigator.pop(ctx),
          ),
        ],
      ),
    );
    if (mode == null) return;

    if (!mounted) return;
    final password = await _askPassword(title: loc.settingsImportPasswordTitle);
    if (password == null) return;

    final repo = ref.read(vaultRepositoryProvider);
    final categoryRepo = ref.read(categoryRepositoryProvider);
    if (repo == null || categoryRepo == null) {
      _showSnack(loc.settingsImportUnlockFirst);
      return;
    }

    if (!mounted) return;
    // 派生密钥要跑好几秒，没有进度提示的话用户会以为没反应，重复点击
    final closeDialog = showImportProgressDialog(context, loc);
    // 导入途中被锁定时本页已销毁，ref 不能再用，先把要用的取出来
    final notice = ref.read(postUnlockNoticeProvider.notifier);

    try {
      final importResult = await BackupService.import(
        bytes,
        password,
        repo,
        categoryRepo,
        mode: mode,
      );
      closeDialog();
      _reportImport(notice, (loc) {
        final replaced = importResult.replaced > 0
            ? loc.settingsImportSuccessReplaced(importResult.replaced)
            : '';
        final skipped = importResult.skipped > 0
            ? loc.settingsImportSuccessSkipped(importResult.skipped)
            : '';
        final errors = importResult.errors.isNotEmpty
            ? loc.settingsImportSuccessErrors(importResult.errors.length)
            : '';
        return loc.settingsImportSuccess(
            importResult.imported, replaced, skipped, errors);
      });
    } catch (e) {
      closeDialog();
      if (mounted) {
        _showSnack(localizeVaultError(loc, e));
      } else {
        notice.state = (loc) => loc.settingsImportBackupInterrupted;
      }
    }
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
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;

    final bytes = result.files.first.bytes;
    await _clearPickerCache();
    if (bytes == null) {
      _showSnack(loc.settingsImportReadFileFailed);
      return;
    }
    final String csvContent;
    try {
      csvContent = utf8.decode(bytes);
    } on FormatException {
      // 不用 allowMalformed：替换字符会悄悄改掉密码
      _showSnack(loc.settingsImportReadFileFailed);
      return;
    }

    final repo = ref.read(vaultRepositoryProvider);
    if (repo == null) {
      _showSnack(loc.settingsImportUnlockFirst);
      return;
    }

    final progress = ValueNotifier<(int, int)>((0, 0));
    // 导入途中被锁定时本页已销毁，ref 不能再用，先把要用的取出来
    final notice = ref.read(postUnlockNoticeProvider.notifier);
    final manager = ref.read(sessionManagerProvider);

    final importFuture = BwImporter.importCsv(
      csvContent,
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
    } catch (e) {
      closeDialog?.call();
      progress.dispose();
      if (mounted) _showSnack(loc.settingsImportBitwardenFailed(e.toString()));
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

  Future<String?> _askPassword({required String title}) async {
    final result = await showDialog<String>(
      context: context,
      barrierColor: const Color(0x52141416),
      builder: (_) => _PasswordPromptDialog(title: title),
    );
    return (result == null || result.isEmpty) ? null : result;
  }

  Future<void> _rebindBiometric() async {
    final loc = AppLocalizations.of(context);
    final ok = await BiometricService.authenticate(
      reason: loc.authSetupBiometricReason,
    );
    var bound = ok;
    if (ok) {
      try {
        await ref.read(vaultStatusProvider.notifier).saveBiometricKey();
      } catch (e) {
        debugPrint('Save biometric key failed: ${e.runtimeType}');
        bound = false;
      }
    }
    // 识别失败或取消时也要说一声，否则用户分不清是绑上了还是没绑上
    _showSnack(
      bound ? loc.settingsRebindBiometricsDone : loc.authSetupBiometricSkipped,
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

  bool get _lastBackupFailed {
    final status = ref.watch(backupStatusProvider).valueOrNull;
    return status != null &&
        (status.local.lastFailed || status.cloud.lastFailed);
  }

  String _lastSuccessDetail(AppLocalizations loc, DateTime? time) =>
      time == null
          ? loc.settingsLastBackupNever
          : formatBackupTime(context, time);

  String? _autoBackupBanner(AppLocalizations loc) {
    if (Platform.isIOS && !_autoBackupConfigured) {
      return loc.settingsBannerIosNotConfigured;
    }
    if (_lastBackupFailed) {
      return loc.settingsBannerLastBackupFailed;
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

  String _gDriveDetail(AppLocalizations loc) {
    if (!_gDriveEnabled) return loc.settingsGDriveSignInRequired;
    return switch (_gDriveSessionValid) {
      null => loc.settingsGDriveChecking,
      true => loc.settingsGDriveConnected,
      false => loc.settingsGDriveSessionExpired,
    };
  }

  /// 卡片里的行：最后一行不画分割线。条件行用 `if` 加进列表，不再用占位的
  /// SizedBox（那样前一行仍然以为自己不是最后一行，多出一条线）。
  Widget _glassRows(List<GlassRow Function(bool isLast)> rows) => Column(
        children: [
          for (var i = 0; i < rows.length; i++) rows[i](i == rows.length - 1),
        ],
      );

  bool get _autoBackupBannerIsWarning =>
      (Platform.isIOS && !_autoBackupConfigured) ||
      _lastBackupFailed ||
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

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom + 24;
    final loc = AppLocalizations.of(context);
    final currentLocale = ref.watch(localeProvider);
    final banner = _autoBackupBanner(loc);
    final backupStatus = ref.watch(backupStatusProvider).valueOrNull;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      body: GlassBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(0, 0, 0, bottomPad),
                  children: [
                    // 标题跟着列表滚走。固定在上面时它没有背景，列表滚上去
                    // 像是从标题底下被生硬地切掉
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                          kHPadding + 4, 14, kHPadding + 4, 20),
                      child: GlassLargeTitle(label: loc.settingsTitle),
                    ),
                    // 通用
                    GlassSectionTitle(label: loc.settingsSectionGeneral),
                    GlassCard(
                      child: GlassRow(
                        icon: Icons.language_rounded,
                        label: loc.settingsLanguageTitle,
                        detail: _languageDetail(loc, currentLocale),
                        showChevron: true,
                        isLast: true,
                        onTap: _showLanguagePicker,
                      ),
                    ),

                    // 安全
                    GlassSectionTitle(label: loc.settingsSectionSecurity),
                    GlassCard(
                      child: Column(
                        children: [
                          GlassRow(
                            icon: Icons.lock_clock_outlined,
                            label: loc.settingsAutoLock,
                            detail: _timeoutLabel(loc),
                            showChevron: true,
                            onTap: _showTimeoutPicker,
                          ),
                          GlassRow(
                            icon: Icons.health_and_safety_outlined,
                            label: loc.settingsHealthReport,
                            showChevron: true,
                            onTap: () => context.push('/health'),
                          ),
                          GlassRow(
                            icon: Icons.password_rounded,
                            label: loc.settingsChangeMasterPassword,
                            showChevron: true,
                            onTap: _showChangeMasterPasswordDialog,
                          ),
                          if (_biometricAvailable)
                            GlassRow(
                              icon: Icons.fingerprint_rounded,
                              label: loc.settingsRebindBiometrics,
                              showChevron: true,
                              isLast: true,
                              onTap: _rebindBiometric,
                            )
                          else
                            // 占位用，保证最后一行没分割线
                            const SizedBox.shrink(),
                        ],
                      ),
                    ),

                    // 自动备份
                    GlassSectionTitle(label: loc.settingsSectionBackup),
                    if (banner != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                            kHPadding + 4, 0, kHPadding + 4, 8),
                        child: Text(
                          banner,
                          style: TextStyle(
                            fontSize: 11.5,
                            height: 1.5,
                            color: _autoBackupBannerIsWarning
                                ? GlassColors.warn
                                : GlassColors.ink50,
                          ),
                        ),
                      ),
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
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: GlassColors.ink45,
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
                                detail: _lastSuccessDetail(
                                  loc,
                                  backupStatus?.local.lastSuccessAt,
                                ),
                                isLast: last,
                              ),
                        if (_autoBackupDir != null)
                          (last) => GlassRow(
                                icon: Icons.restart_alt_rounded,
                                label: loc.settingsResetToDefaultFolder,
                                isLast: last,
                                onTap: _clearAutoBackupDir,
                              ),
                      ]),
                    ),

                    // 云备份
                    GlassSectionTitle(label: loc.settingsSectionCloud),
                    GlassCard(
                      child: _glassRows([
                        if (CloudBackupService.isICloudAvailable)
                          (last) => GlassRow(
                                icon: Icons.cloud_outlined,
                                label: loc.settingsICloudBackup,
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
                                detail: _gDriveDetail(loc),
                                isLast: last,
                                onTap: _gDriveEnabled &&
                                        _gDriveSessionValid == false
                                    ? _reSignInGoogle
                                    : null,
                                trailing: GlassSwitch(
                                  value: _gDriveEnabled,
                                  onChanged: _toggleGDrive,
                                ),
                              ),
                        if (_iCloudEnabled || _gDriveEnabled)
                          (last) => GlassRow(
                                icon: Icons.history_rounded,
                                label: loc.settingsLastBackupCloud,
                                detail: _lastSuccessDetail(
                                  loc,
                                  backupStatus?.cloud.lastSuccessAt,
                                ),
                                isLast: last,
                              ),
                      ]),
                    ),

                    // 数据
                    GlassSectionTitle(label: loc.settingsSectionData),
                    GlassCard(
                      child: Column(
                        children: [
                          GlassRow(
                            icon: Icons.backup_outlined,
                            label: loc.settingsExportEncryptedBackup,
                            showChevron: true,
                            onTap: _exportBackup,
                          ),
                          GlassRow(
                            icon: Icons.restore_outlined,
                            label: loc.settingsImportBackup,
                            showChevron: true,
                            onTap: _importBackup,
                          ),
                          GlassRow(
                            icon: Icons.upload_file_outlined,
                            label: loc.settingsImportBitwarden,
                            showChevron: true,
                            onTap: _importBitwardenCsv,
                          ),
                          GlassRow(
                            icon: Icons.table_rows_outlined,
                            label: loc.settingsExportCsv,
                            showChevron: true,
                            isLast: true,
                            onTap: _exportCsv,
                          ),
                        ],
                      ),
                    ),

                    // 关于
                    GlassSectionTitle(label: loc.settingsSectionAbout),
                    GlassCard(
                      child: GlassRow(
                        icon: Icons.info_outline_rounded,
                        label: loc.settingsVersionTitle,
                        detail: _appVersion,
                        isLast: true,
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

/// 输入密码的对话框。控制器由对话框的 State 持有：在 `await showDialog` 之后才 dispose
/// 的话，退场动画期间输入框还在用它，会报 “used after being disposed”。
class _PasswordPromptDialog extends StatefulWidget {
  final String title;

  const _PasswordPromptDialog({required this.title});

  @override
  State<_PasswordPromptDialog> createState() => _PasswordPromptDialogState();
}

class _PasswordPromptDialogState extends State<_PasswordPromptDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return GlassDialog(
      maxWidth: 320,
      headerIconBg: GlassDialogIcon.lock.bg,
      headerIconRadius: GlassDialogIcon.lock.radius,
      headerIcon: Icon(
        GlassDialogIcon.lock.icon,
        size: GlassDialogIcon.lock.size,
        color: GlassDialogIcon.lock.color,
      ),
      title: widget.title,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
          decoration: BoxDecoration(
            color: GlassColors.ink05,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                loc.settingsImportPasswordLabel,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: GlassColors.ink45,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 1),
              TextField(
                controller: _ctrl,
                obscureText: true,
                autofocus: true,
                autocorrect: false,
                enableSuggestions: false,
                cursorColor: GlassColors.ink,
                style: const TextStyle(
                  fontSize: 14,
                  color: GlassColors.ink,
                  letterSpacing: 0.5,
                  fontFamily: kMonoFamily,
                ),
                decoration: const InputDecoration(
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
                ),
                onSubmitted: (v) => Navigator.pop(context, v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        GlassDialogAction(
          label: loc.commonCancel,
          onPressed: () => Navigator.pop(context),
        ),
        GlassDialogAction(
          label: loc.settingsImportOk,
          emphasized: true,
          onPressed: () => Navigator.pop(context, _ctrl.text),
        ),
      ],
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
    // 取消按钮提交时已禁用，系统返回键也要拦住：修改还在后台进行，用户却以为取消了，
    // 结果成败都看不到提示。
    return PopScope(
      canPop: !_submitting,
      child: GlassDialog(
        maxWidth: 320,
        headerIconBg: GlassColors.ink05,
        headerIconRadius: 12,
        headerIcon: const Icon(
          Icons.lock_outline_rounded,
          size: 20,
          color: GlassColors.ink,
        ),
        title: loc.settingsChangePwdTitle,
        subtitle: loc.settingsChangePwdSubtitle,
        body: Padding(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PwdFieldCard(
                en: 'CURRENT',
                zh: loc.settingsChangePwdCurrentLabel,
                hint: loc.settingsChangePwdInputHint,
                controller: _oldCtrl,
                autofocus: true,
              ),
              const SizedBox(height: 6),
              _PwdFieldCard(
                en: 'NEW',
                zh: loc.settingsChangePwdNewLabel,
                hint: loc.settingsChangePwdInputHint,
                controller: _newCtrl,
              ),
              const SizedBox(height: 6),
              _PwdFieldCard(
                en: 'CONFIRM',
                zh: loc.settingsChangePwdConfirmLabel,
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
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: GlassColors.warn,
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
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: GlassColors.ink,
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
  final String en;
  final String zh;
  final String hint;
  final TextEditingController controller;
  final bool autofocus;

  const _PwdFieldCard({
    required this.en,
    required this.zh,
    required this.hint,
    required this.controller,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
      decoration: BoxDecoration(
        color: GlassColors.ink05,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                en,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: GlassColors.ink45,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                zh,
                style: const TextStyle(
                  fontSize: 10,
                  color: GlassColors.ink30,
                ),
              ),
            ],
          ),
          const SizedBox(height: 1),
          TextField(
            controller: controller,
            obscureText: true,
            autofocus: autofocus,
            autocorrect: false,
            enableSuggestions: false,
            style: const TextStyle(
              fontSize: 14,
              color: GlassColors.ink,
              letterSpacing: 0.5,
              fontFamily: kMonoFamily,
            ),
            cursorColor: GlassColors.ink,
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
              hintStyle: const TextStyle(
                fontSize: 14,
                color: GlassColors.ink30,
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
    final (label, color) = switch (strength) {
      null => (loc.authSetupStrengthUnknown, GlassColors.ink35),
      PasswordStrength.weak => (loc.authSetupStrengthWeak, GlassColors.warn),
      PasswordStrength.fair => (
          loc.authSetupStrengthFair,
          const Color(0xFFCB8C40)
        ),
      PasswordStrength.strong => (loc.authSetupStrengthStrong, GlassColors.ok),
      PasswordStrength.veryStrong => (
          loc.authSetupStrengthVeryStrong,
          GlassColors.ok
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
                      color: on ? color : GlassColors.ink08,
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
            fontSize: 10.5,
            color: strength == null ? GlassColors.ink35 : color,
            fontWeight: strength == null ? FontWeight.w400 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
