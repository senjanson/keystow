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

class _LockScreenState extends ConsumerState<LockScreen>
    with SingleTickerProviderStateMixin {
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  int _failCount = 0;
  String? _errorText;

  bool _biometricAvailable = false;
  bool _hasFaceId = false;

  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _initBiometrics();
  }

  @override
  void dispose() {
    _passwordCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  Future<void> _initBiometrics() async {
    final available = await BiometricService.isAvailable();
    if (!available || !mounted) return;

    final hasKey =
        await ref.read(vaultStatusProvider.notifier).hasBiometricKey();
    if (!hasKey || !mounted) return;

    final types = await BiometricService.getAvailableBiometrics();
    final hasFace = types.contains(BiometricType.face) ||
        types.contains(BiometricType.strong);

    setState(() {
      _biometricAvailable = true;
      _hasFaceId = hasFace;
    });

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
      ok =
          await ref.read(vaultStatusProvider.notifier).unlockWithBiometrics();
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
      // 用户主动取消，保持界面可见让用户改用密码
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
        _errorText =
            _failCount == 1 ? '密码错误，请重试' : '密码错误（已失败 $_failCount 次）';
        _passwordCtrl.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    // 渐变色：深蓝紫，与密码管理器的安全感气质匹配
    final gradientColors = isDark
        ? [const Color(0xFF1A1A2E), const Color(0xFF16213E), const Color(0xFF0F3460)]
        : [const Color(0xFF1565C0), const Color(0xFF1976D2), const Color(0xFF42A5F5)];

    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Stack(
          children: [
            // 全屏渐变背景
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: gradientColors,
                ),
              ),
            ),

            // 半透明装饰圆形（增加层次感）
            Positioned(
              top: -80,
              right: -60,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
            ),
            Positioned(
              bottom: 160,
              left: -80,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.04),
                ),
              ),
            ),

            // 内容
            SafeArea(
              child: Column(
                children: [
                  // ─── 上半部分：Logo + 标题 ───────────────────────
                  Expanded(
                    flex: 5,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // App 图标
                          Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.3),
                                width: 1.5,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(22),
                              child: Image.asset(
                                'assets/icon/app_icon.png',
                                width: 96,
                                height: 96,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Icon(
                                  Icons.shield_rounded,
                                  size: 52,
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Password Vault',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '密码库已锁定',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ─── 下半部分：解锁操作卡片 ───────────────────────
                  Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 20,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(28, 32, 28, 32),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 360),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // 拖拽指示条
                            Container(
                              width: 36,
                              height: 4,
                              margin: const EdgeInsets.only(bottom: 28),
                              decoration: BoxDecoration(
                                color: colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),

                            // 生物识别按钮
                            if (_biometricAvailable) ...[
                              FilledButton.icon(
                                onPressed: _loading ? null : _tryBiometrics,
                                icon: Icon(
                                  _hasFaceId
                                      ? Icons.face_unlock_rounded
                                      : Icons.fingerprint,
                                  size: 22,
                                ),
                                label: Text(
                                  _hasFaceId ? '面容 ID 解锁' : '指纹解锁',
                                  style: const TextStyle(fontSize: 16),
                                ),
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 52),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  const Expanded(child: Divider()),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12),
                                    child: Text(
                                      '或使用主密码',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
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
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscure
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                  ),
                                  onPressed: () =>
                                      setState(() => _obscure = !_obscure),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // 密码解锁按钮
                            FilledButton.tonal(
                              onPressed: _loading ? null : _unlockWithPassword,
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(double.infinity, 52),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: _loading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
