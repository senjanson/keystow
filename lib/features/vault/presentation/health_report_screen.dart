import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/duo_cover.dart';
import '../../../core/layout/duo_layout.dart';
import '../../../core/locale/user_error.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/keys/key_art.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/vault_item_model.dart';
import '../providers/password_health_provider.dart';
import 'widgets/vault_item_icon.dart';

// ── Screen ────────────────────────────────────────────────────────────────────

class HealthReportScreen extends ConsumerWidget {
  const HealthReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    void refresh() => ref.invalidate(passwordHealthReportProvider);

    return Scaffold(
      backgroundColor: skin.bg,
      body: ref.watch(passwordHealthReportProvider).when(
            // 条目被修改或点刷新都会重新扫描，这里切成加载态的话
            // 列表被卸载，返回时滚动位置就丢了
            skipLoadingOnReload: true,
            loading: () => _MessagePage(
              onRefresh: refresh,
              child: const _LoadingView(),
            ),
            error: (e, st) => _MessagePage(
              onRefresh: refresh,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: kHPadding),
                child: Text(
                  userErrorMessage(loc, e, st, 'health report'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                    color: skin.textSecondary,
                  ),
                ),
              ),
            ),
            data: (report) => _ReportView(report: report, onRefresh: refresh),
          ),
    );
  }
}

/// 还没有报告时：普通页头加一句居中的话。
class _MessagePage extends StatelessWidget {
  final VoidCallback onRefresh;
  final Widget child;
  const _MessagePage({required this.onRefresh, required this.child});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    if (DuoLayout.of(context).isBook) {
      final look = _HeroLook.clear;
      return DuoCoverSpread(
        ground: look.groundOf(context.skin),
        cover: DuoCover(
          ink: look.ink,
          title: loc.vaultHealthTitle,
          onBack: () => GlassPageHeader.back(context),
          actions: [
            GlassIconButton(
              icon: Icons.refresh_rounded,
              label: loc.vaultA11yRefresh,
              onColor: look.ink,
              onTap: onRefresh,
            ),
          ],
          art: look.coverArt,
        ),
        content: SafeArea(child: Center(child: child)),
      );
    }
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          DuoPageHeader(
            title: loc.vaultHealthTitle,
            actions: [
              GlassIconButton(
                icon: Icons.refresh_rounded,
                label: loc.vaultA11yRefresh,
                onTap: onRefresh,
              ),
            ],
          ),
          Expanded(child: Center(child: child)),
        ],
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: 28,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: skin.textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          AppLocalizations.of(context).vaultHealthScanning,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: skin.textTertiary,
          ),
        ),
      ],
    );
  }
}

// ── 主体 ──────────────────────────────────────────────────────────────────────

/// 头图的颜色和两把钥匙：有问题是珊瑚色，两把一样的钥匙；没问题是薄荷绿，两把不同的。
class _HeroLook {
  final Color light;
  final Color dark;
  final Color ink;
  final KeyPalette backKey;
  final KeyPalette frontKey;
  final KeyShape backShape;
  final KeyShape frontShape;

  const _HeroLook({
    required this.light,
    required this.dark,
    required this.ink,
    required this.backKey,
    required this.frontKey,
    required this.backShape,
    required this.frontShape,
  });

  Color groundOf(AppSkin skin) => skin.isDark ? dark : light;

  /// iPhone Duo 展开后封面上的两把钥匙
  Widget get coverArt => DuoCoverArt(
        keys: [
          (
            shape: backShape,
            palette: backKey,
            pose: const KeyPose(338, 74, 46, 1.2),
            opacity: 1,
          ),
          (
            shape: frontShape,
            palette: frontKey,
            pose: const KeyPose(222, 74, 46, 1.2),
            opacity: 1,
          ),
        ],
      );

  static final issues = _HeroLook(
    light: const Color(0xFFFFC4B8),
    dark: const Color(0xFFF5A99B),
    ink: const Color(0xFF3F0A0E),
    backKey: KeyPalette.coral,
    frontKey: const _KeyColors(Color(0xFFFF7A5C), Color(0xFFDA5233)),
    backShape: KeyShape.build(KeyBow.arch, 'same'),
    frontShape: KeyShape.build(KeyBow.arch, 'same'),
  );

  static final clear = _HeroLook(
    light: const Color(0xFFBDEBC8),
    dark: const Color(0xFF9ADBAA),
    ink: const Color(0xFF06331A),
    backKey: KeyPalette.mint,
    frontKey: const _KeyColors(Color(0xFF0F6B45), Color(0xFF07472C)),
    backShape: KeyShape.build(KeyBow.flower, 'clear1'),
    frontShape: KeyShape.build(KeyBow.square, 'clear2'),
  );
}

/// 固定配色里没有的钥匙颜色。
class _KeyColors implements KeyPalette {
  @override
  final Color key;
  @override
  final Color keyShade;
  const _KeyColors(this.key, this.keyShade);

  @override
  Color get ground => KeyPalette.coral.ground;

  @override
  Color get ink => KeyPalette.coral.ink;

  @override
  bool get isDark => false;
}

class _ReportView extends StatefulWidget {
  final PasswordHealthReport report;
  final VoidCallback onRefresh;
  const _ReportView({required this.report, required this.onRefresh});

  @override
  State<_ReportView> createState() => _ReportViewState();
}

class _ReportViewState extends State<_ReportView> {
  final _scroll = RowScrollController();

  /// 折叠、展开时列表换到别的位置，靠它保住滚动位置
  final _listKey = GlobalKey();
  final _headerKey = GlobalKey();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final report = widget.report;
    final look = report.totalIssues == 0 ? _HeroLook.clear : _HeroLook.issues;
    final ground = look.groundOf(skin);
    final duo = DuoLayout.of(context);
    final columns = duo.isTall ? 2 : 1;
    _scroll.arrange(
      layout: duo.form,
      columns: columns,
      header: () => _headerKey.boxHeight,
    );
    if (duo.isBook) return _buildBook(context, look, ground);
    final wide = duo.form == DuoForm.closedWide;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // 状态栏压在浅色块上，深色模式下图标也要用深色
      value: AppTheme.overlayStyleFor(skin).copyWith(
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: _StripBand(
        color: ground,
        child: Column(
          children: [
            ColoredBox(
              color: ground,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: kHPadding,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      GlassIconButton(
                        icon: Icons.arrow_back_rounded,
                        label: loc.vaultA11yBack,
                        onColor: look.ink,
                        onTap: () => GlassPageHeader.back(context),
                      ),
                      Expanded(
                        child: _BarTitle(
                          controller: _scroll,
                          title: loc.vaultHealthTitle,
                          color: look.ink,
                          always: wide,
                        ),
                      ),
                      GlassIconButton(
                        icon: Icons.refresh_rounded,
                        label: loc.vaultA11yRefresh,
                        onColor: look.ink,
                        onTap: widget.onRefresh,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ColoredBox(
                color: skin.bg,
                // 内容不满一屏时列表自己不裁，头图往上延伸的底色会盖住顶栏
                child: ClipRect(
                  child: _buildList(
                    context,
                    columns: columns,
                    header: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // 下拉回弹时色块跟着拉长，不露出页面底色
                        Positioned(
                          top: -600,
                          left: 0,
                          right: 0,
                          height: 601,
                          child: ColoredBox(color: ground),
                        ),
                        ColoredBox(
                          color: ground,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (wide)
                                _WideHero(report: report, look: look)
                              else
                                _Hero(
                                  report: report,
                                  look: look,
                                  compact: duo.form == DuoForm.closed,
                                ),
                              Container(
                                padding: EdgeInsets.fromLTRB(
                                  duo.isTall ? 28 : kHPadding,
                                  18,
                                  duo.isTall ? 28 : kHPadding,
                                  0,
                                ),
                                decoration: BoxDecoration(
                                  color: skin.bg,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(34),
                                  ),
                                ),
                                child: _Stats(report: report),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// iPhone Duo 展开：左页是分数和概况，右页是问题列表
  Widget _buildBook(BuildContext context, _HeroLook look, Color ground) {
    final loc = AppLocalizations.of(context);
    final report = widget.report;
    return DuoCoverSpread(
      ground: ground,
      cover: DuoCover(
        ink: look.ink,
        title: loc.vaultHealthTitle,
        titleSize: 30,
        onBack: () => GlassPageHeader.back(context),
        actions: [
          GlassIconButton(
            icon: Icons.refresh_rounded,
            label: loc.vaultA11yRefresh,
            onColor: look.ink,
            onTap: widget.onRefresh,
          ),
        ],
        summary: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Score(report: report, look: look, size: 148),
            const SizedBox(height: 14),
            _Verdict(report: report, look: look, size: 30),
          ],
        ),
        art: look.coverArt,
      ),
      content: SafeArea(
        bottom: false,
        child: Builder(
          builder: (context) => _buildList(
            context,
            columns: 1,
            header: Padding(
              padding: const EdgeInsets.fromLTRB(kHPadding, 16, kHPadding, 0),
              child: _Stats(report: report),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context, {
    required int columns,
    required Widget header,
  }) {
    final sections = _sections(
      AppLocalizations.of(context),
      context.skin,
      columns,
    );
    return KeyedSubtree(
      key: _listKey,
      child: ListView(
        controller: _scroll,
        // 二级页不在 MainShell 里，底部只留安全区
        padding: EdgeInsets.fromLTRB(
          0,
          0,
          0,
          MediaQuery.paddingOf(context).bottom + 24,
        ),
        children: [
          KeyedSubtree(key: _headerKey, child: header),
          if (columns == 1)
            ...sections
          else
            // 展开竖放时边距 28
            for (final section in sections)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: section,
              ),
        ],
      ),
    );
  }

  /// 一段里的条目按 [columns] 列排，先左后右
  static List<Widget> _grid(int columns, List<Widget> tiles) => columns == 1
      ? tiles
      : [
          for (var i = 0; i < tiles.length; i += columns)
            Row(
              children: [
                for (var j = i; j < i + columns; j++)
                  Expanded(
                    child: j < tiles.length ? tiles[j] : const SizedBox(),
                  ),
              ],
            ),
        ];

  List<Widget> _sections(AppLocalizations loc, AppSkin skin, int columns) {
    final report = widget.report;
    if (report.totalIssues == 0) return const [_EmptyIssues()];
    final weakIds = {for (final w in report.weak) w.id};
    final duplicateIds = {for (final d in report.duplicate) d.id};
    final weakOnly =
        report.weak.where((w) => !duplicateIds.contains(w.id)).toList();
    return [
      if (report.unreadable.isNotEmpty) ...[
        _SectionHeader(
          label: loc.vaultHealthKindUnreadable,
          detail: loc.vaultHealthIssuesCount(report.unreadable.length),
        ),
        ..._grid(columns, [
          for (final (i, item) in report.unreadable.indexed)
            _IssueTile(
              item: item,
              isFirst: i < columns,
              keyId: item.id,
              palette: KeyPalette.faded(skin.brightness),
            ),
        ]),
      ],
      if (weakOnly.isNotEmpty) ...[
        _SectionHeader(
          label: loc.vaultHealthKindWeak,
          detail: loc.vaultHealthIssuesCount(weakOnly.length),
        ),
        ..._grid(columns, [
          for (final (i, item) in weakOnly.indexed)
            _IssueTile(
              item: item,
              isFirst: i < columns,
              keyId: item.id,
              palette: _paletteOf(item),
            ),
        ]),
      ],
      // 重复的按密码分组，看得出谁和谁用了同一个密码
      for (final group in report.reusedGroups) ...[
        _SectionHeader(
          label: loc.vaultHealthKindReused,
          detail: loc.vaultHealthReusedGroup(group.length),
        ),
        ..._grid(columns, [
          for (final (i, item) in group.indexed)
            _IssueTile(
              item: item,
              isFirst: i < columns,
              // 同一组画同一把钥匙。取第一条的编号，不能从密码算
              keyId: group.first.id,
              palette: _paletteOf(group.first),
              // 既弱又重复的要标出来，不然改成不重复后还是弱密码
              tag: weakIds.contains(item.id) ? loc.vaultHealthKindWeak : null,
            ),
        ]),
      ],
    ];
  }

  static KeyPalette _paletteOf(VaultItemModel item) => KeyPalette.of(
        itemId: item.id,
        brandKey: item.iconType == VaultIconType.preset ? item.iconValue : null,
      );
}

/// iPhone Duo 合上时，状态栏那一条整条用头图的颜色，像书脊；没有那一条时什么也不加。
class _StripBand extends StatelessWidget {
  final Color color;
  final Widget child;
  const _StripBand({required this.color, required this.child});

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return ColoredBox(
      color: color,
      child: Padding(
        padding: EdgeInsets.only(left: padding.left, right: padding.right),
        child: MediaQuery.removePadding(
          context: context,
          removeLeft: true,
          removeRight: true,
          child: child,
        ),
      ),
    );
  }
}

/// 头图里的标题滚走以后，顶栏中间补一个小标题。
class _BarTitle extends StatelessWidget {
  final ScrollController controller;
  final String title;
  final Color color;

  /// 头图里没有标题时一直显示
  final bool always;
  const _BarTitle({
    required this.controller,
    required this.title,
    required this.color,
    required this.always,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final shown = always || controller.hasClients && controller.offset > 36;
        // 没滚动时大标题还在，不让读屏读两遍
        if (!shown) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(title, style: context.appTitle(18, color: color)),
          ),
        );
      },
    );
  }
}

// ── 头图：大分数和两把钥匙 ────────────────────────────────────────────────────

class _Score extends StatelessWidget {
  final PasswordHealthReport report;
  final _HeroLook look;
  final double size;
  const _Score({required this.report, required this.look, required this.size});

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${report.score}',
              key: const ValueKey('health-score'),
              // 已经很大，再放大会压到钥匙
              textScaler: TextScaler.noScaling,
              style: context.appTitle(
                size,
                color: look.ink,
                height: 1,
                letterSpacing: size * -6 / 104,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            AppLocalizations.of(context).vaultHealthScoreOf100,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: look.ink,
            ),
          ),
        ],
      );
}

/// 一句结论和有问题的条数
class _Verdict extends StatelessWidget {
  final PasswordHealthReport report;
  final _HeroLook look;
  final double size;
  const _Verdict({required this.report, required this.look, this.size = 22});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 右边是钥匙插图，留给结论的宽度很窄，德语的长词要缩小，不能从中间拆开
        FitTitle(
          _headline(loc),
          // 能折行就保持原字号，只有长词放不下时才缩小
          shrink: 1,
          maxLines: 3,
          style: context.appTitle(size, color: look.ink, height: 28 / 22),
        ),
        const SizedBox(height: 2),
        BalancedText(
          loc.vaultHealthNeedsAttentionDetail(
            report.totalIssues,
            report.total,
          ),
          style: TextStyle(
            fontSize: 14,
            height: 20 / 14,
            fontWeight: FontWeight.w600,
            color: look.ink,
          ),
        ),
      ],
    );
  }

  String _headline(AppLocalizations loc) {
    if (report.totalIssues == 0) return loc.vaultHealthHeadlineAllClear;
    if (report.score >= 70) return loc.vaultHealthHeadlineGood;
    return loc.vaultHealthHeadlineNeedsAttention;
  }
}

/// iPhone Duo 合上横放：分数和结论排成一行，标题在顶栏里
class _WideHero extends StatelessWidget {
  final PasswordHealthReport report;
  final _HeroLook look;
  const _WideHero({required this.report, required this.look});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
        child: Row(
          children: [
            _Score(report: report, look: look, size: 76),
            const SizedBox(width: 24),
            Expanded(child: _Verdict(report: report, look: look)),
            const SizedBox(width: 12),
            SizedBox(
              width: 150,
              height: 96,
              // 封面的留白是按整页给的，这里放大一些
              child: Transform.scale(scale: 1.5, child: look.coverArt),
            ),
          ],
        ),
      );
}

class _Hero extends StatelessWidget {
  final PasswordHealthReport report;
  final _HeroLook look;

  /// iPhone Duo 合上时屏幕矮，字和钥匙都小一号
  final bool compact;
  const _Hero({
    required this.report,
    required this.look,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    const art = Size(402, 258);
    final k = compact ? .8 : 1.0;
    Widget key(KeyShape shape, KeyPalette palette, double x, double y) =>
        KeyArt(
          shape: shape,
          palette: palette,
          pose: KeyPose(art.width - (art.width - x) * k, y * k, 24, k),
          size: art,
          shadowOpacity: .15,
        );
    return Stack(
      children: [
        PositionedDirectional(
          top: 0,
          end: 0,
          width: art.width,
          height: art.height,
          child: Stack(
            children: [
              key(look.backShape, look.backKey, 334, 52),
              key(look.frontShape, look.frontKey, 270, 64),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 14),
          child: LayoutBuilder(
            builder: (context, c) => Align(
              alignment: AlignmentDirectional.topStart,
              child: SizedBox(
                // 右边留给钥匙
                width: c.maxWidth - 184,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: FitTitle(
                        loc.vaultHealthTitle,
                        shrink: 1,
                        maxLines: 3,
                        style: context.appTitle(
                          18,
                          color: look.ink,
                          height: 24 / 18,
                        ),
                      ),
                    ),
                    _Score(
                      report: report,
                      look: look,
                      size: compact ? 82 : 104,
                    ),
                    SizedBox(height: compact ? 8 : 18),
                    _Verdict(report: report, look: look),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── 统计 ──────────────────────────────────────────────────────────────────────

class _Stats extends StatelessWidget {
  final PasswordHealthReport report;
  const _Stats({required this.report});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final stats = [
      (report.weak.length, loc.vaultHealthStatWeak),
      (report.duplicate.length, loc.vaultHealthStatReused),
      if (report.unreadable.isNotEmpty)
        (report.unreadable.length, loc.vaultHealthKindUnreadable),
    ];
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (count, label)) in stats.indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: _StatChip(
                count: count,
                label: label,
                padding: stats.length > 2 ? 14 : 18,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final int count;
  final String label;
  final double padding;

  const _StatChip({
    required this.count,
    required this.label,
    required this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 72),
        padding: EdgeInsets.symmetric(horizontal: padding, vertical: 8),
        alignment: AlignmentDirectional.centerStart,
        decoration: BoxDecoration(
          color: skin.fillSubtle,
          borderRadius: BorderRadius.circular(22),
        ),
        // 一行放不下时文字换到数字下面
        child: Wrap(
          spacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '$count',
              style: context.appTitle(36, color: skin.textPrimary),
            ),
            // 长单词缩小，不从中间断开
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  color: skin.textTertiary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 问题列表 ──────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String label;
  final String detail;
  const _SectionHeader({required this.label, required this.detail});

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding, 18, kHPadding, 0),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Semantics(
            header: true,
            child: Text(
              label,
              style: context.appTitle(
                20,
                color: skin.textPrimary,
                height: 28 / 20,
              ),
            ),
          ),
          Text(
            detail,
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              fontWeight: FontWeight.w700,
              color: skin.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

class _IssueTile extends StatelessWidget {
  final VaultItemModel item;
  final bool isFirst;

  /// 决定行尾那把钥匙的形状，只能传条目编号
  final String keyId;
  final KeyPalette palette;

  /// 这一段标题以外的另一个问题
  final String? tag;

  const _IssueTile({
    required this.item,
    required this.isFirst,
    required this.keyId,
    required this.palette,
    this.tag,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final subtitle = item.subtitle ?? '';
    return InkWell(
      onTap: () => context.push('/vault/${item.id}'),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: kHPadding),
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: isFirst
            ? null
            : BoxDecoration(
                border: Border(top: BorderSide(color: skin.divider)),
              ),
        child: Row(
          children: [
            VaultItemIcon(
              iconType: item.iconType,
              iconValue: item.iconValue,
              itemType: item.type,
              size: 44,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 17,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                      color: skin.textPrimary,
                    ),
                  ),
                  if (tag != null || subtitle.isNotEmpty)
                    Row(
                      children: [
                        if (tag != null)
                          Text(
                            tag!,
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.33,
                              fontWeight: FontWeight.w700,
                              color: skin.danger,
                            ),
                          ),
                        if (tag != null && subtitle.isNotEmpty)
                          const SizedBox(width: 8),
                        if (subtitle.isNotEmpty)
                          Flexible(
                            child: Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              // 用户名、邮箱在从右往左的语言里也按原样显示
                              textDirection: TextDirection.ltr,
                              style: TextStyle(
                                fontSize: 13.5,
                                height: 1.33,
                                fontWeight: FontWeight.w500,
                                color: skin.textTertiary,
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            KeyChip(itemId: keyId, palette: palette, size: 44),
            const SizedBox(width: 6),
            Icon(
              Icons.chevron_right_rounded,
              size: 22,
              color: skin.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyIssues extends StatelessWidget {
  const _EmptyIssues();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 56, 32, 0),
      child: Column(
        children: [
          Icon(Icons.verified_outlined, size: 44, color: skin.success),
          const SizedBox(height: 12),
          Text(
            loc.vaultHealthAllClearTitle,
            textAlign: TextAlign.center,
            style: context.appTitle(24, color: skin.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            loc.vaultHealthAllClearSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              height: 1.45,
              fontWeight: FontWeight.w500,
              color: skin.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
