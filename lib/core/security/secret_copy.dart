import 'dart:async';

import 'package:flutter/material.dart';

import 'clipboard_service.dart';

/// 包住密码类输入框（或可选中的密码文字）：选中后用快捷键、应用菜单复制和剪切时改走
/// [ClipboardService]，带保密标记、到时清除。系统自己的复制两样都没有。
///
/// 长按、右键出来的菜单不走快捷键那条路，里面的输入框还要写上
/// `contextMenuBuilder: SecretCopy.menu`。内容遮着时系统本来就不让复制，不变。
class SecretCopy extends StatelessWidget {
  const SecretCopy({super.key, this.enabled = true, required this.child});

  /// 为 false 时和普通输入框一样。会变的话改这个，不要拿掉这一层：输入框会重建、丢光标
  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) => Actions(
        actions: {CopySelectionTextIntent: _CopySecretAction(enabled)},
        child: child,
      );

  /// 输入框的长按、右键菜单。外面没有 [SecretCopy] 或者没启用时就是系统默认的那个
  static Widget menu(BuildContext context, EditableTextState field) {
    final scope = field.context.findAncestorWidgetOfExactType<SecretCopy>();
    final secret = scope?.enabled ?? false;
    void copy() => _copy(field, SelectionChangedCause.toolbar, cut: false);
    void cut() => _copy(field, SelectionChangedCause.toolbar, cut: true);

    if (SystemContextMenu.isSupportedByField(field)) {
      final loc = WidgetsLocalizations.of(context);
      return SystemContextMenu.editableText(
        editableTextState: field,
        items: [
          for (final item in SystemContextMenu.getDefaultItems(field))
            switch (item) {
              IOSSystemContextMenuItemCopy() when secret =>
                IOSSystemContextMenuItemCustom(
                  title: loc.copyButtonLabel,
                  onPressed: copy,
                ),
              IOSSystemContextMenuItemCut() when secret =>
                IOSSystemContextMenuItemCustom(
                  title: loc.cutButtonLabel,
                  onPressed: cut,
                ),
              _ => item,
            },
        ],
      );
    }
    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: field.contextMenuAnchors,
      buttonItems: [
        for (final item in field.contextMenuButtonItems)
          switch (item.type) {
            ContextMenuButtonType.copy when secret =>
              item.copyWith(onPressed: copy),
            ContextMenuButtonType.cut when secret =>
              item.copyWith(onPressed: cut),
            _ => item,
          },
      ],
    );
  }

  /// 和 [EditableTextState.copySelection]、[EditableTextState.cutSelection] 一样，
  /// 只换了写剪贴板这一步
  static void _copy(
    EditableTextState field,
    SelectionChangedCause cause, {
    required bool cut,
  }) {
    final value = field.textEditingValue;
    final selection = value.selection;
    if (!selection.isValid || selection.isCollapsed) return;
    if (field.widget.obscureText || cut && field.widget.readOnly) return;

    unawaited(
      ClipboardService.copyWithAutoClear(selection.textInside(value.text))
          .then((_) {
        // 剪贴板里有东西了，菜单里要出现“粘贴”
        if (field.mounted) unawaited(field.clipboardStatus.update());
      }),
    );
    final toolbar = cause == SelectionChangedCause.toolbar;
    if (cut) {
      field.userUpdateTextEditingValue(value.replaced(selection, ''), cause);
      if (toolbar) field.hideToolbar();
      return;
    }
    if (!toolbar) return;
    field
      ..bringIntoView(selection.extent)
      ..hideToolbar(false);
    // Android 复制后取消选中
    if (Theme.of(field.context).platform == TargetPlatform.android) {
      field.userUpdateTextEditingValue(
        value.copyWith(
          selection: TextSelection.collapsed(offset: selection.end),
        ),
        cause,
      );
    }
  }
}

class _CopySecretAction extends Action<CopySelectionTextIntent> {
  _CopySecretAction(this.enabled);

  final bool enabled;

  @override
  Object? invoke(CopySelectionTextIntent intent) {
    // 快捷键和应用菜单都是对着有光标的输入框来的
    final field = enabled
        ? primaryFocus?.context?.findAncestorStateOfType<EditableTextState>()
        : null;
    if (field == null) return callingAction?.invoke(intent);
    SecretCopy._copy(field, intent.cause, cut: intent.collapseSelection);
    return null;
  }
}
