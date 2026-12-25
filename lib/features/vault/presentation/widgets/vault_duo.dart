import 'package:flutter/material.dart';

import '../../../../core/layout/duo_layout.dart';
import '../../../../core/theme/glass.dart';

/// 首页在各形态下的尺寸，普通手机是原来的数值。
class VaultHomeMetrics {
  /// 内容离页边的距离，按阅读方向
  final double start;
  final double end;
  final double rowHeight;

  /// 标题栏收起后的高度，它一直钉在顶上
  final double titleExtent;
  final double searchExtent;
  final int columns;

  const VaultHomeMetrics._({
    this.start = kHPadding,
    this.end = kHPadding,
    this.rowHeight = 66,
    this.titleExtent = GlassSliverLargeTitle.collapsedHeight,
    this.searchExtent = 60,
    this.columns = 1,
  });

  static VaultHomeMetrics of(BuildContext context) {
    final duo = DuoLayout.of(context);
    return switch (duo.form) {
      DuoForm.phone => const VaultHomeMetrics._(),
      DuoForm.closed ||
      DuoForm.closedWide =>
        const VaultHomeMetrics._(rowHeight: 62, titleExtent: 64),
      DuoForm.open || DuoForm.desktop => VaultHomeMetrics._(
          start: 28,
          // 半开时让开折痕，选中行的底色仍然连到分界线
          end: 28 + duo.foldInset,
          rowHeight: 64,
          titleExtent: 64,
        ),
      DuoForm.tall => const VaultHomeMetrics._(
          start: 28,
          end: 28,
          rowHeight: 68,
          titleExtent: 84,
          searchExtent: 68,
          columns: 2,
        ),
    };
  }

  EdgeInsetsDirectional insets({double top = 0, double bottom = 0}) =>
      EdgeInsetsDirectional.fromSTEB(start, top, end, bottom);
}

/// 展开竖放时，状态栏在顶上占住一角，同一高度的内容两侧各要让开多少。
({double left, double right}) duoStatusInsets(DuoLayout duo) {
  if (!duo.isTall) return (left: 0, right: 0);
  // 还没从系统读到时按右上角留
  if (duo.covered.isEmpty) return (left: 0, right: 144);
  var left = 0.0;
  var right = 0.0;
  for (final r in duo.covered) {
    if (r.top >= duo.safe.top) continue;
    if (r.center.dx > duo.size.width / 2) {
      right = right < duo.size.width - r.left ? duo.size.width - r.left : right;
    } else {
      left = left < r.right ? r.right : left;
    }
  }
  return (left: left, right: right);
}
