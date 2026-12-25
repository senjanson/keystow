import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart' show BiometricType;

import '../../../core/locale/user_error.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/security/session_manager.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/providers/auth_provider.dart';
import '../../settings/presentation/settings_widgets.dart';

/// 交出密码库之前重新验证一次身份，用什么方式。
enum IdentityMethod { faceId, touchId, biometric, password }

/// 只有在 App 里开了生物识别解锁才用它，否则输主密码：设备上录过的指纹不一定是
/// 密码库主人的。
final confirmIdentityMethodProvider =
    FutureProvider.autoDispose<IdentityMethod>((ref) async {
  final auth = ref.watch(vaultStatusProvider.notifier);
  if (!await BiometricService.isAvailable()) return IdentityMethod.password;
  if (!await auth.hasBiometricKey()) return IdentityMethod.password;
  final types = await BiometricService.getAvailableBiometrics();
  if (types.contains(BiometricType.face)) return IdentityMethod.faceId;
  if (types.contains(BiometricType.fingerprint)) return IdentityMethod.touchId;
  return IdentityMethod.biometric;
});

/// 弹系统的生物识别。测试里换掉。
final biometricPromptProvider =
    Provider<Future<bool> Function({required String reason})>(
  (_) => BiometricService.authenticate,
);

/// 校验主密码，不改变解锁状态。测试里换掉。
final verifyMasterPasswordProvider = Provider<Future<bool> Function(String)>(
  (ref) => ref.watch(sessionManagerProvider).verifyMasterPassword,
);

/// 重新验证身份，通过才返回 true。生物识别没通过或取消了，可以改输主密码。
Future<bool> confirmIdentity(
  BuildContext context,
  WidgetRef ref, {
  required String reason,
}) async {
  final prompt = ref.read(biometricPromptProvider);
  final verify = ref.read(verifyMasterPasswordProvider);
  var method = IdentityMethod.password;
  try {
    method = await ref.read(confirmIdentityMethodProvider.future);
  } catch (e) {
    debugPrint('Identity method check failed: ${e.runtimeType}');
  }
  if (method != IdentityMethod.password && await prompt(reason: reason)) {
    return true;
  }
  if (!context.mounted) return false;
  return await showDialog<bool>(
        context: context,
        barrierColor: context.skin.scrim,
        builder: (_) => _PasswordDialog(verify: verify, reason: reason),
      ) ??
      false;
}

class _PasswordDialog extends StatefulWidget {
  final Future<bool> Function(String) verify;
  final String reason;
  const _PasswordDialog({required this.verify, required this.reason});

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _password.addListener(_changed);
  }

  void _changed() => setState(() {
        if (!_busy && _password.text.isNotEmpty) _error = null;
      });

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || _password.text.isEmpty) return;
    final loc = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    String error;
    try {
      final ok = await widget.verify(_password.text);
      if (!mounted) return;
      if (ok) {
        Navigator.of(context).pop(true);
        return;
      }
      error = loc.authLockWrongPassword;
    } on UnlockThrottledException catch (e) {
      final seconds = (e.retryAfter.inMilliseconds / 1000).ceil();
      error = loc.authLockThrottled(
        seconds < 60
            ? loc.authLockWaitSeconds(seconds)
            : loc.authLockWaitMinutes((seconds / 60).ceil()),
      );
    } catch (e, st) {
      error = userErrorMessage(loc, e, st, 'confirm identity');
    }
    if (!mounted) return;
    _password.clear();
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return GlassDialog(
      headerIconBg: GlassDialogIcon.lock.bgOf(skin),
      headerIconRadius: GlassDialogIcon.lock.radius,
      headerIcon: GlassDialogIcon.lock.iconOf(skin),
      title: loc.bioPromptTitle,
      subtitle: widget.reason,
      body: Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 4),
        child: DialogPasswordField(
          label: loc.authLockPasswordHint,
          controller: _password,
          autofocus: true,
          onSubmitted: (_) => _submit(),
        ),
      ),
      footer: _error == null ? null : DialogErrorText(_error!),
      actions: [
        GlassDialogAction(
          label: loc.commonCancel,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        GlassDialogAction(
          label: loc.commonConfirm,
          emphasized: true,
          onPressed: _busy || _password.text.isEmpty ? null : _submit,
        ),
      ],
    );
  }
}
