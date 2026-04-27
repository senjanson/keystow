import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../../../core/crypto/password_generator.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/theme/glass.dart';

class SetupMasterPasswordScreen extends ConsumerStatefulWidget {
  const SetupMasterPasswordScreen({super.key});

  @override
  ConsumerState<SetupMasterPasswordScreen> createState() =>
      _SetupMasterPasswordScreenState();
}

class _SetupMasterPasswordScreenState
    extends ConsumerState<SetupMasterPasswordScreen> {
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _obscure1 = true;
  bool _obscure2 = true;
  bool _loading = false;
  bool _enableBiometrics = false;
  bool _biometricAvailable = false;

  @override
  void initState() {
    super.initState();
    _passwordCtrl.addListener(() => setState(() {}));
    BiometricService.isAvailable().then((v) {
      if (mounted) setState(() => _biometricAvailable = v);
    });
  }

  @override
  void dispose() {
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final notifier = ref.read(vaultStatusProvider.notifier);
      await notifier.setup(_passwordCtrl.text);

      if (_enableBiometrics) {
        final authenticated = await BiometricService.authenticate(
          reason: '验证身份以启用生物识别解锁',
        );
        if (!authenticated) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('未完成生物识别验证，本次未启用生物识别解锁')),
            );
          }
        } else {
          await notifier.saveBiometricKey();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('设置失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(0, 28, 0, 24),
              children: [
                // 盾牌图标 + 标题
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
                  child: _ShieldHeader(),
                ),
                const SizedBox(height: 22),

                // 字段卡
                _FieldCard(
                  labelEn: 'Master password',
                  labelCn: '主密码',
                  controller: _passwordCtrl,
                  obscure: _obscure1,
                  onToggle: () => setState(() => _obscure1 = !_obscure1),
                  validator: (v) {
                    if (v == null || v.length < 8) return '密码不能少于 8 位';
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                _FieldCard(
                  labelEn: 'Confirm password',
                  labelCn: '确认密码',
                  controller: _confirmCtrl,
                  obscure: _obscure2,
                  onToggle: () => setState(() => _obscure2 = !_obscure2),
                  validator: (v) {
                    if (v != _passwordCtrl.text) return '两次密码不一致';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // 强度条
                _StrengthBar(password: _passwordCtrl.text),

                if (_biometricAvailable) ...[
                  const SizedBox(height: 16),
                  GlassCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    child: GlassRow(
                      icon: Icons.fingerprint,
                      en: 'Biometric unlock',
                      cn: '生物识别解锁',
                      isLast: true,
                      trailing: GlassSwitch(
                        value: _enableBiometrics,
                        onChanged: (v) => setState(() => _enableBiometrics = v),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 28),

                // 创建按钮
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: kHPadding),
                  child: _PrimaryButton(
                    onTap: _loading ? null : _submit,
                    loading: _loading,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── 头部：玻璃盾牌图标 + 双语标题 ────────────────────────────────────

class _ShieldHeader extends StatelessWidget {
  const _ShieldHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 玻璃盾牌图标
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0x99FFFFFF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: GlassColors.ink08, width: 0.5),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.shield_outlined,
                size: 28,
                color: GlassColors.ink,
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Set master password',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            color: GlassColors.ink,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          '设置主密码',
          style: TextStyle(
            fontSize: 15,
            color: GlassColors.ink40,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'This password unlocks your entire vault. It cannot be recovered.',
          style: TextStyle(
            fontSize: 12.5,
            color: GlassColors.ink55,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          '此密码用于解锁整个密码库，无法找回。',
          style: TextStyle(
            fontSize: 12,
            color: GlassColors.ink40,
            height: 1.55,
          ),
        ),
      ],
    );
  }
}

// ── 玻璃字段卡（双语 label + 输入框 + 显隐切换） ────────────────────

class _FieldCard extends StatelessWidget {
  final String labelEn;
  final String labelCn;
  final TextEditingController controller;
  final bool obscure;
  final VoidCallback onToggle;
  final String? Function(String?)? validator;

  const _FieldCard({
    required this.labelEn,
    required this.labelCn,
    required this.controller,
    required this.obscure,
    required this.onToggle,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(14, 8, 6, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 双语 label
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 2),
            child: Row(
              children: [
                Text(
                  labelEn.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                    color: GlassColors.ink40,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  labelCn,
                  style: const TextStyle(
                    fontSize: 10,
                    color: GlassColors.ink30,
                  ),
                ),
              ],
            ),
          ),
          // 输入框
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: TextFormField(
                  controller: controller,
                  obscureText: obscure,
                  textAlignVertical: TextAlignVertical.center,
                  style: const TextStyle(
                    fontFamily: kMonoFamily,
                    fontSize: 14,
                    letterSpacing: -0.1,
                    color: GlassColors.ink,
                    height: 1.2,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    hintStyle: TextStyle(
                      color: GlassColors.ink30,
                      height: 1.2,
                    ),
                  ),
                  validator: validator,
                ),
              ),
              IconButton(
                padding: const EdgeInsets.all(6),
                constraints: const BoxConstraints(),
                icon: Icon(
                  obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 18,
                  color: GlassColors.ink45,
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

// ── 5 段强度条 ───────────────────────────────────────────────────────

class _StrengthBar extends StatelessWidget {
  final String password;
  const _StrengthBar({required this.password});

  @override
  Widget build(BuildContext context) {
    final strength = password.isEmpty
        ? null
        : PasswordGenerator.evaluate(password);
    final filled = switch (strength) {
      null => 0,
      PasswordStrength.weak => 1,
      PasswordStrength.fair => 3,
      PasswordStrength.strong => 4,
      PasswordStrength.veryStrong => 5,
    };
    final (label, cn, color) = switch (strength) {
      null => ('—', '未输入', GlassColors.ink30),
      PasswordStrength.weak => ('Weak', '弱', GlassColors.warn),
      PasswordStrength.fair => ('Fair', '一般', Color(0xFFCB8C40)),
      PasswordStrength.strong => ('Strong', '强', GlassColors.ok),
      PasswordStrength.veryStrong => ('Very strong', '非常强', GlassColors.ok),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kHPadding + 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Text(
                    'Strength',
                    style: TextStyle(fontSize: 11, color: GlassColors.ink50),
                  ),
                  SizedBox(width: 4),
                  Text(
                    '· 强度',
                    style: TextStyle(fontSize: 11, color: GlassColors.ink30),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '· $cn',
                    style: const TextStyle(
                      fontSize: 11,
                      color: GlassColors.ink30,
                    ),
                  ),
                ],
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
                      color: i < filled ? GlassColors.ink : GlassColors.ink10,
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

// ── 黑色主按钮 ───────────────────────────────────────────────────────

class _PrimaryButton extends StatelessWidget {
  final VoidCallback? onTap;
  final bool loading;

  const _PrimaryButton({required this.onTap, required this.loading});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: onTap == null ? GlassColors.ink50 : GlassColors.ink,
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text(
                    'Create vault',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                      letterSpacing: -0.2,
                    ),
                  ),
                  SizedBox(width: 6),
                  Text(
                    '创建密码库',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0x99FFFFFF),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
