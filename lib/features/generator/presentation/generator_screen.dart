import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/password_generator.dart';
import '../../../core/security/clipboard_service.dart';
import '../../../core/theme/glass.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../providers/generator_providers.dart';
import 'widgets/length_slider.dart';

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

    // paddingOf：MainShell 已经把底部导航的高度算进 padding.bottom
    final bottomPad = MediaQuery.paddingOf(context).bottom + 16;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      body: GlassBackground(
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            slivers: [
              GlassSliverLargeTitle(
                title: loc.genTitle,
                actions: [
                  if (history.isNotEmpty)
                    GlassIconButton(
                      icon: _showHistory
                          ? Icons.history_toggle_off
                          : Icons.history,
                      iconSize: 16,
                      label: loc.genA11yHistory,
                      onTap: () => setState(() => _showHistory = !_showHistory),
                    ),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.only(top: 4),
                sliver: SliverList.list(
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
                          label: loc.genLength,
                          value: pinLength,
                          min: generatorMinPinLength,
                          max: generatorMaxPinLength,
                          isLast: true,
                          onChanged: (v) {
                            ref
                                .read(generatorPinLengthProvider.notifier)
                                .state = v;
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
                          ref.read(_generatedPasswordProvider.notifier).state =
                              p;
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
              SliverPadding(padding: EdgeInsets.only(bottom: bottomPad)),
            ],
          ),
        ),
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

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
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
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: skin.textTertiary,
                  letterSpacing: 0.6,
                ),
              ),
              const Spacer(),
              Text(
                wordCount != null
                    ? loc.genWordCount(wordCount)
                    : loc.genCharCount(password.length),
                style: TextStyle(
                  fontSize: 12,
                  color: skin.textTertiary,
                  fontFamily: kMonoFamily,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SelectableText.rich(
            TextSpan(
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
                fontFamily: kMonoFamily,
                color: skin.textPrimary,
                height: 1.35,
              ),
              children: _colorize(skin, password.isEmpty ? '—' : password),
            ),
          ),
          const SizedBox(height: 14),
          _StrengthBlock(password: password, strength: strength),
          const SizedBox(height: 16),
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

  /// 数字用 warning（橙）、符号用 success（绿）区分，字母用主文字色
  static List<TextSpan> _colorize(AppSkin skin, String s) {
    return s.split('').map((ch) {
      final code = ch.codeUnitAt(0);
      final isDigit = code >= 0x30 && code <= 0x39;
      final isLetter =
          (code >= 0x41 && code <= 0x5A) || (code >= 0x61 && code <= 0x7A);
      Color c = skin.textPrimary;
      if (isDigit) {
        c = skin.warning;
      } else if (!isLetter && ch.trim().isNotEmpty) {
        c = skin.success;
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
    final skin = context.skin;
    final (strengthLabel, filledBars) = switch (strength) {
      PasswordStrength.weak => (loc.authSetupStrengthWeak, 1),
      PasswordStrength.fair => (loc.authSetupStrengthFair, 2),
      PasswordStrength.strong => (loc.authSetupStrengthStrong, 4),
      PasswordStrength.veryStrong => (loc.authSetupStrengthVeryStrong, 5),
    };
    final color = strength == PasswordStrength.weak
        ? skin.warning
        : (strength == PasswordStrength.fair
            ? skin.textSecondary
            : skin.success);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              loc.genStrengthLabel,
              style: TextStyle(fontSize: 12, color: skin.textSecondary),
            ),
            const Spacer(),
            Text(
              strengthLabel,
              style: TextStyle(
                fontSize: 12,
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
                  color: i < filledBars ? skin.textPrimary : skin.fillStrong,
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
          style: TextStyle(
            fontSize: 12,
            color: skin.textTertiary,
            fontFamily: kMonoFamily,
            fontFeatures: const [FontFeature.tabularFigures()],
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
    final skin = context.skin;
    // 选中的那格：药丸底色叠在页面底色上，接近不透明的浅色
    final selectedFill = Color.alphaBlend(skin.surfacePill, skin.bgTop);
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
          color: skin.fillSubtle,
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
                    color: selected ? selectedFill : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: skin.surfaceShadow,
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
                        color: selected ? skin.textPrimary : skin.textSecondary,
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
            label: loc.genLength,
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
  final String label;
  final int value;
  final int min;
  final int max;
  final bool isLast;
  final ValueChanged<int> onChanged;
  const _LengthRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    this.isLast = false,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: isLast
          ? null
          : BoxDecoration(
              border: Border(
                bottom: BorderSide(color: context.skin.divider, width: 0.5),
              ),
            ),
      // 左右 16，和同卡片里的 GlassRow 对齐
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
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

// ── Passphrase 选项卡 ─────────────────────────────────────────────────

class _PassphraseOptionsCard extends StatelessWidget {
  final PassphraseOptions opts;
  final ValueChanged<PassphraseOptions> onChange;

  const _PassphraseOptionsCard({required this.opts, required this.onChange});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final separators = [
      ('-', loc.genSepHyphen),
      ('_', loc.genSepUnderscore),
      ('.', loc.genSepDot),
      (' ', loc.genSepSpace),
    ];

    return GlassCard(
      // 撑满卡片宽度：默认居中的话，分隔符这块比卡片窄，会整块缩到中间
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _LengthRow(
            label: loc.genWords,
            value: opts.wordCount,
            min: generatorMinWords,
            max: generatorMaxWords,
            onChanged: (v) => onChange(opts.copyWith(wordCount: v)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 和上面“单词数量”的标签同一个样式
                Text(
                  loc.genSeparatorLabel.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: skin.textTertiary,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 8),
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
                          color: selected ? skin.accent : skin.fillSubtle,
                          borderRadius: BorderRadius.circular(kPillRadius),
                          border: selected
                              ? null
                              : Border.all(
                                  color: skin.divider,
                                  width: 0.5,
                                ),
                        ),
                        child: Text(
                          sep.$2,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: selected ? skin.onAccent : skin.textPrimary,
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
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: context.skin.divider, width: 0.5),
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
    final skin = context.skin;
    return Container(
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(color: skin.divider, width: 0.5),
              ),
      ),
      // 左 16 和下面「清空历史」的 GlassRow 对齐；右边是图标按钮自带的留白
      padding: const EdgeInsets.fromLTRB(16, 9, 8, 9),
      child: Row(
        children: [
          Expanded(
            child: Text(
              password,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: skin.textPrimary,
                fontFamily: kMonoFamily,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.content_copy_rounded, size: 16),
            color: skin.textSecondary,
            visualDensity: VisualDensity.compact,
            tooltip: loc.commonCopy,
            onPressed: onCopy,
          ),
          IconButton(
            icon: const Icon(Icons.arrow_upward_rounded, size: 16),
            color: skin.textSecondary,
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

/// 主按钮和刷新按钮的高度（刷新是同高的正方形）
const double _kActionHeight = 44;

/// 「复制」：占满刷新按钮左边的整行，强调色底
class _ActionPrimary extends StatelessWidget {
  final bool enabled;
  final VoidCallback? onTap;
  const _ActionPrimary({required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(12),
            child: Ink(
              height: _kActionHeight,
              decoration: BoxDecoration(
                color: skin.accent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.content_copy_rounded,
                      size: 16,
                      color: skin.onAccent,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        loc.commonCopy,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: skin.onAccent,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 「刷新」：主按钮右侧的方形次要按钮
class _ActionSecondary extends StatelessWidget {
  final VoidCallback onTap;
  const _ActionSecondary({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return Semantics(
      button: true,
      label: loc.vaultA11yRefresh,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            width: _kActionHeight,
            height: _kActionHeight,
            decoration: BoxDecoration(
              color: skin.fillSubtle,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: skin.surfaceBorder, width: 0.5),
            ),
            child: Icon(
              Icons.refresh_rounded,
              size: 20,
              color: skin.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
