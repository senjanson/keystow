import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// 分类被删、引用它的数据跟着变成无分类时，[device] 用这个名字单独计数。
String cascadeCounter(String device) => '$device-c';

bool isCascadeCounter(String counter) => counter.endsWith('-c');

enum VersionOrder { equal, before, after, concurrent }

/// 版本向量：每台设备各改过几次。
///
/// 能分出“对方是在我的基础上改的”和“两边各改各的”，不依赖设备时间。
@immutable
class VersionVector {
  const VersionVector(this.counters);

  factory VersionVector.parse(String json) => VersionVector.fromJson(
        jsonDecode(json) as Map<String, dynamic>,
      );

  factory VersionVector.fromJson(Map<String, dynamic> json) =>
      VersionVector({for (final e in json.entries) e.key: e.value as int});

  static const empty = VersionVector({});

  final Map<String, int> counters;

  int operator [](String device) => counters[device] ?? 0;

  VersionVector bump(String device) =>
      VersionVector({...counters, device: this[device] + 1});

  VersionVector merge(VersionVector other) => VersionVector({
        for (final d in {...counters.keys, ...other.counters.keys})
          d: math.max(this[d], other[d]),
      });

  VersionOrder compareTo(VersionVector other) {
    var less = false;
    var more = false;
    for (final d in {...counters.keys, ...other.counters.keys}) {
      if (this[d] < other[d]) less = true;
      if (this[d] > other[d]) more = true;
    }
    if (less && more) return VersionOrder.concurrent;
    if (less) return VersionOrder.before;
    if (more) return VersionOrder.after;
    return VersionOrder.equal;
  }

  /// [other] 已经包含这里的全部改动
  bool isSeenBy(VersionVector other) =>
      counters.entries.every((e) => e.value <= other[e.key]);

  Map<String, int> toJson() => counters;

  /// 键排好序，相同的版本写出来的字符串也相同
  String encode() => jsonEncode({
        for (final k in counters.keys.toList()..sort()) k: counters[k],
      });

  @override
  bool operator ==(Object other) =>
      other is VersionVector && compareTo(other) == VersionOrder.equal;

  @override
  int get hashCode => encode().hashCode;

  @override
  String toString() => encode();
}
