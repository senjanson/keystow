import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/layout/duo_cover.dart';
import '../../../core/layout/duo_layout.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/storage/vault_data_directory.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/keys/key_art.dart';
import '../../../core/theme/screen_adapter.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'widgets/fade_bottom.dart';

/// 锁屏「忘记主密码？」的说明页（B4）：无法找回、可以抹掉数据后从备份恢复、
/// 备份也需要当时的主密码。只是说明，不在这里抹掉任何数据。
///
/// 电脑上卸载不会清数据，改成教用户给数据文件夹改名，并给出它的位置。
class ForgotMasterPasswordScreen extends StatelessWidget {
  const ForgotMasterPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final colors = _ForgotColors.of(context.skin.brightness);
    final padding = MediaQuery.paddingOf(context);
    final duo = DuoLayout.of(context);
    if (duo.isBook || duo.form == DuoForm.closedWide) {
      return _buildSpread(context, duo, colors);
    }
    return Scaffold(
      backgroundColor: colors.ground,
      body: Padding(
        // 合上竖放时右边是状态栏那一条，普通手机上是 0
        padding: EdgeInsets.only(left: padding.left, right: padding.right),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: duo.isTall ? 608 : 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: FadeBottom(
                    color: colors.ground,
                    child: ListView(
                      padding: EdgeInsets.only(
                        top: math.max(padding.top - 2, 8),
                        bottom: FadeBottom.height,
                      ),
                      children: [
                        _Header(
                          colors: colors,
                          height: switch (duo.form) {
                            DuoForm.closed => 190,
                            DuoForm.tall => 300,
                            _ => 246,
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Semantics(
                                header: true,
                                child: FitTitle(
                                  loc.lockForgotTitle,
                                  maxLines: 3,
                                  style: context.appTitle(
                                    40,
                                    color: colors.ink,
                                    height: 46 / 40,
                                    letterSpacing: -1,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              ..._sections(loc, colors),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    8,
                    24,
                    math.max(16, padding.bottom),
                  ),
                  child: _backButton(context, colors),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static List<Widget> _sections(
    AppLocalizations loc,
    _ForgotColors colors, {
    double titleSize = 17,
  }) =>
      [
        for (final (title, body, extra) in [
          (
            loc.lockForgotNoRecoveryTitle,
            [
              loc.lockForgotNoRecoveryBody,
              if (BiometricService.isSupported)
                loc.lockForgotBiometricBody(loc.settingsExportJson),
            ],
            null,
          ),
          if (ScreenAdapter.isDesktop)
            (
              loc.lockForgotDesktopTitle,
              [loc.lockForgotDesktopBody],
              _DataFolder(colors: colors),
            )
          else
            (
              loc.lockForgotRestoreTitle,
              [
                loc.lockForgotRestoreBody,
                if (defaultTargetPlatform == TargetPlatform.iOS)
                  loc.lockForgotRestoreIosBody,
              ],
              null,
            ),
          (loc.lockForgotBackupTitle, [loc.lockForgotBackupBody], null),
        ])
          _Section(
            colors: colors,
            title: title,
            body: body,
            extra: extra,
            titleSize: titleSize,
          ),
      ];

  static Widget _backButton(BuildContext context, _ForgotColors colors) =>
      KeyButton(
        label: AppLocalizations.of(context).lockForgotBack,
        minHeight: 58,
        fill: colors.button,
        foreground: colors.onButton,
        onPressed: () => Navigator.of(context).pop(),
      );

  /// iPhone Duo 横过来：一边是标题和锁孔，另一边是说明
  Widget _buildSpread(
    BuildContext context,
    DuoLayout duo,
    _ForgotColors colors,
  ) {
    final loc = AppLocalizations.of(context);
    final book = duo.isBook;
    // 展开后封面是整页色块，深色模式也用亮的那一套
    final cover = book ? _ForgotColors._light : colors;
    final start = DuoCover(
      ink: cover.ink,
      title: loc.lockForgotTitle,
      titleSize: book ? 52 : 32,
      onBack: () => Navigator.of(context).pop(),
      art: ExcludeSemantics(
        child: CustomPaint(
          size: Size.infinite,
          painter: _HeaderPainter(
            colors: cover,
            mirrored: Directionality.of(context) == TextDirection.rtl,
            fit: true,
          ),
        ),
      ),
      footer: _backButton(context, cover),
    );
    final end = Builder(
      builder: (context) {
        final padding = MediaQuery.paddingOf(context);
        return ListView(
          padding: EdgeInsets.fromLTRB(
            padding.left + (book ? 32 : 8),
            padding.top + (book ? 52 : 4),
            padding.right + (book ? 20 : 24),
            padding.bottom + 16,
          ),
          children: _sections(loc, colors, titleSize: book ? 20 : 17),
        );
      },
    );
    return Scaffold(
      backgroundColor: colors.ground,
      body: book
          ? DuoCoverSpread(ground: cover.ground, cover: start, content: end)
          : DuoSideBySide(start: start, end: end),
    );
  }
}

/// 这一页整屏蓝色，用不了通用皮肤里给浅底配的颜色。
class _ForgotColors {
  final Color ground;
  final Color ink;
  final Color sub;
  final Color key;
  final Color keyShade;
  final Color keyhole;
  final Color button;
  final Color onButton;

  const _ForgotColors({
    required this.ground,
    required this.ink,
    required this.sub,
    required this.key,
    required this.keyShade,
    required this.keyhole,
    required this.button,
    required this.onButton,
  });

  TextStyle get bodyStyle => TextStyle(
        fontSize: 14,
        height: 1.5,
        fontWeight: FontWeight.w500,
        color: sub,
      );

  static _ForgotColors of(Brightness b) =>
      b == Brightness.dark ? _dark : _light;

  static const _light = _ForgotColors(
    ground: Color(0xFFBFD8FF),
    ink: Color(0xFF0A2147),
    sub: Color(0xFF33507F),
    key: Color(0xFF1D6CF0),
    keyShade: Color(0xFF0D48B0),
    keyhole: Color(0xFF0A2147),
    button: Color(0xFF0A2147),
    onButton: Color(0xFFFFFFFF),
  );

  static const _dark = _ForgotColors(
    ground: Color(0xFF101A30),
    ink: Color(0xFFEAF1FF),
    sub: Color(0xFFA9BBDC),
    key: Color(0xFF7FB0FF),
    keyShade: Color(0xFF4D84DE),
    keyhole: Color(0xFF000000),
    button: Color(0xFFEAF1FF),
    onButton: Color(0xFF0A2147),
  );
}

/// 返回按钮和头图：一把插不进去的小钥匙和一个大锁孔。
class _Header extends StatelessWidget {
  final _ForgotColors colors;
  final double height;
  const _Header({required this.colors, this.height = 246});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          PositionedDirectional(
            top: 0,
            start: 0,
            end: 0,
            bottom: 0,
            child: ExcludeSemantics(
              child: CustomPaint(
                painter: _HeaderPainter(
                  colors: colors,
                  mirrored: Directionality.of(context) == TextDirection.rtl,
                  fit: height != 246,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: 0,
            start: kHPadding,
            child: GlassIconButton(
              icon: Icons.arrow_back_rounded,
              label: MaterialLocalizations.of(context).backButtonTooltip,
              onColor: colors.ink,
              onTap: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderPainter extends CustomPainter {
  final _ForgotColors colors;
  final bool mirrored;

  /// 按比例缩放到给的高度，锁孔仍靠行尾
  final bool fit;

  const _HeaderPainter({
    required this.colors,
    required this.mirrored,
    this.fit = false,
  });

  static final _shape = KeyShape.build(KeyBow.heart, 'fg');

  @override
  void paint(Canvas canvas, Size size) {
    if (mirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    if (fit) {
      final scale = math.min(size.width / 360, size.height / 240);
      if (size.height < 80) return;
      canvas.scale(scale);
      size = size / scale;
    }
    canvas.drawPath(
      keyholePath(size.width - 112, 60, 44),
      Paint()..color = colors.keyhole,
    );
    canvas
      ..translate(60, 154)
      ..rotate(-68 * math.pi / 180)
      ..scale(-.62, .62)
      ..drawPath(
        _shape.body.shift(const Offset(-8, 8)),
        Paint()..color = const Color(0x24000000),
      )
      ..drawPath(_shape.body, Paint()..color = colors.key)
      ..drawPath(_shape.shade, Paint()..color = colors.keyShade)
      ..clipPath(_shape.body)
      ..drawRect(
        const Rect.fromLTRB(-1.4, -90, 0, 260),
        Paint()..color = const Color(0x59FFFFFF),
      );
  }

  @override
  bool shouldRepaint(_HeaderPainter old) =>
      old.colors != colors || old.mirrored != mirrored || old.fit != fit;
}

class _Section extends StatelessWidget {
  final _ForgotColors colors;
  final String title;

  /// 一项一段
  final List<String> body;
  final Widget? extra;
  final double titleSize;

  const _Section({
    required this.colors,
    required this.title,
    required this.body,
    this.extra,
    this.titleSize = 17,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: colors.ink.withValues(alpha: .15),
            width: 1.5,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: context.appTitle(
                titleSize,
                color: colors.ink,
                height: 24 / 17,
              ),
            ),
          ),
          const SizedBox(height: 3),
          for (final (i, text) in body.indexed) ...[
            if (i > 0) const SizedBox(height: 8),
            Text(text, style: colors.bodyStyle),
          ],
          if (extra case final extra?) ...[const SizedBox(height: 8), extra],
        ],
      ),
    );
  }
}

/// 这台电脑上数据文件夹的位置，可以选中复制
class _DataFolder extends StatefulWidget {
  final _ForgotColors colors;
  const _DataFolder({required this.colors});

  @override
  State<_DataFolder> createState() => _DataFolderState();
}

class _DataFolderState extends State<_DataFolder> {
  String? _path;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final dir = await vaultDataDirectory();
      if (mounted) setState(() => _path = dir.path);
    } catch (e) {
      debugPrint('Locate data folder failed: ${e.runtimeType}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = _path;
    if (path == null) return const SizedBox.shrink();
    final style = widget.colors.bodyStyle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppLocalizations.of(context).lockForgotDesktopFolder,
          style: style.copyWith(
            fontWeight: FontWeight.w700,
            color: widget.colors.ink,
          ),
        ),
        SelectableText(
          path,
          textDirection: TextDirection.ltr,
          textAlign: Directionality.of(context) == TextDirection.rtl
              ? TextAlign.right
              : TextAlign.left,
          style: style.copyWith(color: widget.colors.ink),
        ),
      ],
    );
  }
}
