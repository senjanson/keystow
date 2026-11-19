import 'package:flutter/material.dart';

import '../../../core/theme/glass.dart';
import '../../../l10n/generated/app_localizations.dart';

/// 锁屏「忘记主密码？」的说明页（B4）：无法找回、可以抹掉数据后从备份恢复、
/// 备份也需要当时的主密码。只是说明，不在这里抹掉任何数据。
class ForgotMasterPasswordScreen extends StatelessWidget {
  const ForgotMasterPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(kHPadding, 8, kHPadding, 6),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Semantics(
                    button: true,
                    label: MaterialLocalizations.of(context).backButtonTooltip,
                    child: GlassIconPill(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(0, 12, 0, 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: kHPadding + 4,
                      ),
                      child: Text(
                        loc.lockForgotTitle,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          color: skin.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _Section(
                      icon: Icons.lock_outline_rounded,
                      title: loc.lockForgotNoRecoveryTitle,
                      body: loc.lockForgotNoRecoveryBody,
                    ),
                    const SizedBox(height: 10),
                    _Section(
                      icon: Icons.restore_rounded,
                      title: loc.lockForgotRestoreTitle,
                      body: loc.lockForgotRestoreBody,
                    ),
                    const SizedBox(height: 10),
                    _Section(
                      icon: Icons.key_outlined,
                      title: loc.lockForgotBackupTitle,
                      body: loc.lockForgotBackupBody,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(kHPadding, 8, kHPadding, 16),
                child: SizedBox(
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: skin.accent,
                      foregroundColor: skin.onAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(loc.lockForgotBack),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _Section({required this.icon, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: skin.textPrimary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: skin.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.55,
                    color: skin.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
