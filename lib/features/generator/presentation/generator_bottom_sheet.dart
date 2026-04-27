import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/password_generator.dart';
import '../../../core/security/clipboard_service.dart';
import '../../../core/theme/glass.dart';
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
  PasswordOptions _opts = const PasswordOptions();
  PassphraseOptions _ppOpts = const PassphraseOptions();
  int _pinLen = 6;
  _Mode _mode = _Mode.password;
  String _password = '';

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    String pwd;
    switch (_mode) {
      case _Mode.password:
        pwd = PasswordGenerator.generate(_opts);
      case _Mode.passphrase:
        pwd = PasswordGenerator.generatePassphrase(_ppOpts);
      case _Mode.pin:
        pwd = PasswordGenerator.generate(
          PasswordOptions(
            length: _pinLen,
            useUppercase: false,
            useLowercase: false,
            useDigits: true,
            useSymbols: false,
          ),
        );
    }
    setState(() => _password = pwd);
  }

  Future<void> _use() async {
    await ref.read(generatorHistoryProvider.notifier).add(_password);
    if (mounted) Navigator.of(context).pop(_password);
  }

  @override
  Widget build(BuildContext context) {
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
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: GlassColors.ink60,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Column(
                          children: const [
                            Text(
                              'Generate',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: GlassColors.ink,
                              ),
                            ),
                            Text(
                              '生成密码',
                              style: TextStyle(
                                fontSize: 10,
                                color: GlassColors.ink40,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        _BlackPill(
                          label: 'Use',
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
                          onRefresh: _refresh,
                          onCopy: () =>
                              _copy(context, _password),
                        ),
                        const SizedBox(height: 10),
                        if (_mode == _Mode.password) ...[
                          _LengthCard(
                            label: 'Length',
                            cn: '长度',
                            value: _opts.length,
                            min: 8,
                            max: 48,
                            divisions: 40,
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
                            label: 'Words',
                            cn: '单词数',
                            value: _ppOpts.wordCount,
                            min: 3,
                            max: 6,
                            divisions: 3,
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
                            label: 'Length',
                            cn: '长度',
                            value: _pinLen,
                            min: 4,
                            max: 12,
                            divisions: 8,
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

Future<void> _copy(BuildContext context, String value) async {
  await ClipboardService.copyWithAutoClear(value);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已复制（30秒后自动清除）')),
    );
  }
}

// ── 输出卡：彩色字符 + 强度条 + 刷新/复制 ────────────────────────────

class _OutputCard extends StatelessWidget {
  final String password;
  final VoidCallback onRefresh;
  final VoidCallback onCopy;

  const _OutputCard({
    required this.password,
    required this.onRefresh,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final strength = password.isEmpty
        ? PasswordStrength.weak
        : PasswordGenerator.evaluate(password);
    final filled = switch (strength) {
      PasswordStrength.weak => 1,
      PasswordStrength.fair => 3,
      PasswordStrength.strong => 4,
      PasswordStrength.veryStrong => 5,
    };
    final (label, cn, color) = switch (strength) {
      PasswordStrength.weak => ('Weak', '弱', GlassColors.warn),
      PasswordStrength.fair => ('Fair', '一般', Color(0xFFCB8C40)),
      PasswordStrength.strong => ('Strong', '强', GlassColors.ok),
      PasswordStrength.veryStrong => ('Very strong', '非常强', GlassColors.ok),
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
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                cn,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: GlassColors.ink35,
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
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.content_copy_rounded,
                      size: 16, color: GlassColors.ink55),
                ),
              ),
            ],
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
    const items = <(_Mode, String, String)>[
      (_Mode.password, 'Password', '密码'),
      (_Mode.passphrase, 'Passphrase', '短语'),
      (_Mode.pin, 'PIN', '数字码'),
    ];
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: GlassColors.ink06,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          for (final (m, en, cn) in items)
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
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          en,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: value == m
                                ? GlassColors.ink
                                : GlassColors.ink55,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          cn,
                          style: const TextStyle(
                            fontSize: 10,
                            color: GlassColors.ink35,
                          ),
                        ),
                      ],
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
  final String cn;
  final int value;
  final int min;
  final int max;
  final int divisions;
  final ValueChanged<int> onChanged;

  const _LengthCard({
    required this.label,
    required this.cn,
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
              const SizedBox(width: 6),
              Text(
                cn,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: GlassColors.ink30,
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kHPadding),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _OptionTile(
                  symbol: 'A–Z',
                  cn: '大写',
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
                  cn: '小写',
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
                  cn: '数字',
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
                  cn: '符号',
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
  final String cn;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _OptionTile({
    required this.symbol,
    required this.cn,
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
                  cn,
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

  static const _options = [
    ('-', '连字符'),
    ('_', '下划线'),
    ('.', '点'),
    (' ', '空格'),
  ];

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Text(
                'SEPARATOR',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: GlassColors.ink40,
                  letterSpacing: 0.6,
                ),
              ),
              SizedBox(width: 6),
              Text(
                '分隔符',
                style: TextStyle(fontSize: 10.5, color: GlassColors.ink30),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _options.map((opt) {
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
