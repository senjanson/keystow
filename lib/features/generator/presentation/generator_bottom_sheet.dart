import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/password_generator.dart';
import '../../../core/theme/colors.dart';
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

  /// 弹出生成器底部弹窗，返回用户选择的密码（取消返回 null）
  static Future<String?> show(BuildContext context) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const GeneratorBottomSheet(),
    );
  }

  @override
  ConsumerState<GeneratorBottomSheet> createState() => _GeneratorBottomSheetState();
}

class _GeneratorBottomSheetState extends ConsumerState<GeneratorBottomSheet> {
  PasswordOptions _opts = const PasswordOptions();
  PassphraseOptions _ppOpts = const PassphraseOptions();
  _SheetMode _mode = _SheetMode.random;
  String _password = '';

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    final pwd = _mode == _SheetMode.random
        ? PasswordGenerator.generate(_opts)
        : PasswordGenerator.generatePassphrase(_ppOpts);
    setState(() => _password = pwd);
  }

  Future<void> _use() async {
    await ref.read(generatorHistoryProvider.notifier).add(_password);
    if (mounted) Navigator.of(context).pop(_password);
  }

  @override
  Widget build(BuildContext context) {
    final strength = PasswordGenerator.evaluate(_password);

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollCtrl) {
        return Column(
          children: [
            // 拖拽把手
            const _DragHandle(),

            // 滚动内容
            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                children: [
                  // 模式切换
                  SegmentedButton<_SheetMode>(
                    segments: const [
                      ButtonSegment(value: _SheetMode.random, label: Text('随机密码')),
                      ButtonSegment(value: _SheetMode.passphrase, label: Text('助记词')),
                    ],
                    selected: {_mode},
                    onSelectionChanged: (set) {
                      setState(() => _mode = set.first);
                      _refresh();
                    },
                  ),
                  const SizedBox(height: 16),

                  // 密码展示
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
                          _password.isEmpty ? '点击刷新' : _password,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 17,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _StrengthBadge(strength),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.refresh),
                              tooltip: '重新生成',
                              onPressed: _refresh,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 随机密码选项
                  if (_mode == _SheetMode.random) ...[
                    Text('长度：${_opts.length}',
                        style: Theme.of(context)
                            .textTheme
                            .labelLarge
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    Slider(
                      value: _opts.length.toDouble(),
                      min: 4,
                      max: 64,
                      divisions: 60,
                      label: _opts.length.toString(),
                      onChanged: (v) {
                        setState(() => _opts = _opts.copyWith(length: v.round()));
                        _refresh();
                      },
                    ),
                    _SheetSwitch(
                      title: '大写字母 (A-Z)',
                      value: _opts.useUppercase,
                      onChanged: (v) {
                        if (!v && !_opts.useLowercase && !_opts.useDigits && !_opts.useSymbols) return;
                        setState(() => _opts = _opts.copyWith(useUppercase: v));
                        _refresh();
                      },
                    ),
                    _SheetSwitch(
                      title: '小写字母 (a-z)',
                      value: _opts.useLowercase,
                      onChanged: (v) {
                        if (!v && !_opts.useUppercase && !_opts.useDigits && !_opts.useSymbols) return;
                        setState(() => _opts = _opts.copyWith(useLowercase: v));
                        _refresh();
                      },
                    ),
                    _SheetSwitch(
                      title: '数字 (0-9)',
                      value: _opts.useDigits,
                      onChanged: (v) {
                        if (!v && !_opts.useUppercase && !_opts.useLowercase && !_opts.useSymbols) return;
                        setState(() => _opts = _opts.copyWith(useDigits: v));
                        _refresh();
                      },
                    ),
                    _SheetSwitch(
                      title: '符号 (!@#\$...)',
                      value: _opts.useSymbols,
                      onChanged: (v) {
                        if (!v && !_opts.useUppercase && !_opts.useLowercase && !_opts.useDigits) return;
                        setState(() => _opts = _opts.copyWith(useSymbols: v));
                        _refresh();
                      },
                    ),
                  ],

                  // Passphrase 选项
                  if (_mode == _SheetMode.passphrase) ...[
                    Text('单词数量：${_ppOpts.wordCount}',
                        style: Theme.of(context)
                            .textTheme
                            .labelLarge
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    Slider(
                      value: _ppOpts.wordCount.toDouble(),
                      min: 3,
                      max: 6,
                      divisions: 3,
                      label: _ppOpts.wordCount.toString(),
                      onChanged: (v) {
                        setState(
                          () => _ppOpts = _ppOpts.copyWith(wordCount: v.round()),
                        );
                        _refresh();
                      },
                    ),
                    const SizedBox(height: 8),
                    Text('分隔符',
                        style: Theme.of(context)
                            .textTheme
                            .labelLarge
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ('-', '连字符 -'),
                        ('_', '下划线 _'),
                        ('.', '点 .'),
                        (' ', '空格'),
                      ]
                          .map(
                            (opt) => ChoiceChip(
                              label: Text(opt.$2),
                              selected: _ppOpts.separator == opt.$1,
                              onSelected: (_) {
                                setState(
                                  () => _ppOpts =
                                      _ppOpts.copyWith(separator: opt.$1),
                                );
                                _refresh();
                              },
                            ),
                          )
                          .toList(),
                    ),
                  ],

                  const SizedBox(height: 16),
                ],
              ),
            ),

            // 底部按钮
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _password.isEmpty ? null : _use,
                    icon: const Icon(Icons.check),
                    label: const Text('使用此密码'),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

enum _SheetMode { random, passphrase }

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 12),
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      );
}

class _SheetSwitch extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SheetSwitch({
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
