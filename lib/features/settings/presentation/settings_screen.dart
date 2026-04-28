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
import '../../../core/locale/locale_provider.dart';
import '../../../core/locale/vault_error_translator.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/theme/glass.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../categories/providers/category_provider.dart';
import '../../vault/providers/vault_providers.dart';
import '../data/auto_backup_service.dart';
import '../data/backup_service.dart';
import '../data/bitwarden_importer.dart';
import '../data/cloud_backup_service.dart';
import '../data/csv_exporter.dart';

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
      _showSnack(
        value
            ? loc.settingsICloudEnabled
            : (Platform.isIOS && !configured
                ? loc.settingsICloudDisabledIosWarning
                : loc.settingsICloudDisabled),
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
      setState(() => _gDriveEnabled = value);
      _showSnack(
          value ? loc.settingsGDriveEnabled : loc.settingsGDriveDisabled);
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
      final displayName = await AutoBackupService.iosPickBackupDirectory();
      if (displayName == null) return;
      final configured = await AutoBackupService.isAutoBackupConfigured();
      if (mounted) {
        setState(() {
          _autoBackupDir = displayName;
          _autoBackupDirInsideSandbox = false;
          _autoBackupConfigured = configured;
        });
      }
      _showSnack(loc.settingsAutoBackupDirSet);
      return;
    }

    final picked = await FilePicker.platform.getDirectoryPath(
      dialogTitle: loc.settingsPickFolderDialogTitle,
      initialDirectory: _autoBackupDir ?? _defaultBackupDir,
    );
    if (picked == null) return;

    final insideSandbox = await AutoBackupService.isInsideSandbox(picked);
    if (insideSandbox && mounted) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(loc.settingsSandboxWarningTitle),
          content: Text(loc.settingsSandboxWarningContent),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(loc.commonCancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(loc.settingsSandboxWarningUseAnyway),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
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
    _showSnack(
      Platform.isIOS && configured
          ? loc.settingsAutoBackupDirSet
          : loc.settingsAutoBackupDirSetGeneric,
    );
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
      builder: (ctx) => AlertDialog(
        title: Text(loc.settingsIosAutoBackupSetupTitle),
        content: Text(loc.settingsIosAutoBackupSetupContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(loc.commonNotNow),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'icloud'),
            child: Text(loc.settingsIosAutoBackupSetupEnableIcloud),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'dir'),
            child: Text(loc.settingsIosAutoBackupSetupChooseFolder),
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
    final loc = AppLocalizations.of(context);
    final manager = ref.read(sessionManagerProvider);
    final fieldKey = manager.fieldKey;
    final repo = ref.read(vaultRepositoryProvider);
    final categoryRepo = ref.read(categoryRepositoryProvider);
    if (fieldKey == null || repo == null || categoryRepo == null) {
      _showSnack(loc.settingsBackupNowUnlockFirst);
      return;
    }
    if (Platform.isIOS && !_autoBackupConfigured) {
      await _showIosAutoBackupSetupDialog();
      return;
    }
    final ok = await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    if (mounted) {
      _showSnack(ok ? loc.settingsBackupSuccess : loc.settingsBackupFailed);
    }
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
    setState(() => _selectedTimeout = value);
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
    final loc = AppLocalizations.of(context);
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        var submitting = false;
        return StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
            title: Text(loc.settingsChangePwdTitle),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: oldCtrl,
                    obscureText: true,
                    decoration:
                        InputDecoration(labelText: loc.settingsChangePwdCurrentLabel),
                    validator: (v) =>
                        (v == null || v.isEmpty)
                            ? loc.settingsChangePwdCurrentRequired
                            : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: newCtrl,
                    obscureText: true,
                    decoration:
                        InputDecoration(labelText: loc.settingsChangePwdNewLabel),
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return loc.settingsChangePwdNewRequired;
                      }
                      if (v.length < 8) return loc.authSetupPasswordTooShort;
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: confirmCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                        labelText: loc.settingsChangePwdConfirmLabel),
                    validator: (v) => v != newCtrl.text
                        ? loc.authSetupPasswordMismatch
                        : null,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: submitting ? null : () => Navigator.pop(ctx),
                child: Text(loc.commonCancel),
              ),
              TextButton(
                onPressed: submitting
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;
                        setDialogState(() => submitting = true);
                        try {
                          await ref
                              .read(vaultStatusProvider.notifier)
                              .changeMasterPassword(
                                oldCtrl.text,
                                newCtrl.text,
                              );
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(loc.settingsChangePwdSuccess)),
                            );
                          }
                        } catch (e) {
                          setDialogState(() => submitting = false);
                          if (ctx.mounted) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(
                                content: Text(localizeVaultError(loc, e)),
                              ),
                            );
                          }
                        }
                      },
                child: submitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(loc.commonConfirm),
              ),
            ],
          ),
        );
      },
    );

    oldCtrl.dispose();
    newCtrl.dispose();
    confirmCtrl.dispose();
  }

  Future<void> _exportCsv() async {
    final loc = AppLocalizations.of(context);
    final repo = ref.read(vaultRepositoryProvider);
    if (repo == null) {
      _showSnack(loc.settingsImportUnlockFirst);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.settingsExportCsvTitle),
        content: Text(loc.settingsExportCsvContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(loc.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(loc.settingsExportCsvConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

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
      );
    } catch (e) {
      if (mounted) _showSnack(loc.settingsExportFailed(e.toString()));
    } finally {
      if (file != null && await file.exists()) {
        try {
          await file.delete();
        } catch (_) {}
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

    try {
      await BackupService.export(
        repo,
        categoryRepo,
        fieldKey,
        shareSubjectPrefix: loc.settingsExportShareSubject,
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
    if (bytes == null) {
      _showSnack(loc.settingsImportReadFileFailed);
      return;
    }

    if (!mounted) return;
    final mode = await showDialog<BackupImportMode>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.settingsImportModeTitle),
        content: Text(loc.settingsImportModeContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(loc.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, BackupImportMode.merge),
            child: Text(loc.settingsImportModeAppend),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, BackupImportMode.overwrite),
            child: Text(loc.settingsImportModeOverwrite),
          ),
        ],
      ),
    );
    if (mode == null) return;

    if (!mounted) return;
    final password =
        await _askPassword(title: loc.settingsImportPasswordTitle);
    if (password == null) return;

    final repo = ref.read(vaultRepositoryProvider);
    final categoryRepo = ref.read(categoryRepositoryProvider);
    if (repo == null || categoryRepo == null) {
      _showSnack(loc.settingsImportUnlockFirst);
      return;
    }

    try {
      final importResult = await BackupService.import(
        bytes,
        password,
        repo,
        categoryRepo,
        mode: mode,
      );
      if (mounted) {
        final replaced = importResult.replaced > 0
            ? loc.settingsImportSuccessReplaced(importResult.replaced)
            : '';
        final skipped = importResult.skipped > 0
            ? loc.settingsImportSuccessSkipped(importResult.skipped)
            : '';
        final errors = importResult.errors.isNotEmpty
            ? loc.settingsImportSuccessErrors(importResult.errors.length)
            : '';
        _showSnack(loc.settingsImportSuccess(
            importResult.imported, replaced, skipped, errors));
      }
    } catch (e) {
      if (mounted) {
        _showSnack(localizeVaultError(loc, e));
      }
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
    if (bytes == null) {
      _showSnack(loc.settingsImportReadFileFailed);
      return;
    }
    final csvContent = utf8.decode(bytes);

    final repo = ref.read(vaultRepositoryProvider);
    if (repo == null) {
      _showSnack(loc.settingsImportUnlockFirst);
      return;
    }

    final progress = ValueNotifier<(int, int)>((0, 0));

    final importFuture = BwImporter.importCsv(
      csvContent,
      repo,
      onProgress: (cur, tot) => progress.value = (cur, tot),
    );

    if (mounted) {
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => PopScope(
          canPop: false,
          child: AlertDialog(
            title: Text(loc.settingsImportProgress),
            content: ValueListenableBuilder<(int, int)>(
              valueListenable: progress,
              builder: (_, p, __) {
                final (cur, tot) = p;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LinearProgressIndicator(
                      value: tot > 0 ? cur / tot : null,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tot > 0
                          ? loc.settingsImportProgressCount(cur, tot)
                          : loc.settingsImportAnalyzing,
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );
    }

    ImportResult importResult;
    try {
      importResult = await importFuture;
    } catch (e) {
      if (mounted) Navigator.of(context).pop();
      progress.dispose();
      if (mounted) _showSnack(loc.settingsImportBitwardenFailed(e.toString()));
      return;
    }

    if (mounted) Navigator.of(context).pop();
    progress.dispose();

    if (mounted) {
      final skipped = importResult.skipped > 0
          ? loc.settingsImportSuccessSkipped(importResult.skipped)
          : '';
      final errors = importResult.errors.isNotEmpty
          ? loc.settingsImportSuccessErrors(importResult.errors.length)
          : '';
      _showSnack(
        loc.settingsImportBitwardenSuccess(importResult.imported, skipped, errors),
        duration: const Duration(seconds: 4),
      );
    }
  }

  Future<String?> _askPassword({required String title}) async {
    final loc = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          obscureText: true,
          autofocus: true,
          decoration:
              InputDecoration(labelText: loc.settingsImportPasswordLabel),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(loc.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: Text(loc.settingsImportOk),
          ),
        ],
      ),
    );
    ctrl.dispose();
    return (result == null || result.isEmpty) ? null : result;
  }

  Future<void> _rebindBiometric() async {
    final loc = AppLocalizations.of(context);
    final ok = await BiometricService.authenticate(
      reason: loc.authSetupBiometricReason,
    );
    if (ok) {
      await ref.read(vaultStatusProvider.notifier).saveBiometricKey();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(loc.authSetupBiometricUnlock)),
        );
      }
    }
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

  String? _autoBackupBanner(AppLocalizations loc) {
    if (Platform.isIOS && !_autoBackupConfigured) {
      return loc.settingsBannerIosNotConfigured;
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

  bool get _autoBackupBannerIsWarning =>
      (Platform.isIOS && !_autoBackupConfigured) ||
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

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      body: GlassBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    kHPadding + 4, 14, kHPadding + 4, 0),
                child: GlassLargeTitle(label: loc.settingsTitle),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(0, 8, 0, bottomPad),
                  children: [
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
                      child: Column(
                        children: [
                          if (Platform.isIOS && !_autoBackupConfigured)
                            GlassRow(
                              icon: Icons.shield_outlined,
                              label: loc.settingsCompleteIosSetup,
                              showChevron: true,
                              onTap: _showIosAutoBackupSetupDialog,
                            ),
                          GlassRow(
                            icon: Icons.folder_outlined,
                            label: loc.settingsBackupFolder,
                            detail: _backupDirDetail(loc),
                            showChevron: true,
                            onTap: _pickAutoBackupDir,
                          ),
                          GlassRow(
                            icon: Icons.backup_outlined,
                            label: loc.settingsBackupNow,
                            showChevron: true,
                            onTap: _triggerAutoBackupNow,
                          ),
                          if (_autoBackupDir != null)
                            GlassRow(
                              icon: Icons.restart_alt_rounded,
                              label: loc.settingsResetToDefaultFolder,
                              isLast: true,
                              onTap: _clearAutoBackupDir,
                            )
                          else
                            const SizedBox.shrink(),
                        ],
                      ),
                    ),

                    // 云备份
                    GlassSectionTitle(label: loc.settingsSectionCloud),
                    GlassCard(
                      child: Column(
                        children: [
                          if (CloudBackupService.isICloudAvailable)
                            GlassRow(
                              icon: Icons.cloud_outlined,
                              label: loc.settingsICloudBackup,
                              trailing: GlassSwitch(
                                value: _iCloudEnabled,
                                onChanged: _toggleICloud,
                              ),
                            ),
                          GlassRow(
                            icon: Icons.add_to_drive_outlined,
                            label: loc.settingsGDriveBackup,
                            detail: _gDriveEnabled
                                ? loc.settingsGDriveConnected
                                : loc.settingsGDriveSignInRequired,
                            isLast: true,
                            trailing: GlassSwitch(
                              value: _gDriveEnabled,
                              onChanged: _toggleGDrive,
                            ),
                          ),
                        ],
                      ),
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
