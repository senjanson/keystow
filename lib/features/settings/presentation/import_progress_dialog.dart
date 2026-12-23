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
  final skin = context.skin;
  final route = DialogRoute<void>(
    context: context,
    themes: InheritedTheme.capture(from: context, to: navigator.context),
    barrierDismissible: false,
    barrierColor: skin.scrim,
    builder: (ctx) => PopScope(
      canPop: false,
      child: GlassDialog(
        headerIconBg: GlassDialogIcon.info.bgOf(skin),
        headerIconRadius: GlassDialogIcon.info.radius,
        headerIcon: SizedBox.square(
          dimension: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: skin.textPrimary,
          ),
        ),
        title: loc.settingsImportProgress,
        body: Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 26),
          child: ValueListenableBuilder<(int, int)>(
            valueListenable: progress ?? ValueNotifier((0, 0)),
            builder: (_, p, __) {
              final (cur, tot) = p;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: LinearProgressIndicator(
                      value: tot > 0 ? cur / tot : null,
                      minHeight: 6,
                      backgroundColor: skin.fillStrong,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        skin.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tot > 0
                        ? loc.settingsImportProgressCount(cur, tot)
                        : loc.settingsImportAnalyzing,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: skin.textTertiary,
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
