import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/glass.dart';
import '../../../../core/theme/screen_adapter.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/sync_models.dart';
import '../mobile/sync_widgets.dart';
import '../sync_strings.dart';

/// 默认遮挡的字段，和条目详情一致。不认识的也遮住：可能是以后版本新增的 PIN 之类。
bool isSecretField(String key) =>
    !key.startsWith('custom:') &&
    !const {
      'title',
      'username',
      'urls',
      'notes',
      'cardholderName',
      'brand',
      'expMonth',
      'expYear',
      'firstName',
      'lastName',
      'email',
      'phone',
      'address',
      'icon',
    }.contains(key);

/// 字段名写成界面上的叫法。
String conflictFieldLabel(AppLocalizations loc, String key) {
  for (final prefix in const ['custom:', 'hidden:']) {
    if (key.startsWith(prefix)) return key.substring(prefix.length);
  }
  return switch (key) {
    'title' => loc.vaultEditFieldTitle,
    'username' => loc.vaultEditFieldUsername,
    'password' => loc.vaultEditFieldPassword,
    'urls' => loc.vaultDetailFieldWebsite,
    'notes' => loc.vaultEditFieldNote,
    'totp' => loc.vaultDetailTotpCode,
    'cardholderName' => loc.vaultEditFieldCardholder,
    'number' => loc.vaultEditFieldCardNumber,
    'brand' => loc.vaultEditFieldCardBrand,
    'expMonth' => loc.vaultEditFieldExpMonth,
    'expYear' => loc.vaultEditFieldExpYear,
    'cvv' => loc.vaultEditFieldCvv,
    'firstName' => loc.vaultEditFieldFirstName,
    'lastName' => loc.vaultEditFieldLastName,
    'email' => loc.vaultEditFieldEmail,
    'phone' => loc.vaultEditFieldPhone,
    'address' => loc.vaultEditFieldAddress,
    'category' => loc.vaultEditFieldCategory,
    'favorite' => loc.vaultEditFieldFavorite,
    'icon' => loc.catSectionIcon,
    _ => loc.syncDesktopConflictOtherField,
  };
}

/// 两份里出现过的字段，按同样的顺序各列一遍，好左右对照。
List<String> conflictKeys(ItemConflict conflict) => {
      for (final f in conflict.current.fields) f.key,
      for (final f in conflict.other.fields) f.key,
    }.toList();

/// 两份内容的对比和三种选择。
class ConflictCompare extends StatefulWidget {
  final ItemConflict conflict;
  final bool busy;
  final ValueChanged<ConflictChoice> onChoose;

  /// “两份都留”放在这里还是由页面固定在底部
  final bool showBoth;

  /// 换条目时要换 key，“已显示”的密码不能带到下一条
  ConflictCompare({
    required this.conflict,
    required this.busy,
    required this.onChoose,
    this.showBoth = true,
  }) : super(key: ValueKey(conflict.id));

  @override
  State<ConflictCompare> createState() => _ConflictCompareState();
}

class _ConflictCompareState extends State<ConflictCompare> {
  bool _show = false;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final conflict = widget.conflict;
    final keys = conflictKeys(conflict);
    final faint = TextStyle(
      fontSize: 14.5,
      height: 1.45,
      fontWeight: FontWeight.w600,
      color: skin.textTertiary,
    );
    final note = Text(
      keys.contains('password')
          ? loc.syncDesktopConflictNotePassword
          : loc.syncDesktopConflictNoteOther(loc.syncDesktopConflictBoth),
      textAlign: widget.showBoth ? TextAlign.start : TextAlign.center,
      style: faint.copyWith(fontSize: 13.5, fontWeight: FontWeight.w500),
    );

    return LayoutBuilder(builder: (context, c) {
      // 太窄时上下排
      final sideBySide = c.maxWidth >= 440;
      final cardWidth = sideBySide ? (c.maxWidth - 12) / 2 : c.maxWidth;
      Widget card(ConflictVersion version, {required bool current}) =>
          _VersionCard(
            version: version,
            current: current,
            keys: keys,
            show: _show,
            tall: sideBySide,
            width: cardWidth,
            onUse: widget.busy
                ? null
                : () => widget.onChoose(
                      current
                          ? ConflictChoice.keepCurrent
                          : ConflictChoice.useOther,
                    ),
          );
      final mine = card(conflict.current, current: true);
      final other = card(conflict.other, current: false);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(loc.syncDesktopConflictIntro, style: faint),
              ),
              if (keys.any(isSecretField)) ...[
                const SizedBox(width: 10),
                GlassIconButton(
                  icon: _show
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  label: _show ? loc.vaultA11yHide : loc.vaultA11yShow,
                  onTap: () => setState(() => _show = !_show),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          if (sideBySide)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: mine),
                  const SizedBox(width: 12),
                  Expanded(child: other),
                ],
              ),
            )
          else ...[
            mine,
            const SizedBox(height: 12),
            other,
          ],
          const SizedBox(height: 14),
          if (widget.showBoth)
            Row(
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: c.maxWidth * .5),
                  child: SyncSmallButton(
                    label: loc.syncDesktopConflictBoth,
                    onTap: widget.busy
                        ? null
                        : () => widget.onChoose(ConflictChoice.keepBoth),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(child: note),
              ],
            )
          else
            note,
        ],
      );
    });
  }
}

/// 其中一份：哪台设备、什么时候改的、不一样的字段、用它的按钮。
class _VersionCard extends StatelessWidget {
  final ConflictVersion version;
  final bool current;
  final List<String> keys;
  final bool show;

  /// 左右并排时按钮在卡底；上下排时在设备名那一行
  final bool tall;
  final double width;
  final VoidCallback? onUse;

  const _VersionCard({
    required this.version,
    required this.current,
    required this.keys,
    required this.show,
    required this.tall,
    required this.width,
    required this.onUse,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final platform = version.platform;
    final time = syncTimeText(context, version.updatedAt);
    final self = ScreenAdapter.isDesktop
        ? loc.syncDesktopThisComputer
        : loc.syncClipThisPhone;
    final when = current
        ? loc.syncDesktopConflictCurrent(time)
        : version.isSelf
            ? loc.syncJoin(time, self)
            : time;
    final values = {for (final f in version.fields) f.key: f.value};

    final header = Row(
      children: [
        if (platform != null) ...[
          DeviceChip(DeviceLook.of(platform), size: tall ? 36 : 42),
          const SizedBox(width: 11),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                version.deviceName ?? loc.syncUnnamedDevice,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.35,
                  fontWeight: FontWeight.w800,
                  color: skin.textPrimary,
                ),
              ),
              Text(
                when,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                  color: skin.textTertiary,
                ),
              ),
            ],
          ),
        ),
        if (!tall) ...[
          const SizedBox(width: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 130),
            child: SyncSmallButton(
              label: current
                  ? loc.syncDesktopConflictKeepShort
                  : loc.syncDesktopConflictUse,
              fill: current ? skin.strongFill : null,
              foreground: current ? skin.onStrongFill : null,
              onTap: onUse,
            ),
          ),
        ],
      ],
    );

    final fields = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        for (final key in keys)
          Padding(
            padding: const EdgeInsets.only(top: 11),
            child: Semantics(
              container: true,
              child: _FieldValue(
                label: conflictFieldLabel(loc, key),
                fieldKey: key,
                value: values[key] ?? '',
                show: show,
                width: width - 32,
              ),
            ),
          ),
      ],
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Container(
        constraints: BoxConstraints(minHeight: tall ? 330 : 0),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: skin.surface,
          borderRadius: BorderRadius.circular(24),
        ),
        foregroundDecoration: BoxDecoration(
          border: Border.all(
            color: current ? skin.textPrimary : skin.divider,
            width: current ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: !tall
            ? fields
            : Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  fields,
                  Padding(
                    padding: const EdgeInsets.only(top: 18),
                    child: KeyButton(
                      label: current
                          ? loc.syncDesktopConflictKeep
                          : loc.syncDesktopConflictUse,
                      style: current
                          ? KeyButtonStyle.strong
                          : KeyButtonStyle.quiet,
                      minHeight: 50,
                      onPressed: onUse,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _FieldValue extends StatelessWidget {
  final String label;
  final String fieldKey;
  final String value;
  final bool show;
  final double width;
  const _FieldValue({
    required this.label,
    required this.fieldKey,
    required this.value,
    required this.show,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final plain = TextStyle(
      fontSize: 16,
      height: 1.45,
      fontWeight: FontWeight.w600,
      color: skin.textPrimary,
    );
    final Widget content;
    if (value.isEmpty) {
      content = Text(
        loc.syncDesktopConflictEmpty,
        style: plain.copyWith(color: skin.textTertiary),
      );
    } else if (fieldKey == 'icon') {
      // 图标的值是内部编号，写出来看不懂
      content = Text(loc.syncDesktopConflictIconDiff, style: plain);
    } else if (isSecretField(fieldKey)) {
      const size = 20.0;
      final scaled = MediaQuery.textScalerOf(context).scale(size);
      // 等宽字体一个字约 0.6 个字号宽
      final perLine = math.max(6, (width / (scaled * .62)).floor());
      content = Text.rich(
        _secretSpan(skin, show ? _splitSecret(value, perLine) : _mask),
        semanticsLabel: show ? value : loc.vaultA11yHide,
        textDirection: TextDirection.ltr,
        textAlign: Directionality.of(context) == TextDirection.rtl
            ? TextAlign.right
            : TextAlign.left,
        style: TextStyle(
          fontFamily: kMonoFamily,
          fontSize: size,
          height: 1.4,
          fontWeight: FontWeight.w700,
          color: skin.textPrimary,
        ),
      );
    } else {
      content = Text(value, style: plain);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            height: 1.35,
            fontWeight: FontWeight.w600,
            color: skin.textTertiary,
          ),
        ),
        const SizedBox(height: 1),
        content,
      ],
    );
  }
}

// 下面三个和条目详情里的写法一样，那边是私有的

const String _mask = '••••••••••••';

/// 数字和符号各一种颜色，字母用主文字色。
TextSpan _secretSpan(AppSkin skin, String text) {
  final digit = RegExp(r'\d');
  final symbol = RegExp(r'[^\p{L}\p{M}\d\s•]', unicode: true);
  return TextSpan(
    children: [
      for (final ch in text.characters)
        TextSpan(
          text: ch,
          style: digit.hasMatch(ch)
              ? TextStyle(color: skin.passwordDigit)
              : symbol.hasMatch(ch)
                  ? TextStyle(color: skin.passwordSymbol)
                  : null,
        ),
    ],
  );
}

/// 折成长度相近的几行。自动折行会在连字符处断开，几行长短不一。
String _splitSecret(String text, int perLine) {
  final chars = text.characters.toList();
  if (chars.length <= perLine) return text;
  final lines = (chars.length / perLine).ceil();
  final per = (chars.length / lines).ceil();
  return [
    for (var i = 0; i < chars.length; i += per)
      chars.sublist(i, math.min(i + per, chars.length)).join(),
  ].join('\n');
}
