import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/password_generator.dart';
import '../../../core/security/clipboard_service.dart';
import '../../../core/theme/glass.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../providers/generator_providers.dart';
import 'widgets/length_slider.dart';

/// 密码生成器底部弹窗
///
/// 使用方式：
/// ```dart
/// final password = await GeneratorBottomSheet.show(context);
/// if (password != null) controller.text = password;
/// ```
class GeneratorBottomSheet extends ConsumerStatefulWidget {
  const GeneratorBottomSheet({super.key});

  static Future<String?> show(BuildContext context) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const GeneratorBottomSheet(),
    );
  }

  @override
  ConsumerState<GeneratorBottomSheet> createState() =>
      _GeneratorBottomSheetState();
}

enum _Mode { password, passphrase, pin }

class _GeneratorBottomSheetState
    extends ConsumerState<GeneratorBottomSheet> {
  // 选项和生成器页签共用一份（见 generator_providers.dart），这里改了那边也跟着变
  PasswordOptions get _opts => ref.read(generatorOptionsProvider);
  set _opts(PasswordOptions v) =>
      ref.read(generatorOptionsProvider.notifier).state = v;
  PassphraseOptions get _ppOpts => ref.read(generatorPassphraseOptionsProvider);
  set _ppOpts(PassphraseOptions v) =>
      ref.read(generatorPassphraseOptionsProvider.notifier).state = v;
  int get _pinLen => ref.read(generatorPinLengthProvider);
  set _pinLen(int v) => ref.read(generatorPinLengthProvider.notifier).state = v;

  _Mode _mode = _Mode.password;
  String _password = '';

  /// 刚复制过。提示条会被这个弹窗挡住，所以反馈直接显示在弹窗里。
  bool _copied = false;
  Timer? _copiedTimer;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _copiedTimer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    final copying = _password;
    // 先拿到 notifier：复制完弹窗可能已经关了，不能再用 ref
    final history = ref.read(generatorHistoryProvider.notifier);
    final ok = await ClipboardService.copyWithAutoClear(copying);
    // 复制出去多半是拿去注册了，关掉弹窗后还得找得回来，所以和“使用”一样写历史
    if (ok) {
      unawaited(
        history.add(copying).catchError((Object e) {
          debugPrint('Save generator history failed: ${e.runtimeType}');
        }),
      );
    }
    // 复制期间刷新过的话，现在显示的已经不是剪贴板里那个
    if (!mounted || !ok || _password != copying) return;
    setState(() => _copied = true);
    _copiedTimer?.cancel();
    _copiedTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  void _refresh() {
    String pwd;
    switch (_mode) {
      case _Mode.password:
        pwd = PasswordGenerator.generate(_opts);
      case _Mode.passphrase:
        pwd = PasswordGenerator.generatePassphrase(_ppOpts);
      case _Mode.pin:
        pwd = PasswordGenerator.generate(pinOptions(_pinLen));
    }
    _copiedTimer?.cancel();
    setState(() {
      _password = pwd;
      _copied = false;
    });
  }

  /// 写历史要等数据库，连点的话第二次会再 pop 一次，把下面的编辑页也关掉
  bool _using = false;

  Future<void> _use() async {
    if (_using) return;
    _using = true;
    // 历史只是附带功能，写不进去不能让密码回不到表单
    try {
      await ref.read(generatorHistoryProvider.notifier).add(_password);
    } catch (e) {
      debugPrint('Save generator history failed: ${e.runtimeType}');
    }
    if (mounted) Navigator.of(context).pop(_password);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final mq = MediaQuery.of(context);
    final h = (mq.size.height * 0.78).clamp(520.0, 760.0);
    final skin = context.skin;

    return Padding(
      padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: h,
            // 不透明底：深色皮肤下弹层后面的页面内容不能透出来干扰读字
            decoration: BoxDecoration(
              color: skin.surfaceOpaque,
              boxShadow: [
                BoxShadow(
                  color: skin.surfaceShadow,
                  blurRadius: 32,
                  offset: const Offset(0, -8),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  // 抓手
                  Container(
                    margin: const EdgeInsets.only(top: 8, bottom: 4),
                    width: 38,
                    height: 5,
                    decoration: BoxDecoration(
                      color: skin.fillStrong,
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),

                  // 顶栏
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                        kHPadding, 6, kHPadding, 10),
                    child: Row(
                      children: [
                        GlassPill(
                          onTap: () => Navigator.pop(context),
                          padding:
                              const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            loc.commonCancel,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: skin.textSecondary,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          loc.genSheetTitle,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: skin.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        _UsePill(
                          label: loc.genUsePassword,
                          onTap: _password.isEmpty ? null : _use,
                        ),
                      ],
                    ),
                  ),

                  // Type segment
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                    child: _ModeSegment(
                      value: _mode,
                      onChanged: (m) {
                        setState(() => _mode = m);
                        _refresh();
                      },
                    ),
                  ),

                  // 滚动内容
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(0, 0, 0, 16),
                      children: [
                        _OutputCard(
                          password: _password,
                          copied: _copied,
                          onRefresh: _refresh,
                          onCopy: _copy,
                        ),
                        const SizedBox(height: 10),
                        if (_mode == _Mode.password) ...[
                          _LengthCard(
                            label: loc.genLength,
                            value: _opts.length,
                            min: generatorMinLength,
                            max: generatorMaxLength,
                            onChanged: (v) {
                              setState(() =>
                                  _opts = _opts.copyWith(length: v));
                              _refresh();
                            },
                          ),
                          const SizedBox(height: 10),
                          _OptionsGrid(
                            opts: _opts,
                            onChanged: (o) {
                              setState(() => _opts = o);
                              _refresh();
                            },
                          ),
                        ] else if (_mode == _Mode.passphrase) ...[
                          _LengthCard(
                            label: loc.genWords,
                            value: _ppOpts.wordCount,
                            min: generatorMinWords,
                            max: generatorMaxWords,
                            onChanged: (v) {
                              setState(() => _ppOpts =
                                  _ppOpts.copyWith(wordCount: v));
                              _refresh();
                            },
                          ),
                          const SizedBox(height: 10),
                          _SeparatorRow(
                            value: _ppOpts.separator,
                            onChanged: (s) {
                              setState(() => _ppOpts =
                                  _ppOpts.copyWith(separator: s));
                              _refresh();
                            },
                          ),
                        ] else ...[
                          _LengthCard(
                            label: loc.genLength,
                            value: _pinLen,
                            min: generatorMinPinLength,
                            max: generatorMaxPinLength,
                            onChanged: (v) {
                              setState(() => _pinLen = v);
                              _refresh();
                            },
                          ),
                        ],
                      ],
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

// ── 输出卡：彩色字符 + 强度条 + 刷新/复制 ────────────────────────────

class _OutputCard extends StatelessWidget {
  final String password;
  final bool copied;
  final VoidCallback onRefresh;
  final VoidCallback onCopy;

  const _OutputCard({
    required this.password,
    required this.copied,
    required this.onRefresh,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final strength = PasswordGenerator.evaluateGenerated(password);
    final filled = switch (strength) {
      PasswordStrength.weak => 1,
      PasswordStrength.fair => 3,
      PasswordStrength.strong => 4,
      PasswordStrength.veryStrong => 5,
    };
    final skin = context.skin;
    // 强度配色和详情页、改主密码弹窗统一：弱 danger、一般 warning、强/很强 success
    final (strengthLabel, color) = switch (strength) {
      PasswordStrength.weak => (loc.authSetupStrengthWeak, skin.danger),
      PasswordStrength.fair => (loc.authSetupStrengthFair, skin.warning),
      PasswordStrength.strong => (loc.authSetupStrengthStrong, skin.success),
      PasswordStrength.veryStrong => (
          loc.authSetupStrengthVeryStrong,
          skin.success
        ),
    };

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 字符着色：字母 textPrimary、数字 textSecondary、符号 textTertiary
          SelectableText.rich(
            TextSpan(
              children: [
                for (final ch in password.split(''))
                  TextSpan(
                    text: ch,
                    style: TextStyle(
                      color: _digit(ch)
                          ? skin.textSecondary
                          : (_letter(ch)
                              ? skin.textPrimary
                              : skin.textTertiary),
                    ),
                  ),
              ],
            ),
            style: const TextStyle(
              fontFamily: kMonoFamily,
              fontSize: 20,
              letterSpacing: 0.5,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Row(
                children: List.generate(5, (i) {
                  return Padding(
                    padding: EdgeInsets.only(right: i == 4 ? 0 : 3),
                    child: Container(
                      width: 14,
                      height: 3,
                      decoration: BoxDecoration(
                        color: i < filled
                            ? skin.textPrimary
                            : skin.fillStrong,
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(width: 8),
              Text(
                strengthLabel,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: onRefresh,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(Icons.refresh_rounded,
                      size: 18, color: skin.textSecondary),
                ),
              ),
              GestureDetector(
                onTap: onCopy,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    copied ? Icons.check_rounded : Icons.content_copy_rounded,
                    size: 16,
                    color: copied ? skin.success : skin.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          if (copied)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                loc.genCopiedSnack,
                style: TextStyle(fontSize: 11, color: skin.success),
              ),
            ),
        ],
      ),
    );
  }

  bool _digit(String ch) => RegExp(r'[0-9]').hasMatch(ch);
  bool _letter(String ch) => RegExp(r'[a-zA-Z]').hasMatch(ch);
}

// ── Mode segment ────────────────────────────────────────────────────

class _ModeSegment extends StatelessWidget {
  final _Mode value;
  final ValueChanged<_Mode> onChanged;

  const _ModeSegment({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final items = <(_Mode, String)>[
      (_Mode.password, loc.genModePassword),
      (_Mode.passphrase, loc.genModePassphrase),
      (_Mode.pin, loc.genModePin),
    ];
    final skin = context.skin;
    // 选中格和生成器页一致：药丸底色叠在背景顶色上
    final selectedFill = Color.alphaBlend(skin.surfacePill, skin.bgTop);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: skin.fillSubtle,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          for (final (m, label) in items)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(m),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: value == m ? selectedFill : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: value == m
                        ? [
                            BoxShadow(
                              color: skin.surfaceShadow,
                              blurRadius: 2,
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: value == m
                            ? skin.textPrimary
                            : skin.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── 长度卡：滑块 ─────────────────────────────────────────────────────

class _LengthCard extends StatelessWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _LengthCard({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: GeneratorLengthSlider(
        label: label,
        value: value,
        min: min,
        max: max,
        onChanged: onChanged,
      ),
    );
  }
}

// ── 选项 2x2 网格 ────────────────────────────────────────────────────

class _OptionsGrid extends StatelessWidget {
  final PasswordOptions opts;
  final ValueChanged<PasswordOptions> onChanged;

  const _OptionsGrid({required this.opts, required this.onChanged});

  bool _allowToggle(bool currentValue, bool newValue, bool a, bool b, bool c) {
    if (newValue) return true;
    // 至少保留一个开启的选项
    return a || b || c;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kHPadding),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _OptionTile(
                  symbol: 'A–Z',
                  label: loc.genUppercase,
                  value: opts.useUppercase,
                  onChanged: (v) {
                    if (!_allowToggle(opts.useUppercase, v, opts.useLowercase,
                        opts.useDigits, opts.useSymbols)) {
                      return;
                    }
                    onChanged(opts.copyWith(useUppercase: v));
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _OptionTile(
                  symbol: 'a–z',
                  label: loc.genLowercase,
                  value: opts.useLowercase,
                  onChanged: (v) {
                    if (!_allowToggle(opts.useLowercase, v, opts.useUppercase,
                        opts.useDigits, opts.useSymbols)) {
                      return;
                    }
                    onChanged(opts.copyWith(useLowercase: v));
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _OptionTile(
                  symbol: '0–9',
                  label: loc.genDigits,
                  value: opts.useDigits,
                  onChanged: (v) {
                    if (!_allowToggle(opts.useDigits, v, opts.useUppercase,
                        opts.useLowercase, opts.useSymbols)) {
                      return;
                    }
                    onChanged(opts.copyWith(useDigits: v));
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _OptionTile(
                  symbol: '!@#',
                  label: loc.genSymbols,
                  value: opts.useSymbols,
                  onChanged: (v) {
                    if (!_allowToggle(opts.useSymbols, v, opts.useUppercase,
                        opts.useLowercase, opts.useDigits)) {
                      return;
                    }
                    onChanged(opts.copyWith(useSymbols: v));
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String symbol;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _OptionTile({
    required this.symbol,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return GlassCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  symbol,
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily: kMonoFamily,
                    color: skin.textPrimary,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: skin.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          GlassSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

// ── 分隔符选项（passphrase） ──────────────────────────────────────────

class _SeparatorRow extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const _SeparatorRow({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final options = [
      ('-', loc.genSepHyphen),
      ('_', loc.genSepUnderscore),
      ('.', loc.genSepDot),
      (' ', loc.genSepSpace),
    ];
    final skin = context.skin;

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.genSeparatorLabel.toUpperCase(),
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: skin.textTertiary,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: options.map((opt) {
              final selected = value == opt.$1;
              return GestureDetector(
                onTap: () => onChanged(opt.$1),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: selected ? skin.accent : skin.fillSubtle,
                    borderRadius: BorderRadius.circular(kPillRadius),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        opt.$1.isEmpty ? '·' : opt.$1,
                        style: TextStyle(
                          fontSize: 13,
                          fontFamily: kMonoFamily,
                          color: selected
                              ? skin.onAccent
                              : skin.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        opt.$2,
                        style: TextStyle(
                          fontSize: 11,
                          color: selected
                              ? skin.onAccent.withValues(alpha: 0.78)
                              : skin.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _UsePill extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const _UsePill({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(kPillRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            constraints: const BoxConstraints(minWidth: 56, minHeight: 32),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: onTap == null
                  ? skin.accent.withValues(alpha: 0.5)
                  : skin.accent,
              borderRadius: BorderRadius.circular(kPillRadius),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: skin.onAccent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
