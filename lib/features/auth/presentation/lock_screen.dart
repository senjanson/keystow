import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../providers/auth_provider.dart';
import 'forgot_master_password_screen.dart';
import '../../../core/layout/duo_cover.dart';
import '../../../core/layout/duo_layout.dart';
import '../../../core/locale/user_error.dart';
import '../../../core/locale/vault_error_translator.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/security/privacy_shield.dart' show lockGround, lockPage;
import '../../../core/security/session_manager.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/keys/key_art.dart';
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

  /// 折叠、展开时面板换到别的位置，靠它保住输入框的内容和焦点
  final _panelKey = GlobalKey();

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
  String _errorMessage(
          AppLocalizations loc, Object e, StackTrace st, String where) =>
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
    final skin = context.skin;
    final ground = lockGround(skin.brightness);
    final size = MediaQuery.sizeOf(context);
    // 看整块屏幕，不看键盘弹起后剩下的高度，免得竖着的平板一弹键盘就换布局
    final sideBySide = size.width >= 560 && size.width > size.height * 1.15;
    final duo = DuoLayout.of(context);
    if (duo.isDuo) return _buildDuo(context, duo, ground);

    return Scaffold(
      backgroundColor: ground,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final padding = MediaQuery.paddingOf(context);
            final available = constraints.maxHeight - padding.top;
            final textScale = MediaQuery.textScalerOf(context).scale(1);
            return Stack(
              fit: StackFit.expand,
              children: [
                // 横竖两种布局用同一棵树，转屏时输入的内容和焦点都还在
                Flex(
                  direction: sideBySide ? Axis.horizontal : Axis.vertical,
                  children: [
                    Expanded(child: _KeyWall(brightness: skin.brightness)),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: 402,
                        maxHeight: math.max(0, available),
                      ),
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          math.max(24, padding.left),
                          0,
                          math.max(24, padding.right),
                          math.max(12, padding.bottom),
                        ),
                        child: _buildPanel(
                          context,
                          dense: available < 330 * textScale,
                        ),
                      ),
                    ),
                  ],
                ),
                // 墙往上让位时钥匙会滑到状态栏下面，盖一层底色保证时间和电量看得清
                PositionedDirectional(
                  top: 0,
                  start: 0,
                  end: 0,
                  height: padding.top,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [.6, 1],
                          colors: [ground, ground.withValues(alpha: 0)],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// iPhone Duo：展开时左页钥匙墙、右页解锁；半开立着时上半屏钥匙墙、下半屏解锁；
  /// 合上横放时左右分；合上竖放、展开竖放和手机一样上下排。
  Widget _buildDuo(BuildContext context, DuoLayout duo, Color ground) {
    final skin = context.skin;
    final page = lockPage(skin.brightness);
    // 半开立着时键盘盖住下半屏，输入框搬到上半屏
    final typingOnLap =
        duo.isLaptop && MediaQuery.viewInsetsOf(context).bottom > 0;

    final Widget body;
    if (duo.isBook) {
      body = BookPages(
        startColor: ground,
        endColor: page,
        start: _duoWall(_WallSpec.book),
        end: DuoAboveKeyboard(child: _duoPage(skin.brightness)),
      );
    } else if (typingOnLap) {
      body = LaptopPages(
        top: _duoSideBySide(context),
        bottom: const SizedBox.expand(),
      );
    } else if (duo.isLaptop) {
      body = LaptopPages(
        top: _duoWall(_WallSpec.laptop),
        bottom: _duoForm(titleSize: 52, center: true),
      );
    } else if (duo.form == DuoForm.closedWide) {
      body = _duoSideBySide(context);
    } else {
      body = DuoAboveKeyboard(child: _duoStacked(context, duo));
    }

    // 状态栏竖在右边：压在朱红上用深色，压在深色页上用浅色
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final onDark = skin.isDark || (duo.isBook && duo.stripOnRight != rtl);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyleFor(skin).copyWith(
        statusBarIconBrightness: onDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: onDark ? Brightness.dark : Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: ground,
        // 钥匙墙和页面底色一直铺到键盘后面，只有解锁区往上让
        resizeToAvoidBottomInset: false,
        body: FadeTransition(opacity: _fadeAnim, child: body),
      ),
    );
  }

  /// 钥匙墙，让开摄像头和状态栏那一条
  Widget _duoWall(_WallSpec spec) => Builder(
        builder: (context) {
          final padding = MediaQuery.paddingOf(context);
          return Padding(
            padding: EdgeInsets.only(left: padding.left, right: padding.right),
            child: _KeyWall(brightness: context.skin.brightness, spec: spec),
          );
        },
      );

  Widget _duoStacked(BuildContext context, DuoLayout duo) {
    return LayoutBuilder(
      builder: (context, c) {
        final top = MediaQuery.paddingOf(context).top;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _duoWall(
                duo.isTall ? _WallSpec.tall : _WallSpec.closed,
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: math.max(0, c.maxHeight - top),
              ),
              child: _duoForm(titleSize: duo.isTall ? 60 : 46),
            ),
          ],
        );
      },
    );
  }

  Widget _duoSideBySide(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Builder(
            builder: (context) {
              // 靠另一半的那一侧没有安全区
              final rtl = Directionality.of(context) == TextDirection.rtl;
              return MediaQuery.removePadding(
                context: context,
                removeLeft: rtl,
                removeRight: !rtl,
                child: _duoWall(_WallSpec.side),
              );
            },
          ),
        ),
        Builder(
          builder: (context) {
            final rtl = Directionality.of(context) == TextDirection.rtl;
            final padding = MediaQuery.paddingOf(context);
            return SizedBox(
              width: 332 + (rtl ? padding.left : padding.right),
              child: MediaQuery.removePadding(
                context: context,
                removeLeft: !rtl,
                removeRight: rtl,
                child: DuoAboveKeyboard(
                  child: _duoForm(titleSize: 46, center: true),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  /// 展开时的右页：大锁孔在上，解锁区在下
  Widget _duoPage(Brightness brightness) {
    final colors = _LockColors.bookOf(brightness);
    return Builder(
      builder: (context) {
        final padding = MediaQuery.paddingOf(context);
        return LayoutBuilder(
          builder: (context, c) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: padding.left,
                    right: padding.right,
                    top: padding.top,
                  ),
                  child: ExcludeSemantics(
                    child: CustomPaint(
                      painter: _BigKeyholePainter(colors.button),
                    ),
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: math.max(0, c.maxHeight - padding.top),
                ),
                child: _duoForm(titleSize: 62, colors: colors, side: 36),
              ),
            ],
          ),
        );
      },
    );
  }

  /// 解锁区。放不下时先换紧凑版，再不够就去掉品牌名，最后才滚动。
  Widget _duoForm({
    required double titleSize,
    _LockColors? colors,
    double side = 24,
    bool center = false,
  }) {
    return LayoutBuilder(
      builder: (context, c) {
        final padding = MediaQuery.paddingOf(context);
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final room = c.maxHeight - (center ? padding.top : 0);
        final dense = room < 400 * textScale;
        final bottom = math.max(12.0, padding.bottom);
        final form = SingleChildScrollView(
          // 键盘弹起时最要紧的是输入框和下面的提示，放不下就从上面滚走
          reverse: true,
          padding: EdgeInsets.fromLTRB(
            side + padding.left,
            // 上面就是钥匙尖，留一点空
            center ? 0 : 10,
            padding.right + (padding.right > 0 ? side - 4 : side),
            bottom,
          ),
          child: KeyedSubtree(
            key: _panelKey,
            child: _buildPanel(
              context,
              dense: dense,
              colors: colors,
              titleSize: room < 260 * textScale
                  ? 0
                  : dense
                      ? math.min(titleSize, 38)
                      : titleSize,
              book: colors != null,
            ),
          ),
        );
        final narrow = ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 508),
          child: form,
        );
        return center
            ? Padding(
                padding: EdgeInsets.only(top: padding.top),
                child: Center(child: narrow),
              )
            : Align(
                alignment: Alignment.bottomCenter,
                heightFactor: 1,
                child: narrow,
              );
      },
    );
  }

  /// 标题和解锁区。[dense] 是小屏弹起键盘时的紧凑版。
  ///
  /// 后三个参数只有 iPhone Duo 用：[titleSize] 为 0 时不显示品牌名，
  /// [book] 是展开后的右页，地方大，副标题一直显示。
  Widget _buildPanel(
    BuildContext context, {
    required bool dense,
    _LockColors? colors,
    double? titleSize,
    bool book = false,
  }) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    colors ??= _LockColors.of(skin.brightness);
    final showSubtitle = !_biometricAvailable || (book && !dense);
    final throttleLeft = _throttleSecondsLeft;
    final throttled = throttleLeft != null;
    final messageText = throttled
        ? loc.authLockThrottled(_waitText(loc, Duration(seconds: throttleLeft)))
        : _errorText;
    final unlockEnabled = !_loading && !throttled;
    // 用主密码解锁时输入框里一定有内容，据此决定在哪个按钮上转圈
    final biometricBusy =
        _loading && _biometricAvailable && _passwordCtrl.text.isEmpty;
    final gap = dense ? 8.0 : 10.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 品牌名，不翻译
        if (titleSize != 0)
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              'Keystow',
              style: context.appTitle(
                titleSize ?? (dense ? 34 : 48),
                color: colors.ink,
                height: 52 / 48,
                letterSpacing: dense ? -1.4 : -2,
              ),
            ),
          ),
        if (showSubtitle && titleSize != 0) ...[
          SizedBox(height: dense ? 0 : 4),
          Text(
            loc.authLockSubtitle,
            style: TextStyle(
              fontSize: dense ? 15 : 17,
              fontWeight: FontWeight.w600,
              color: book ? colors.hint : colors.ink,
            ),
          ),
        ],
        SizedBox(
            height: titleSize == 0
                ? 0
                : dense
                    ? 8
                    : 14),

        // 生物识别是主按钮，放最上面
        if (_biometricAvailable) ...[
          _BiometricButton(
            key: const ValueKey('lock-biometric-button'),
            colors: colors,
            minHeight: dense ? 50 : 60,
            icon: _hasFaceId ? Icons.face_outlined : Icons.fingerprint,
            label: _hasFaceId
                ? loc.authLockFaceId
                : _hasTouchId
                    ? loc.authLockTouchId
                    : loc.authSetupBiometricUnlock,
            busy: biometricBusy,
            onTap: _loading ? null : _tryBiometrics,
          ),
          SizedBox(height: gap),
        ],

        // 输入框换位置时（生物识别可用后会插到它上面）靠 key 保住输入框的状态和焦点
        KeyedSubtree(
          key: const ValueKey('lock-password-field'),
          child: _buildPasswordField(
            context,
            colors: colors,
            minHeight: dense ? 52 : 60,
            hasMessage: messageText != null,
            fullHint: !showSubtitle || titleSize == 0,
            unlockBusy: _loading && !biometricBusy,
            onUnlock: unlockEnabled ? _unlockWithPassword : null,
          ),
        ),

        // 错误提示，限流时是倒计时
        if (messageText != null) ...[
          SizedBox(height: gap),
          _LockMessage(text: messageText, waiting: throttled),
        ],

        SizedBox(height: dense ? 0 : 8),
        Center(
          child: TextButton(
            onPressed: _openForgotPassword,
            style: TextButton.styleFrom(
              foregroundColor: colors.ink,
              minimumSize: const Size(44, 44),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            child: Text(
              loc.lockForgotPasswordLink,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField(
    BuildContext context, {
    required _LockColors colors,
    required double minHeight,
    required bool hasMessage,
    required bool fullHint,
    required bool unlockBusy,
    required VoidCallback? onUnlock,
  }) {
    final loc = AppLocalizations.of(context);
    final direction = Directionality.of(context);
    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsetsDirectional.only(start: 20, end: 8),
      decoration: BoxDecoration(
        color: colors.field,
        borderRadius: BorderRadius.circular(20),
      ),
      foregroundDecoration: hasMessage
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.fieldAlert, width: 2),
            )
          : null,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _passwordCtrl,
              obscureText: _obscure,
              autocorrect: false,
              enableSuggestions: false,
              autofocus: !_biometricAvailable,
              onSubmitted: (_) => _unlockWithPassword(),
              // 密码始终从左往右，只有对齐方式跟着语言走
              textDirection: TextDirection.ltr,
              textAlign: direction == TextDirection.rtl
                  ? TextAlign.right
                  : TextAlign.left,
              textAlignVertical: TextAlignVertical.center,
              cursorColor: colors.onField,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: colors.onField,
                height: 1.2,
              ),
              decoration: InputDecoration(
                // 没有副标题时由占位文字说明要输入什么
                hintText:
                    fullHint ? loc.authLockSubtitle : loc.authLockPasswordHint,
                hintTextDirection: direction,
                hintMaxLines: 2,
                hintStyle: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: colors.hint,
                  height: 1.2,
                ),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isCollapsed: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(width: 4),
          // 和建库页、条目编辑页一致：图标表示点了之后会怎样
          _FieldButton(
            tooltip: _obscure ? loc.lockShowPassword : loc.lockHidePassword,
            icon: _obscure
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            foreground: colors.hint,
            onTap: () => setState(() => _obscure = !_obscure),
          ),
          _FieldButton(
            key: const ValueKey('lock-unlock-button'),
            tooltip: loc.authLockUnlockButton,
            icon: Icons.arrow_forward_rounded,
            foreground: colors.onFieldButton,
            fill: colors.fieldButton,
            busy: unlockBusy,
            onTap: onUnlock,
          ),
        ],
      ),
    );
  }
}

/// 锁屏专用的颜色：底色是朱红或深紫，用不了通用皮肤里给浅底、深底配的颜色。
class _LockColors {
  final Color ink;
  final Color button;
  final Color onButton;
  final Color field;
  final Color onField;
  final Color hint;
  final Color fieldButton;
  final Color onFieldButton;
  final Color fieldAlert;

  const _LockColors({
    required this.ink,
    required this.button,
    required this.onButton,
    required this.field,
    required this.onField,
    required this.hint,
    required this.fieldButton,
    required this.onFieldButton,
    required this.fieldAlert,
  });

  static _LockColors of(Brightness b) => b == Brightness.dark ? _dark : _light;

  /// 展开后右页的颜色：两种模式都是深色页，朱红当主按钮
  static _LockColors bookOf(Brightness b) =>
      b == Brightness.dark ? _darkBook : _lightBook;

  static const _lightBook = _LockColors(
    ink: Color(0xFFFFFFFF),
    button: Color(0xFFF2482B),
    onButton: Color(0xFF1A0A06),
    field: Color(0xFF3B211B),
    onField: Color(0xFFFFFFFF),
    hint: Color(0xFFCDB8B2),
    fieldButton: Color(0xFF543A33),
    onFieldButton: Color(0xFFFFFFFF),
    fieldAlert: Color(0xFFFFDF85),
  );

  static const _darkBook = _LockColors(
    ink: Color(0xFFF6F4FA),
    button: Color(0xFFF2482B),
    onButton: Color(0xFF1E0A06),
    field: Color(0xFF36324A),
    onField: Color(0xFFF6F4FA),
    hint: Color(0xFFB8B3C8),
    fieldButton: Color(0xFF4B4663),
    onFieldButton: Color(0xFFFFFFFF),
    fieldAlert: Color(0xFFFFDF85),
  );

  static const _light = _LockColors(
    ink: Color(0xFF1E0A06),
    button: Color(0xFF1E0A06),
    onButton: Color(0xFFFFFFFF),
    field: Color(0xFFFFFFFF),
    onField: Color(0xFF1E0A06),
    hint: Color(0xFF6B5A56),
    fieldButton: Color(0xFFF2E9E6),
    onFieldButton: Color(0xFF1E0A06),
    fieldAlert: Color(0xFF1E0A06),
  );

  static const _dark = _LockColors(
    ink: Color(0xFFF6F4FA),
    button: Color(0xFFF2482B),
    onButton: Color(0xFF1E0A06),
    field: Color(0xFF262331),
    onField: Color(0xFFF6F4FA),
    hint: Color(0xFFA9A4B8),
    fieldButton: Color(0xFF3A3648),
    onFieldButton: Color(0xFFFFFFFF),
    fieldAlert: Color(0xFFFFDF85),
  );
}

/// 生物识别主按钮。[busy] 时转圈；[onTap] 为 null 又没在转圈时变淡。
class _BiometricButton extends StatelessWidget {
  final _LockColors colors;
  final String label;
  final IconData icon;
  final double minHeight;
  final bool busy;
  final VoidCallback? onTap;

  const _BiometricButton({
    super.key,
    required this.colors,
    required this.label,
    required this.icon,
    required this.minHeight,
    required this.busy,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: enabled,
        child: Opacity(
          opacity: enabled || busy ? 1 : .5,
          child: Material(
            color: colors.button,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: minHeight),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox.square(
                        dimension: 24,
                        child: busy
                            ? Padding(
                                padding: const EdgeInsets.all(2),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: colors.onButton,
                                ),
                              )
                            : Icon(icon, size: 24, color: colors.onButton),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.appTitle(18, color: colors.onButton),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 输入框行尾的 44×44 图标按钮。
class _FieldButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final Color foreground;
  final Color fill;
  final bool busy;
  final VoidCallback? onTap;

  const _FieldButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.foreground,
    required this.onTap,
    this.fill = Colors.transparent,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(44),
        minimumSize: const Size.square(44),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        foregroundColor: foreground,
        backgroundColor: fill,
        disabledForegroundColor: foreground.withValues(alpha: .4),
        disabledBackgroundColor: fill,
      ),
      icon: busy
          ? SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: foreground,
              ),
            )
          : Icon(icon, size: 21),
    );
  }
}

/// 错误和倒计时。单独垫一块浅黄（深色模式深黄）底，直接写在朱红上对比度不够醒目。
class _LockMessage extends StatelessWidget {
  final String text;

  /// 正在倒计时
  final bool waiting;

  const _LockMessage({required this.text, required this.waiting});

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: skin.noticeFill,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            waiting ? Icons.timer_outlined : Icons.error_outline_rounded,
            size: 20,
            color: skin.onNoticeFill,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              key: const ValueKey('lock-message'),
              style: TextStyle(
                fontSize: 14,
                height: 1.35,
                fontWeight: FontWeight.w600,
                color: skin.onNoticeFill,
                // 倒计时每秒变，等宽数字不会让后面的字左右晃
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 钥匙墙的排法。高度都是缩放前的。
class _WallSpec {
  /// 固定几行；为 null 时按屏幕高度算
  final int? rows;

  /// 固定几列；为 null 时按宽度算
  final int? columns;
  final double rowStep;
  final double keyScale;

  /// 第一行以上多留的高度
  final double topInset;

  /// 最后一行柄心到墙底的距离
  final double bottomInset;

  /// 第一行的柄顶到墙顶
  final double bowTop;

  /// 最后一行的钥匙尖到墙底
  final double tipGap;

  /// 露出不到这么高的行不画
  final double sliver;

  /// 从墙顶往下排，放不下的在底边切掉；否则从墙底往上排
  final bool fromTop;

  const _WallSpec({
    this.rows,
    this.columns,
    required this.rowStep,
    required this.keyScale,
    required this.topInset,
    required this.bottomInset,
    required this.bowTop,
    required this.tipGap,
    required this.sliver,
    this.fromTop = false,
  });

  /// 设计稿的墙高 592 = 3 行 × 166 + 94
  static const phone = _WallSpec(
    rowStep: 166,
    keyScale: .655,
    topInset: 94,
    bottomInset: 160,
    bowTop: 65,
    tipGap: 27,
    sliver: 50,
  );

  static const closed = _WallSpec(
    rows: 2,
    columns: 4,
    rowStep: 206,
    keyScale: .78,
    topInset: 10,
    bottomInset: 152,
    bowTop: 23,
    tipGap: 4,
    sliver: 62,
  );

  static const laptop = _WallSpec(
    rows: 2,
    columns: 6,
    rowStep: 196,
    keyScale: .74,
    topInset: 14,
    bottomInset: 160,
    bowTop: 10,
    tipGap: 20,
    sliver: 62,
  );

  static const tall = _WallSpec(
    rows: 3,
    columns: 6,
    rowStep: 186,
    keyScale: .72,
    topInset: 14,
    bottomInset: 146,
    bowTop: 16,
    tipGap: 9,
    sliver: 56,
  );

  static const book = _WallSpec(
    rows: 4,
    columns: 4,
    rowStep: 172,
    keyScale: .66,
    topInset: 0,
    bottomInset: 108,
    bowTop: 29,
    tipGap: 0,
    sliver: 0,
    fromTop: true,
  );

  static const side = _WallSpec(
    rows: 3,
    columns: 3,
    rowStep: 172,
    keyScale: .62,
    topInset: 0,
    bottomInset: 110,
    bowTop: 29,
    tipGap: 0,
    sliver: 0,
    fromTop: true,
  );
}

/// 挂满钥匙的墙。底边固定，地方不够时先缩小到八成，再不够就往上滑出屏幕。
class _KeyWall extends StatelessWidget {
  final Brightness brightness;
  final _WallSpec spec;
  const _KeyWall({required this.brightness, this.spec = _WallSpec.phone});

  /// 面板加底部安全区的常规高度，用来估算墙能露出多高
  static const _panelHeight = 282.0;

  static const _minScale = .8;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final top = MediaQuery.viewPaddingOf(context).top;
    // 行数按整块屏幕算，不随键盘变
    final rows = spec.rows ??
        math.max(
          3,
          ((screenHeight - _panelHeight - top - 29) / spec.rowStep).floor(),
        );
    final fullHeight = rows * spec.rowStep + spec.topInset;
    Widget paint(int visibleRows, double scale) => RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _KeyWallPainter(
              dark: brightness == Brightness.dark,
              spec: spec,
              rows: visibleRows,
              scale: scale,
              mirrored: Directionality.of(context) == TextDirection.rtl,
            ),
          ),
        );
    return ExcludeSemantics(
      child: IgnorePointer(
        child: ClipRect(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (spec.fromTop) {
                // 顶上除了留给柄的一点，还要让开安全区
                final height = fullHeight + math.max(0, top - 20);
                return OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: height,
                  maxHeight: height,
                  child: paint(rows, 1),
                );
              }
              // 最上面一行的柄顶要露在状态栏下面
              final scale =
                  ((constraints.maxHeight - top) / (fullHeight - spec.bowTop))
                      .clamp(_minScale, 1.0);
              // 露出不到三成的行不画，只剩几截钥匙尖像没擦干净
              final visibleRows = (((constraints.maxHeight - top) / scale -
                              spec.tipGap -
                              spec.sliver) /
                          spec.rowStep)
                      .floor() +
                  1;
              return OverflowBox(
                alignment: Alignment.bottomCenter,
                minHeight: fullHeight * scale,
                maxHeight: fullHeight * scale,
                child: paint(visibleRows.clamp(0, rows), scale),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// 展开后右页的大锁孔，太矮时不画。
class _BigKeyholePainter extends CustomPainter {
  final Color color;
  const _BigKeyholePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    // 锁孔从圆顶到底边是半径的四倍；设计稿半径 62
    final radius = math.min(62.0, (size.height - 44) / 4);
    if (radius < 22) return;
    final top = math.min(68.0, (size.height - radius * 4) / 2);
    canvas.drawPath(
      keyholePath(size.width / 2, top + radius, radius),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_BigKeyholePainter old) => old.color != color;
}

/// 钥匙固定不变，和密码库里的内容无关：锁屏谁都能看到。
class _KeyWallPainter extends CustomPainter {
  final bool dark;
  final _WallSpec spec;

  /// 从墙底往上画几行
  final int rows;

  /// 钥匙和行距的缩放，列距不变
  final double scale;

  /// 从右往左的语言整幅镜像
  final bool mirrored;

  const _KeyWallPainter({
    required this.dark,
    required this.spec,
    required this.rows,
    required this.scale,
    required this.mirrored,
  });

  static const _holeIndex = 6;

  static const _angles = <double>[
    -3, 2, -1.5, 3, //
    1.5, -2, 0, 2.5,
    -2.5, 1, -1, 2,
  ];

  static const _bows = <KeyBow>[
    KeyBow.ring, KeyBow.clover, KeyBow.heart, KeyBow.hex, //
    KeyBow.flower, KeyBow.arch, KeyBow.ring, KeyBow.square,
    KeyBow.doubleRing, KeyBow.quad, KeyBow.drop, KeyBow.ring,
  ];

  /// 亮面、暗面。锁孔那一格的颜色只在宽屏重复图案时用到
  static const _lightColors = <(Color, Color)>[
    (Color(0xFF2A2448), Color(0xFF130F26)),
    (Color(0xFFFFD9A0), Color(0xFFF0B159)),
    (Color(0xFFFFC1D6), Color(0xFFF48BB0)),
    (Color(0xFF1F4FD8), Color(0xFF12329A)),
    (Color(0xFFFFE45C), Color(0xFFE9BC1F)),
    (Color(0xFFFFFFFF), Color(0xFFE3DCE8)),
    (Color(0xFFBFD8FF), Color(0xFF86AFF0)),
    (Color(0xFF0F6B45), Color(0xFF07472C)),
    (Color(0xFFBFD8FF), Color(0xFF86AFF0)),
    (Color(0xFF2A2448), Color(0xFF130F26)),
    (Color(0xFFFFC1D6), Color(0xFFF48BB0)),
    (Color(0xFFFFD9A0), Color(0xFFF0B159)),
  ];

  static const _darkColors = <(Color, Color)>[
    (Color(0xFFCDB9F5), Color(0xFF9F84DC)),
    (Color(0xFFFF6B57), Color(0xFFD53F31)),
    (Color(0xFFFF8FB6), Color(0xFFDB5A88)),
    (Color(0xFF5C8DFF), Color(0xFF2F60DA)),
    (Color(0xFFFFE45C), Color(0xFFE0B21C)),
    (Color(0xFFFFFFFF), Color(0xFFC9C3D6)),
    (Color(0xFFFFB36B), Color(0xFFE5863A)),
    (Color(0xFF46E383), Color(0xFF1FB55B)),
    (Color(0xFFBFD8FF), Color(0xFF86AFF0)),
    (Color(0xFFFFB36B), Color(0xFFE5863A)),
    (Color(0xFFFF6B57), Color(0xFFD53F31)),
    (Color(0xFF46E383), Color(0xFF1FB55B)),
  ];

  static final _shapes = [
    for (final (i, bow) in _bows.indexed)
      KeyShape.build(bow, 'lock$i', length: 190),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (mirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    // 402 宽正好 4 列、列距 95.3；宽度不同时增减列，把整面墙铺满
    final columns =
        spec.columns ?? math.max(1, (size.width / 95.3 - .218).round());
    final step = size.width / (columns + .218);
    // 固定行数时图案从最上面一行开始排，不足四列时从第一列开始
    final fixedRows = spec.rows;
    final firstColumn =
        fixedRows == null || columns > 4 ? ((columns - 4) / 2).floor() : 0;
    final lastPattern = fixedRows == null ? 2 : fixedRows - 1;
    for (var row = 0; row < rows; row++) {
      final fromBottom = rows - 1 - row;
      final y =
          size.height - (spec.bottomInset + fromBottom * spec.rowStep) * scale;
      for (var col = 0; col < columns; col++) {
        final block = ((col - firstColumn) / 4).floor();
        // 每组往下错一行，重复的图案不会并排出现
        final patternRow = (lastPattern - fromBottom + block) % 3;
        final index = patternRow * 4 + (col - firstColumn) % 4;
        final x = step * (.609 + col);
        // 锁孔只在正中那一组出现一次
        if (index == _holeIndex && block == 0 && fromBottom < 3) {
          _paintKeyhole(canvas, x, y);
        } else {
          _paintKey(canvas, index, x, y);
        }
      }
    }
  }

  void _paintKeyhole(Canvas canvas, double x, double y) {
    // 深色底上锁孔整体淡一点
    Color tone(int light, int darkValue) =>
        dark ? Color(darkValue).withValues(alpha: .9) : Color(light);
    canvas
      ..drawPath(
        keyholePath(x, y + 16 * scale, 24 * scale),
        Paint()..color = tone(0xFF8E1D0C, 0xFF000000),
      )
      ..drawPath(
        keyholePath(x + 2.5 * scale, y + 19.5 * scale, 22.5 * scale),
        Paint()..color = tone(0xFF1E0A06, 0xFF2B2738),
      );
  }

  void _paintKey(Canvas canvas, int index, double x, double y) {
    final shape = _shapes[index];
    final (light, shade) = (dark ? _darkColors : _lightColors)[index];
    canvas
      ..save()
      ..translate(x, y)
      ..rotate(_angles[index] * math.pi / 180)
      ..scale(spec.keyScale * scale)
      ..drawPath(
        shape.body.shift(const Offset(9, 11)),
        Paint()..color = Color.fromRGBO(0, 0, 0, dark ? .45 : .2),
      )
      ..drawPath(shape.body, Paint()..color = light)
      ..drawPath(shape.shade, Paint()..color = shade)
      ..save()
      ..clipPath(shape.body)
      ..drawRect(
        const Rect.fromLTRB(-1.4, -90, 0, 260),
        Paint()..color = const Color(0x59FFFFFF),
      )
      ..restore()
      ..drawPath(
        shape.holes,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = shade.withValues(alpha: .55),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_KeyWallPainter old) =>
      old.dark != dark ||
      old.spec != spec ||
      old.rows != rows ||
      old.scale != scale ||
      old.mirrored != mirrored;
}
