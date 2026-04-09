import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../providers/auth_provider.dart';
import '../../../core/security/biometric_service.dart';

class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  int _failCount = 0;
  String? _errorText;

  // 是否显示生物识别按钮（设备支持 + 已保存密钥）
  bool _biometricAvailable = false;
  bool _hasFaceId = false;

  @override
  void initState() {
    super.initState();
    _initBiometrics();
  }

  @override
  void dispose() {
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _initBiometrics() async {
    // 硬件是否支持
    final available = await BiometricService.isAvailable();
    if (!available || !mounted) return;

    // 用户是否在设置里启用过（keychain 里有密钥）
    // 若无密钥，即使硬件支持也不触发，避免弹出 passcode 对话框但最终仍解锁失败
    final hasKey = await ref.read(vaultStatusProvider.notifier).hasBiometricKey();
    if (!hasKey || !mounted) return;

    final types = await BiometricService.getAvailableBiometrics();
    final hasFace = types.contains(BiometricType.face) ||
        types.contains(BiometricType.strong);

    setState(() {
      _biometricAvailable = true;
      _hasFaceId = hasFace;
    });

    // 自动触发生物识别（与 Bitwarden / 1Password 一致的 UX）
    _tryBiometrics();
  }

  Future<void> _tryBiometrics() async {
    if (!_biometricAvailable) return;

    setState(() {
      _loading = true;
      _errorText = null;
    });

    bool ok = false;
    try {
      ok = await ref.read(vaultStatusProvider.notifier).unlockWithBiometrics();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorText = e.toString();
      });
      return;
    }

    if (!mounted) return;

    setState(() => _loading = false);

    if (!ok) {
      // 用户主动取消不报错，仅在"已启用但失败"时提示
      // 保持界面可见，让用户改用密码
    }
  }

  Future<void> _unlockWithPassword() async {
    final password = _passwordCtrl.text;
    if (password.isEmpty) return;

    setState(() {
      _loading = true;
      _errorText = null;
    });

    bool ok = false;
    try {
      ok = await ref
          .read(vaultStatusProvider.notifier)
          .unlockWithPassword(password);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorText = e.toString();
        _passwordCtrl.clear();
      });
      return;
    }

    if (!mounted) return;

    if (ok) {
      _passwordCtrl.clear();
    } else {
      _failCount++;
      setState(() {
        _loading = false;
        _errorText = _failCount == 1 ? '密码错误，请重试' : '密码错误（已失败 $_failCount 次）';
        _passwordCtrl.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 锁图标
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.lock_rounded,
                      size: 40,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Password Vault',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '密码库已锁定',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // 面部/指纹解锁（大按钮，仅在支持时显示）
                  if (_biometricAvailable) ...[
                    FilledButton.icon(
                      onPressed: _loading ? null : _tryBiometrics,
                      icon: Icon(
                        _hasFaceId ? Icons.face_unlock_rounded : Icons.fingerprint,
                        size: 22,
                      ),
                      label: Text(
                        _hasFaceId ? '面部解锁' : '指纹解锁',
                        style: const TextStyle(fontSize: 16),
                      ),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(double.infinity, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            '或者',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],

                  // 密码输入框
                  TextField(
                    controller: _passwordCtrl,
                    obscureText: _obscure,
                    autofocus: !_biometricAvailable,
                    onSubmitted: (_) => _unlockWithPassword(),
                    decoration: InputDecoration(
                      labelText: '主密码',
                      errorText: _errorText,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 解锁按钮
                  FilledButton.tonal(
                    onPressed: _loading ? null : _unlockWithPassword,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            '密码解锁',
                            style: TextStyle(fontSize: 16),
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
