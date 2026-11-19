import '../../l10n/generated/app_localizations.dart';
import '../security/session_manager.dart';

/// 把任意异常翻译成当前 locale 的用户可见文案。
///
/// - 已知的 [VaultOperationException]：根据 [VaultErrorKind] 返回 ARB 文案
/// - 其它异常：fallback 到 `error.toString()`（去掉 "Exception: " 前缀）
String localizeVaultError(AppLocalizations loc, Object error) {
  if (error is VaultOperationException) {
    return switch (error.kind) {
      VaultErrorKind.setupFailed => loc.vaultErrorSetupFailed,
      VaultErrorKind.unlockUnknown => loc.vaultErrorUnlockUnknown,
      VaultErrorKind.biometricFailed => loc.vaultErrorBiometricFailed,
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
  return error.toString().replaceAll('Exception: ', '');
}
