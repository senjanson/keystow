import 'package:flutter/material.dart';

import '../../../../core/security/privacy_shield.dart' show lockGround;
import '../../../../core/theme/glass.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'key_wall.dart';

/// 电脑上进密码库之前的画面（界面稿 D8、D9）：左边一面钥匙墙，右边是 [child]。
class DesktopEntry extends StatelessWidget {
  final Widget child;
  const DesktopEntry({super.key, required this.child});

  /// 右边内容最宽多少，窗口再宽也不拉长输入框
  static const double _maxWidth = 440;

  @override
  Widget build(BuildContext context) {
    final brightness = context.skin.brightness;
    return Scaffold(
      backgroundColor: lockGround(brightness),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 62,
            child: KeyWall(brightness: brightness, spec: KeyWallSpec.desktop),
          ),
          Expanded(
            flex: 46,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.fromSTEB(40, 24, 40, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxWidth),
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 第一次打开：从其他设备同步、新建、从备份恢复，三选一（界面稿 D8）。
class DesktopFirstRun extends StatelessWidget {
  final VoidCallback onSync;
  final VoidCallback onCreate;
  final VoidCallback onRestore;

  const DesktopFirstRun({
    super.key,
    required this.onSync,
    required this.onCreate,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final dark = context.skin.isDark;
    const night = Color(0xFF1E0A06);
    final ink = dark ? const Color(0xFFF6F4FA) : night;
    return DesktopEntry(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 品牌名，不翻译
          Text(
            'Keystow',
            style: context.appTitle(
              59,
              color: ink,
              height: 52 / 48,
              letterSpacing: -2,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            loc.desktopEntryHint,
            style: TextStyle(
              fontSize: 18,
              height: 1.55,
              fontWeight: FontWeight.w600,
              color: ink,
            ),
          ),
          const SizedBox(height: 30),
          KeyButton(
            label: loc.desktopEntryFromDevice,
            minHeight: 64,
            leading: const Icon(Icons.laptop_mac_rounded),
            fill: dark ? const Color(0xFFF2482B) : night,
            foreground: dark ? night : Colors.white,
            onPressed: onSync,
          ),
          const SizedBox(height: 11),
          KeyButton(
            label: loc.desktopEntryNew,
            minHeight: 64,
            fill: dark ? const Color(0xFF262331) : Colors.white,
            foreground: ink,
            onPressed: onCreate,
          ),
          const SizedBox(height: 11),
          DesktopHover(
            child: TextButton(
              onPressed: onRestore,
              style: TextButton.styleFrom(
                foregroundColor: ink,
                minimumSize: const Size(44, 50),
                textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              child: Text(
                loc.settingsRestoreFromBackup,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
