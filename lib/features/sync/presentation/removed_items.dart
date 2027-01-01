import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/glass.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../vault/domain/vault_item_model.dart';
import '../../vault/presentation/widgets/vault_home_extras.dart'
    show vaultKeyPalette;
import '../../vault/presentation/widgets/vault_item_icon.dart';
import '../../vault/providers/vault_providers.dart';
import '../domain/sync_models.dart';
import '../providers/sync_providers.dart';

/// 合并预览里，一边删过、另一边还在用的条目：每条选保留还是删除。手机和电脑都用。
class RemovedItems extends ConsumerWidget {
  final List<RemovedItem> items;
  final String peerName;

  /// 选了删除的
  final Set<String> delete;
  final void Function(String id, {required bool delete})? onChanged;
  final double inset;

  const RemovedItems({
    super.key,
    required this.items,
    required this.peerName,
    required this.delete,
    required this.onChanged,
    this.inset = kHPadding,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final desktop = ref.watch(
      syncStateProvider.select((s) => s.selfPlatform.isDesktop),
    );
    // 在这台上删过的不在列表里，只能用默认图标
    final known = {
      for (final i in ref.watch(vaultListProvider).valueOrNull ?? const [])
        i.id: i,
    };
    final here =
        desktop ? loc.syncMergeRemovedComputer : loc.syncMergeRemovedPhone;
    final there = loc.syncMergeRemovedPeer(peerName);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(inset, 0, inset, 4),
          child: Text(
            loc.syncMergeRemovedBody,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.45,
              fontWeight: FontWeight.w500,
              color: skin.textTertiary,
            ),
          ),
        ),
        for (final (i, item) in items.indexed)
          Container(
            margin: EdgeInsets.symmetric(horizontal: inset),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: i == 0
                ? null
                : BoxDecoration(
                    border: Border(top: BorderSide(color: skin.divider)),
                  ),
            child: _RemovedRow(
              item: item,
              known: known[item.id],
              note: item.here ? here : there,
              delete: delete.contains(item.id),
              onChanged: onChanged == null
                  ? null
                  : (v) => onChanged!(item.id, delete: v),
            ),
          ),
      ],
    );
  }
}

class _RemovedRow extends StatelessWidget {
  final RemovedItem item;
  final VaultItemModel? known;
  final String note;
  final bool delete;
  final ValueChanged<bool>? onChanged;
  const _RemovedRow({
    required this.item,
    required this.known,
    required this.note,
    required this.delete,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final known = this.known;
    final subtitle = item.subtitle ?? '';
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 17,
            height: 1.35,
            fontWeight: FontWeight.w700,
            color: skin.textPrimary,
          ),
        ),
        if (subtitle.isNotEmpty)
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _noteStyle(skin),
          ),
        Text(note, style: _noteStyle(skin)),
      ],
    );
    final choice = Semantics(
      container: true,
      explicitChildNodes: true,
      label: item.title,
      child: IgnorePointer(
        ignoring: onChanged == null,
        child: KeySegmented<bool>(
          options: [
            (false, loc.syncMergeKeep),
            (true, loc.commonDelete),
          ],
          value: delete,
          onChanged: (v) => onChanged?.call(v),
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, c) {
        final width = _choiceWidth(
          context,
          [loc.syncMergeKeep, loc.commonDelete],
        );
        // 按钮文字长、字号大时放到下面一行，不挤标题
        final beside = width <= c.maxWidth * .46;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                VaultItemIcon(
                  iconType: known?.iconType ?? VaultIconType.auto,
                  iconValue: known?.iconValue,
                  itemType: known?.type ?? VaultItemType.login,
                  size: 46,
                  palette: known == null ? null : vaultKeyPalette(known),
                ),
                const SizedBox(width: 13),
                Expanded(child: text),
                if (beside) ...[
                  const SizedBox(width: 10),
                  SizedBox(width: width, child: choice),
                ],
              ],
            ),
            if (!beside) ...[const SizedBox(height: 8), choice],
          ],
        );
      },
    );
  }

  static TextStyle _noteStyle(AppSkin skin) => TextStyle(
        fontSize: 13.5,
        height: 1.35,
        fontWeight: FontWeight.w500,
        color: skin.textTertiary,
      );

  /// 两格一样宽，放得下较长的那个
  static double _choiceWidth(BuildContext context, List<String> labels) {
    var widest = 0.0;
    for (final label in labels) {
      final painter = TextPainter(
        text: TextSpan(
          text: label,
          style: DefaultTextStyle.of(context).style.merge(
                const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      if (painter.width > widest) widest = painter.width;
      painter.dispose();
    }
    // 每格左右各 6，外框各 4，再留一点空
    return (widest + 24) * 2 + 8;
  }
}
