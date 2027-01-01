import 'package:flutter/material.dart';

import '../../../core/layout/duo_cover.dart';
import '../../../core/theme/field_tap_target.dart';
import '../../../core/theme/glass.dart';

/// 设置、恢复相关页面共用的小控件。

/// 放在滚动列表里的 [DuoPageHeader]。
///
/// 列表会把一个子项里不冲突的读屏内容合并，返回按钮、标题和说明会读成一项，所以要
/// 各自分开。
class ScrollingPageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback onBack;

  const ScrollingPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) => Semantics(
        container: true,
        explicitChildNodes: true,
        child: DuoPageHeader(
          title: title,
          subtitle: subtitle,
          onBack: onBack,
        ),
      );
}

/// 一行设置：图标、标题（可带说明）、当前值、开关或箭头，直接铺在页面底色上。
///
/// 不用公用的 [GlassRow]：它按卡片内的边距排，当前值超过两行会截断。这里标题和当前值
/// 放不下一行时自动上下排，长译文和长路径都能看全。
class SettingsRow extends StatelessWidget {
  final IconData? icon;
  final String label;
  final double labelSize;
  final String? subtitle;

  /// 当前值
  final String? detail;

  /// 当前值是文件路径：从右往左的语言里也保持从左往右
  final bool detailIsPath;
  final Widget? trailing;

  /// 不为 null 时行尾是开关
  final bool? switchValue;
  final ValueChanged<bool>? onSwitch;

  /// 这台设备上用不了的开关，画淡一些。正在读、正在处理时不用，免得闪一下
  final bool switchUnavailable;

  /// 单选列表里用：选中的那行打勾。不是单选时传 null
  final bool? selected;
  final bool showChevron;
  final double inset;
  final VoidCallback? onTap;

  const SettingsRow({
    super.key,
    this.icon,
    required this.label,
    this.labelSize = 16,
    this.subtitle,
    this.detail,
    this.detailIsPath = false,
    this.trailing,
    this.switchValue,
    this.onSwitch,
    this.switchUnavailable = false,
    this.selected,
    this.showChevron = false,
    this.inset = kHPadding,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final row = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: subtitle == null ? 56 : 70),
          padding: EdgeInsets.symmetric(horizontal: inset, vertical: 10),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 22, color: skin.textPrimary),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 1,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: labelSize,
                            height: 1.35,
                            fontWeight: FontWeight.w700,
                            color: skin.textPrimary,
                          ),
                        ),
                        if (detail != null)
                          Text(
                            detail!,
                            textDirection:
                                detailIsPath ? TextDirection.ltr : null,
                            textAlign: rtl ? TextAlign.right : TextAlign.left,
                            style: TextStyle(
                              fontSize: 15,
                              height: 1.35,
                              fontWeight: FontWeight.w600,
                              color: skin.textTertiary,
                            ),
                          ),
                      ],
                    ),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Text(
                          subtitle!,
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.35,
                            fontWeight: FontWeight.w500,
                            color: skin.textTertiary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 12), trailing!],
              if (switchValue case final value?) ...[
                const SizedBox(width: 12),
                Semantics(
                  container: true,
                  toggled: value,
                  // 能用时由 GlassSwitch 自己写；两层都写会拆成两个焦点
                  enabled: onSwitch == null ? false : null,
                  // 整行也能点时开关单独读，要带上名字
                  label: onTap == null ? null : label,
                  child: Opacity(
                    opacity: switchUnavailable ? .4 : 1,
                    child: GlassSwitch(value: value, onChanged: onSwitch),
                  ),
                ),
              ],
              if (selected == true) ...[
                const SizedBox(width: 12),
                Icon(Icons.check_rounded, size: 22, color: skin.textPrimary),
              ],
              if (showChevron) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 22,
                  color: skin.textTertiary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
    // 只有开关能点的行，标题、说明和开关读成一项
    if (switchValue != null && onTap == null) return MergeSemantics(child: row);
    // 每行自成一项：不然没有点按的行会和旁边的标题、行混在一起读
    return Semantics(
      container: true,
      button: selected == null ? null : true,
      selected: selected,
      child: row,
    );
  }
}

/// 把几行排在一起，行间一条细线。
class SettingsRows extends StatelessWidget {
  final List<Widget> children;
  final double inset;

  const SettingsRows({
    super.key,
    required this.children,
    this.inset = kHPadding,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0)
            Container(
              height: 1,
              margin: EdgeInsets.symmetric(horizontal: inset),
              color: context.skin.divider,
            ),
          child,
        ],
      ],
    );
  }
}

/// 打开单选面板：标题不动，选项多时列表滚动。
Future<void> showSettingsChoiceSheet<T>({
  required BuildContext context,
  required String title,
  required List<(T, String)> options,
  required T current,
  required ValueChanged<T> onSelected,
}) =>
    showModalBottomSheet<void>(
      context: context,
      // 底部导航栏叠在页面上面，弹层要放到最外层才不会被它盖住
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      barrierColor: context.skin.scrim,
      elevation: 0,
      isScrollControlled: true,
      builder: (ctx) => KeySheet(
        padding: const EdgeInsets.fromLTRB(0, 22, 0, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 6),
              child: Semantics(
                header: true,
                child: FitTitle(
                  title,
                  style: ctx.appTitle(26, color: ctx.skin.textPrimary),
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                child: SettingsRows(
                  inset: 24,
                  children: [
                    for (final (value, label) in options)
                      SettingsRow(
                        label: label,
                        labelSize: 17,
                        inset: 24,
                        selected: value == current,
                        onTap: () {
                          onSelected(value);
                          Navigator.pop(ctx);
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

/// 弹窗里的浅底输入块：小标题在上，内容在下。
class DialogFieldBox extends StatelessWidget {
  final String label;
  final Widget child;
  final EdgeInsetsGeometry padding;

  const DialogFieldBox({
    super.key,
    required this.label,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(18, 11, 18, 11),
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return FieldTapTarget(
        child: Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: padding,
      decoration: BoxDecoration(
        // 深色弹窗的底色和 fillSubtle 几乎一样，用亮一档的
        color: skin.isDark ? skin.fillStrong : skin.fillSubtle,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              height: 1.3,
              fontWeight: FontWeight.w600,
              color: skin.isDark ? skin.textSecondary : skin.textTertiary,
            ),
          ),
          const SizedBox(height: 2),
          child,
        ],
      ),
    ));
  }
}

/// [DialogFieldBox] 里的密码输入框，始终隐藏内容、不进输入法词库。
class DialogPasswordField extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController controller;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;

  const DialogPasswordField({
    super.key,
    required this.label,
    this.hint,
    required this.controller,
    this.autofocus = false,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return DialogFieldBox(
      label: label,
      child: TextField(
        controller: controller,
        obscureText: true,
        autofillHints: null,
        autofocus: autofocus,
        autocorrect: false,
        enableSuggestions: false,
        onSubmitted: onSubmitted,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: skin.textPrimary,
          fontFamily: kMonoFamily,
        ),
        decoration: InputDecoration(
          isDense: true,
          filled: false,
          fillColor: Colors.transparent,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          contentPadding: EdgeInsets.zero,
          hintText: hint,
          hintStyle: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: skin.isDark ? skin.textSecondary : skin.textTertiary,
            fontFamily: context.uiFamily,
          ),
        ),
      ),
    );
  }
}

/// 弹窗按钮上方的错误提示。
class DialogErrorText extends StatelessWidget {
  final String text;
  const DialogErrorText(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          height: 1.4,
          fontWeight: FontWeight.w600,
          color: context.skin.danger,
        ),
      ),
    );
  }
}

/// 弹窗正文的样式，和 `showGlassConfirm` 的一致。
TextStyle dialogBodyStyle(AppSkin skin) => TextStyle(
      fontSize: 15,
      height: 1.5,
      fontWeight: FontWeight.w500,
      color: skin.textTertiary,
    );
