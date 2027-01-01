import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/field_encryptor.dart';
import '../../../core/crypto/password_generator.dart';
import '../../../core/database/app_database.dart';
import '../../../core/security/session_manager.dart';
import '../../auth/providers/auth_provider.dart';

// 生成器的选项。页签和编辑页里的弹窗共用一份，并且不随页面销毁：选项不是秘密，
// 每次锁定或切走就恢复默认的话，用户得反复重新设置。
final generatorOptionsProvider =
    StateProvider<PasswordOptions>((_) => const PasswordOptions());
final generatorPassphraseOptionsProvider =
    StateProvider<PassphraseOptions>((_) => const PassphraseOptions());
final generatorPinLengthProvider = StateProvider<int>((_) => 6);

const generatorMinLength = 4;
const generatorMaxLength = 64;
const generatorMinWords = 3;
const generatorMaxWords = 8;
const generatorMinPinLength = 4;
const generatorMaxPinLength = 12;

/// 纯数字码的生成选项
PasswordOptions pinOptions(int length) => PasswordOptions(
      length: length,
      useUppercase: false,
      useLowercase: false,
      useDigits: true,
      useSymbols: false,
    );

/// 生成器历史记录（最近 10 条，持久化到 AppSettings）
///
/// 会话状态变了就重建：锁定时丢弃内存里的明文历史，解锁后重新从数据库加载。
final generatorHistoryProvider =
    StateNotifierProvider<GeneratorHistoryNotifier, List<String>>((ref) {
  ref.watch(vaultStatusProvider);
  ref.watch(sessionRevisionProvider);
  final manager = ref.watch(sessionManagerProvider);
  final notifier = GeneratorHistoryNotifier(manager);
  // 没有页面在看时，重建要等到下次有人读（只在编辑页的弹窗里用过生成器就是这样），
  // 所以锁定时先主动清空
  ref.listen(vaultStatusProvider, (_, status) {
    if (status != VaultStatus.unlocked) notifier.forget();
  });
  return notifier;
});

class GeneratorHistoryNotifier extends StateNotifier<List<String>> {
  final SessionManager _manager;
  static const _max = 10;

  // 写入前要等加载完：生成器弹窗第一次用到这个 provider 时会立刻 add，
  // 此时 state 还是空的，直接写会把数据库里的历史全部覆盖掉。
  late final Future<void> _loaded;

  GeneratorHistoryNotifier(this._manager) : super([]) {
    _loaded = _load();
  }

  /// 只丢掉内存里的，不动保存的
  void forget() => state = [];

  Future<void> _load() async {
    final db = _manager.database;
    final fieldKey = _manager.fieldKey;
    if (db == null || fieldKey == null) return;
    try {
      final raw = await db.getSetting(generatorHistorySettingKey);
      if (raw == null) return;
      // 旧版本存的是明文 JSON 数组；密文是 base64，不会以 [ 开头
      final legacy = raw.startsWith('[');
      final json = legacy ? raw : await FieldEncryptor.decrypt(raw, fieldKey);
      final history = (jsonDecode(json) as List).cast<String>();
      if (!mounted) return;
      state = history;
      if (legacy && history.isNotEmpty) await _save(db, fieldKey, history);
    } catch (e) {
      debugPrint('Load generator history failed: ${e.runtimeType}');
    }
  }

  /// 历史里是用户真正采用过的密码，和条目一样用 fieldKey 加密后再存，不能只靠
  /// 数据库加密。
  Future<void> _save(
    AppDatabase db,
    Uint8List fieldKey,
    List<String> history,
  ) async {
    await db.setSetting(
      generatorHistorySettingKey,
      await FieldEncryptor.encrypt(jsonEncode(history), fieldKey),
    );
  }

  /// 添加和清空排队执行。添加要先加密再写库，和清空交错的话，先开始的添加会
  /// 在清空之后才写进去，清掉的密码下次打开又回来了。
  Future<void> _writes = Future.value();

  Future<void> _enqueue(Future<void> Function() write) {
    final result = _writes.then((_) => write());
    _writes = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<void> add(String password) => _enqueue(() async {
        final db = _manager.database;
        final fieldKey = _manager.fieldKey;
        if (db == null || fieldKey == null) return;
        await _loaded;
        if (!mounted) return;
        final updated = [
          password,
          ...state.where((p) => p != password),
        ].take(_max).toList();
        state = updated;
        await _save(db, fieldKey, updated);
      });

  /// [add]，不等它写完，出错只记日志
  void remember(String password) => unawaited(
        add(password).catchError((Object e) {
          debugPrint('Save generator history failed: ${e.runtimeType}');
        }),
      );

  Future<void> clear() => _enqueue(() async {
        final db = _manager.database;
        if (db == null) return;
        await _loaded;
        if (!mounted) return;
        state = [];
        await db.setSetting(generatorHistorySettingKey, '[]');
      });
}
