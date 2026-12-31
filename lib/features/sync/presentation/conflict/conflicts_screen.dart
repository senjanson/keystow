import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/layout/book_bookmark.dart';
import '../../../../core/layout/book_tile.dart';
import '../../../../core/layout/duo_layout.dart';
import '../../../../core/locale/user_error.dart';
import '../../../../core/theme/glass.dart';
import '../../../../core/theme/keys/key_art.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../vault/domain/vault_item_model.dart';
import '../../../vault/presentation/vault_item_detail_screen.dart'
    show vaultItemGround, vaultItemOverlayStyle;
import '../../../vault/presentation/widgets/vault_home_extras.dart'
    show vaultKeyPalette;
import '../../../vault/presentation/widgets/vault_item_icon.dart';
import '../../../vault/providers/vault_providers.dart';
import '../../domain/sync_models.dart';
import '../../providers/sync_providers.dart';
import '../mobile/sync_widgets.dart';
import '../sync_strings.dart';
import 'conflict_widgets.dart';

/// 两台设备都改过的条目，选留哪一份。
///
/// 手机上多个时先看列表，只有一个就直接打开；电脑和 Duo 展开时左页列表、右页对比。
class ConflictsScreen extends ConsumerStatefulWidget {
  const ConflictsScreen({super.key});

  @override
  ConsumerState<ConflictsScreen> createState() => _ConflictsScreenState();
}

class _ConflictsScreenState extends ConsumerState<ConflictsScreen> {
  String? _chosen;

  /// 已经处理、服务那边还没刷新的，先从列表里拿掉
  final _resolved = <String>{};
  bool _busy = false;

  Future<void> _resolve(ItemConflict conflict, ConflictChoice choice) async {
    if (_busy) return;
    final before = _visible(ref.read(conflictsProvider).valueOrNull);
    final index = before.indexWhere((c) => c.id == conflict.id);
    setState(() => _busy = true);
    var done = false;
    final ok = await guardSync(context, 'resolve conflict', () async {
      done = await ref.read(syncServiceProvider).resolveConflict(
            conflict,
            choice,
          );
    });
    if (!mounted) return;
    if (ok && !done) {
      ref.invalidate(conflictsProvider);
      showSyncSnack(
        context,
        AppLocalizations.of(context).syncConflictChanged,
      );
    }
    if (!done) {
      setState(() => _busy = false);
      return;
    }
    // 处理期间同步可能又带来新的冲突，用最新的列表决定下一个
    _resolved.add(conflict.id);
    final rest = _visible(ref.read(conflictsProvider).valueOrNull);
    setState(() {
      _busy = false;
      _chosen = rest.isEmpty ? null : rest[index.clamp(0, rest.length - 1)].id;
    });
    if (rest.isEmpty) syncBack(context);
  }

  List<ItemConflict> _visible(List<ItemConflict>? all) =>
      [...?all?.where((c) => !_resolved.contains(c.id))];

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final duo = DuoLayout.of(context);
    final async = ref.watch(conflictsProvider);
    final list = _visible(async.valueOrNull);
    final items = {
      for (final i
          in ref.watch(vaultListProvider).valueOrNull ?? <VaultItemModel>[])
        i.id: i,
    };

    if (list.isEmpty) {
      return Scaffold(
        body: GlassBackground(
          child: SafeArea(
            child: async.isLoading
                ? const Center(child: CircularProgressIndicator())
                : _Empty(
                    title: async.hasError
                        ? loc.commonErrorGeneric
                        : loc.syncDesktopConflictDone,
                    body: async.hasError
                        ? userErrorMessage(
                            loc,
                            async.error!,
                            async.stackTrace ?? StackTrace.empty,
                            'load conflicts',
                          )
                        : loc.syncDesktopConflictDoneBody,
                  ),
          ),
        ),
      );
    }

    final chosen = list.where((c) => c.id == _chosen).firstOrNull ??
        (duo.isBook || list.length == 1 ? list.first : null);

    if (duo.isBook) {
      final look = _ItemLook.of(skin, chosen!, items[chosen.itemId]);
      return Scaffold(
        backgroundColor: skin.bg,
        body: BookPages(
          startColor: skin.bg,
          endColor: look.ground,
          start: _ConflictList(
            list: list,
            items: items,
            selected: chosen.id,
            onSelect: _busy ? null : (id) => setState(() => _chosen = id),
          ),
          end: _tile(chosen, look, onBack: null),
        ),
      );
    }

    if (chosen == null) {
      return Scaffold(
        body: GlassBackground(
          child: SafeArea(
            bottom: false,
            child: _ConflictList(
              list: list,
              items: items,
              onSelect: (id) => setState(() => _chosen = id),
            ),
          ),
        ),
      );
    }

    final look = _ItemLook.of(skin, chosen, items[chosen.itemId]);
    // 有好几个时，返回先回到列表
    final toList = list.length > 1;
    void back() => toList ? setState(() => _chosen = null) : syncBack(context);
    return PopScope(
      canPop: !toList,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) back();
      },
      child: Scaffold(
        backgroundColor: skin.bg,
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: vaultItemOverlayStyle(skin, look.palette),
          child: duo.isDuo
              ? _tile(chosen, look, onBack: back)
              : _PhoneConflict(
                  conflict: chosen,
                  look: look,
                  busy: _busy,
                  onBack: back,
                  onChoose: (choice) => _resolve(chosen, choice),
                ),
        ),
      ),
    );
  }

  Widget _tile(
    ItemConflict conflict,
    _ItemLook look, {
    required VoidCallback? onBack,
  }) {
    final loc = AppLocalizations.of(context);
    return BookTile(
      title: conflict.title,
      // Duo 上色块矮，长的一句会伸到钥匙下面
      subtitle: DuoLayout.of(context).isDesktop
          ? loc.syncDesktopConflictSubLong
          : loc.syncDesktopConflictSub,
      userSubtitle: false,
      shape: look.shape,
      palette: look.palette,
      ground: look.ground,
      leading: onBack == null
          ? null
          : GlassIconButton(
              icon: Icons.arrow_back_rounded,
              label: loc.vaultA11yBack,
              onTap: onBack,
              onColor: look.palette.ink,
            ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: ConflictCompare(
          conflict: conflict,
          busy: _busy,
          onChoose: (choice) => _resolve(conflict, choice),
        ),
      ),
    );
  }
}

/// 条目那把钥匙的样子，和密码库里一样。
class _ItemLook {
  final KeyPalette palette;
  final KeyShape shape;
  final Color ground;
  const _ItemLook(this.palette, this.shape, this.ground);

  factory _ItemLook.of(
    AppSkin skin,
    ItemConflict conflict,
    VaultItemModel? item,
  ) {
    // 列表还没读出来时先按编号给
    final palette = item == null
        ? KeyPalette.forId(conflict.itemId)
        : vaultKeyPalette(item);
    return _ItemLook(
      palette,
      KeyShape.forId(conflict.itemId),
      vaultItemGround(skin, palette),
    );
  }
}

/// 有冲突的条目。
class _ConflictList extends StatelessWidget {
  final List<ItemConflict> list;
  final Map<String, VaultItemModel> items;
  final String? selected;
  final ValueChanged<String>? onSelect;
  const _ConflictList({
    required this.list,
    required this.items,
    this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final book = DuoLayout.of(context).isBook;
    final padding = book ? MediaQuery.paddingOf(context) : EdgeInsets.zero;
    final bottom = MediaQuery.paddingOf(context).bottom + 24;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // 半开时折痕那边要让开：文字让，书签的底色一直连到分界线
    final end = 20 + (rtl ? padding.left : padding.right);

    Widget row(ItemConflict conflict) {
      final item = items[conflict.itemId];
      final look = _ItemLook.of(skin, conflict, item);
      final on = conflict.id == selected;
      final ink = on ? look.palette.ink : skin.textPrimary;
      final time = syncTimeText(context, conflict.current.updatedAt);
      final sub = item?.subtitle ?? '';
      final faint = TextStyle(
        fontSize: 13.5,
        height: 1.35,
        fontWeight: FontWeight.w500,
        color: on ? ink.withValues(alpha: .8) : skin.textTertiary,
      );
      return GlassTapTarget(
        label: '${conflict.title}\n${sub.isEmpty ? time : '$sub\n$time'}',
        selected: selected == null ? null : on,
        onTap: onSelect == null ? null : () => onSelect!(conflict.id),
        child: BookBookmark(
          color: on ? look.ground : null,
          inset: 6,
          radius: 20,
          child: Container(
            constraints: const BoxConstraints(minHeight: 66),
            padding: EdgeInsetsDirectional.fromSTEB(16, 8, end, 8),
            child: Row(
              children: [
                VaultItemIcon(
                  iconType: item?.iconType ?? VaultIconType.auto,
                  iconValue: item?.iconValue,
                  itemType: item?.type ?? VaultItemType.login,
                  size: 46,
                  palette: look.palette,
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        conflict.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          height: 1.35,
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                      if (sub.isNotEmpty)
                        Text(
                          sub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: faint,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(time, style: faint),
                if (!book) ...[
                  const SizedBox(width: 6),
                  SyncRow.chevron(context),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      primary: false,
      clipBehavior: Clip.none,
      padding: EdgeInsetsDirectional.fromSTEB(
        rtl ? padding.right : padding.left,
        padding.top + 7,
        0,
        bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(start: 16, end: end),
            child: Row(
              children: [
                GlassIconButton(
                  icon: Icons.arrow_back_rounded,
                  label: loc.vaultA11yBack,
                  onTap: () => syncBack(context),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: FitTitle(
                      loc.syncDesktopConflictTitle,
                      style: context.appTitle(28, color: skin.textPrimary),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(16, 10, end, 12),
            child: Text(
              loc.syncConflictsBanner(list.length),
              style: TextStyle(
                fontSize: 14.5,
                height: 1.45,
                fontWeight: FontWeight.w500,
                color: skin.textTertiary,
              ),
            ),
          ),
          for (final conflict in list) row(conflict),
        ],
      ),
    );
  }
}

/// 手机上的一个条目：色块、大钥匙，下面整块面板，底部固定“两份都留”。
class _PhoneConflict extends StatelessWidget {
  final ItemConflict conflict;
  final _ItemLook look;
  final bool busy;
  final VoidCallback onBack;
  final ValueChanged<ConflictChoice> onChoose;
  const _PhoneConflict({
    required this.conflict,
    required this.look,
    required this.busy,
    required this.onBack,
    required this.onChoose,
  });

  static const double _titleSize = 38;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final ink = look.palette.ink;
    final padding = MediaQuery.paddingOf(context);
    final width = MediaQuery.sizeOf(context).width;
    final top = math.max(padding.top, 10.0);
    final titleStyle = context.userTitle(
      _titleSize,
      color: ink,
      height: 1.16,
      letterSpacing: -1,
    );
    final subStyle = TextStyle(
      fontSize: 15,
      height: 1.4,
      fontWeight: FontWeight.w600,
      color: ink,
    );
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    double widthOf(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final w = painter.width;
      painter.dispose();
      return w;
    }

    // 文字伸到钥匙杆下面会看不清：钥匙缩小、放平，挪到按钮那一行
    final clear = widthOf(conflict.title, titleStyle) <= 150 &&
        widthOf(loc.syncDesktopConflictSub, subStyle) <= 130;
    final pose = clear
        ? KeyPose(width - 96, top + 50, 50, fitKeyBow(look.shape, .98))
        : KeyPose(width - 66, top + 30, 88, fitKeyBow(look.shape, .56));

    return ColoredBox(
      color: look.ground,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: top + 246,
            child: ClipRect(
              child: KeyArt(
                shape: look.shape,
                palette: look.palette,
                pose: pose,
                size: Size(width, top + 246),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(20, top + 8, 20, 26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GlassIconButton(
                        icon: Icons.arrow_back_rounded,
                        label: loc.vaultA11yBack,
                        onTap: onBack,
                        onColor: ink,
                      ),
                      const SizedBox(height: 13),
                      Semantics(
                        header: true,
                        child: FitTitle(conflict.title, style: titleStyle),
                      ),
                      Text(loc.syncDesktopConflictSub, style: subStyle),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Material(
                  color: skin.bg,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(34)),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: BookFade(
                          height: 24,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                            child: ConflictCompare(
                              conflict: conflict,
                              busy: busy,
                              onChoose: onChoose,
                              showBoth: false,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          4,
                          20,
                          math.max(padding.bottom, 20),
                        ),
                        child: KeyButton(
                          label: loc.syncDesktopConflictBoth,
                          style: KeyButtonStyle.quiet,
                          minHeight: 54,
                          onPressed: busy
                              ? null
                              : () => onChoose(ConflictChoice.keepBoth),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final String title;
  final String body;
  const _Empty({required this.title, required this.body});

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SyncHeadline(title: title, body: body),
                const SizedBox(height: 24),
                KeyButton(
                  label: AppLocalizations.of(context).commonDone,
                  onPressed: () => syncBack(context),
                ),
              ],
            ),
          ),
        ),
      );
}
