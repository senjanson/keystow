import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/field_tap_target.dart';
import '../providers/auth_provider.dart';
import 'away_clear.dart';
import '../../../core/crypto/password_generator.dart';
import '../../../core/layout/duo_cover.dart';
import '../../../core/layout/duo_layout.dart';
import '../../../core/locale/user_error.dart';
import '../../../core/locale/vault_error_translator.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/security/secret_copy.dart';
import '../../../core/security/session_manager.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/screen_adapter.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../core/theme/keys/key_art.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'widgets/desktop_entry.dart';
import 'widgets/fade_bottom.dart';

class SetupMasterPasswordScreen extends ConsumerStatefulWidget {
  /// 电脑上选了“从其他设备同步”：建好主密码后直接去配对（见路由的 redirect）
  final bool forSync;

  /// 从恢复页过来，建好以后接着恢复
  final bool forRestore;

  const SetupMasterPasswordScreen({
    super.key,
    this.forSync = false,
    this.forRestore = false,
  });

  @override
  ConsumerState<SetupMasterPasswordScreen> createState() =>
      _SetupMasterPasswordScreenState();
}

class _SetupMasterPasswordScreenState
    extends ConsumerState<SetupMasterPasswordScreen>
    with WidgetsBindingObserver {
  late var _passwordCtrl = _watch(TextEditingController());
  late var _confirmCtrl = _watch(TextEditingController());
  late final AwayClear _awayClear;
  final _formKey = GlobalKey<FormState>();
  final _confirmFocus = FocusNode();

  /// 折叠、展开时输入区换到别的位置，靠它保住焦点和校验结果
  final _fieldsKey = GlobalKey();

  /// 第一次提交没通过之后改为随输入校验，否则错误会一直挂着，改对了也不消失。
  /// 一开始就随输入校验的话，刚打第一个字就会报“不能少于 8 位”。
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  /// 电脑上先三选一，选了新建或同步才到设主密码这一步
  late bool _choosing = !widget.forRestore;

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
    _awayClear = AwayClear(
      () => setState(() {
        _passwordCtrl = _watch(replaceSecretController(_passwordCtrl));
        _confirmCtrl = _watch(replaceSecretController(_confirmCtrl));
      }),
    );
    WidgetsBinding.instance.addObserver(this);
    BiometricService.isAvailable().then((v) {
      if (mounted) setState(() => _biometricAvailable = v);
    });
  }

  /// 强度跟着输入变，两次一致时确认框行尾要打勾
  TextEditingController _watch(TextEditingController controller) =>
      controller..addListener(_changed);

  void _changed() => setState(() {});

  /// 未解锁时没有隐私遮罩。主密码正以明文显示时离开前台，会被拍进任务切换器的快照。
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && (!_obscure1 || !_obscure2)) {
      setState(() {
        _obscure1 = true;
        _obscure2 = true;
      });
    }
    _awayClear.onLifecycleChanged(state);
  }

  @override
  void didUpdateWidget(SetupMasterPasswordScreen old) {
    super.didUpdateWidget(old);
    // 恢复页是盖在这一页上面打开的，回来时还是同一个页面
    if (widget.forRestore && !old.forRestore) _choosing = false;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _awayClear.dispose();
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

    // 确认框开着时切走 App 会清空输入框，要用提交那一刻的
    final password = _passwordCtrl.text;
    final loc = AppLocalizations.of(context);
    // 弱密码（比如 12345678）能过 8 位的校验，建库前再确认一次
    if (PasswordGenerator.evaluate(password) == PasswordStrength.weak) {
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
      await notifier.setup(password);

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
    final colors = _SetupColors.of(context.skin.brightness);
    final duo = DuoLayout.of(context);
    if (duo.isDesktop) {
      if (_choosing) {
        return DesktopFirstRun(
          onSync: () {
            setState(() => _choosing = false);
            context.go('/setup?next=sync');
          },
          onCreate: () => setState(() => _choosing = false),
          onRestore: () => context.push('/restore'),
        );
      }
      return DesktopWithoutRail(
        child: Builder(
          builder: (context) =>
              _buildSpread(context, DuoLayout.of(context), colors),
        ),
      );
    }
    if (duo.isBook || duo.isLaptop || duo.form == DuoForm.closedWide) {
      return _buildSpread(context, duo, colors);
    }
    // Scaffold 会把键盘高度从 body 的 MediaQuery 里去掉，要在外面取
    final keyboardUp = MediaQuery.viewInsetsOf(context).bottom > 0;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return Scaffold(
      backgroundColor: colors.ground,
      body: GestureDetector(
        // 点空白处收起键盘
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: duo.isTall ? 608 : 480),
              child: Form(
                key: _formKey,
                autovalidateMode: _autovalidate,
                // 创建按钮固定在底部，不放进滚动区：Scaffold 随键盘缩小，按钮就始终
                // 在键盘上方
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, c) {
                          final roomy = c.maxHeight >= 330 * textScale;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // 钥匙占剩下的高度；打字时也留一条，看得到齿在变
                              Expanded(
                                child: _StrengthKey(
                                  strength: _strength,
                                  colors: colors,
                                  grow: duo.isTall,
                                ),
                              ),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxHeight: math.max(
                                      0, c.maxHeight - (roomy ? 88 : 0)),
                                ),
                                child: FadeBottom(
                                  color: colors.ground,
                                  child: _buildPanel(
                                    context,
                                    colors,
                                    dense: c.maxHeight < 480 * textScale,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    _buildActions(context, colors, keyboardUp: keyboardUp),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// iPhone Duo 展开时左页封面、右页表单；半开立着时上下分；合上横放时左右分。
  Widget _buildSpread(
    BuildContext context,
    DuoLayout duo,
    _SetupColors colors,
  ) {
    final loc = AppLocalizations.of(context);
    final book = duo.isBook;
    final keyboardUp = MediaQuery.viewInsetsOf(context).bottom > 0;
    // 半开立着时键盘盖住下半屏，表单搬到上半屏
    final typingOnLap = duo.isLaptop && keyboardUp;
    // 展开后封面是整页黄色，深色模式也用亮的那一套
    final cover = book ? _SetupColors._light : colors;

    final art = DuoCoverArt(
      shadowOpacity: cover.shadow,
      keys: [
        (
          shape: _MasterKeyShape.withTeeth(4),
          palette: _PlainPalette(cover.key, cover.key),
          pose: _coverPose,
          opacity: .16,
        ),
        (
          shape: _MasterKeyShape.withTeeth(
            _MasterKeyShape.teethOf(_strength),
          ),
          palette: _PlainPalette(cover.key, cover.keyShade),
          pose: _coverPose,
          opacity: 1,
        ),
      ],
    );
    // 上半屏又宽又矮，钥匙放到标题旁边才够大
    final artAside = duo.isLaptop && !typingOnLap;
    final start = DuoCover(
      ink: cover.ink,
      title: loc.authSetupTitle,
      titleSize: book
          ? 56
          : artAside
              ? 44
              : 32,
      subtitle: widget.forSync ? loc.desktopSetupForSync : loc.authSetupHelp,
      onBack: duo.isDesktop
          ? () {
              setState(() => _choosing = true);
              context.go('/setup');
            }
          : null,
      art: artAside ? const SizedBox.shrink() : art,
      footer: keyboardUp && !book ? null : _NoRecoveryWarning(colors: cover),
    );

    final formColors = book ? _SetupColors.pageOf(context.skin) : colors;
    final form = DuoAboveKeyboard(
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 608),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: FadeBottom(
                    color: formColors.ground,
                    child: Center(
                      child: SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.fromLTRB(
                          _kSide,
                          8,
                          _kSide,
                          FadeBottom.height,
                        ),
                        child: _buildFields(context, formColors),
                      ),
                    ),
                  ),
                ),
                _buildActions(context, formColors, keyboardUp: keyboardUp),
              ],
            ),
          ),
        ),
      ),
    );

    final Widget body;
    if (book) {
      body = DuoCoverSpread(ground: cover.ground, cover: start, content: form);
    } else if (typingOnLap) {
      body = LaptopPages(
        top: DuoSideBySide(start: start, end: form, startFlex: 4, endFlex: 5),
        bottom: const SizedBox.expand(),
      );
    } else if (duo.isLaptop) {
      body = LaptopPages(
        top: DuoSideBySide(
          start: start,
          end: SafeArea(child: art),
          startFlex: 5,
          endFlex: 4,
        ),
        bottom: form,
      );
    } else {
      body = DuoSideBySide(start: start, end: form, startFlex: 4, endFlex: 5);
    }
    return Scaffold(
      backgroundColor: colors.ground,
      // 封面铺到键盘后面，只有表单往上让
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Form(
          key: _formKey,
          autovalidateMode: _autovalidate,
          child: body,
        ),
      ),
    );
  }

  static const _coverPose = KeyPose(322, 84, 54, 1.42);

  /// 没输入时是 null。画钥匙和强度条只用这个等级，不碰密码本身
  PasswordStrength? get _strength => _passwordCtrl.text.isEmpty
      ? null
      : PasswordGenerator.evaluate(_passwordCtrl.text);

  /// 标题、输入框和说明。[dense] 是弹起键盘或矮屏时的紧凑版。
  Widget _buildPanel(
    BuildContext context,
    _SetupColors colors, {
    required bool dense,
  }) {
    final loc = AppLocalizations.of(context);
    // 不用 ListView：它会回收滚出屏幕的输入框，被回收的字段不参与
    // Form.validate，矮屏开着键盘时确认密码就不校验了
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(_kSide, 0, _kSide, FadeBottom.height),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: FitTitle(
              loc.authSetupTitle,
              style: context.appTitle(
                dense ? 28 : 42,
                color: colors.ink,
                height: 48 / 42,
                letterSpacing: dense ? -.6 : -1,
              ),
            ),
          ),
          SizedBox(height: dense ? 2 : 6),
          Text(
            loc.authSetupHelp,
            style: TextStyle(
              fontSize: dense ? 14 : 15,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: colors.sub,
            ),
          ),
          SizedBox(height: dense ? 10 : 18),
          _buildFields(context, colors),
          _NoRecoveryWarning(colors: colors),
        ],
      ),
    );
  }

  /// 两个密码框、强度和生物识别开关
  Widget _buildFields(BuildContext context, _SetupColors colors) {
    final loc = AppLocalizations.of(context);
    final confirmed =
        _confirmCtrl.text.isNotEmpty && _confirmCtrl.text == _passwordCtrl.text;
    return KeyedSubtree(
      key: _fieldsKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PasswordField(
            label: loc.authSetupMasterPasswordLabel,
            controller: _passwordCtrl,
            colors: colors,
            obscure: _obscure1,
            onToggle: () => setState(() => _obscure1 = !_obscure1),
            textInputAction: TextInputAction.next,
            onSubmitted: _confirmFocus.requestFocus,
            // 把强度条和确认框也滚进可见区域
            revealBelow: 120,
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
          _StrengthBar(strength: _strength, colors: colors),
          _PasswordField(
            label: loc.authSetupConfirmPasswordLabel,
            controller: _confirmCtrl,
            colors: colors,
            obscure: _obscure2,
            matched: confirmed,
            onToggle: () => setState(() => _obscure2 = !_obscure2),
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
          if (_biometricAvailable)
            _BiometricRow(
              colors: colors,
              value: _enableBiometrics,
              onChanged: (v) => setState(() => _enableBiometrics = v),
            )
          else
            const SizedBox(height: 12),
        ],
      ),
    );
  }

  /// 创建按钮和恢复入口。恢复入口固定在第一屏：放到滚动区末尾，换手机的人容易错过。
  /// 弹起键盘时先收起它，把地方让给输入框。
  Widget _buildActions(
    BuildContext context,
    _SetupColors colors, {
    required bool keyboardUp,
  }) {
    final loc = AppLocalizations.of(context);
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        _kSide,
        keyboardUp ? 4 : 8,
        _kSide,
        keyboardUp ? 8 : math.max(12, safeBottom - 8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KeyButton(
            label: loc.authSetupCreateButton,
            minHeight: keyboardUp ? 50 : 58,
            fill: colors.button,
            foreground: colors.onButton,
            busy: _loading,
            onPressed: _submit,
          ),
          // 电脑上恢复入口在上一步
          if (!keyboardUp && !DuoLayout.of(context).isDesktop) ...[
            const SizedBox(height: 2),
            Center(
              child: TextButton(
                key: const ValueKey('setup-restore-link'),
                onPressed: _loading ? null : () => context.push('/restore'),
                style: TextButton.styleFrom(
                  foregroundColor: colors.ink,
                  disabledForegroundColor: colors.sub,
                  minimumSize: const Size(44, 44),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                child: Text(loc.setupHaveBackup, textAlign: TextAlign.center),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 内容离屏幕边的距离
const double _kSide = 24;

/// 建库页专用的颜色：浅色模式整屏是黄色，用不了通用皮肤里给浅底配的颜色。
class _SetupColors {
  final Color ground;
  final Color ink;
  final Color sub;
  final Color key;
  final Color keyShade;
  final double shadow;
  final Color field;
  final Color button;
  final Color onButton;
  final Color switchOn;
  final Color note;

  const _SetupColors({
    required this.ground,
    required this.ink,
    required this.sub,
    required this.key,
    required this.keyShade,
    required this.shadow,
    required this.field,
    required this.button,
    required this.onButton,
    required this.switchOn,
    required this.note,
  });

  static _SetupColors of(Brightness b) => b == Brightness.dark ? _dark : _light;

  /// 展开后的右页：底色是普通页面，输入框换成浅灰底才看得见
  static _SetupColors pageOf(AppSkin skin) {
    final base = of(skin.brightness);
    return _SetupColors(
      ground: skin.bg,
      ink: skin.textPrimary,
      sub: skin.textSecondary,
      key: base.key,
      keyShade: base.keyShade,
      shadow: base.shadow,
      field: skin.fillSubtle,
      button: base.button,
      onButton: base.onButton,
      switchOn: base.switchOn,
      note: base.note,
    );
  }

  static const _light = _SetupColors(
    ground: Color(0xFFF9CB40),
    ink: Color(0xFF2A1E00),
    sub: Color(0xFF5A4300),
    key: Color(0xFF2A1E00),
    keyShade: Color(0xFF120C00),
    shadow: .15,
    field: Color(0xFFFFFFFF),
    button: Color(0xFF2A1E00),
    onButton: Color(0xFFFFFFFF),
    switchOn: Color(0xFF2A1E00),
    note: Color(0x172A1E00),
  );

  static const _dark = _SetupColors(
    ground: Color(0xFF15131D),
    ink: Color(0xFFF6F4FA),
    sub: Color(0xFFA9A4B8),
    key: Color(0xFFF9CB40),
    keyShade: Color(0xFFD9A520),
    shadow: .45,
    field: Color(0xFF211F29),
    button: Color(0xFFF9CB40),
    onButton: Color(0xFF2A1E00),
    switchOn: Color(0xFFF2482B),
    note: Color(0x80262331),
  );
}

// ── 主钥匙：强度越高齿越完整 ─────────────────────────────────────────

/// 横放的主钥匙。没长出来的齿只有淡淡的影子。
///
/// 只收强度等级。绝不能把密码传进来，否则等于把密码的特征画在屏幕上。
class _StrengthKey extends StatelessWidget {
  final PasswordStrength? strength;
  final _SetupColors colors;

  /// 展开竖放时地方大，跟着放大
  final bool grow;

  const _StrengthKey({
    required this.strength,
    required this.colors,
    this.grow = false,
  });

  /// 设计稿宽 402，钥匙连影子高约 142
  static const _size = Size(402, 160);

  @override
  Widget build(BuildContext context) {
    final teeth = _MasterKeyShape.teethOf(strength);
    Widget key(KeyShape shape, KeyPalette palette, double shadow) => KeyArt(
          shape: shape,
          palette: palette,
          // 整幅水平翻转后柄在左边、齿朝下
          pose: KeyPose(_size.width - 104, 84, 90, 1.28),
          size: _size,
          shadowOpacity: shadow,
          shadowOffset: const Offset(-9, 9),
        );
    return LayoutBuilder(
      builder: (context, c) {
        // 只剩一条缝时画出来是个看不清的小东西
        if (c.maxHeight < 56) return const SizedBox.shrink();
        return FittedBox(
          fit: grow ? BoxFit.contain : BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Transform.flip(
            flipX: true,
            child: Stack(
              children: [
                key(
                  _MasterKeyShape.withTeeth(4),
                  _PlainPalette(
                    colors.key.withValues(alpha: .16),
                    colors.key.withValues(alpha: 0),
                  ),
                  0,
                ),
                key(
                  _MasterKeyShape.withTeeth(teeth),
                  _PlainPalette(colors.key, colors.keyShade),
                  colors.shadow,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 固定的主钥匙，按个数留齿：前三个是正面的齿，第四个在背面。
class _MasterKeyShape implements KeyShape {
  @override
  final Path body;
  @override
  final Path shade;

  const _MasterKeyShape._(this.body, this.shade);

  static final _full = KeyShape.build(KeyBow.ring, 'master2');

  /// 三个齿在钥匙坐标里的上下边，和 [KeyShape.build] 的画法对应
  static const _teeth = [(144.0, 157.0), (161.0, 171.0), (175.0, 190.0)];

  static final _cache = [for (var n = 0; n <= 4; n++) _build(n)];

  static KeyShape withTeeth(int n) => _cache[n];

  static int teethOf(PasswordStrength? strength) => switch (strength) {
        null => 0,
        PasswordStrength.weak => 1,
        PasswordStrength.fair => 2,
        PasswordStrength.strong => 3,
        PasswordStrength.veryStrong => 4,
      };

  static _MasterKeyShape _build(int n) {
    var body = _full.body;
    for (final (top, bottom) in _teeth.skip(n)) {
      body = Path.combine(
        PathOperation.difference,
        body,
        Path()..addRect(Rect.fromLTRB(8, top - 1, 70, bottom + 1)),
      );
    }
    if (n > 3) {
      body = Path.combine(
        PathOperation.union,
        body,
        Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(-24, 150, 24, 13),
              const Radius.circular(2.5),
            ),
          ),
      );
    }
    return _MasterKeyShape._(
      body,
      Path.combine(
        PathOperation.intersect,
        body,
        Path()..addRect(const Rect.fromLTRB(0, -90, 110, 260)),
      ),
    );
  }

  @override
  KeyBow get bow => _full.bow;

  @override
  Path get holes => _full.holes;
}

/// 只给钥匙本身上色，页面底色另外画。
class _PlainPalette implements KeyPalette {
  @override
  final Color key;
  @override
  final Color keyShade;

  const _PlainPalette(this.key, this.keyShade);

  @override
  Color get ground => Colors.transparent;

  @override
  Color get ink => key;

  @override
  bool get isDark => false;

  @override
  bool operator ==(Object other) =>
      other is _PlainPalette && other.key == key && other.keyShade == keyShade;

  @override
  int get hashCode => Object.hash(key, keyShade);
}

// ── 密码框：小标签 + 输入框 + 显隐切换 ───────────────────────────────

class _PasswordField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final _SetupColors colors;
  final bool obscure;

  /// 两次输入一致时在行尾打勾
  final bool matched;
  final VoidCallback onToggle;
  final String? Function(String?)? validator;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final VoidCallback? onSubmitted;

  /// 键盘弹起时，输入框下面至少再露出多高
  final double revealBelow;

  const _PasswordField({
    required this.label,
    required this.controller,
    required this.colors,
    required this.obscure,
    required this.onToggle,
    this.matched = false,
    this.validator,
    this.focusNode,
    this.textInputAction,
    this.onSubmitted,
    this.revealBelow = 20,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final loc = AppLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return FieldTapTarget(
        child: Container(
      constraints: const BoxConstraints(minHeight: 62),
      padding: const EdgeInsetsDirectional.only(
        start: 18,
        end: 8,
        top: 10,
        bottom: 8,
      ),
      decoration: BoxDecoration(
        color: colors.field,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 16 / 12.5,
                    fontWeight: FontWeight.w600,
                    color: skin.textTertiary,
                  ),
                ),
                SecretCopy(
                  child: TextFormField(
                    controller: controller,
                    focusNode: focusNode,
                    contextMenuBuilder: SecretCopy.menu,
                    obscureText: obscure,
                    autocorrect: false,
                    enableSuggestions: false,
                    // 显示明文时也不让 iPhone 键盘把引号、短横线换成别的字符
                    smartDashesType: SmartDashesType.disabled,
                    smartQuotesType: SmartQuotesType.disabled,
                    textInputAction: textInputAction,
                    onFieldSubmitted:
                        onSubmitted == null ? null : (_) => onSubmitted!(),
                    scrollPadding: EdgeInsets.fromLTRB(20, 20, 20, revealBelow),
                    // 密码始终从左往右，只有对齐方式跟着语言走
                    textDirection: TextDirection.ltr,
                    textAlign: rtl ? TextAlign.right : TextAlign.left,
                    cursorColor: skin.textPrimary,
                    // 圆点和明文用的字体不同，固定行高，切换时输入框不跳
                    strutStyle: const StrutStyle(
                      fontSize: 18,
                      height: 1.3,
                      forceStrutHeight: true,
                    ),
                    style: TextStyle(
                      fontFamily: obscure ? null : kMonoFamily,
                      fontSize: obscure ? 18 : 16,
                      letterSpacing: obscure ? 2 : 0,
                      fontWeight: FontWeight.w700,
                      color: skin.textPrimary,
                    ),
                    decoration: InputDecoration(
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      isCollapsed: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 2),
                      errorMaxLines: 3,
                      errorStyle: TextStyle(
                        fontSize: 13,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: skin.danger,
                      ),
                    ),
                    validator: validator,
                  ),
                ),
              ],
            ),
          ),
          if (matched) Icon(Icons.check_rounded, size: 22, color: skin.success),
          IconButton(
            tooltip: obscure ? loc.lockShowPassword : loc.lockHidePassword,
            style: IconButton.styleFrom(
              fixedSize: const Size.square(44),
              minimumSize: const Size.square(44),
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: skin.textTertiary,
            ),
            icon: Icon(
              obscure
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              size: 21,
            ),
            onPressed: onToggle,
          ),
        ],
      ),
    ));
  }
}

// ── 5 段强度条 ────────────────────────────────────────────────────────

class _StrengthBar extends StatelessWidget {
  final PasswordStrength? strength;
  final _SetupColors colors;
  const _StrengthBar({required this.strength, required this.colors});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final (filled, label) = switch (strength) {
      null => (0, loc.authSetupStrengthUnknown),
      PasswordStrength.weak => (1, loc.authSetupStrengthWeak),
      PasswordStrength.fair => (3, loc.authSetupStrengthFair),
      PasswordStrength.strong => (4, loc.authSetupStrengthStrong),
      PasswordStrength.veryStrong => (5, loc.authSetupStrengthVeryStrong),
    };
    // 黄底上红、绿、琥珀色都不够清楚，文字统一用底色配的深色
    final style = TextStyle(
      fontSize: 14,
      height: 1.3,
      fontWeight: FontWeight.w700,
      color: colors.ink,
    );
    return Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: LayoutBuilder(
        builder: (context, c) => Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 202),
                  child: Row(
                    children: [
                      for (var i = 0; i < 5; i++) ...[
                        if (i > 0) const SizedBox(width: 3),
                        Expanded(
                          child: Container(
                            height: 6,
                            decoration: BoxDecoration(
                              color: i < filled
                                  ? colors.key
                                  : colors.key.withValues(alpha: .2),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // 译文长时文字缩小，至少给强度条留 80
            ConstrainedBox(
              constraints:
                  BoxConstraints(maxWidth: math.max(0, c.maxWidth - 92)),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: MergeSemantics(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(loc.authSetupStrengthLabel, style: style),
                      const SizedBox(width: 10),
                      Text(label, style: style),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 生物识别开关 ──────────────────────────────────────────────────────

class _BiometricRow extends StatelessWidget {
  final _SetupColors colors;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _BiometricRow({
    required this.colors,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Semantics(
        toggled: value,
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            children: [
              Icon(Icons.fingerprint, size: 24, color: colors.ink),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  ScreenAdapter.isDesktop
                      ? AppLocalizations.of(context).desktopTouchIdUnlock
                      : AppLocalizations.of(context).authSetupBiometricUnlock,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: colors.ink,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // 公用开关的朱红和浅灰在黄底上不协调，换成这一页的颜色
              Theme(
                data: theme.copyWith(
                  extensions: [
                    context.skin.copyWith(
                      accent: colors.switchOn,
                      fillStrong: colors.ink.withValues(alpha: .28),
                    ),
                  ],
                ),
                child: GlassSwitch(value: value, onChanged: onChanged),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── 主密码不可找回的警示 ──────────────────────────────────────────────

class _NoRecoveryWarning extends StatelessWidget {
  final _SetupColors colors;
  const _NoRecoveryWarning({required this.colors});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Container(
      key: const ValueKey('setup-no-recovery'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.note,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            loc.setupNoRecoveryTitle,
            style: context.appTitle(14, color: colors.ink, height: 1.4),
          ),
          const SizedBox(height: 1),
          Text(
            loc.setupNoRecoveryBody,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: colors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
