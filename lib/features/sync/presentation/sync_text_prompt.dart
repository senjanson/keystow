import 'package:flutter/material.dart';

import '../../../core/theme/glass.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../settings/presentation/settings_widgets.dart';

/// 弹窗里填一行字：改名、手动输入地址。
///
/// [onSubmit] 返回 null 表示成功，关掉弹窗；返回文字则显示在按钮上方，可以改了再试。
Future<void> showSyncTextPrompt(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String label,
  String initial = '',
  String? hint,
  String? note,
  required String confirmLabel,
  TextInputType? keyboardType,
  int? maxLength,
  required Future<String?> Function(String value) onSubmit,
}) =>
    showDialog<void>(
      context: context,
      barrierColor: context.skin.scrim,
      builder: (_) => _TextPrompt(
        icon: icon,
        title: title,
        label: label,
        initial: initial,
        hint: hint,
        note: note,
        confirmLabel: confirmLabel,
        keyboardType: keyboardType,
        maxLength: maxLength,
        onSubmit: onSubmit,
      ),
    );

class _TextPrompt extends StatefulWidget {
  final IconData icon;
  final String title;
  final String label;
  final String initial;
  final String? hint;
  final String? note;
  final String confirmLabel;
  final TextInputType? keyboardType;
  final int? maxLength;
  final Future<String?> Function(String value) onSubmit;

  const _TextPrompt({
    required this.icon,
    required this.title,
    required this.label,
    required this.initial,
    required this.hint,
    required this.note,
    required this.confirmLabel,
    required this.keyboardType,
    required this.maxLength,
    required this.onSubmit,
  });

  @override
  State<_TextPrompt> createState() => _TextPromptState();
}

class _TextPromptState extends State<_TextPrompt> {
  late final _text = TextEditingController.fromValue(
    TextEditingValue(
      text: widget.initial,
      // 打开就全选，直接打字就能换掉旧名字
      selection: TextSelection(
        baseOffset: 0,
        extentOffset: widget.initial.length,
      ),
    ),
  );
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _text.addListener(_changed);
  }

  void _changed() => setState(() {
        if (!_busy) _error = null;
      });

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final value = _text.text.trim();
    if (_busy || value.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.onSubmit(value);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return GlassDialog(
      headerIconBg: skin.fillSubtle,
      headerIcon: Icon(widget.icon, size: 22, color: skin.textPrimary),
      title: widget.title,
      subtitle: widget.note,
      body: Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 4),
        child: DialogFieldBox(
          label: widget.label,
          child: TextField(
            controller: _text,
            autofocus: true,
            autocorrect: false,
            keyboardType: widget.keyboardType,
            maxLength: widget.maxLength,
            onSubmitted: (_) => _submit(),
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: skin.textPrimary,
            ),
            decoration: InputDecoration(
              isDense: true,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              counterText: '',
              hintText: widget.hint,
              hintStyle: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: skin.isDark ? skin.textSecondary : skin.textTertiary,
              ),
            ),
          ),
        ),
      ),
      footer: _error == null ? null : DialogErrorText(_error!),
      actions: [
        GlassDialogAction(
          label: loc.commonCancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        GlassDialogAction(
          label: widget.confirmLabel,
          emphasized: true,
          onPressed: _busy || _text.text.trim().isEmpty ? null : _submit,
        ),
      ],
    );
  }
}
