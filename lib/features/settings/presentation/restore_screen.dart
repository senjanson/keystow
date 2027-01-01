import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/duo_cover.dart';
import '../../../core/layout/duo_layout.dart';
import '../../../core/locale/user_error.dart';
import '../../../core/security/session_manager.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../core/theme/keys/key_art.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/line_break.dart';
import '../../auth/providers/auth_provider.dart';
import '../../vault/providers/vault_providers.dart';
import '../data/backup_listing.dart';
import '../data/cloud_backup_service.dart';
import '../data/export_file.dart';
import '../data/vault_id.dart';
import 'backup_format.dart';
import 'backup_restore_flow.dart';
import 'import_progress_dialog.dart';
import 'settings_screen.dart';
import 'settings_widgets.dart';

/// 从备份目录或云端恢复（B7），路由 `/restore`。
///
/// 还没有密码库时（建库页链过来）不能直接恢复：导入要用当前库的密钥加密写入，
/// 建库和导入的事务也不该在这里重写。这时先去设主密码，建好后路由会再回到这一页。
class RestoreScreen extends ConsumerWidget {
  const RestoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(vaultStatusProvider);
    final unlocked = status == VaultStatus.unlocked;
    void leave() => _leave(context, unlocked);

    return PopScope(
      // 首次恢复时下面没有上一页，系统返回会直接退出 App，改走和返回箭头一样的路
      canPop: ModalRoute.canPopOf(context) ?? true,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) leave();
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: GlassBackground(
          child: unlocked
              ? _RestoreList(onBack: leave)
              : _NoVaultView(
                  onBack: leave,
                  onSetup: () => context.go('/setup?next=restore'),
                ),
        ),
      ),
    );
  }

  static final _coverShape = KeyShape.build(KeyBow.doubleRing, 'restore');

  /// iPhone Duo 展开后的样子：左页封面，右页 [content]
  static Widget _spread(
    BuildContext context, {
    String? subtitle,
    required VoidCallback onBack,
    Widget? footer,
    required Widget content,
  }) {
    const cover = KeyPalette.blue;
    return DuoCoverSpread(
      ground: cover.ground,
      cover: DuoCover(
        ink: cover.ink,
        title: AppLocalizations.of(context).restoreTitle,
        subtitle: subtitle,
        onBack: onBack,
        art: DuoCoverArt.single(shape: _coverShape, palette: cover),
        footer: footer,
      ),
      content: content,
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
  final VoidCallback onBack;
  final VoidCallback onSetup;

  const _NoVaultView({required this.onBack, required this.onSetup});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final text = [
      Text(
        loc.restoreNoVaultTitle,
        style: context.appTitle(
          21,
          color: skin.textPrimary,
          height: 1.3,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        loc.restoreNoVaultBody,
        style: TextStyle(
          fontSize: 15,
          height: 1.5,
          fontWeight: FontWeight.w500,
          color: skin.textTertiary,
        ),
      ),
      const SizedBox(height: 18),
      KeyButton(label: loc.restoreNoVaultAction, onPressed: onSetup),
    ];
    final card = Container(
      margin: const EdgeInsets.fromLTRB(kHPadding, 6, kHPadding, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: skin.fillSubtle,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: text,
      ),
    );
    final duo = DuoLayout.of(context);
    if (duo.isBook) {
      return RestoreScreen._spread(
        context,
        onBack: onBack,
        content: SafeArea(
          child: Center(child: SingleChildScrollView(child: card)),
        ),
      );
    }
    return SafeArea(
      bottom: false,
      minimum: EdgeInsets.symmetric(horizontal: duo.isTall ? 8 : 0),
      child: Builder(
        builder: (context) => ListView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom + 24,
          ),
          children: [
            DuoPageHeader(title: loc.restoreTitle, onBack: onBack),
            card,
          ],
        ),
      ),
    );
  }
}

/// 一个来源的加载状态。
class _SourceState {
  final List<BackupListEntry>? entries;
  final Object? error;

  /// 要先登录才能看里面有没有备份：没开 Google Drive 备份，或手机没登录 iCloud。
  final bool needsSignIn;

  const _SourceState({this.entries, this.error, this.needsSignIn = false});

  bool get loading => entries == null && error == null && !needsSignIn;
}

class _RestoreList extends ConsumerStatefulWidget {
  final VoidCallback onBack;

  const _RestoreList({required this.onBack});

  @override
  ConsumerState<_RestoreList> createState() => _RestoreListState();
}

class _RestoreListState extends ConsumerState<_RestoreList>
    with BackupRestoreFlow, WidgetsBindingObserver {
  final _sources = <BackupSource, _SourceState>{};
  String? _vaultId;
  bool _reading = false;
  bool _signingIn = false;

  /// 在这一页登录过 Google。
  bool _signedInHere = false;

  /// 本机列表空着不代表没有备份，见 [BackupListing.localListMayMissEarlierInstalls]。
  bool _mayMissEarlierInstalls = false;

  final _scroll = RowScrollController();

  /// 折叠、展开时列表换到别的位置，靠它保住滚动位置
  final _listKey = GlobalKey();
  final _headerKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 可能刚去系统设置里登录了 iCloud
    if (state == AppLifecycleState.resumed &&
        (_sources[BackupSource.iCloud]?.needsSignIn ?? false)) {
      _loadICloud();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_signedInHere) unawaited(CloudBackupService.endRestoreSignIn());
    _scroll.dispose();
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
    if (await CloudBackupService.isICloudUsable()) {
      await _loadSource(BackupSource.iCloud);
    } else if (SettingsScreen.iCloudSupported()) {
      // 直接藏掉的话，换了新手机的人不知道要先登录 iCloud
      _setSource(BackupSource.iCloud, const _SourceState(needsSignIn: true));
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
      outcome = await CloudBackupService.signInGoogle(forRestore: true);
    } finally {
      _signingIn = false;
    }
    if (outcome == GoogleSignInOutcome.success) {
      if (!mounted) {
        // 登录页开着时这一页已经关了，dispose 里还不知道登录过
        await CloudBackupService.endRestoreSignIn();
        return;
      }
      _signedInHere = true;
      await _askBackupAccount();
      if (!mounted) return;
      await _loadSource(BackupSource.googleDrive);
    } else if (mounted) {
      _show(googleSignInMessage(AppLocalizations.of(context), outcome));
    }
  }

  /// 登录的不是自动备份用的那个账号时，问要不要以后也备份到它。没选就当作只用来恢复。
  Future<void> _askBackupAccount() async {
    final email = CloudBackupService.restoreOnlyEmail;
    if (email == null) return;
    final loc = AppLocalizations.of(context);
    // 这一页没了就读不到，先取出来
    final repo = ref.read(vaultRepositoryProvider);
    final use = await showGlassConfirm(
      context: context,
      title: loc.restoreSwitchAccountTitle,
      content: loc.restoreSwitchAccountContent(
        // 邮箱里有标点，在从右往左的语言里会被拆开重排
        Directionality.of(context) == TextDirection.rtl
            ? '\u2066$email\u2069'
            : email,
      ),
      cancelLabel: loc.restoreSwitchAccountKeep,
      confirmLabel: loc.restoreSwitchAccountUse,
      icon: GlassDialogIcon.cloud,
    );
    if (!use || !mounted) return;
    if (await CloudBackupService.backUpToRestoreAccount()) {
      // 新账号里还没有备份
      repo?.onChanged?.call();
    }
  }

  Future<void> _restore(BackupListEntry entry) async {
    if (_reading) return;
    final loc = AppLocalizations.of(context);
    setState(() => _reading = true);
    // 云端要先下载，可能要一会儿
    final canceled = Completer<Uint8List?>();
    final closeDialog = showImportProgressDialog(
      context,
      loc,
      onCancel: canceled.complete,
    );
    final Uint8List? bytes;
    try {
      // 取消后不再等：读取那边会自己结束或超时，结果不要
      bytes = await Future.any([BackupListing.read(entry), canceled.future]);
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
    if (bytes == null) return;
    await restoreBackupBytes(bytes);
  }

  Future<void> _pickFile() async {
    final loc = AppLocalizations.of(context);
    final file = await pickImportFile(
      dialogTitle: stripLineBreakHints(loc.restorePickFile),
    );
    if (file == null || !mounted) return;
    final bytes = file.bytes;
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
        BackupSource.iCloud => loc.restoreSectionICloud,
        BackupSource.googleDrive => 'Google Drive',
      };

  String _subtitle(AppLocalizations loc, BackupListEntry e) {
    final parts = <String>[
      // 隔离符让“46 KB”在从右往左的语言里不会变成“KB 46”
      if (e.size != null)
        Directionality.of(context) == TextDirection.rtl
            ? '\u2066${formatBackupSize(e.size!, Localizations.localeOf(context))}\u2069'
            : formatBackupSize(e.size!, Localizations.localeOf(context)),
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
      body = Container(
        height: 66,
        alignment: Alignment.center,
        child: SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: context.skin.textTertiary,
          ),
        ),
      );
    } else if (state.needsSignIn && source == BackupSource.iCloud) {
      body = SettingsRow(
        label: loc.restoreICloudSignIn,
        subtitle: loc.restoreICloudSignInHint,
        onTap: _loadICloud,
      );
    } else if (state.needsSignIn) {
      body = SettingsRow(
        label: loc.restoreGoogleSignIn,
        showChevron: true,
        onTap: _signInGoogle,
      );
    } else if (state.error != null || state.entries!.isEmpty) {
      final error = state.error;
      final signIn = error is GDriveException && error.issue.needsSignIn;
      body = SettingsRow(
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
        onTap: signIn
            ? _signInGoogle
            : error != null || source == BackupSource.iCloud
                ? () => _loadSource(source)
                : null,
      );
    } else {
      body = SettingsRows(
        children: [
          for (final entry in state.entries!)
            SettingsRow(
              label: entry.time == null
                  ? entry.name
                  : formatBackupTime(context, entry.time!),
              labelSize: 17,
              subtitle: _subtitle(loc, entry),
              showChevron: true,
              onTap: _reading ? null : () => _restore(entry),
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SourceTitle(
          icon: source == BackupSource.local
              ? Icons.folder_outlined
              : Icons.cloud_outlined,
          label: _sourceTitle(loc, source),
        ),
        body,
        if (source == BackupSource.local &&
            _mayMissEarlierInstalls &&
            state.entries != null &&
            state.entries!.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: kHPadding),
            child: Text(
              loc.restoreEmptyReinstallHint,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.45,
                fontWeight: FontWeight.w500,
                color: context.skin.textTertiary,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final duo = DuoLayout.of(context);
    final book = duo.isBook;
    _scroll.arrange(
      layout: duo.form,
      header: () => _headerKey.boxHeight,
    );
    final list = KeyedSubtree(
      key: _listKey,
      child: ListView(
        controller: _scroll,
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          KeyedSubtree(
            key: _headerKey,
            child: book
                ? const SizedBox(height: 6)
                : DuoPageHeader(
                    title: loc.restoreTitle,
                    subtitle: loc.restoreIntro,
                    onBack: widget.onBack,
                  ),
          ),
          for (final source in BackupSource.values)
            if (_sources.containsKey(source)) _section(loc, source),
        ],
      ),
    );
    if (book) {
      return RestoreScreen._spread(
        context,
        subtitle: loc.restoreIntro,
        onBack: widget.onBack,
        footer: KeyButton(
          label: loc.restorePickFile,
          minHeight: 58,
          fill: KeyPalette.blue.ink,
          foreground: KeyPalette.blue.ground,
          onPressed: _reading ? null : _pickFile,
        ),
        content: SafeArea(child: list),
      );
    }
    return SafeArea(
      bottom: false,
      // 展开竖放时边距 28
      minimum: EdgeInsets.symmetric(horizontal: duo.isTall ? 8 : 0),
      child: Column(
        children: [
          Expanded(child: list),
          Padding(
            padding: EdgeInsets.fromLTRB(
              kHPadding,
              8,
              kHPadding,
              MediaQuery.paddingOf(context).bottom + 12,
            ),
            child: KeyButton(
              label: loc.restorePickFile,
              style: KeyButtonStyle.quiet,
              minHeight: 58,
              onPressed: _reading ? null : _pickFile,
            ),
          ),
        ],
      ),
    );
  }
}

/// 一个来源的标题：图标加名字。
class _SourceTitle extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SourceTitle({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding, 14, kHPadding, 0),
      child: Row(
        children: [
          Icon(icon, size: 22, color: skin.textPrimary),
          const SizedBox(width: 9),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                label,
                style: context.appTitle(
                  20,
                  color: skin.textPrimary,
                  height: 1.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
