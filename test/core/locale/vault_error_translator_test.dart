import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/locale/vault_error_translator.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

void main() {
  final loc = lookupAppLocalizations(const Locale('zh'));

  test('已知错误给对应文案', () {
    expect(
      localizeVaultError(
        loc,
        const VaultOperationException(VaultErrorKind.backupNewerVersion),
      ),
      loc.vaultErrorBackupNewerVersion,
    );
  });

  test('其他异常显示通用文案，不把原始异常文本给用户看', () {
    final message = localizeVaultError(
      loc,
      Exception('PlatformException(/data/user/0/secret/path)'),
    );
    expect(message, loc.commonErrorGeneric);
    expect(message, isNot(contains('secret')));
  });
}
