import 'package:flutter/material.dart';
import 'package:flutter/services.dart'
    show LogicalKeyboardKey, SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/password_generator.dart';
import '../../../core/layout/desktop_keys.dart';
import '../../../core/layout/duo_layout.dart';
import '../../../core/security/clipboard_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/glass.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../vault/providers/vault_editor_provider.dart';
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

    final duo = DuoLayout.of(context);
    final skin = context.skin;
    final look = switch (mode) {
      _GenMode.random => GeneratorCardLook.random(opts.length),
      _GenMode.passphrase => GeneratorCardLook.passphrase(ppOpts.wordCount),
      _GenMode.pin => GeneratorCardLook.pin(pinLength),
    };
    final onCopy = password.isEmpty ? null : () => _copy(password);
    // 宽而矮的形态里四格排成一行，少占高度
    final columns = duo.isTall || duo.form == DuoForm.closedWide ? 4 : 2;

    final title = loc.genTitle;
    final titleActions = [
      // 电脑上历史一直显示在下面
      if (history.isNotEmpty && !duo.isDesktop)
        GlassIconButton(
          icon: _showHistory ? Icons.history_toggle_off : Icons.history,
          label: loc.genA11yHistory,
          onTap: _toggleHistory,
        ),
    ];
    final modeSwitch = KeySegmented<_GenMode>(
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
    );
    final slider = switch (mode) {
      _GenMode.random => GeneratorLengthSlider(
          label: loc.genLength,
          value: opts.length,
          min: generatorMinLength,
          max: generatorMaxLength,
          onChanged: (v) => ref.read(generatorOptionsProvider.notifier).state =
              opts.copyWith(length: v),
        ),
      _GenMode.passphrase => GeneratorLengthSlider(
          label: loc.genWords,
          value: ppOpts.wordCount,
          min: generatorMinWords,
          max: generatorMaxWords,
          onChanged: (v) => ref
              .read(generatorPassphraseOptionsProvider.notifier)
              .state = ppOpts.copyWith(wordCount: v),
        ),
      _GenMode.pin => GeneratorLengthSlider(
          label: loc.genLength,
          value: pinLength,
          min: generatorMinPinLength,
          max: generatorMaxPinLength,
          onChanged: (v) =>
              ref.read(generatorPinLengthProvider.notifier).state = v,
        ),
    };
    final grid = switch (mode) {
      _GenMode.random => GeneratorCharsetGrid(
          opts: opts,
          columns: columns,
          onChanged: (o) =>
              ref.read(generatorOptionsProvider.notifier).state = o,
        ),
      _GenMode.passphrase => GeneratorSeparatorGrid(
          value: ppOpts.separator,
          columns: columns,
          onChanged: (s) => ref
              .read(generatorPassphraseOptionsProvider.notifier)
              .state = ppOpts.copyWith(separator: s),
        ),
      _GenMode.pin => null,
    };
    final historyList = _showHistory && history.isNotEmpty
        ? _History(
            key: _historyKey,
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
          )
        : null;

    Widget actions({bool onGround = true}) => GeneratorActions(
          look: look,
          onCopy: onCopy,
          onRefresh: _generate,
          onGround: onGround,
          height: duo.isDesktop ? 64 : 58,
          onNewItem: duo.isDesktop && password.isNotEmpty
              ? () => startVaultEdit(context, ref, password: password)
              : null,
        );

    final Widget body;
    if (duo.isBook) {
      // 左页调选项，右页整页是结果
      body = BookPages(
        startColor: skin.bg,
        endColor: look.groundOf(context),
        start: Builder(
          builder: (context) => SafeArea(
            bottom: false,
            child: ListView(
              // 历史记录自带 20 的边距，加起来是 28。电脑上和密码库的标题对齐
              padding: EdgeInsetsDirectional.fromSTEB(
                duo.isDesktop ? 0 : 8,
                6,
                duo.isDesktop ? 0 : 8,
                MediaQuery.paddingOf(context).bottom + 16,
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: kHPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 44),
                        child: Row(
                          children: [
                            Expanded(
                              child: Semantics(
                                header: true,
                                child: FitTitle(
                                  title,
                                  style: context.appTitle(
                                    duo.isDesktop ? 32 : 36,
                                    color: skin.textPrimary,
                                    letterSpacing: -.5,
                                  ),
                                ),
                              ),
                            ),
                            for (final a in titleActions) ...[
                              const SizedBox(width: 8),
                              a,
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      modeSwitch,
                      const SizedBox(height: 30),
                      slider,
                      if (grid != null) ...[const SizedBox(height: 28), grid],
                    ],
                  ),
                ),
                if (duo.isDesktop && history.isNotEmpty)
                  _DesktopHistory(
                    history: history,
                    onCopy: _copy,
                    onClear: ref.read(generatorHistoryProvider.notifier).clear,
                  )
                else if (historyList != null)
                  historyList,
              ],
            ),
          ),
        ),
        end: GeneratorStage(
          desktop: duo.isDesktop,
          password: password,
          look: look,
          actions: actions(),
        ),
      );
    } else if (duo.isLaptop) {
      // 上半屏立着看结果，下半屏平放着操作
      body = LaptopPages(
        top: ColoredBox(
          color: look.groundOf(context),
          child: GeneratorStage(password: password, look: look, title: title),
        ),
        bottom: Builder(
          builder: (context) => ListView(
            padding: EdgeInsets.fromLTRB(
              8,
              18,
              8,
              MediaQuery.paddingOf(context).bottom + 16,
            ),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: kHPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(child: actions(onGround: false)),
                        for (final a in titleActions) ...[
                          const SizedBox(width: 8),
                          a,
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    modeSwitch,
                    const SizedBox(height: 10),
                    slider,
                    if (grid != null) ...[const SizedBox(height: 6), grid],
                  ],
                ),
              ),
              if (historyList != null) historyList,
            ],
          ),
        ),
      );
    } else {
      // paddingOf：MainShell 已经把底部导航的高度算进 padding.bottom
      final bottomPad = MediaQuery.paddingOf(context).bottom + 16;
      // 展开竖放的边距是 28，比手机多 8
      final extra = duo.isTall ? 8.0 : 0.0;
      body = SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            for (final sliver in <Widget>[
              GlassSliverLargeTitle(title: title, actions: titleActions),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: kHPadding),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GeneratorCard(
                        password: password,
                        look: look,
                        artHeight: switch (duo.form) {
                          DuoForm.closed => 84,
                          DuoForm.tall => 236,
                          _ => null,
                        },
                        onCopy: onCopy,
                        onRefresh: _generate,
                      ),
                      const SizedBox(height: 12),
                      modeSwitch,
                      const SizedBox(height: 10),
                      slider,
                      if (grid != null) ...[const SizedBox(height: 6), grid],
                    ],
                  ),
                ),
              ),
              if (historyList != null) SliverToBoxAdapter(child: historyList),
            ])
              extra > 0
                  ? SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: extra),
                      sliver: sliver,
                    )
                  : sliver,
            SliverPadding(padding: EdgeInsets.only(bottom: bottomPad)),
          ],
        ),
      );
    }

    final overlay = AppTheme.overlayStyleFor(skin);
    final onColor = duo.isBook || duo.isLaptop;
    final page = AnnotatedRegion<SystemUiOverlayStyle>(
      // 展开后状态栏压在结果的色块上，图标颜色跟色块深浅走
      value: onColor
          ? overlay.copyWith(
              statusBarIconBrightness:
                  look.palette.isDark ? Brightness.light : Brightness.dark,
              statusBarBrightness:
                  look.palette.isDark ? Brightness.dark : Brightness.light,
            )
          : overlay,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        body: GlassBackground(child: body),
      ),
    );
    return DesktopKeys(
      bindings: {
        desktopKey(LogicalKeyboardKey.keyC): () {
          if (onCopy == null || DesktopKeys.ownsCopy) return false;
          onCopy();
          return true;
        },
        desktopKey(LogicalKeyboardKey.keyR): () {
          _generate();
          return true;
        },
      },
      child: page,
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
    super.key,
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

/// 电脑左页下面一直显示的生成历史（界面稿 D11）
class _DesktopHistory extends StatelessWidget {
  final List<String> history;
  final void Function(String) onCopy;
  final VoidCallback onClear;

  const _DesktopHistory({
    required this.history,
    required this.onCopy,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding, 26, kHPadding, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  loc.genA11yHistory,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: skin.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GlassTapTarget(
                label: loc.genClearHistory,
                onTap: onClear,
                child: Container(
                  height: kMinTapTarget,
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    loc.genClearHistory,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: skin.textTertiary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          for (final password in history)
            _HistoryRow(
              password: password,
              isFirst: false,
              side: 0,
              onCopy: () => onCopy(password),
            ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  final String password;
  final bool isFirst;
  final double side;
  final VoidCallback onCopy;
  final VoidCallback? onUse;

  const _HistoryRow({
    required this.password,
    required this.isFirst,
    this.side = kHPadding,
    required this.onCopy,
    this.onUse,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: side),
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
          if (onUse != null)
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
