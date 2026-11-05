import 'package:flutter/material.dart';

import '../../../core/theme/glass.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../l10n/generated/app_localizations.dart';

/// 显示不可关闭的导入进度框，返回关闭它的函数。[progress] 为 null 时显示不确定进度。
///
/// 要按 route 关闭，不能用 Navigator.pop：设置页在 ShellRoute 里，
/// Navigator.of(context) 拿到的是 shell 的导航器，而对话框在根导航器上；导入途中被
/// 锁定时，对话框可能已随页面一起移除，再 pop 就会弹掉别的页面。
VoidCallback showImportProgressDialog(
  BuildContext context,
  AppLocalizations loc, {
  ValueNotifier<(int, int)>? progress,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = DialogRoute<void>(
    context: context,
    themes: InheritedTheme.capture(from: context, to: navigator.context),
    barrierDismissible: false,
    barrierColor: const Color(0x52141416),
    builder: (ctx) => PopScope(
      canPop: false,
      child: GlassDialog(
        maxWidth: 280,
        radius: 20,
        headerIconBg: GlassDialogIcon.info.bg,
        headerIconRadius: GlassDialogIcon.info.radius,
        headerIcon: const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: GlassColors.ink,
          ),
        ),
        title: loc.settingsImportProgress,
        body: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 18),
          child: ValueListenableBuilder<(int, int)>(
            valueListenable: progress ?? ValueNotifier((0, 0)),
            builder: (_, p, __) {
              final (cur, tot) = p;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: LinearProgressIndicator(
                      value: tot > 0 ? cur / tot : null,
                      minHeight: 3,
                      backgroundColor: GlassColors.ink08,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        GlassColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tot > 0
                        ? loc.settingsImportProgressCount(cur, tot)
                        : loc.settingsImportAnalyzing,
                    style: const TextStyle(
                      fontSize: 12,
                      color: GlassColors.ink50,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        actions: const [],
      ),
    ),
  );
  navigator.push(route);
  return () {
    if (route.isActive) route.navigator?.removeRoute(route);
  };
}
