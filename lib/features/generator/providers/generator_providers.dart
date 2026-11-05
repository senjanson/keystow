import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/session_manager.dart';
import '../../auth/providers/auth_provider.dart';

/// 生成器历史记录（最近 10 条，持久化到 AppSettings）
///
/// watch 会话状态：锁定时丢弃内存里的明文历史，解锁后重新从数据库加载。
final generatorHistoryProvider =
    StateNotifierProvider<GeneratorHistoryNotifier, List<String>>((ref) {
  ref.watch(vaultStatusProvider);
  ref.watch(sessionRevisionProvider);
  final manager = ref.watch(sessionManagerProvider);
  return GeneratorHistoryNotifier(manager);
});

class GeneratorHistoryNotifier extends StateNotifier<List<String>> {
  final SessionManager _manager;
  static const _key = 'generatorHistory';
  static const _max = 10;

  GeneratorHistoryNotifier(this._manager) : super([]) {
    _load();
  }

  Future<void> _load() async {
    final db = _manager.database;
    if (db == null) return;
    try {
      final raw = await db.getSetting(_key);
      if (!mounted) return;
      if (raw != null) {
        state = (jsonDecode(raw) as List).cast<String>();
      }
    } catch (e, st) {
      debugPrint('Load generator history failed: $e\n$st');
    }
  }

  Future<void> add(String password) async {
    final db = _manager.database;
    if (db == null) return;
    final updated = [
      password,
      ...state.where((p) => p != password),
    ].take(_max).toList();
    state = updated;
    await db.setSetting(_key, jsonEncode(updated));
  }

  Future<void> clear() async {
    final db = _manager.database;
    if (db == null) return;
    state = [];
    await db.setSetting(_key, '[]');
  }
}
