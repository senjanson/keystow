import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/fit_label.dart';
import '../../../../core/theme/glass.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../mobile/sync_widgets.dart';

/// 电脑上“设备”几页共用的小件。

/// 信息卡里内容离卡边的距离
const double kDesktopCardInset = 22;

/// Mac 的“隐私与安全性”里的一项。
enum MacPrivacy {
  localNetwork('Privacy_LocalNetwork'),
  pasteboard('Privacy_Pasteboard');

  final String anchor;
  const MacPrivacy(this.anchor);
}

/// 打开系统设置里对应的一项；系统不认识那一项时会停在“隐私与安全性”。
Future<void> openMacPrivacy(BuildContext context, MacPrivacy pane) async {
  var ok = false;
  try {
    ok = await launchUrl(
      Uri.parse(
        'x-apple.systempreferences:com.apple.preference.security?${pane.anchor}',
      ),
    );
  } catch (e) {
    debugPrint('Open system settings failed: ${e.runtimeType}');
  }
  if (ok || !context.mounted) return;
  showSyncSnack(context, AppLocalizations.of(context).syncOpenSettingsFailed);
}

/// 页头上的黑色小按钮。
class DesktopPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const DesktopPill({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Semantics(
      container: true,
      button: true,
      child: GlassPill(
        onTap: onTap,
        color: skin.strongFill,
        padding: const EdgeInsetsDirectional.only(start: 13, end: 18),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 21, color: skin.onStrongFill),
            const SizedBox(width: 6),
            Text(label, style: context.appTitle(16, color: skin.onStrongFill)),
          ],
        ),
      ),
    );
  }
}

/// 小标题，行尾可以带一句说明。
class DesktopSectionTitle extends StatelessWidget {
  final String text;
  final String? note;
  final EdgeInsetsGeometry padding;
  const DesktopSectionTitle(
    this.text, {
    super.key,
    this.note,
    this.padding = const EdgeInsetsDirectional.fromSTEB(16, 18, 20, 5),
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: padding,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: [
            Semantics(
              header: true,
              child: Text(
                text,
                style: context.appTitle(16, color: context.skin.textPrimary),
              ),
            ),
            if (note != null)
              Text(
                note!,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: context.skin.textTertiary,
                ),
              ),
          ],
        ),
      );
}

/// 左页的提醒：能点的行尾有箭头。
class DesktopNotice extends StatelessWidget {
  final IconData icon;
  final String? title;
  final String text;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry margin;

  const DesktopNotice({
    super.key,
    required this.icon,
    this.title,
    required this.text,
    this.onTap,
    this.margin = const EdgeInsetsDirectional.fromSTEB(16, 12, 20, 0),
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final ink = skin.onNoticeFill;
    return Padding(
      padding: margin,
      child: Semantics(
        container: true,
        button: onTap == null ? null : true,
        child: Material(
          color: skin.noticeFill,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(icon, size: 21, color: ink),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (title != null)
                          Text(
                            title!,
                            style: TextStyle(
                              fontSize: 15.5,
                              height: 1.4,
                              fontWeight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                        Text(
                          text,
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.45,
                            fontWeight: title == null
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onTap != null) ...[
                    const SizedBox(width: 6),
                    Icon(Icons.chevron_right_rounded, size: 21, color: ink),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 信息卡底部那一行：左边说明，右边按钮。
class DesktopFooter extends StatelessWidget {
  final String text;
  final String actionLabel;
  final Color? actionColor;
  final VoidCallback? onAction;
  const DesktopFooter({
    super.key,
    required this.text,
    required this.actionLabel,
    this.actionColor,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                height: 1.45,
                fontWeight: FontWeight.w500,
                color: context.skin.textTertiary,
              ),
            ),
          ),
          const SizedBox(width: 18),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: SyncSmallButton(
              label: actionLabel,
              foreground: actionColor,
              onTap: onAction,
            ),
          ),
        ],
      );
}

/// 圆圈数字加一句话。
class DesktopStep extends StatelessWidget {
  final int number;
  final String text;
  final DeviceLook look;
  const DesktopStep(this.number, this.text, {super.key, required this.look});

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: look.groundOf(context.skin),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              textScaler: TextScaler.noScaling,
              style: context.userTitle(15, color: look.palette.ink),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              // 窄窗口里放不下德语的长词时缩小，不从词中间断开
              child: FitTitle(
                text,
                shrink: 1,
                maxLines: 8,
                minScale: .7,
                style: TextStyle(
                  fontSize: 17,
                  height: 1.5,
                  fontWeight: FontWeight.w700,
                  color: context.skin.textPrimary,
                ),
              ),
            ),
          ),
        ],
      );
}

/// 次要动作：只有文字。
class DesktopTextButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const DesktopTextButton(
      {super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
        container: true,
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kMinTapTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: FitLabel(
                      label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: context.skin.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
