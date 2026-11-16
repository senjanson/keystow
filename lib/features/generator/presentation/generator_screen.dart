import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/password_generator.dart';
import '../../../core/security/clipboard_service.dart';
import '../../../core/theme/glass.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../providers/generator_providers.dart';

// ── 模式 ──────────────────────────────────────────────────────────────────────

enum _GenMode { random, passphrase, pin }

// 模式和选项一样不随页面销毁；生成出来的密码是秘密，离开页面就丢弃
final _modeProvider = StateProvider<_GenMode>((_) => _GenMode.random);
final _generatedPasswordProvider = StateProvider.autoDispose<String>((_) => '');

// ── Screen ────────────────────────────────────────────────────────────────────

class GeneratorScreen extends ConsumerStatefulWidget {
  const GeneratorScreen({super.key});

  @override
  ConsumerState<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends ConsumerState<GeneratorScreen> {
  bool _showHistory = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _generate());
  }

  void _generate() {
    final mode = ref.read(_modeProvider);
    final String pwd;
    switch (mode) {
      case _GenMode.random:
        pwd = PasswordGenerator.generate(ref.read(generatorOptionsProvider));
      case _GenMode.passphrase:
        pwd = PasswordGenerator.generatePassphrase(
          ref.read(generatorPassphraseOptionsProvider),
        );
      case _GenMode.pin:
        pwd = PasswordGenerator.generate(
          pinOptions(ref.read(generatorPinLengthProvider)),
        );
    }
    ref.read(_generatedPasswordProvider.notifier).state = pwd;
  }

  Future<void> _copy(String password) async {
    final copied = await ClipboardService.copyWithAutoClear(password);
    await ref.read(generatorHistoryProvider.notifier).add(password);
    if (mounted) {
      final loc = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            copied
                ? loc.genCopiedSnack
                : loc.snackCopyFailed(loc.genModePassword),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final password = ref.watch(_generatedPasswordProvider);
    final mode = ref.watch(_modeProvider);
    final opts = ref.watch(generatorOptionsProvider);
    final ppOpts = ref.watch(generatorPassphraseOptionsProvider);
    final pinLength = ref.watch(generatorPinLengthProvider);
    final strength = PasswordGenerator.evaluateGenerated(password);
    final history = ref.watch(generatorHistoryProvider);

    // 选项和编辑页的生成器弹窗共用。这个页签一直挂在后台，那边改了选项，回来
    // 时显示的密码要按新选项重新生成，不然看到的选项和复制出去的密码对不上。
    // 这里自己改选项也靠这几个监听重新生成。
    ref.listen(generatorOptionsProvider, (_, __) => _generate());
    ref.listen(generatorPassphraseOptionsProvider, (_, __) => _generate());
    ref.listen(generatorPinLengthProvider, (_, __) => _generate());

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      body: GlassBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _Header(
                hasHistory: history.isNotEmpty,
                showHistory: _showHistory,
                onToggleHistory: () =>
                    setState(() => _showHistory = !_showHistory),
                onRefresh: _generate,
              ),
              const SizedBox(height: 6),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    0,
                    8,
                    0,
                    MediaQuery.of(context).padding.bottom + 24,
                  ),
                  children: [
                    _PasswordHeroCard(
                      password: password,
                      strength: strength,
                      onCopy: password.isEmpty ? null : () => _copy(password),
                      onRefresh: _generate,
                    ),
                    const SizedBox(height: 12),
                    _ModeSegment(
                      mode: mode,
                      onChanged: (m) {
                        ref.read(_modeProvider.notifier).state = m;
                        _generate();
                      },
                    ),
                    const SizedBox(height: 8),
                    if (mode == _GenMode.random)
                      _RandomOptionsCard(
                        opts: opts,
                        onChange: (o) {
                          ref.read(generatorOptionsProvider.notifier).state = o;
                        },
                      )
                    else if (mode == _GenMode.passphrase)
                      _PassphraseOptionsCard(
                        opts: ppOpts,
                        onChange: (o) {
                          ref
                              .read(generatorPassphraseOptionsProvider.notifier)
                              .state = o;
                        },
                      )
                    else
                      GlassCard(
                        child: _LengthRow(
                          value: pinLength,
                          min: generatorMinPinLength,
                          max: generatorMaxPinLength,
                          isLast: true,
                          onChanged: (v) {
                            ref.read(generatorPinLengthProvider.notifier).state =
                                v;
                          },
                        ),
                      ),
                    if (_showHistory && history.isNotEmpty) ...[
                      GlassSectionTitle(
                        label: loc.genHistoryTitle(history.length),
                      ),
                      _HistoryCard(
                        history: history,
                        onCopy: _copy,
                        onUse: (p) {
                          ref.read(_generatedPasswordProvider.notifier).state = p;
                          setState(() => _showHistory = false);
                        },
                        onClear: () async {
                          await ref
                              .read(generatorHistoryProvider.notifier)
                              .clear();
                          if (mounted) setState(() => _showHistory = false);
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
    );
  }
}

// ── 顶部 Header ──────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final bool hasHistory;
  final bool showHistory;
  final VoidCallback onToggleHistory;
  final VoidCallback onRefresh;

  const _Header({
    required this.hasHistory,
    required this.showHistory,
    required this.onToggleHistory,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding + 4, 8, kHPadding + 4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (hasHistory) ...[
                GlassIconPill(
                  icon: showHistory
                      ? Icons.history_toggle_off
                      : Icons.history,
                  iconSize: 16,
                  onTap: onToggleHistory,
                ),
                const SizedBox(width: 6),
              ],
              GlassIconPill(
                icon: Icons.refresh_rounded,
                iconSize: 17,
                onTap: onRefresh,
              ),
            ],
          ),
          const SizedBox(height: 14),
          GlassLargeTitle(label: loc.genTitle),
        ],
      ),
    );
  }
}

// ── 大密码卡 ──────────────────────────────────────────────────────────

class _PasswordHeroCard extends StatelessWidget {
  final String password;
  final PasswordStrength strength;
  final VoidCallback? onCopy;
  final VoidCallback onRefresh;

  const _PasswordHeroCard({
    required this.password,
    required this.strength,
    required this.onCopy,
    required this.onRefresh,
  });

  static const _digitColor = Color(0xFFD97757);
  static const _symbolColor = Color(0xFF4A8A7B);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final wordCount = PasswordGenerator.passphraseWordCount(password);
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                loc.genGeneratedLabel.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: GlassColors.ink40,
                  letterSpacing: 0.6,
                ),
              ),
              const Spacer(),
              Text(
                wordCount != null
                    ? loc.genWordCount(wordCount)
                    : loc.genCharCount(password.length),
                style: const TextStyle(
                  fontSize: 10,
                  color: GlassColors.ink35,
                  fontFamily: kMonoFamily,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SelectableText.rich(
            TextSpan(
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
                fontFamily: kMonoFamily,
                color: GlassColors.ink,
                height: 1.35,
              ),
              children: _colorize(password.isEmpty ? '—' : password),
            ),
          ),
          const SizedBox(height: 14),
          _StrengthBlock(password: password, strength: strength),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _ActionPrimary(
                  enabled: onCopy != null,
                  onTap: onCopy,
                ),
              ),
              const SizedBox(width: 8),
              _ActionSecondary(onTap: onRefresh),
            ],
          ),
        ],
      ),
    );
  }

  static List<TextSpan> _colorize(String s) {
    return s.split('').map((ch) {
      final code = ch.codeUnitAt(0);
      final isDigit = code >= 0x30 && code <= 0x39;
      final isLetter = (code >= 0x41 && code <= 0x5A) ||
          (code >= 0x61 && code <= 0x7A);
      Color c = GlassColors.ink;
      if (isDigit) {
        c = _digitColor;
      } else if (!isLetter && ch.trim().isNotEmpty) {
        c = _symbolColor;
      }
      return TextSpan(text: ch, style: TextStyle(color: c));
    }).toList();
  }
}

// ── 强度区块 ──────────────────────────────────────────────────────────

class _StrengthBlock extends StatelessWidget {
  final String password;
  final PasswordStrength strength;

  const _StrengthBlock({required this.password, required this.strength});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final (strengthLabel, filledBars) = switch (strength) {
      PasswordStrength.weak => (loc.authSetupStrengthWeak, 1),
      PasswordStrength.fair => (loc.authSetupStrengthFair, 2),
      PasswordStrength.strong => (loc.authSetupStrengthStrong, 4),
      PasswordStrength.veryStrong => (loc.authSetupStrengthVeryStrong, 5),
    };
    final color = strength == PasswordStrength.weak
        ? GlassColors.warn
        : (strength == PasswordStrength.fair
            ? GlassColors.ink60
            : GlassColors.ok);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              loc.genStrengthLabel,
              style: const TextStyle(fontSize: 11, color: GlassColors.ink50),
            ),
            const Spacer(),
            Text(
              strengthLabel,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          children: List.generate(5, (i) {
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: i == 4 ? 0 : 3),
                height: 4,
                decoration: BoxDecoration(
                  color: i < filledBars ? GlassColors.ink : GlassColors.ink10,
                  borderRadius: BorderRadius.circular(kPillRadius),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 6),
        Text(
          password.isEmpty
              ? '—'
              : loc.genEntropyHint(
                  password.length,
                  PasswordGenerator.estimateGeneratedBits(password),
                ),
          style: const TextStyle(
            fontSize: 10,
            color: GlassColors.ink35,
            fontFamily: kMonoFamily,
            fontFeatures: [FontFeature.tabularFigures()],
            letterSpacing: 0.02,
          ),
        ),
      ],
    );
  }
}

// ── 模式 segment ──────────────────────────────────────────────────────

class _ModeSegment extends StatelessWidget {
  final _GenMode mode;
  final ValueChanged<_GenMode> onChanged;
  const _ModeSegment({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final items = [
      (_GenMode.random, loc.genModeRandom),
      (_GenMode.passphrase, loc.genModePassphrase),
      (_GenMode.pin, loc.genModePin),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kHPadding),
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: GlassColors.ink06,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: items.map((it) {
            final selected = it.$1 == mode;
            return Expanded(
              child: GestureDetector(
                onTap: () => onChanged(it.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: selected ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: selected
                        ? const [
                            BoxShadow(
                              color: Color(0x0F000000),
                              blurRadius: 2,
                              offset: Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      it.$2,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: selected
                            ? GlassColors.ink
                            : GlassColors.ink55,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

// ── 随机密码选项卡 ─────────────────────────────────────────────────────

class _RandomOptionsCard extends StatelessWidget {
  final PasswordOptions opts;
  final ValueChanged<PasswordOptions> onChange;

  const _RandomOptionsCard({required this.opts, required this.onChange});

  bool _canDisable(bool currentValue, {required bool isThis}) {
    // 至少保留一个字符类
    if (!currentValue) return true; // 开启不会让全部都关
    int active = 0;
    if (opts.useUppercase) active++;
    if (opts.useLowercase) active++;
    if (opts.useDigits) active++;
    if (opts.useSymbols) active++;
    return active > 1 || !isThis;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return GlassCard(
      child: Column(
        children: [
          _LengthRow(
            value: opts.length,
            min: generatorMinLength,
            max: generatorMaxLength,
            onChanged: (v) => onChange(opts.copyWith(length: v)),
          ),
          GlassRow(
            label: '${loc.genUppercase}  A–Z',
            trailing: GlassSwitch(
              value: opts.useUppercase,
              onChanged: _canDisable(opts.useUppercase, isThis: true)
                  ? (v) => onChange(opts.copyWith(useUppercase: v))
                  : null,
            ),
          ),
          GlassRow(
            label: '${loc.genLowercase}  a–z',
            trailing: GlassSwitch(
              value: opts.useLowercase,
              onChanged: _canDisable(opts.useLowercase, isThis: true)
                  ? (v) => onChange(opts.copyWith(useLowercase: v))
                  : null,
            ),
          ),
          GlassRow(
            label: '${loc.genDigits}  0–9',
            trailing: GlassSwitch(
              value: opts.useDigits,
              onChanged: _canDisable(opts.useDigits, isThis: true)
                  ? (v) => onChange(opts.copyWith(useDigits: v))
                  : null,
            ),
          ),
          GlassRow(
            label: '${loc.genSymbols}  !@#\$',
            isLast: true,
            trailing: GlassSwitch(
              value: opts.useSymbols,
              onChanged: _canDisable(opts.useSymbols, isThis: true)
                  ? (v) => onChange(opts.copyWith(useSymbols: v))
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _LengthRow extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final bool isLast;
  final ValueChanged<int> onChanged;
  const _LengthRow({
    required this.value,
    required this.min,
    required this.max,
    this.isLast = false,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Container(
      decoration: isLast
          ? null
          : const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: GlassColors.ink06, width: 0.5),
              ),
            ),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              loc.genLength,
              style: const TextStyle(
                fontSize: 14.5,
                color: GlassColors.ink,
                letterSpacing: -0.2,
              ),
            ),
          ),
          _Stepper(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _Stepper({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepperButton(
          icon: Icons.remove_rounded,
          enabled: value > min,
          onTap: () => onChanged(value - 1),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 24,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: GlassColors.ink,
              fontFamily: kMonoFamily,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(width: 10),
        _StepperButton(
          icon: Icons.add_rounded,
          enabled: value < max,
          onTap: () => onChanged(value + 1),
        ),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
  const _StepperButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.3,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(kPillRadius),
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: GlassColors.ink05,
              borderRadius: BorderRadius.circular(kPillRadius),
            ),
            child: Icon(icon, size: 16, color: GlassColors.ink),
          ),
        ),
      ),
    );
  }
}

// ── Passphrase 选项卡 ─────────────────────────────────────────────────

class _PassphraseOptionsCard extends StatelessWidget {
  final PassphraseOptions opts;
  final ValueChanged<PassphraseOptions> onChange;

  const _PassphraseOptionsCard({required this.opts, required this.onChange});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final separators = [
      ('-', loc.genSepHyphen),
      ('_', loc.genSepUnderscore),
      ('.', loc.genSepDot),
      (' ', loc.genSepSpace),
    ];

    return GlassCard(
      child: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: GlassColors.ink06, width: 0.5),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    loc.genWords,
                    style: const TextStyle(
                      fontSize: 14.5,
                      color: GlassColors.ink,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                _Stepper(
                  value: opts.wordCount,
                  min: generatorMinWords,
                  max: generatorMaxWords,
                  onChanged: (v) => onChange(opts.copyWith(wordCount: v)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.genSeparatorLabel,
                  style: const TextStyle(
                    fontSize: 14.5,
                    color: GlassColors.ink,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: separators.map((sep) {
                    final selected = opts.separator == sep.$1;
                    return GestureDetector(
                      onTap: () => onChange(opts.copyWith(separator: sep.$1)),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? GlassColors.ink : GlassColors.ink05,
                          borderRadius: BorderRadius.circular(kPillRadius),
                          border: selected
                              ? null
                              : Border.all(
                                  color: GlassColors.ink06,
                                  width: 0.5,
                                ),
                        ),
                        child: Text(
                          sep.$2,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: selected
                                ? Colors.white
                                : GlassColors.ink,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── 历史记录卡 ────────────────────────────────────────────────────────

class _HistoryCard extends StatelessWidget {
  final List<String> history;
  final void Function(String) onCopy;
  final void Function(String) onUse;
  final VoidCallback onClear;

  const _HistoryCard({
    required this.history,
    required this.onCopy,
    required this.onUse,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return GlassCard(
      child: Column(
        children: [
          for (var i = 0; i < history.length; i++)
            _HistoryRow(
              password: history[i],
              isLast: i == history.length - 1 && history.isNotEmpty,
              onCopy: () => onCopy(history[i]),
              onUse: () => onUse(history[i]),
            ),
          Container(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: GlassColors.ink06, width: 0.5),
              ),
            ),
            child: GlassRow(
              label: loc.genClearHistory,
              isLast: true,
              icon: Icons.delete_outline_rounded,
              onTap: onClear,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  final String password;
  final bool isLast;
  final VoidCallback onCopy;
  final VoidCallback onUse;

  const _HistoryRow({
    required this.password,
    required this.isLast,
    required this.onCopy,
    required this.onUse,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(
                bottom: BorderSide(color: GlassColors.ink06, width: 0.5),
              ),
      ),
      padding: const EdgeInsets.fromLTRB(14, 9, 8, 9),
      child: Row(
        children: [
          Expanded(
            child: Text(
              password,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: GlassColors.ink,
                fontFamily: kMonoFamily,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.content_copy_rounded, size: 16),
            color: GlassColors.ink60,
            visualDensity: VisualDensity.compact,
            tooltip: loc.commonCopy,
            onPressed: onCopy,
          ),
          IconButton(
            icon: const Icon(Icons.arrow_upward_rounded, size: 16),
            color: GlassColors.ink60,
            visualDensity: VisualDensity.compact,
            tooltip: loc.genUseTooltip,
            onPressed: onUse,
          ),
        ],
      ),
    );
  }
}

// ── 主操作按钮 ────────────────────────────────────────────────────────

class _ActionPrimary extends StatelessWidget {
  final bool enabled;
  final VoidCallback? onTap;
  const _ActionPrimary({required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              color: GlassColors.ink,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.content_copy_rounded, size: 14, color: Colors.white),
                const SizedBox(width: 6),
                Text(
                  loc.commonCopy,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.2,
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

class _ActionSecondary extends StatelessWidget {
  final VoidCallback onTap;
  const _ActionSecondary({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: GlassColors.ink05,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.refresh_rounded,
            size: 18,
            color: GlassColors.ink,
          ),
        ),
      ),
    );
  }
}
