import '../../l10n/generated/app_localizations.dart';
import '../security/session_manager.dart';
import 'user_error.dart';

/// 把任意异常翻译成当前 locale 的用户可见文案。
///
/// - 已知的 [VaultOperationException]：根据 [VaultErrorKind] 返回 ARB 文案
/// - 输错太多次（[UnlockThrottledException]）：显示还要等多久
/// - 其它异常：显示通用文案，原始信息只进日志（B5：异常文本可能带路径、
///   插件内部信息，也看不懂）
String localizeVaultError(AppLocalizations loc, Object error) {
  if (error is VaultOperationException) {
    return switch (error.kind) {
      VaultErrorKind.setupFailed => loc.vaultErrorSetupFailed,
      VaultErrorKind.vaultAlreadyExists => loc.vaultErrorAlreadyExists,
      VaultErrorKind.unlockUnknown => loc.vaultErrorUnlockUnknown,
      VaultErrorKind.biometricFailed => loc.vaultErrorBiometricFailed,
      VaultErrorKind.biometricsChanged => loc.vaultErrorBiometricsChanged,
      VaultErrorKind.biometricNeedsPassword =>
        loc.vaultErrorBiometricNeedsPassword,
      VaultErrorKind.oldPasswordWrong => loc.vaultErrorOldPasswordWrong,
      VaultErrorKind.saveNewMasterFailed => loc.vaultErrorSaveNewMasterFailed,
      VaultErrorKind.changeMasterRollbackFailed =>
        loc.vaultErrorChangeMasterRollbackFailed,
      VaultErrorKind.changeMasterRolledBack =>
        loc.vaultErrorChangeMasterRolledBack,
      VaultErrorKind.backupCorrupted => loc.vaultErrorBackupCorrupted,
      VaultErrorKind.backupWrongPassword => loc.vaultErrorBackupWrongPassword,
      VaultErrorKind.backupNewerVersion => loc.vaultErrorBackupNewerVersion,
    };
  }
  if (error is UnlockThrottledException) {
    final seconds = (error.retryAfter.inMilliseconds / 1000).ceil();
    return loc.authLockThrottled(
      seconds < 60
          ? loc.authLockWaitSeconds(seconds)
          : loc.authLockWaitMinutes((seconds / 60).ceil()),
    );
  }
  logUserError(error, null, 'localizeVaultError');
  return loc.commonErrorGeneric;
}
