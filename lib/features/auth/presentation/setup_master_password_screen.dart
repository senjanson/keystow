import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../../../core/crypto/password_generator.dart';
import '../../../core/locale/user_error.dart';
import '../../../core/locale/vault_error_translator.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/security/session_manager.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../l10n/generated/app_localizations.dart';

class SetupMasterPasswordScreen extends ConsumerStatefulWidget {
  const SetupMasterPasswordScreen({super.key});

  @override
  ConsumerState<SetupMasterPasswordScreen> createState() =>
      _SetupMasterPasswordScreenState();
}

class _SetupMasterPasswordScreenState
    extends ConsumerState<SetupMasterPasswordScreen>
    with WidgetsBindingObserver {
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _confirmFocus = FocusNode();

  /// 第一次提交没通过之后改为随输入校验，否则错误会一直挂着，改对了也不消失。
  /// 一开始就随输入校验的话，刚打第一个字就会报“不能少于 8 位”。
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  bool _obscure1 = true;
  bool _obscure2 = true;
  bool _loading = false;

  /// 弱密码确认框开着。不用 [_loading]：确认期间不该显示转圈
  bool _confirmingWeak = false;
  bool _enableBiometrics = false;
  bool _biometricAvailable = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _passwordCtrl.addListener(() => setState(() {}));
    BiometricService.isAvailable().then((v) {
      if (mounted) setState(() => _biometricAvailable = v);
    });
  }

  /// 未解锁时没有隐私遮罩。主密码正以明文显示时离开前台，会被拍进任务切换器的快照。
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && (!_obscure1 || !_obscure2)) {
      setState(() {
        _obscure1 = true;
        _obscure2 = true;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // 两次并发的设置各用各的 salt，交错后 salt 和数据库密钥可能不配套
    if (_loading || _confirmingWeak) return;
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }
    FocusScope.of(context).unfocus();

    final loc = AppLocalizations.of(context);
    // 弱密码（比如 12345678）能过 8 位的校验，建库前再确认一次
    if (PasswordGenerator.evaluate(_passwordCtrl.text) ==
        PasswordStrength.weak) {
      _confirmingWeak = true;
      final useAnyway = await showGlassConfirm(
        context: context,
        title: loc.setupWeakTitle,
        content: loc.setupWeakBody,
        cancelLabel: loc.setupWeakChange,
        confirmLabel: loc.setupWeakUseAnyway,
        destructive: true,
      );
      _confirmingWeak = false;
      if (!mounted || !useAnyway) return;
    }

    // setup 成功后路由立刻离开本页，后面 mounted 为 false，要提前取到 messenger。
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _loading = true);
    try {
      final notifier = ref.read(vaultStatusProvider.notifier);
      await notifier.setup(_passwordCtrl.text);

      if (_enableBiometrics) {
        var enabled = await BiometricService.authenticate(
          reason: loc.authSetupBiometricReason,
        );
        if (enabled) {
          try {
            await notifier.saveBiometricKey();
          } catch (e, st) {
            debugPrint('Save biometric key failed: $e\n$st');
            enabled = false;
          }
        }
        if (!enabled) {
          messenger.showSnackBar(
            SnackBar(content: Text(loc.authSetupBiometricSkipped)),
          );
        }
      }
    } catch (e, st) {
      // 已知的密码库错误按类型给文案，其他异常不把原始信息给用户看
      final message = e is VaultOperationException
          ? localizeVaultError(loc, e)
          : userErrorMessage(loc, e, st, 'setup master password');
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GestureDetector(
        // 点空白处收起键盘
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: GlassBackground(
          child: SafeArea(
            child: Form(
              key: _formKey,
              autovalidateMode: _autovalidate,
              // 创建按钮固定在底部，不放进列表：Scaffold 随键盘缩小，按钮就始终在
              // 键盘上方。放在列表末尾时，开着生物识别那一行，确认密码框的
              // scrollPadding 不够，按钮会被键盘挡住
              child: Column(
                children: [
                  // 不用 ListView：它会回收滚出屏幕的输入框，被回收的字段不参与
                  // Form.validate，矮屏开着键盘时确认密码就不校验了
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(0, 28, 0, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 盾牌图标 + 标题。恢复入口放在右上角：放到列表末尾时，
                          // 第一屏看不到，换手机的人容易错过
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                            child: _ShieldHeader(
                              trailing: TextButton(
                                key: const ValueKey('setup-restore-link'),
                                onPressed: _loading
                                    ? null
                                    : () => context.push('/restore'),
                                style: TextButton.styleFrom(
                                  foregroundColor: context.skin.textSecondary,
                                  padding: EdgeInsets.zero,
                                  textStyle: const TextStyle(fontSize: 13),
                                ),
                                child: Text(
                                  loc.setupHaveBackup,
                                  textAlign: TextAlign.end,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),

                          // 字段卡
                          _FieldCard(
                            label: loc.authSetupMasterPasswordLabel,
                            controller: _passwordCtrl,
                            obscure: _obscure1,
                            onToggle: () =>
                                setState(() => _obscure1 = !_obscure1),
                            textInputAction: TextInputAction.next,
                            onSubmitted: _confirmFocus.requestFocus,
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return loc.authSetupPasswordRequired;
                              }
                              if (v.length < 8) {
                                return loc.authSetupPasswordTooShort;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 10),
                          _FieldCard(
                            label: loc.authSetupConfirmPasswordLabel,
                            controller: _confirmCtrl,
                            obscure: _obscure2,
                            onToggle: () =>
                                setState(() => _obscure2 = !_obscure2),
                            focusNode: _confirmFocus,
                            textInputAction: TextInputAction.done,
                            onSubmitted: _submit,
                            validator: (v) {
                              if (v != _passwordCtrl.text) {
                                return loc.authSetupPasswordMismatch;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // 强度条
                          _StrengthBar(password: _passwordCtrl.text),
                          const SizedBox(height: 16),

                          // 不可找回的警示
                          const _NoRecoveryWarning(),

                          if (_biometricAvailable) ...[
                            const SizedBox(height: 16),
                            GlassCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              child: GlassRow(
                                icon: Icons.fingerprint,
                                label: loc.authSetupBiometricUnlock,
                                isLast: true,
                                trailing: GlassSwitch(
                                  value: _enableBiometrics,
                                  onChanged: (v) =>
                                      setState(() => _enableBiometrics = v),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // 创建按钮
                  Padding(
                    padding:
                        const EdgeInsets.fromLTRB(kHPadding, 8, kHPadding, 16),
                    child: _PrimaryButton(
                      label: loc.authSetupCreateButton,
                      onTap: _loading ? null : _submit,
                      loading: _loading,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── 头部：玻璃盾牌图标（右侧放 trailing）+ 单语标题 ──────────────────

class _ShieldHeader extends StatelessWidget {
  final Widget trailing;

  const _ShieldHeader({required this.trailing});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // 盾牌图标：材质跟卡片一致（玻璃皮肤模糊背后，实色皮肤不模糊）
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: glassSurfaceBlur(
                skin,
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: skin.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: skin.surfaceBorder, width: 0.5),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.shield_outlined,
                    size: 28,
                    color: skin.textPrimary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: trailing,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          loc.authSetupTitle,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            color: skin.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          loc.authSetupHelp,
          style: TextStyle(
            fontSize: 12.5,
            color: skin.textSecondary,
            height: 1.55,
          ),
        ),
      ],
    );
  }
}

// ── 玻璃字段卡（单语 label + 输入框 + 显隐切换） ─────────────────────

class _FieldCard extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool obscure;
  final VoidCallback onToggle;
  final String? Function(String?)? validator;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final VoidCallback? onSubmitted;

  const _FieldCard({
    required this.label,
    required this.controller,
    required this.obscure,
    required this.onToggle,
    this.validator,
    this.focusNode,
    this.textInputAction,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(14, 8, 6, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 单语 label
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 2),
            child: Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
                color: skin.textTertiary,
              ),
            ),
          ),
          // 输入框
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: TextFormField(
                  controller: controller,
                  focusNode: focusNode,
                  obscureText: obscure,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: textInputAction,
                  onFieldSubmitted:
                      onSubmitted == null ? null : (_) => onSubmitted!(),
                  // 键盘弹起后把下面的强度条和“创建”按钮也滚进可见区域
                  scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 240),
                  textAlignVertical: TextAlignVertical.center,
                  style: TextStyle(
                    fontFamily: kMonoFamily,
                    fontSize: 14,
                    letterSpacing: -0.1,
                    color: skin.textPrimary,
                    height: 1.2,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    hintStyle: TextStyle(
                      color: skin.textDisabled,
                      height: 1.2,
                    ),
                  ),
                  validator: validator,
                ),
              ),
              IconButton(
                padding: const EdgeInsets.all(6),
                constraints: const BoxConstraints(),
                tooltip: obscure
                    ? AppLocalizations.of(context).lockShowPassword
                    : AppLocalizations.of(context).lockHidePassword,
                icon: Icon(
                  obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 18,
                  color: skin.textTertiary,
                ),
                onPressed: onToggle,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── 主密码不可找回的警示 ──────────────────────────────────────────────

class _NoRecoveryWarning extends StatelessWidget {
  const _NoRecoveryWarning();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kHPadding),
      child: Container(
        key: const ValueKey('setup-no-recovery'),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        decoration: BoxDecoration(
          color: skin.danger.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: skin.danger.withValues(alpha: 0.25),
            width: 0.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.warning_amber_rounded,
              size: 18,
              color: skin.danger,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.setupNoRecoveryTitle,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: skin.danger,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    loc.setupNoRecoveryBody,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: skin.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 5 段强度条（单语） ────────────────────────────────────────────────

class _StrengthBar extends StatelessWidget {
  final String password;
  const _StrengthBar({required this.password});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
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
      // 和详情页、改主密码弹窗一致：弱 danger、一般 warning、强 / 很强 success
      null => (loc.authSetupStrengthUnknown, skin.textTertiary),
      PasswordStrength.weak => (loc.authSetupStrengthWeak, skin.danger),
      PasswordStrength.fair => (loc.authSetupStrengthFair, skin.warning),
      PasswordStrength.strong => (loc.authSetupStrengthStrong, skin.success),
      PasswordStrength.veryStrong => (
          loc.authSetupStrengthVeryStrong,
          skin.success
        ),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kHPadding + 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                loc.authSetupStrengthLabel,
                style: TextStyle(
                  fontSize: 11,
                  color: skin.textSecondary,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: List.generate(5, (i) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i == 4 ? 0 : 3),
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: i < filled ? skin.textPrimary : skin.fillStrong,
                      borderRadius: BorderRadius.circular(kPillRadius),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ── 主按钮（强调色实心，和锁屏一致） ────────────────────────────────

class _PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool loading;

  const _PrimaryButton({
    required this.label,
    required this.onTap,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: onTap == null
              ? skin.accent.withValues(alpha: 0.5)
              : skin.accent,
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: loading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: skin.onAccent,
                ),
              )
            : Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: skin.onAccent,
                  letterSpacing: -0.2,
                ),
              ),
      ),
    );
  }
}
