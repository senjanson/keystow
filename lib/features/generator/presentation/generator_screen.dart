import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/password_generator.dart';
import '../../../core/security/clipboard_service.dart';
import '../../../core/theme/glass.dart';
import '../providers/generator_providers.dart';

// ── 模式 ──────────────────────────────────────────────────────────────────────

enum _GenMode { random, passphrase }

final _modeProvider = StateProvider.autoDispose<_GenMode>((_) => _GenMode.random);
final _optionsProvider = StateProvider.autoDispose<PasswordOptions>((_) => const PasswordOptions());
final _passphraseOptionsProvider =
    StateProvider.autoDispose<PassphraseOptions>((_) => const PassphraseOptions());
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
    if (mode == _GenMode.random) {
      pwd = PasswordGenerator.generate(ref.read(_optionsProvider));
    } else {
      pwd = PasswordGenerator.generatePassphrase(ref.read(_passphraseOptionsProvider));
    }
    ref.read(_generatedPasswordProvider.notifier).state = pwd;
  }

  Future<void> _copy(String password) async {
    await ClipboardService.copyWithAutoClear(password);
    await ref.read(generatorHistoryProvider.notifier).add(password);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已复制，30 秒后自动清除')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final password = ref.watch(_generatedPasswordProvider);
    final mode = ref.watch(_modeProvider);
    final opts = ref.watch(_optionsProvider);
    final ppOpts = ref.watch(_passphraseOptionsProvider);
    final strength = PasswordGenerator.evaluate(password);
    final history = ref.watch(generatorHistoryProvider);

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
                      mode: mode,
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
                          ref.read(_optionsProvider.notifier).state = o;
                          _generate();
                        },
                      )
                    else
                      _PassphraseOptionsCard(
                        opts: ppOpts,
                        onChange: (o) {
                          ref.read(_passphraseOptionsProvider.notifier).state = o;
                          _generate();
                        },
                      ),
                    if (_showHistory && history.isNotEmpty) ...[
                      GlassSectionTitle(
                        en: 'Recent · ${history.length}',
                        cn: '最近生成',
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
          const GlassLargeTitle(en: 'Generator', cn: '密码生成器'),
        ],
      ),
    );
  }
}

// ── 大密码卡 ──────────────────────────────────────────────────────────

class _PasswordHeroCard extends StatelessWidget {
  final String password;
  final PasswordStrength strength;
  final _GenMode mode;
  final VoidCallback? onCopy;
  final VoidCallback onRefresh;

  const _PasswordHeroCard({
    required this.password,
    required this.strength,
    required this.mode,
    required this.onCopy,
    required this.onRefresh,
  });

  static const _digitColor = Color(0xFFD97757);
  static const _symbolColor = Color(0xFF4A8A7B);

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text(
                'GENERATED',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: GlassColors.ink40,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                '已生成',
                style: TextStyle(fontSize: 10.5, color: GlassColors.ink30),
              ),
              const Spacer(),
              Text(
                mode == _GenMode.passphrase
                    ? '${password.split(' ').where((w) => w.isNotEmpty).length} words'
                    : '${password.length} chars',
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
    final label = switch (strength) {
      PasswordStrength.weak => ('Weak', '弱', 1),
      PasswordStrength.fair => ('Fair', '一般', 2),
      PasswordStrength.strong => ('Strong', '强', 4),
      PasswordStrength.veryStrong => ('Very strong', '极强', 5),
    };
    final filledBars = label.$3;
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
            const Text(
              'Strength',
              style: TextStyle(fontSize: 11, color: GlassColors.ink50),
            ),
            const SizedBox(width: 4),
            const Text(
              '· 强度',
              style: TextStyle(fontSize: 10.5, color: GlassColors.ink35),
            ),
            const Spacer(),
            Text(
              '${label.$1} · ${label.$2}',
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
              : '${password.length} chars · entropy ${_estimateBits(password)} bits',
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

  static int _estimateBits(String pwd) {
    // 粗略估算：字符集大小取自实际出现过的字符类
    int alphabet = 0;
    bool hasUpper = false, hasLower = false, hasDigit = false, hasSym = false;
    for (final code in pwd.codeUnits) {
      if (code >= 0x41 && code <= 0x5A) {
        hasUpper = true;
      } else if (code >= 0x61 && code <= 0x7A) {
        hasLower = true;
      } else if (code >= 0x30 && code <= 0x39) {
        hasDigit = true;
      } else {
        hasSym = true;
      }
    }
    if (hasUpper) alphabet += 26;
    if (hasLower) alphabet += 26;
    if (hasDigit) alphabet += 10;
    if (hasSym) alphabet += 32;
    if (alphabet == 0) return 0;
    return (pwd.length * math.log(alphabet) / math.ln2).round();
  }
}

// ── 模式 segment ──────────────────────────────────────────────────────

class _ModeSegment extends StatelessWidget {
  final _GenMode mode;
  final ValueChanged<_GenMode> onChanged;
  const _ModeSegment({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final items = const [
      (_GenMode.random, 'Random', '随机'),
      (_GenMode.passphrase, 'Passphrase', '助记词'),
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        it.$2,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: selected
                              ? GlassColors.ink
                              : GlassColors.ink55,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        it.$3,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: GlassColors.ink30,
                        ),
                      ),
                    ],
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
    return GlassCard(
      child: Column(
        children: [
          _LengthRow(
            value: opts.length,
            onChanged: (v) => onChange(opts.copyWith(length: v)),
          ),
          GlassRow(
            en: 'Uppercase  A–Z',
            cn: '大写字母',
            trailing: GlassSwitch(
              value: opts.useUppercase,
              onChanged: _canDisable(opts.useUppercase, isThis: true)
                  ? (v) => onChange(opts.copyWith(useUppercase: v))
                  : null,
            ),
          ),
          GlassRow(
            en: 'Lowercase  a–z',
            cn: '小写字母',
            trailing: GlassSwitch(
              value: opts.useLowercase,
              onChanged: _canDisable(opts.useLowercase, isThis: true)
                  ? (v) => onChange(opts.copyWith(useLowercase: v))
                  : null,
            ),
          ),
          GlassRow(
            en: 'Digits  0–9',
            cn: '数字',
            trailing: GlassSwitch(
              value: opts.useDigits,
              onChanged: _canDisable(opts.useDigits, isThis: true)
                  ? (v) => onChange(opts.copyWith(useDigits: v))
                  : null,
            ),
          ),
          GlassRow(
            en: 'Symbols  !@#\$',
            cn: '符号',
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
  final ValueChanged<int> onChanged;
  const _LengthRow({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: GlassColors.ink06, width: 0.5),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Length',
                  style: TextStyle(
                    fontSize: 14.5,
                    color: GlassColors.ink,
                    letterSpacing: -0.2,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  '长度',
                  style: TextStyle(fontSize: 11, color: GlassColors.ink35),
                ),
              ],
            ),
          ),
          _Stepper(
            value: value,
            min: 4,
            max: 64,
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

  static const _separators = [
    ('-', 'Hyphen', '连字符'),
    ('_', 'Underscore', '下划线'),
    ('.', 'Dot', '点'),
    (' ', 'Space', '空格'),
  ];

  @override
  Widget build(BuildContext context) {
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
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Words',
                        style: TextStyle(
                          fontSize: 14.5,
                          color: GlassColors.ink,
                          letterSpacing: -0.2,
                        ),
                      ),
                      SizedBox(height: 1),
                      Text(
                        '单词数量',
                        style: TextStyle(
                          fontSize: 11,
                          color: GlassColors.ink35,
                        ),
                      ),
                    ],
                  ),
                ),
                _Stepper(
                  value: opts.wordCount,
                  min: 3,
                  max: 8,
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
                const Text(
                  'Separator · 分隔符',
                  style: TextStyle(
                    fontSize: 14.5,
                    color: GlassColors.ink,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _separators.map((sep) {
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
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              sep.$2,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: selected
                                    ? Colors.white
                                    : GlassColors.ink,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              sep.$3,
                              style: TextStyle(
                                fontSize: 10,
                                color: selected
                                    ? Colors.white.withValues(alpha: 0.55)
                                    : GlassColors.ink35,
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
              en: 'Clear history',
              cn: '清空历史',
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
            tooltip: '复制',
            onPressed: onCopy,
          ),
          IconButton(
            icon: const Icon(Icons.arrow_upward_rounded, size: 16),
            color: GlassColors.ink60,
            visualDensity: VisualDensity.compact,
            tooltip: '使用此密码',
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
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.content_copy_rounded, size: 14, color: Colors.white),
                SizedBox(width: 6),
                Text(
                  'Copy',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.2,
                  ),
                ),
                SizedBox(width: 6),
                Text(
                  '复制',
                  style: TextStyle(
                    color: Color(0x99FFFFFF),
                    fontSize: 11,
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
