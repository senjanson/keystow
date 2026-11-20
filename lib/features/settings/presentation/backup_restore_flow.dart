import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/locale/vault_error_translator.dart';
import '../../../core/security/post_unlock_notice.dart';
import '../../../core/security/session_manager.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../categories/providers/category_provider.dart';
import '../../vault/providers/vault_providers.dart';
import '../data/backup_service.dart';
import '../data/bitwarden_importer.dart';
import 'backup_format.dart';
import 'import_progress_dialog.dart';

/// 恢复备份的完整流程（B8），设置页“从文件恢复”和恢复页共用：
///
/// 1. 读备份头：不是备份 / 损坏 / 版本更新，这一步就能告诉用户；
/// 2. 输入备份时的主密码，输错可以直接重输，不用从选文件重来；
/// 3. 解开后显示备份时间和条数，再选覆盖还是合并；
/// 4. 导入，结果里列出没能导入的条目标题。
mixin BackupRestoreFlow<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  Future<void> restoreBackupBytes(Uint8List bytes) async {
    final loc = AppLocalizations.of(context);

    try {
      BackupService.readHeader(bytes);
    } catch (e) {
      _snack(localizeVaultError(loc, e));
      return;
    }

    // 输错密码时留在这一步，带着提示让用户重输
    DecryptedBackup? backup;
    String? passwordError;
    while (backup == null) {
      if (!mounted) return;
      final password = await showDialog<String>(
        context: context,
        barrierColor: context.skin.scrim,
        builder: (_) => BackupPasswordDialog(
          title: loc.settingsImportPasswordTitle,
          error: passwordError,
        ),
      );
      if (password == null || password.isEmpty || !mounted) return;

      // 派生密钥要跑好几秒，没有进度提示的话用户会以为没反应，重复点击
      final closeDialog = showImportProgressDialog(context, loc);
      try {
        backup = await BackupService.decrypt(bytes, password);
        closeDialog();
      } on VaultOperationException catch (e) {
        closeDialog();
        if (e.kind != VaultErrorKind.backupWrongPassword) {
          _snack(localizeVaultError(loc, e));
          return;
        }
        passwordError = loc.restoreWrongPasswordRetry;
      } catch (e) {
        closeDialog();
        _snack(localizeVaultError(loc, e));
        return;
      }
    }

    if (!mounted) return;
    final mode = await _chooseMode(loc, backup);
    if (mode == null || !mounted) return;

    final repo = ref.read(vaultRepositoryProvider);
    final categoryRepo = ref.read(categoryRepositoryProvider);
    if (repo == null || categoryRepo == null) {
      _snack(loc.settingsImportUnlockFirst);
      return;
    }

    final closeDialog = showImportProgressDialog(context, loc);
    // 导入途中被锁定时本页已销毁，ref 不能再用，先把要用的取出来
    final notice = ref.read(postUnlockNoticeProvider.notifier);
    try {
      final result = await BackupService.importDecrypted(
        backup,
        repo,
        categoryRepo,
        mode: mode,
      );
      closeDialog();
      String summary(AppLocalizations loc) {
        final replaced = result.replaced > 0
            ? loc.settingsImportSuccessReplaced(result.replaced)
            : '';
        final skipped = result.skipped > 0
            ? loc.settingsImportSuccessSkipped(result.skipped)
            : '';
        final errors = result.errors.isNotEmpty
            ? loc.settingsImportSuccessErrors(result.errors.length)
            : '';
        return loc.settingsImportSuccess(
            result.imported, replaced, skipped, errors);
      }

      if (!mounted) {
        notice.state = summary;
        return;
      }
      if (result.failedTitles.isEmpty) {
        _snack(summary(loc));
      } else {
        await _showFailedTitles(loc, summary(loc), result);
      }
    } catch (e) {
      closeDialog();
      if (mounted) {
        _snack(localizeVaultError(loc, e));
      } else {
        notice.state = (loc) => loc.settingsImportBackupInterrupted;
      }
    }
  }

  Future<BackupImportMode?> _chooseMode(
    AppLocalizations loc,
    DecryptedBackup backup,
  ) {
    final createdAt = backup.header.createdAt;
    final time = createdAt == null
        ? loc.restoreBackupTimeUnknown
        : formatBackupTime(context, createdAt);
    final trash = backup.trashCount;
    final info = loc.restoreBackupInfo(time, backup.itemCount) +
        (trash > 0 ? loc.restoreBackupInfoTrash(trash) : '');

    final skin = context.skin;
    return showDialog<BackupImportMode>(
      context: context,
      barrierColor: skin.scrim,
      builder: (ctx) => GlassDialog(
        maxWidth: 300,
        radius: 20,
        headerIconBg: GlassDialogIcon.info.bgOf(skin),
        headerIconRadius: GlassDialogIcon.info.radius,
        headerIcon: GlassDialogIcon.info.iconOf(skin),
        title: loc.settingsImportModeTitle,
        body: Padding(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: skin.fillSubtle,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  info,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: skin.textPrimary,
                  ),
                ),
              ),
              Text(
                loc.settingsImportModeContent,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: skin.textSecondary,
                ),
              ),
            ],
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
            color: skin.danger,
            onPressed: () => Navigator.pop(ctx, BackupImportMode.overwrite),
          ),
          GlassDialogAction(
            label: loc.commonCancel,
            onPressed: () => Navigator.pop(ctx),
          ),
        ],
      ),
    );
  }

  Future<void> _showFailedTitles(
    AppLocalizations loc,
    String summary,
    ImportResult result,
  ) {
    const maxShown = 20;
    final titles = result.failedTitles;
    final shown = titles.take(maxShown).map((t) => '· $t').join('\n');
    final more = titles.length > maxShown
        ? '\n${loc.restoreFailedTitlesMore(titles.length - maxShown)}'
        : '';
    final skin = context.skin;
    return showDialog<void>(
      context: context,
      barrierColor: skin.scrim,
      builder: (ctx) => GlassDialog(
        maxWidth: 320,
        radius: 20,
        headerIconBg: GlassDialogIcon.warn.bgOf(skin),
        headerIconRadius: GlassDialogIcon.warn.radius,
        headerIcon: GlassDialogIcon.warn.iconOf(skin),
        title: loc.restoreFailedTitlesTitle(titles.length),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 14),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 260),
            child: SingleChildScrollView(
              child: Text(
                '$summary\n\n$shown$more',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: skin.textSecondary,
                ),
              ),
            ),
          ),
        ),
        actions: [
          GlassDialogAction(
            label: loc.settingsImportOk,
            emphasized: true,
            onPressed: () => Navigator.pop(ctx),
          ),
        ],
      ),
    );
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 4)),
    );
  }
}

/// 选好的密钥文件（KeePass 用）。
typedef PickedKeyFile = ({String name, Uint8List bytes});

/// 输入备份密码的对话框，导入别的密码管理器的加密文件时也用它。控制器由对话框的
/// State 持有：在 `await showDialog` 之后才 dispose 的话，退场动画期间输入框还在
/// 用它，会报 “used after being disposed”。
///
/// [error] 不为空时显示在输入框下面（例如上次输入的密码不对）。[label] 是输入框上方
/// 的小标题，默认是“主密码”。传了 [keyFile] 时多一行可选的密钥文件，点“选择”调用
/// [onPickKeyFile]，由调用方选文件后写进 [keyFile]，重输密码时不用再选一次。
class BackupPasswordDialog extends StatefulWidget {
  final String title;
  final String? error;
  final String? label;
  final ValueNotifier<PickedKeyFile?>? keyFile;
  final Future<void> Function()? onPickKeyFile;

  const BackupPasswordDialog({
    super.key,
    required this.title,
    this.error,
    this.label,
    this.keyFile,
    this.onPickKeyFile,
  });

  @override
  State<BackupPasswordDialog> createState() => _BackupPasswordDialogState();
}

class _BackupPasswordDialogState extends State<BackupPasswordDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Widget _passwordBox(BuildContext context) {
    final loc = AppLocalizations.of(context);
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
          Text(
            widget.label ?? loc.settingsImportPasswordLabel,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: skin.textTertiary,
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
            cursorColor: skin.textPrimary,
            style: TextStyle(
              fontSize: 14,
              color: skin.textPrimary,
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
    );
  }

  Widget _keyFileRow(
      BuildContext context, ValueNotifier<PickedKeyFile?> keyFile) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return ValueListenableBuilder<PickedKeyFile?>(
      valueListenable: keyFile,
      builder: (context, picked, _) => Container(
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
        decoration: BoxDecoration(
          color: skin.fillSubtle,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.settingsImportKeyFile,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: skin.textTertiary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    picked?.name ?? loc.settingsImportKeyFileNone,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color:
                          picked == null ? skin.textTertiary : skin.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            if (picked != null)
              IconButton(
                tooltip: loc.settingsImportKeyFileRemove,
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.close, size: 18, color: skin.textSecondary),
                onPressed: () => keyFile.value = null,
              ),
            TextButton(
              onPressed: widget.onPickKeyFile,
              child: Text(
                loc.settingsImportKeyFileChoose,
                style: TextStyle(fontSize: 13, color: skin.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return GlassDialog(
      maxWidth: 320,
      headerIconBg: GlassDialogIcon.lock.bgOf(skin),
      headerIconRadius: GlassDialogIcon.lock.radius,
      headerIcon: GlassDialogIcon.lock.iconOf(skin),
      title: widget.title,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _passwordBox(context),
            if (widget.keyFile case final keyFile?) ...[
              const SizedBox(height: 8),
              _keyFileRow(context, keyFile),
            ],
          ],
        ),
      ),
      // 放在 footer：键盘弹起时 body 只露出一部分，写在 body 末尾会被裁掉
      footer: widget.error == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                widget.error!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  color: skin.danger,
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
