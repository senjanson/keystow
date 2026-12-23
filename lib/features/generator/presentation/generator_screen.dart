import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/password_generator.dart';
import '../../../core/security/clipboard_service.dart';
import '../../../core/theme/glass.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../providers/generator_providers.dart';
import 'widgets/generator_card.dart';
import 'widgets/generator_options.dart';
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
  final _historyKey = GlobalKey();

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

  void _toggleHistory() {
    setState(() => _showHistory = !_showHistory);
    if (!_showHistory) return;
    // 历史在选项下面，多半在屏幕外：不滚过去的话，点了按钮像没反应
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _historyKey.currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(
        target,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final password = ref.watch(_generatedPasswordProvider);
    final mode = ref.watch(_modeProvider);
    final opts = ref.watch(generatorOptionsProvider);
    final ppOpts = ref.watch(generatorPassphraseOptionsProvider);
    final pinLength = ref.watch(generatorPinLengthProvider);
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
                      label: loc.genA11yHistory,
                      onTap: _toggleHistory,
                    ),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: kHPadding),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GeneratorCard(
                        password: password,
                        look: switch (mode) {
                          _GenMode.random =>
                            GeneratorCardLook.random(opts.length),
                          _GenMode.passphrase =>
                            GeneratorCardLook.passphrase(ppOpts.wordCount),
                          _GenMode.pin => GeneratorCardLook.pin(pinLength),
                        },
                        onCopy: password.isEmpty ? null : () => _copy(password),
                        onRefresh: _generate,
                      ),
                      const SizedBox(height: 12),
                      KeySegmented<_GenMode>(
                        options: [
                          (_GenMode.random, loc.genModeRandom),
                          (_GenMode.passphrase, loc.genModePassphrase),
                          (_GenMode.pin, loc.genModePin),
                        ],
                        value: mode,
                        onChanged: (m) {
                          ref.read(_modeProvider.notifier).state = m;
                          _generate();
                        },
                      ),
                      const SizedBox(height: 10),
                      ...switch (mode) {
                        _GenMode.random => [
                            GeneratorLengthSlider(
                              label: loc.genLength,
                              value: opts.length,
                              min: generatorMinLength,
                              max: generatorMaxLength,
                              onChanged: (v) => ref
                                  .read(generatorOptionsProvider.notifier)
                                  .state = opts.copyWith(length: v),
                            ),
                            const SizedBox(height: 6),
                            GeneratorCharsetGrid(
                              opts: opts,
                              onChanged: (o) => ref
                                  .read(generatorOptionsProvider.notifier)
                                  .state = o,
                            ),
                          ],
                        _GenMode.passphrase => [
                            GeneratorLengthSlider(
                              label: loc.genWords,
                              value: ppOpts.wordCount,
                              min: generatorMinWords,
                              max: generatorMaxWords,
                              onChanged: (v) => ref
                                  .read(
                                    generatorPassphraseOptionsProvider.notifier,
                                  )
                                  .state = ppOpts.copyWith(wordCount: v),
                            ),
                            const SizedBox(height: 6),
                            GeneratorSeparatorGrid(
                              value: ppOpts.separator,
                              onChanged: (s) => ref
                                  .read(
                                    generatorPassphraseOptionsProvider.notifier,
                                  )
                                  .state = ppOpts.copyWith(separator: s),
                            ),
                          ],
                        _GenMode.pin => [
                            GeneratorLengthSlider(
                              label: loc.genLength,
                              value: pinLength,
                              min: generatorMinPinLength,
                              max: generatorMaxPinLength,
                              onChanged: (v) => ref
                                  .read(generatorPinLengthProvider.notifier)
                                  .state = v,
                            ),
                          ],
                      },
                    ],
                  ),
                ),
              ),
              if (_showHistory && history.isNotEmpty)
                SliverToBoxAdapter(
                  key: _historyKey,
                  child: _History(
                    history: history,
                    onCopy: _copy,
                    onUse: (p) {
                      ref.read(_generatedPasswordProvider.notifier).state = p;
                      setState(() => _showHistory = false);
                    },
                    onClear: () async {
                      await ref.read(generatorHistoryProvider.notifier).clear();
                      if (mounted) setState(() => _showHistory = false);
                    },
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

// ── 历史记录 ──────────────────────────────────────────────────────────

class _History extends StatelessWidget {
  final List<String> history;
  final void Function(String) onCopy;
  final void Function(String) onUse;
  final VoidCallback onClear;

  const _History({
    required this.history,
    required this.onCopy,
    required this.onUse,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassSectionTitle(label: loc.genHistoryTitle(history.length)),
        for (final (i, password) in history.indexed)
          _HistoryRow(
            password: password,
            isFirst: i == 0,
            onCopy: () => onCopy(password),
            onUse: () => onUse(password),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(kHPadding, 10, kHPadding, 0),
          child: KeyButton(
            label: loc.genClearHistory,
            style: KeyButtonStyle.quiet,
            leading: const Icon(Icons.delete_outline_rounded),
            onPressed: onClear,
          ),
        ),
      ],
    );
  }
}

class _HistoryRow extends StatelessWidget {
  final String password;
  final bool isFirst;
  final VoidCallback onCopy;
  final VoidCallback onUse;

  const _HistoryRow({
    required this.password,
    required this.isFirst,
    required this.onCopy,
    required this.onUse,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: kHPadding),
      constraints: const BoxConstraints(minHeight: 56),
      decoration: isFirst
          ? null
          : BoxDecoration(border: Border(top: BorderSide(color: skin.divider))),
      child: Row(
        children: [
          Expanded(
            child: Text(
              password,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.ltr,
              textAlign: Directionality.of(context) == TextDirection.rtl
                  ? TextAlign.right
                  : TextAlign.left,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: skin.textPrimary,
                fontFamily: kMonoFamily,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.content_copy_rounded, size: 19),
            color: skin.textPrimary,
            constraints: const BoxConstraints.tightFor(
              width: kMinTapTarget,
              height: kMinTapTarget,
            ),
            tooltip: loc.commonCopy,
            onPressed: onCopy,
          ),
          IconButton(
            icon: const Icon(Icons.arrow_upward_rounded, size: 21),
            color: skin.textPrimary,
            constraints: const BoxConstraints.tightFor(
              width: kMinTapTarget,
              height: kMinTapTarget,
            ),
            tooltip: loc.genUseTooltip,
            onPressed: onUse,
          ),
        ],
      ),
    );
  }
}
