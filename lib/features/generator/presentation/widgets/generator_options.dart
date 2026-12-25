import 'package:flutter/material.dart';

import '../../../../core/crypto/password_generator.dart';
import '../../../../core/theme/fit_label.dart';
import '../../../../core/theme/glass.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 随机密码用哪几类字符：两列方块，选中是黑底。至少留一类开着。
class GeneratorCharsetGrid extends StatelessWidget {
  final PasswordOptions opts;
  final ValueChanged<PasswordOptions> onChanged;

  /// 一行放几格：宽而矮的屏幕上四格排成一行
  final int columns;

  const GeneratorCharsetGrid({
    super.key,
    required this.opts,
    required this.onChanged,
    this.columns = 2,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final active = [
      opts.useUppercase,
      opts.useLowercase,
      opts.useDigits,
      opts.useSymbols,
    ].where((on) => on).length;
    _OptionTile tile(
      String sample,
      String label,
      bool on,
      PasswordOptions Function(bool) next,
    ) =>
        _OptionTile(
          sample: sample,
          label: label,
          selected: on,
          checkbox: true,
          // 最后一类不能关掉，不然没有字符可用
          onTap: on && active <= 1 ? null : () => onChanged(next(!on)),
        );
    return _Columns(
      count: columns,
      children: [
        tile('A–Z', loc.genUppercase, opts.useUppercase,
            (v) => opts.copyWith(useUppercase: v)),
        tile('a–z', loc.genLowercase, opts.useLowercase,
            (v) => opts.copyWith(useLowercase: v)),
        tile('0–9', loc.genDigits, opts.useDigits,
            (v) => opts.copyWith(useDigits: v)),
        tile('!@#\$', loc.genSymbols, opts.useSymbols,
            (v) => opts.copyWith(useSymbols: v)),
      ],
    );
  }
}

/// 助记词的分隔符，四选一。
class GeneratorSeparatorGrid extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final int columns;

  const GeneratorSeparatorGrid({
    super.key,
    required this.value,
    required this.onChanged,
    this.columns = 2,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: loc.genSeparatorLabel,
      child: _Columns(
        count: columns,
        children: [
          for (final (sep, label) in [
            ('-', loc.genSepHyphen),
            ('_', loc.genSepUnderscore),
            ('.', loc.genSepDot),
            (' ', loc.genSepSpace),
          ])
            _OptionTile(
              sample: 'a${sep}b',
              label: label,
              selected: value == sep,
              checkbox: false,
              onTap: () => onChanged(sep),
            ),
        ],
      ),
    );
  }
}

class _Columns extends StatelessWidget {
  final int count;
  final List<Widget> children;
  const _Columns({required this.count, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < children.length; i += count) ...[
          if (i > 0) const SizedBox(height: 8),
          // 一格文字折行时，同一行的两格一起长高
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = i; j < i + count; j++) ...[
                  if (j > i) const SizedBox(width: 8),
                  Expanded(child: children[j]),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String sample;
  final String label;
  final bool selected;

  /// 多选（字符类）还是单选（分隔符），只影响读屏
  final bool checkbox;
  final VoidCallback? onTap;

  const _OptionTile({
    required this.sample,
    required this.label,
    required this.selected,
    required this.checkbox,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final fg = selected ? skin.onStrongFill : skin.textPrimary;
    return Semantics(
      button: !checkbox,
      checked: checkbox ? selected : null,
      selected: checkbox ? null : selected,
      enabled: onTap != null,
      child: Material(
        color: selected
            ? skin.strongFill
            : skin.isDark
                ? skin.fillStrong
                : skin.fillSubtle,
        borderRadius: BorderRadius.circular(17),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 50),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            alignment: AlignmentDirectional.centerStart,
            child: Wrap(
              spacing: 9,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  sample,
                  textDirection: TextDirection.ltr,
                  style: context.userTitle(17, color: fg),
                ),
                // 字号调大后“Großbuchstaben”“Подчёркивание”一行放不下：整词缩小，
                // 不从中间拆开
                FitLabel(
                  label,
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                    color: fg,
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
