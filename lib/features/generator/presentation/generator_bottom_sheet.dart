import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/password_generator.dart';
import '../../../core/layout/duo_layout.dart';
import '../../../core/security/clipboard_service.dart';
import '../../../core/theme/glass.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../providers/generator_providers.dart';
import 'widgets/generator_card.dart';
import 'widgets/generator_options.dart';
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
      // Duo 上由 KeySheet 让开状态条，这里再让一次弹层会变得很窄
      useSafeArea: !DuoLayout.of(context).isDuo,
      backgroundColor: Colors.transparent,
      barrierColor: context.skin.scrim,
      elevation: 0,
      builder: (_) => const GeneratorBottomSheet(),
    );
  }

  @override
  ConsumerState<GeneratorBottomSheet> createState() =>
      _GeneratorBottomSheetState();
}

enum _Mode { password, passphrase, pin }

class _GeneratorBottomSheetState extends ConsumerState<GeneratorBottomSheet> {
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
    if (ok) _remember(history, copying);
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

  void _use() {
    // 已经在收起了：再关一次会关掉下面的编辑页
    if (ModalRoute.of(context)?.isCurrent == false) return;
    final used = _password;
    // 历史只是附带功能，放到后面写：等它的话，期间刷新、取消都还能点，拿回表单的
    // 就不是点“使用”时的那个，或者把下面的编辑页也关掉
    _remember(ref.read(generatorHistoryProvider.notifier), used);
    Navigator.of(context).pop(used);
  }

  static void _remember(GeneratorHistoryNotifier history, String password) =>
      unawaited(
        history.add(password).catchError((Object e) {
          debugPrint('Save generator history failed: ${e.runtimeType}');
        }),
      );

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final duo = DuoLayout.of(context);
    // 合上横放、半开的下半屏里弹层只有四百多高，钥匙和间距让出地方，
    // 不滚动也看得到结果和类型
    final short = duo.form == DuoForm.closedWide || duo.isLaptop;

    return KeySheet(
      padding: EdgeInsets.zero,
      child: SizedBox(
        // 高度固定，不随模式变：弹层贴着屏幕底部，高度一变，分段控件就从手指下面
        // 跑开。屏幕不够高时由外层压缩，中间那段滚动
        height: 734,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(22, 18, 22, short ? 4 : 10),
              child: Semantics(
                header: true,
                child: FitTitle(
                  loc.genSheetTitle,
                  style: context.appTitle(26, color: skin.textPrimary),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                children: [
                  GeneratorCard(
                    password: _password,
                    look: switch (_mode) {
                      _Mode.password => GeneratorCardLook.random(_opts.length),
                      _Mode.passphrase =>
                        GeneratorCardLook.passphrase(_ppOpts.wordCount),
                      _Mode.pin => GeneratorCardLook.pin(_pinLen),
                    },
                    compact: true,
                    artHeight: short ? 36 : null,
                    copied: _copied,
                    onRefresh: _refresh,
                    onCopy: _copy,
                  ),
                  SizedBox(height: short ? 8 : 12),
                  KeySegmented<_Mode>(
                    options: [
                      (_Mode.password, loc.genModePassword),
                      (_Mode.passphrase, loc.genModePassphrase),
                      (_Mode.pin, loc.genModePin),
                    ],
                    value: _mode,
                    onChanged: (m) {
                      setState(() => _mode = m);
                      _refresh();
                    },
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: _options(loc, skin),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
              child: Row(
                children: [
                  Expanded(
                    flex: 100,
                    child: KeyButton(
                      label: loc.commonCancel,
                      style: KeyButtonStyle.quiet,
                      fill: skin.isDark ? skin.fillStrong : null,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 135,
                    child: KeyButton(
                      label: loc.genUsePassword,
                      onPressed: _password.isEmpty ? null : _use,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _options(AppLocalizations loc, AppSkin skin) {
    final ring = skin.isDark ? skin.surface : skin.bg;
    return switch (_mode) {
      _Mode.password => [
          GeneratorLengthSlider(
            label: loc.genLength,
            value: _opts.length,
            min: generatorMinLength,
            max: generatorMaxLength,
            ringColor: ring,
            onChanged: (v) {
              setState(() => _opts = _opts.copyWith(length: v));
              _refresh();
            },
          ),
          const SizedBox(height: 6),
          GeneratorCharsetGrid(
            opts: _opts,
            onChanged: (o) {
              setState(() => _opts = o);
              _refresh();
            },
          ),
        ],
      _Mode.passphrase => [
          GeneratorLengthSlider(
            label: loc.genWords,
            value: _ppOpts.wordCount,
            min: generatorMinWords,
            max: generatorMaxWords,
            ringColor: ring,
            onChanged: (v) {
              setState(() => _ppOpts = _ppOpts.copyWith(wordCount: v));
              _refresh();
            },
          ),
          const SizedBox(height: 6),
          GeneratorSeparatorGrid(
            value: _ppOpts.separator,
            onChanged: (s) {
              setState(() => _ppOpts = _ppOpts.copyWith(separator: s));
              _refresh();
            },
          ),
        ],
      _Mode.pin => [
          GeneratorLengthSlider(
            label: loc.genLength,
            value: _pinLen,
            min: generatorMinPinLength,
            max: generatorMaxPinLength,
            ringColor: ring,
            onChanged: (v) {
              setState(() => _pinLen = v);
              _refresh();
            },
          ),
        ],
    };
  }
}
