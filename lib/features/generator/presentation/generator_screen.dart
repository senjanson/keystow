import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/password_generator.dart';
import '../../../core/security/clipboard_service.dart';
import '../../../core/theme/colors.dart';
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
      appBar: AppBar(
        title: const Text('密码生成器'),
        actions: [
          if (history.isNotEmpty)
            IconButton(
              icon: Icon(_showHistory ? Icons.history_toggle_off : Icons.history),
              tooltip: '生成历史',
              onPressed: () => setState(() => _showHistory = !_showHistory),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 模式切换
          SegmentedButton<_GenMode>(
            segments: const [
              ButtonSegment(value: _GenMode.random, label: Text('随机密码'), icon: Icon(Icons.shuffle)),
              ButtonSegment(value: _GenMode.passphrase, label: Text('助记词'), icon: Icon(Icons.text_fields)),
            ],
            selected: {mode},
            onSelectionChanged: (set) {
              ref.read(_modeProvider.notifier).state = set.first;
              _generate();
            },
          ),
          const SizedBox(height: 16),

          // 生成的密码展示
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(
                  password.isEmpty ? '点击生成' : password,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: mode == _GenMode.passphrase ? 16 : 18,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _StrengthBadge(strength),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.copy),
                      tooltip: '复制',
                      onPressed: password.isEmpty ? null : () => _copy(password),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      tooltip: '重新生成',
                      onPressed: _generate,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 随机密码选项
          if (mode == _GenMode.random) ...[
            _SectionHeader('长度：${opts.length}'),
            Slider(
              value: opts.length.toDouble(),
              min: 4,
              max: 64,
              divisions: 60,
              label: opts.length.toString(),
              onChanged: (v) {
                ref.read(_optionsProvider.notifier).state =
                    opts.copyWith(length: v.round());
                _generate();
              },
            ),
            const SizedBox(height: 16),
            _SectionHeader('字符类型'),
            _OptionTile(
              title: '大写字母 (A-Z)',
              value: opts.useUppercase,
              onChanged: (v) {
                if (!v && !opts.useLowercase && !opts.useDigits && !opts.useSymbols) return;
                ref.read(_optionsProvider.notifier).state = opts.copyWith(useUppercase: v);
                _generate();
              },
            ),
            _OptionTile(
              title: '小写字母 (a-z)',
              value: opts.useLowercase,
              onChanged: (v) {
                if (!v && !opts.useUppercase && !opts.useDigits && !opts.useSymbols) return;
                ref.read(_optionsProvider.notifier).state = opts.copyWith(useLowercase: v);
                _generate();
              },
            ),
            _OptionTile(
              title: '数字 (0-9)',
              value: opts.useDigits,
              onChanged: (v) {
                if (!v && !opts.useUppercase && !opts.useLowercase && !opts.useSymbols) return;
                ref.read(_optionsProvider.notifier).state = opts.copyWith(useDigits: v);
                _generate();
              },
            ),
            _OptionTile(
              title: '符号 (!@#\$...)',
              value: opts.useSymbols,
              onChanged: (v) {
                if (!v && !opts.useUppercase && !opts.useLowercase && !opts.useDigits) return;
                ref.read(_optionsProvider.notifier).state = opts.copyWith(useSymbols: v);
                _generate();
              },
            ),
          ],

          // Passphrase 选项
          if (mode == _GenMode.passphrase) ...[
            _SectionHeader('单词数量：${ppOpts.wordCount}'),
            Slider(
              value: ppOpts.wordCount.toDouble(),
              min: 3,
              max: 6,
              divisions: 3,
              label: ppOpts.wordCount.toString(),
              onChanged: (v) {
                ref.read(_passphraseOptionsProvider.notifier).state =
                    ppOpts.copyWith(wordCount: v.round());
                _generate();
              },
            ),
            const SizedBox(height: 16),
            _SectionHeader('分隔符'),
            _SeparatorSelector(
              value: ppOpts.separator,
              onChanged: (s) {
                ref.read(_passphraseOptionsProvider.notifier).state =
                    ppOpts.copyWith(separator: s);
                _generate();
              },
            ),
          ],

          // 历史记录
          if (_showHistory && history.isNotEmpty) ...[
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _SectionHeader('最近生成')),
                TextButton(
                  onPressed: () async {
                    await ref.read(generatorHistoryProvider.notifier).clear();
                    if (mounted) setState(() => _showHistory = false);
                  },
                  child: const Text('清空'),
                ),
              ],
            ),
            ...history.map(
              (p) => _HistoryTile(
                password: p,
                onCopy: () => _copy(p),
                onUse: () {
                  ref.read(_generatedPasswordProvider.notifier).state = p;
                  setState(() => _showHistory = false);
                },
              ),
            ),
          ],

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ── 分隔符选择 ────────────────────────────────────────────────────────────────

class _SeparatorSelector extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const _SeparatorSelector({required this.value, required this.onChanged});

  static const _options = [
    ('-', '连字符 -'),
    ('_', '下划线 _'),
    ('.', '点 .'),
    (' ', '空格'),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: _options
          .map(
            (opt) => ChoiceChip(
              label: Text(opt.$2),
              selected: value == opt.$1,
              onSelected: (_) => onChanged(opt.$1),
            ),
          )
          .toList(),
    );
  }
}

// ── 历史条目 ──────────────────────────────────────────────────────────────────

class _HistoryTile extends StatelessWidget {
  final String password;
  final VoidCallback onCopy;
  final VoidCallback onUse;

  const _HistoryTile({
    required this.password,
    required this.onCopy,
    required this.onUse,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(
        password,
        style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.copy, size: 18),
            tooltip: '复制',
            onPressed: onCopy,
          ),
          IconButton(
            icon: const Icon(Icons.arrow_upward, size: 18),
            tooltip: '使用此密码',
            onPressed: onUse,
          ),
        ],
      ),
    );
  }
}

// ── 通用组件 ──────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          title,
          style: Theme.of(context)
              .textTheme
              .labelLarge
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
      );
}

class _OptionTile extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _OptionTile({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => SwitchListTile(
        title: Text(title),
        value: value,
        onChanged: onChanged,
        contentPadding: EdgeInsets.zero,
        dense: true,
      );
}

class _StrengthBadge extends StatelessWidget {
  final PasswordStrength strength;
  const _StrengthBadge(this.strength);

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (strength) {
      PasswordStrength.weak => ('弱', AppColors.strengthWeak),
      PasswordStrength.fair => ('一般', AppColors.strengthFair),
      PasswordStrength.strong => ('强', AppColors.strengthStrong),
      PasswordStrength.veryStrong => ('非常强', AppColors.strengthVeryStrong),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }
}
