import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/locale/user_error.dart';
import '../../../core/security/auto_lock_hold.dart';
import '../../../core/security/session_manager.dart';
import '../../../core/theme/glass.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/backup_listing.dart';
import '../data/cloud_backup_service.dart';
import '../data/vault_id.dart';
import 'backup_format.dart';
import 'backup_restore_flow.dart';
import 'import_progress_dialog.dart';

/// 从备份目录或云端恢复（B7），路由 `/restore`。
///
/// 还没有密码库时（建库页链过来）不能直接恢复：导入要用当前库的密钥加密写入，
/// 建库和导入的事务也不该在这里重写。这时只说明怎么做，并提供回建库页的按钮。
class RestoreScreen extends ConsumerWidget {
  const RestoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final status = ref.watch(vaultStatusProvider);
    final unlocked = status == VaultStatus.unlocked;
    final skin = context.skin;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(kHPadding, 8, kHPadding, 6),
                child: Row(
                  children: [
                    GlassPill(
                      onTap: () => _leave(context, unlocked),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.arrow_back_rounded,
                            size: 16,
                            color: skin.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            loc.restoreBack,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: skin.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      loc.restoreTitle,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: skin.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    // 和左边的按钮等宽，标题才居中
                    const SizedBox(width: 72),
                  ],
                ),
              ),
              Expanded(
                child: unlocked
                    ? const _RestoreList()
                    : _NoVaultView(onSetup: () => _leave(context, false)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void _leave(BuildContext context, bool unlocked) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(unlocked ? '/settings' : '/setup');
    }
  }
}

class _NoVaultView extends StatelessWidget {
  final VoidCallback onSetup;

  const _NoVaultView({required this.onSetup});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 14, 0, 24),
      children: [
        GlassCard(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                loc.restoreNoVaultTitle,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: skin.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                loc.restoreNoVaultBody,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.55,
                  color: skin.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerRight,
                child: GlassPill(
                  onTap: onSetup,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    loc.restoreNoVaultAction,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: skin.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 一个来源的加载状态。
class _SourceState {
  final List<BackupListEntry>? entries;
  final Object? error;

  /// 没开 Google Drive 备份：登录后才能看里面有没有备份。
  final bool needsSignIn;

  const _SourceState({this.entries, this.error, this.needsSignIn = false});

  bool get loading => entries == null && error == null && !needsSignIn;
}

class _RestoreList extends ConsumerStatefulWidget {
  const _RestoreList();

  @override
  ConsumerState<_RestoreList> createState() => _RestoreListState();
}

class _RestoreListState extends ConsumerState<_RestoreList>
    with BackupRestoreFlow {
  final _sources = <BackupSource, _SourceState>{};
  String? _vaultId;
  bool _reading = false;
  bool _signingIn = false;

  /// 在这一页登录过 Google。
  bool _signedInHere = false;

  /// 本机列表空着不代表没有备份，见 [BackupListing.localListMayMissEarlierInstalls]。
  bool _mayMissEarlierInstalls = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    if (_signedInHere) {
      unawaited(CloudBackupService.signOutGoogleIfBackupOff());
    }
    super.dispose();
  }

  Future<void> _load() async {
    final db = ref.read(sessionManagerProvider).database;
    if (db != null) {
      final id = await db.getSetting(vaultIdSettingKey);
      if (mounted) setState(() => _vaultId = id);
    }
    final mayMiss = await BackupListing.localListMayMissEarlierInstalls();
    if (mounted) setState(() => _mayMissEarlierInstalls = mayMiss);

    // 换手机或重装后云备份的开关是关的，但云端可能有备份，所以不看开关
    await Future.wait([
      _loadSource(BackupSource.local),
      _loadICloud(),
      _loadGoogleDrive(),
    ]);
  }

  Future<void> _loadICloud() async {
    if (!CloudBackupService.isICloudAvailable) return;
    if (await CloudBackupService.isICloudEnabled() ||
        await CloudBackupService.isICloudUsable()) {
      await _loadSource(BackupSource.iCloud);
    }
  }

  /// 没开 Google Drive 备份时不主动联网，等用户点登录。
  Future<void> _loadGoogleDrive() async {
    if (!CloudBackupService.isGDriveAvailable) return;
    if (await CloudBackupService.isGDriveEnabled()) {
      await _loadSource(BackupSource.googleDrive);
    } else {
      _setSource(
        BackupSource.googleDrive,
        const _SourceState(needsSignIn: true),
      );
    }
  }

  void _setSource(BackupSource source, _SourceState state) {
    if (mounted) setState(() => _sources[source] = state);
  }

  Future<void> _loadSource(BackupSource source) async {
    _setSource(source, const _SourceState());
    try {
      final entries = await switch (source) {
        BackupSource.local => BackupListing.listLocal(),
        BackupSource.iCloud => BackupListing.listICloud(),
        BackupSource.googleDrive => BackupListing.listGoogleDrive(),
      };
      _setSource(source, _SourceState(entries: entries));
    } catch (e, st) {
      logUserError(e, st, 'list backups ${source.name}');
      _setSource(source, _SourceState(error: e));
    }
  }

  Future<void> _signInGoogle() async {
    if (_signingIn) return;
    _signingIn = true;
    final GoogleSignInOutcome outcome;
    try {
      outcome = await CloudBackupService.signInGoogle();
    } finally {
      _signingIn = false;
    }
    if (outcome == GoogleSignInOutcome.success) {
      if (!mounted) {
        // 登录页开着时这一页已经关了，dispose 里还不知道登录过
        await CloudBackupService.signOutGoogleIfBackupOff();
        return;
      }
      _signedInHere = true;
      await _loadSource(BackupSource.googleDrive);
    } else if (mounted) {
      _show(googleSignInMessage(AppLocalizations.of(context), outcome));
    }
  }

  Future<void> _restore(BackupListEntry entry) async {
    if (_reading) return;
    final loc = AppLocalizations.of(context);
    setState(() => _reading = true);
    // 云端要先下载，可能要一会儿
    final closeDialog = showImportProgressDialog(context, loc);
    Uint8List bytes;
    try {
      bytes = await BackupListing.read(entry);
    } catch (e, st) {
      closeDialog();
      if (mounted) {
        setState(() => _reading = false);
        logUserError(e, st, 'read backup');
        _show(loc.restoreReadFailed);
      }
      return;
    }
    closeDialog();
    if (!mounted) return;
    setState(() => _reading = false);
    await restoreBackupBytes(bytes);
  }

  Future<void> _pickFile() async {
    final loc = AppLocalizations.of(context);
    final result = await AutoLockHold.during(
      () => FilePicker.platform.pickFiles(type: FileType.any, withData: true),
    );
    if (result == null || result.files.isEmpty) return;
    final bytes = result.files.first.bytes;
    try {
      await FilePicker.platform.clearTemporaryFiles();
    } catch (_) {
      // 桌面端没有实现，也不会留副本
    }
    if (!mounted) return;
    if (bytes == null) {
      _show(loc.settingsImportReadFileFailed);
      return;
    }
    await restoreBackupBytes(bytes);
  }

  void _show(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String _sourceTitle(AppLocalizations loc, BackupSource source) =>
      switch (source) {
        BackupSource.local => loc.restoreSectionLocal,
        BackupSource.iCloud => 'iCloud Drive',
        BackupSource.googleDrive => 'Google Drive',
      };

  String _subtitle(AppLocalizations loc, BackupListEntry e) {
    final parts = <String>[
      if (e.size != null) formatBackupSize(e.size!),
      if (e.vaultId != null)
        e.vaultId == _vaultId ? loc.restoreThisVault : loc.restoreOtherVault,
      if (!e.isAutoBackup) e.name,
    ];
    return parts.join(' · ');
  }

  Widget _section(AppLocalizations loc, BackupSource source) {
    final state = _sources[source]!;
    final Widget body;
    if (state.loading) {
      body = Padding(
        padding: const EdgeInsets.all(18),
        child: Center(
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: context.skin.textTertiary,
            ),
          ),
        ),
      );
    } else if (state.needsSignIn) {
      body = GlassRow(
        icon: Icons.login_rounded,
        label: loc.restoreGoogleSignIn,
        showChevron: true,
        isLast: true,
        onTap: _signInGoogle,
      );
    } else if (state.error != null || state.entries!.isEmpty) {
      final error = state.error;
      final signIn = error is GDriveException && error.issue.needsSignIn;
      body = GlassRow(
        label: switch (error) {
          null => loc.restoreEmpty,
          _ when signIn => loc.restoreSignInRequired,
          GDriveException(issue: GDriveIssue.offline) =>
            loc.settingsGDriveOffline,
          _ => loc.restoreLoadFailed,
        },
        subtitle: signIn
            ? loc.restoreTapToSignIn
            : error != null
                ? loc.restoreTapToRetry
                : source == BackupSource.iCloud
                    ? loc.restoreICloudEmptyHint
                    : null,
        isLast: true,
        onTap: signIn
            ? _signInGoogle
            : error != null || source == BackupSource.iCloud
                ? () => _loadSource(source)
                : null,
      );
    } else {
      final entries = state.entries!;
      body = Column(
        children: [
          for (var i = 0; i < entries.length; i++)
            GlassRow(
              icon: Icons.inventory_2_outlined,
              label: entries[i].time == null
                  ? entries[i].name
                  : formatBackupTime(context, entries[i].time!),
              subtitle: _subtitle(loc, entries[i]),
              showChevron: true,
              isLast: i == entries.length - 1,
              onTap: _reading ? null : () => _restore(entries[i]),
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassSectionTitle(label: _sourceTitle(loc, source)),
        GlassCard(child: body),
        if (source == BackupSource.local &&
            _mayMissEarlierInstalls &&
            state.entries != null &&
            state.entries!.isEmpty)
          Padding(
            padding:
                const EdgeInsets.fromLTRB(kHPadding + 4, 8, kHPadding + 4, 0),
            child: Text(
              loc.restoreEmptyReinstallHint,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.5,
                color: context.skin.textSecondary,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final bottomPad = MediaQuery.of(context).padding.bottom + 24;
    return ListView(
      padding: EdgeInsets.fromLTRB(0, 6, 0, bottomPad),
      children: [
        Padding(
          padding:
              const EdgeInsets.fromLTRB(kHPadding + 4, 4, kHPadding + 4, 4),
          child: Text(
            loc.restoreIntro,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.5,
              color: context.skin.textSecondary,
            ),
          ),
        ),
        for (final source in BackupSource.values)
          if (_sources.containsKey(source)) _section(loc, source),
        const SizedBox(height: 14),
        GlassCard(
          child: GlassRow(
            icon: Icons.file_open_outlined,
            label: loc.restorePickFile,
            showChevron: true,
            isLast: true,
            onTap: _reading ? null : _pickFile,
          ),
        ),
      ],
    );
  }
}
