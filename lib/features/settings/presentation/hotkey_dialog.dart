import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/desktop/desktop_shell.dart';
import '../../../core/desktop/mac_desktop_shell.dart' show hotkeyLabel;
import '../../../core/theme/glass.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../l10n/generated/app_localizations.dart';

/// 换一个打开小窗的快捷键：弹窗开着时直接按键，按对了就保存并关闭。
Future<void> showHotkeyDialog(BuildContext context, DesktopShell shell) =>
    showDialog<void>(
      context: context,
      barrierColor: context.skin.scrim,
      builder: (_) => _HotkeyDialog(shell: shell),
    );

/// 按下的组合写成 `alt+meta+k` 的格式。只按了修饰键、没带修饰键或这个键不能用时返回 null。
String? hotkeyFrom(LogicalKeyboardKey key, Set<LogicalKeyboardKey> pressed) {
  final named = {
    LogicalKeyboardKey.space: 'space',
    LogicalKeyboardKey.enter: 'enter',
    LogicalKeyboardKey.tab: 'tab',
  };
  final label = key.keyLabel.toLowerCase();
  final name = named[key] ??
      (RegExp(r'^([a-z0-9]|f([1-9]|1[0-2]))$').hasMatch(label) ? label : null);
  if (name == null) return null;
  bool held(LogicalKeyboardKey left, LogicalKeyboardKey right) =>
      pressed.contains(left) || pressed.contains(right);
  final modifiers = [
    if (held(LogicalKeyboardKey.controlLeft, LogicalKeyboardKey.controlRight))
      'ctrl',
    if (held(LogicalKeyboardKey.altLeft, LogicalKeyboardKey.altRight)) 'alt',
    if (held(LogicalKeyboardKey.metaLeft, LogicalKeyboardKey.metaRight)) 'meta',
  ];
  // 只有 Shift 会抢走正常打字
  if (modifiers.isEmpty) return null;
  return [
    ...modifiers,
    if (held(LogicalKeyboardKey.shiftLeft, LogicalKeyboardKey.shiftRight))
      'shift',
    name,
  ].join('+');
}

class _HotkeyDialog extends StatefulWidget {
  final DesktopShell shell;
  const _HotkeyDialog({required this.shell});

  @override
  State<_HotkeyDialog> createState() => _HotkeyDialogState();
}

class _HotkeyDialogState extends State<_HotkeyDialog> {
  late String _hotkey = widget.shell.settings.value.hotkey;
  bool _taken = false;

  Future<void> _set(String value) async {
    final ok = await widget.shell.setHotkey(value);
    if (!mounted) return;
    if (ok) return Navigator.of(context).pop();
    setState(() {
      _hotkey = value;
      _taken = true;
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final hotkey = hotkeyFrom(
      event.logicalKey,
      HardwareKeyboard.instance.logicalKeysPressed,
    );
    if (hotkey == null) return KeyEventResult.ignored;
    _set(hotkey);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    const icon = GlassDialogIcon.info;
    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: GlassDialog(
        headerIconBg: icon.bgOf(skin),
        headerIconRadius: icon.radius,
        headerIcon: Icon(Icons.keyboard_rounded, size: 24, color: skin.accent),
        title: loc.desktopHotkey,
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc.desktopHotkeyPress,
              style: TextStyle(
                fontSize: 15,
                height: 1.45,
                fontWeight: FontWeight.w500,
                color: skin.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            HotkeyCaps(hotkey: _hotkey),
            if (_taken) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(
                  loc.desktopHotkeyTaken,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w700,
                    color: skin.accentText,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          GlassDialogAction(
            label: loc.desktopHotkeyClear,
            onPressed: () => _set(''),
          ),
          GlassDialogAction(
            label: loc.commonCancel,
            emphasized: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

/// 一排键帽，例如 ⌥ ⌘ K。没设置时写“未设置”。
class HotkeyCaps extends StatelessWidget {
  final String hotkey;
  const HotkeyCaps({super.key, required this.hotkey});

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    if (hotkey.isEmpty) {
      return Text(
        AppLocalizations.of(context).desktopHotkeyNone,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: skin.textTertiary,
        ),
      );
    }
    final key = hotkeyLabel(hotkey.split('+').last);
    final modifiers = hotkeyLabel(hotkey);
    return Semantics(
      label: modifiers,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        // 按键的顺序和键盘上一样，不随语言方向反过来
        textDirection: TextDirection.ltr,
        children: [
          for (final (i, cap) in [
            ...modifiers.substring(0, modifiers.length - key.length).characters,
            key,
          ].indexed) ...[
            if (i > 0) const SizedBox(width: 5),
            Container(
              constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
              padding: const EdgeInsets.symmetric(horizontal: 9),
              decoration: BoxDecoration(
                color: skin.fillSubtle,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  cap,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: skin.textPrimary,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
