import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../providers/auth_provider.dart';
import 'forgot_master_password_screen.dart';
import '../../../core/locale/user_error.dart';
import '../../../core/locale/vault_error_translator.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/security/session_manager.dart';
import '../../../l10n/generated/app_localizations.dart';

class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  int _failCount = 0;
  String? _errorText;

  /// 输错太多次后还要等的秒数，倒计时到 0 后清掉。非 null 时不能用主密码解锁。
  int? _throttleSecondsLeft;
  Timer? _throttleTimer;

  bool _biometricAvailable = false;
  bool _hasFaceId = false;
  bool _hasTouchId = false;

  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    WidgetsBinding.instance.addObserver(this);
    _initBiometrics();
    _refreshThrottle();
  }

  /// 未解锁时没有隐私遮罩。主密码正以明文显示时离开前台，会被拍进任务切换器的快照。
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && !_obscure) {
      setState(() => _obscure = true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _throttleTimer?.cancel();
    _passwordCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  /// 问一下还要等多久。打开锁屏时（上次输错太多次后杀掉 App 重进）、每次输错后、
  /// 倒计时走完时调用。
  Future<void> _refreshThrottle() async {
    Duration? wait;
    try {
      wait = await ref.read(vaultStatusProvider.notifier).unlockWaitRemaining();
    } catch (e, st) {
      logUserError(e, st, 'read unlock wait');
      return;
    }
    if (!mounted) return;
    if (wait == null) {
      if (_throttleSecondsLeft != null) setState(_stopThrottle);
      return;
    }
    _startThrottle(wait);
  }

  void _startThrottle(Duration wait) {
    final seconds = (wait.inMilliseconds / 1000).ceil();
    _throttleTimer?.cancel();
    setState(() {
      _throttleSecondsLeft = seconds < 1 ? 1 : seconds;
      _errorText = null;
    });
    _throttleTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final left = (_throttleSecondsLeft ?? 0) - 1;
      if (left > 0) {
        setState(() => _throttleSecondsLeft = left);
        return;
      }
      setState(_stopThrottle);
      // 以 SessionManager 记的截止时间为准，再确认一次
      _refreshThrottle();
    });
  }

  void _stopThrottle() {
    _throttleTimer?.cancel();
    _throttleTimer = null;
    _throttleSecondsLeft = null;
  }

  /// 已知的密码库错误按类型给文案，其他异常不把原始信息给用户看
  String _errorMessage(AppLocalizations loc, Object e, StackTrace st, String where) =>
      e is VaultOperationException
          ? localizeVaultError(loc, e)
          : userErrorMessage(loc, e, st, where);

  Future<void> _initBiometrics() async {
    final notifier = ref.read(vaultStatusProvider.notifier);
    // 手动锁定后不自动弹：用户的脸就在屏幕前，一弹就又解开了，等于没锁
    final autoPrompt = !notifier.takeManualLock();

    final available = await BiometricService.isAvailable();
    if (!available || !mounted) return;

    final hasKey = await notifier.hasBiometricKey();
    if (!hasKey || !mounted) return;

    // Android 只返回 strong/weak，表示安全等级而不是具体方式，要用通用文案。
    final types = await BiometricService.getAvailableBiometrics();
    if (!mounted) return;

    setState(() {
      _biometricAvailable = true;
      _hasFaceId = types.contains(BiometricType.face);
      _hasTouchId = types.contains(BiometricType.fingerprint);
    });

    // 旧版明文库要先用主密码迁移一次，自动弹出也只会报错。点按钮时会提示原因
    if (!autoPrompt || await notifier.needsPasswordUnlock() || !mounted) return;
    _tryBiometrics();
  }

  Future<void> _tryBiometrics() async {
    // 自动弹出前用户可能已经提交了密码，不能两边同时解锁
    if (!_biometricAvailable || _loading) return;

    final loc = AppLocalizations.of(context);

    setState(() {
      _loading = true;
      _errorText = null;
    });

    final notifier = ref.read(vaultStatusProvider.notifier);
    var hasKey = true;
    try {
      final ok = await notifier.unlockWithBiometrics(
        reason: loc.authLockBiometricReason,
      );
      // 密钥对不上当前密码库时已被清除。按钮留着的话，用户每次认证都通过，却没有任何结果
      if (!ok) hasKey = await notifier.hasBiometricKey();
    } catch (e, st) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorText = _errorMessage(loc, e, st, 'biometric unlock');
      });
      return;
    }

    if (!mounted) return;
    setState(() {
      _loading = false;
      _biometricAvailable = hasKey;
    });
  }

  Future<void> _unlockWithPassword() async {
    // 键盘提交不经过按钮的禁用状态，连按回车会并发派生密钥、失败计数翻倍。
    if (_loading || _throttleSecondsLeft != null) return;

    final password = _passwordCtrl.text;
    if (password.isEmpty) return;

    final loc = AppLocalizations.of(context);

    setState(() {
      _loading = true;
      _errorText = null;
    });

    bool ok = false;
    try {
      ok = await ref
          .read(vaultStatusProvider.notifier)
          .unlockWithPassword(password);
    } on UnlockThrottledException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _startThrottle(e.retryAfter);
      return;
    } catch (e, st) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorText = _errorMessage(loc, e, st, 'password unlock');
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
        _errorText = _failCount == 1
            ? loc.authLockWrongPassword
            : loc.authLockWrongPasswordCount(_failCount);
        _passwordCtrl.clear();
      });
      // 这次输错可能刚好触发限流，马上显示倒计时，不用等下一次提交被拒
      _refreshThrottle();
    }
  }

  void _openForgotPassword() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ForgotMasterPasswordScreen(),
      ),
    );
  }

  /// 向上取整到秒或分钟，不显示 0 秒
  static String _waitText(AppLocalizations loc, Duration wait) {
    final seconds = (wait.inMilliseconds / 1000).ceil();
    if (seconds < 60) return loc.authLockWaitSeconds(seconds < 1 ? 1 : seconds);
    return loc.authLockWaitMinutes((seconds / 60).ceil());
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final throttleLeft = _throttleSecondsLeft;
    final throttled = throttleLeft != null;
    final messageText = throttled
        ? loc.authLockThrottled(_waitText(loc, Duration(seconds: throttleLeft)))
        : _errorText;
    final unlockEnabled = !_loading && !throttled;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Stack(
          children: [
            // 径向渐变背景
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, -0.4),
                    radius: 1.0,
                    colors: [Color(0xFFFAFAFB), Color(0xFFE8E8EB)],
                  ),
                ),
              ),
            ),

            // 内容
            SafeArea(
              child: Column(
                children: [
                  const Spacer(flex: 2),

                  // 毛玻璃锁图标
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: const Color(0x80FFFFFF),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x14000000),
                              blurRadius: 40,
                              offset: Offset(0, 20),
                              spreadRadius: -20,
                            ),
                          ],
                          border: Border.all(
                            color: const Color(0x14000000),
                            width: 0.5,
                          ),
                        ),
                        child: CustomPaint(
                          painter: _LockIconPainter(),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 标题（品牌名，不翻译）
                  const Text(
                    'Password Vault',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                      color: Color(0xFF111111),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 副标题（单语）
                  Text(
                    loc.authLockSubtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0x8C000000),
                    ),
                  ),

                  const Spacer(flex: 1),

                  // 密码输入区
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      children: [
                        // 输入框（毛玻璃样式）
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: BackdropFilter(
                            filter:
                                ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0x8CFFFFFF),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: messageText != null
                                      ? const Color(0xFFCB6940)
                                      : const Color(0x14000000),
                                  width: 0.5,
                                ),
                              ),
                              child: TextField(
                                controller: _passwordCtrl,
                                obscureText: _obscure,
                                autocorrect: false,
                                enableSuggestions: false,
                                autofocus: !_biometricAvailable,
                                onSubmitted: (_) => _unlockWithPassword(),
                                textAlignVertical: TextAlignVertical.center,
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: Color(0xFF111111),
                                  letterSpacing: 0.5,
                                  height: 1.2,
                                ),
                                decoration: InputDecoration(
                                  hintText: loc.authLockPasswordHint,
                                  hintStyle: const TextStyle(
                                    fontSize: 13.5,
                                    color: Color(0x59000000),
                                    height: 1.2,
                                  ),
                                  border: InputBorder.none,
                                  isCollapsed: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  // 和建库页、条目编辑页一致：图标表示点了之后会怎样
                                  suffixIcon: IconButton(
                                    tooltip: _obscure
                                        ? loc.lockShowPassword
                                        : loc.lockHidePassword,
                                    icon: Icon(
                                      _obscure
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      size: 18,
                                      color: const Color(0x73000000),
                                    ),
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // 错误提示，限流时是倒计时
                        if (messageText != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            messageText,
                            key: const ValueKey('lock-message'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFCB6940),
                            ),
                          ),
                        ],

                        const SizedBox(height: 12),

                        // 解锁按钮（黑色胶囊）
                        GestureDetector(
                          onTap: unlockEnabled ? _unlockWithPassword : null,
                          child: Container(
                            width: double.infinity,
                            height: 50,
                            decoration: BoxDecoration(
                              color: !unlockEnabled
                                  ? const Color(0x80111111)
                                  : const Color(0xFF111111),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: _loading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    loc.authLockUnlockButton,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                          ),
                        ),

                        // 生物识别按钮
                        if (_biometricAvailable) ...[
                          const SizedBox(height: 12),
                          GestureDetector(
                            onTap: _loading ? null : _tryBiometrics,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: BackdropFilter(
                                filter:
                                    ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                                child: Container(
                                  width: double.infinity,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: const Color(0x8CFFFFFF),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: const Color(0x14000000),
                                      width: 0.5,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        _hasFaceId
                                            ? Icons.face_outlined
                                            : Icons.fingerprint,
                                        size: 20,
                                        color: const Color(0xFF111111),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        _hasFaceId
                                            ? loc.authLockFaceId
                                            : _hasTouchId
                                                ? loc.authLockTouchId
                                                : loc.authSetupBiometricUnlock,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF111111),
                                          letterSpacing: -0.2,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _openForgotPassword,
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0x8C000000),
                            textStyle: const TextStyle(fontSize: 13),
                          ),
                          child: Text(loc.lockForgotPasswordLink),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(flex: 2),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LockIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    final paint = Paint()
      ..color = const Color(0xFF111111)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    // 锁体矩形
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 14, cy - 2, 28, 19),
      const Radius.circular(5.5),
    );
    canvas.drawRRect(bodyRect, paint);

    // 锁环
    final shackleRect = Rect.fromLTWH(cx - 9.5, cy - 13, 19, 16);
    final shacklePath = Path()
      ..moveTo(cx - 9.5, cy - 5)
      ..lineTo(cx - 9.5, cy - 6)
      ..arcTo(shackleRect, 3.14, -3.14, false)
      ..lineTo(cx + 9.5, cy - 5);
    canvas.drawPath(shacklePath, paint);

    // 中心小圆点
    final dotPaint = Paint()
      ..color = const Color(0xFF111111)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, cy + 5.5), 2.25, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
