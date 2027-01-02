import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../../core/theme/field_tap_target.dart';
import '../providers/auth_provider.dart';
import 'away_clear.dart';
import 'forgot_master_password_screen.dart';
import 'widgets/desktop_entry.dart';
import 'widgets/key_wall.dart';
import '../../../core/layout/duo_cover.dart';
import '../../../core/layout/duo_layout.dart';
import '../../../core/locale/user_error.dart';
import '../../../core/locale/vault_error_translator.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/security/privacy_shield.dart' show lockGround, lockPage;
import '../../../core/security/secret_copy.dart';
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
  var _passwordCtrl = TextEditingController();
  late final AwayClear _awayClear;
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

  /// App 不在前台时不弹，记下来，等用户切回来
  bool _promptOnResume = false;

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
    _awayClear = AwayClear(() => setState(_clearPassword));
    WidgetsBinding.instance.addObserver(this);
    _initBiometrics();
    _refreshThrottle();
  }

  void _clearPassword() =>
      _passwordCtrl = replaceSecretController(_passwordCtrl);

  /// 未解锁时没有隐私遮罩。主密码正以明文显示时离开前台，会被拍进任务切换器的快照。
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && !_obscure) {
      setState(() => _obscure = true);
    }
    _awayClear.onLifecycleChanged(state);
    if (state != AppLifecycleState.resumed) return;
    // 在后台时倒计时不走，可能早就过了
    _refreshThrottle();
    if (_promptOnResume) {
      _promptOnResume = false;
      _tryBiometrics();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _throttleTimer?.cancel();
    _awayClear.dispose();
    _passwordCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  /// 问一下还要等多久。打开锁屏时（上次输错太多次后杀掉 App 重进）、每次输错后、
  /// 回到前台时、倒计时走完时调用。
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
    final until = DateTime.now().add(wait);
    _throttleTimer?.cancel();
    setState(() {
      _throttleSecondsLeft = seconds < 1 ? 1 : seconds;
      _errorText = null;
    });
    _throttleTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      // 电脑睡眠时计时器不走，醒来后按截止时间算
      final left = math.min(
        (_throttleSecondsLeft ?? 0) - 1,
        (until.difference(DateTime.now()).inMilliseconds / 1000).ceil(),
      );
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
    if (!mounted) return;
    if (!hasKey) {
      if (notifier.takeBiometricsChanged()) {
        final loc = AppLocalizations.of(context);
        setState(() => _errorText = loc.vaultErrorBiometricsChanged);
      }
      return;
    }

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
    // 电脑上自动锁定时、登录后只在菜单栏运行时，用户多半在用别的 App，
    // 触控 ID 的弹窗不能突然冒出来。手机上从后台回来，刚看得见还没拿到焦点时就会
    // 锁上，这时系统弹不出来
    final state = WidgetsBinding.instance.lifecycleState;
    if (state != null && state != AppLifecycleState.resumed) {
      _promptOnResume = true;
      return;
    }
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
        // 密钥已经删掉，按钮再点也没用
        if (e is VaultOperationException &&
            e.kind == VaultErrorKind.biometricsChanged) {
          _biometricAvailable = false;
        }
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
        _clearPassword();
      });
      return;
    }

    if (!mounted) return;

    if (ok) {
      setState(() {
        // 这一页不一定会被换掉：途中系统锁了屏，解开后马上又锁上，还要接着用
        _loading = false;
        _clearPassword();
      });
    } else {
      _failCount++;
      setState(() {
        _loading = false;
        _errorText = _failCount == 1
            ? loc.authLockWrongPassword
            : loc.authLockWrongPasswordCount(_failCount);
        _clearPassword();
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
    if (duo.isDesktop) {
      return FadeTransition(
        opacity: _fadeAnim,
        child: DesktopEntry(
          child: _buildPanel(context, dense: false, titleSize: 59),
        ),
      );
    }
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
                    Expanded(child: KeyWall(brightness: skin.brightness)),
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
        start: _duoWall(KeyWallSpec.book),
        end: DuoAboveKeyboard(child: _duoPage(skin.brightness)),
      );
    } else if (typingOnLap) {
      body = LaptopPages(
        top: _duoSideBySide(context),
        bottom: const SizedBox.expand(),
      );
    } else if (duo.isLaptop) {
      body = LaptopPages(
        top: _duoWall(KeyWallSpec.laptop),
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
  Widget _duoWall(KeyWallSpec spec) => Builder(
        builder: (context) {
          final padding = MediaQuery.paddingOf(context);
          return Padding(
            padding: EdgeInsets.only(left: padding.left, right: padding.right),
            child: KeyWall(brightness: context.skin.brightness, spec: spec),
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
                duo.isTall ? KeyWallSpec.tall : KeyWallSpec.closed,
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
                child: _duoWall(KeyWallSpec.side),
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
    final desktop = DuoLayout.of(context).isDesktop;
    final showSubtitle = !desktop && (!_biometricAvailable || (book && !dense));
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
                : desktop
                    ? 28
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
                    ? (desktop ? loc.desktopUnlockTouchId : loc.authLockTouchId)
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
        if (desktop) ...[
          const SizedBox(height: 20),
          Text(
            loc.desktopLockSyncNote,
            style: TextStyle(
              fontSize: 15.5,
              height: 1.45,
              fontWeight: FontWeight.w600,
              color: colors.ink,
            ),
          ),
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
    return FieldTapTarget(
        child: Container(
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
            child: SecretCopy(
              child: TextField(
                controller: _passwordCtrl,
                contextMenuBuilder: SecretCopy.menu,
                obscureText: _obscure,
                autofillHints: null,
                autocorrect: false,
                enableSuggestions: false,
                // 显示明文时也不让 iPhone 键盘把引号、短横线换成别的字符
                smartDashesType: SmartDashesType.disabled,
                smartQuotesType: SmartQuotesType.disabled,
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
                  hintText: DuoLayout.of(context).isDesktop && _biometricAvailable
                      ? loc.desktopOrMasterPassword
                      : fullHint
                          ? loc.authLockSubtitle
                          : loc.authLockPasswordHint,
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
    ));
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
