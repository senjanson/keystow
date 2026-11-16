import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/password_generator.dart';
import '../../../core/security/clipboard_service.dart';
import '../../../core/theme/glass.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../providers/generator_providers.dart';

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
    final ok = await ClipboardService.copyWithAutoClear(copying);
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

  Future<void> _use() async {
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

    return Padding(
      padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: h,
            decoration: const BoxDecoration(
              color: Color(0xEBF8F8FA),
              boxShadow: [
                BoxShadow(
                  color: Color(0x1F000000),
                  blurRadius: 32,
                  offset: Offset(0, -8),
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
                      color: GlassColors.ink22,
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
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: GlassColors.ink60,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          loc.genSheetTitle,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: GlassColors.ink,
                          ),
                        ),
                        const Spacer(),
                        _BlackPill(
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
                            divisions: generatorMaxLength - generatorMinLength,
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
                            divisions: generatorMaxWords - generatorMinWords,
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
                            divisions:
                                generatorMaxPinLength - generatorMinPinLength,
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
    final (strengthLabel, color) = switch (strength) {
      PasswordStrength.weak => (loc.authSetupStrengthWeak, GlassColors.warn),
      PasswordStrength.fair => (loc.authSetupStrengthFair, const Color(0xFFCB8C40)),
      PasswordStrength.strong => (loc.authSetupStrengthStrong, GlassColors.ok),
      PasswordStrength.veryStrong => (loc.authSetupStrengthVeryStrong, GlassColors.ok),
    };

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 字符着色：letters=ink, digits=ink55, symbols=ink40
          SelectableText.rich(
            TextSpan(
              children: [
                for (final ch in password.split(''))
                  TextSpan(
                    text: ch,
                    style: TextStyle(
                      color: _digit(ch)
                          ? GlassColors.ink55
                          : (_letter(ch)
                              ? GlassColors.ink
                              : GlassColors.ink40),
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
                            ? GlassColors.ink
                            : GlassColors.ink10,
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
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.refresh_rounded,
                      size: 18, color: GlassColors.ink55),
                ),
              ),
              GestureDetector(
                onTap: onCopy,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    copied ? Icons.check_rounded : Icons.content_copy_rounded,
                    size: 16,
                    color: copied ? GlassColors.ok : GlassColors.ink55,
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
                style: const TextStyle(fontSize: 11, color: GlassColors.ok),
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
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: GlassColors.ink06,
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
                    color: value == m ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: value == m
                        ? const [
                            BoxShadow(
                              color: Color(0x0F000000),
                              blurRadius: 2,
                              offset: Offset(0, 1),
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
                            ? GlassColors.ink
                            : GlassColors.ink55,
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
  final int divisions;
  final ValueChanged<int> onChanged;

  const _LengthCard({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: GlassColors.ink40,
                  letterSpacing: 0.6,
                ),
              ),
              const Spacer(),
              Text(
                '$value',
                style: const TextStyle(
                  fontSize: 15,
                  color: GlassColors.ink,
                  fontFamily: kMonoFamily,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: GlassColors.ink,
              inactiveTrackColor: GlassColors.ink08,
              thumbColor: Colors.white,
              overlayShape: SliderComponentShape.noOverlay,
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(
                enabledThumbRadius: 9,
                elevation: 1.5,
              ),
            ),
            child: Slider(
              value: value.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: divisions,
              onChanged: (v) => onChanged(v.round()),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$min',
                style: const TextStyle(
                  fontSize: 10,
                  color: GlassColors.ink35,
                  fontFamily: kMonoFamily,
                ),
              ),
              Text(
                '$max',
                style: const TextStyle(
                  fontSize: 10,
                  color: GlassColors.ink35,
                  fontFamily: kMonoFamily,
                ),
              ),
            ],
          ),
        ],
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
                  style: const TextStyle(
                    fontSize: 13,
                    fontFamily: kMonoFamily,
                    color: GlassColors.ink,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    color: GlassColors.ink40,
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

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.genSeparatorLabel.toUpperCase(),
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: GlassColors.ink40,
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
                    color: selected ? GlassColors.ink : GlassColors.ink05,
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
                              ? Colors.white
                              : GlassColors.ink,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        opt.$2,
                        style: TextStyle(
                          fontSize: 11,
                          color: selected
                              ? const Color(0xC7FFFFFF)
                              : GlassColors.ink55,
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

class _BlackPill extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const _BlackPill({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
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
              color: onTap == null ? GlassColors.ink50 : GlassColors.ink,
              borderRadius: BorderRadius.circular(kPillRadius),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
