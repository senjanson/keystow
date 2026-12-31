import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/edit_draft_store.dart';
import '../../../core/security/session_manager.dart';
import '../../vault/data/icon_storage.dart';

/// 全局 SessionManager 单例
final sessionManagerProvider = Provider<SessionManager>((ref) {
  return SessionManager();
});

/// 锁定时暂存的编辑草稿（见 [EditDraftStore]）
final editDraftStoreProvider = Provider<EditDraftStore>((ref) {
  return EditDraftStore(
    deleteIcon: (filename) => IconStorage.delete(filename).ignore(),
  );
});

/// 会话密钥版本号
///
/// 当主密码变更但 vault 状态仍保持 unlocked 时，依赖数据库/fieldKey 的
/// provider 需要显式重建以拿到新的密钥和数据库句柄。
final sessionRevisionProvider = StateProvider<int>((ref) => 0);

/// Vault 状态 provider
final vaultStatusProvider =
    StateNotifierProvider<VaultStatusNotifier, VaultStatus>((ref) {
  final manager = ref.watch(sessionManagerProvider);
  return VaultStatusNotifier(ref, manager);
});

class VaultStatusNotifier extends StateNotifier<VaultStatus> {
  final Ref _ref;
  final SessionManager _manager;
  bool _manuallyLocked = false;

  // 初始值取 manager 当前状态：main() 里已提前初始化，首帧就能进入正确页面，
  // 不会先闪一下“设置主密码”。
  VaultStatusNotifier(this._ref, this._manager) : super(_manager.status) {
    _init();
  }

  Future<void> _init() async {
    await _manager.initialize();
    state = _manager.status;
  }

  /// 设置主密码（首次使用）
  Future<void> setup(String password) async {
    try {
      await _manager.setupMasterPassword(password);
    } finally {
      // 发现已经有密码库时会转到锁定状态
      state = _manager.status;
    }
  }

  /// 主密码解锁
  Future<bool> unlockWithPassword(String password) async {
    final ok = await _manager.unlockWithPassword(password);
    if (ok) state = VaultStatus.unlocked;
    return ok;
  }

  /// 生物识别解锁
  ///
  /// [reason] 是系统弹出生物识别对话框时显示的本地化提示文案，由调用方传入。
  Future<bool> unlockWithBiometrics({required String reason}) async {
    final ok = await _manager.unlockWithBiometrics(reason: reason);
    if (!ok) return false;
    // 认证结果回来时弹窗可能还在收起，iOS 仍是 inactive。这时就进列表的话，隐私遮罩
    // 会盖上来，浅色皮肤下像白屏闪一下。所以等回到前台再切页面
    if (!await _waitUntilForeground()) {
      // 弹窗没收完就切走了 App：重新锁上，不能等下次回来直接打开
      await lock(auto: true);
      return false;
    }
    if (_manager.status != VaultStatus.unlocked) return false;
    state = VaultStatus.unlocked;
    return true;
  }

  /// 等 App 回到前台。返回 false 表示没回来，而是进了后台。只有 iOS 要等，
  /// 因为隐私遮罩只在 iOS 上盖（见 privacy_shield.dart）。
  Future<bool> _waitUntilForeground() async {
    bool? foreground(AppLifecycleState? state) => switch (state) {
          AppLifecycleState.inactive => null,
          AppLifecycleState.hidden || AppLifecycleState.paused => false,
          _ => true,
        };

    if (defaultTargetPlatform != TargetPlatform.iOS) return true;
    final now = foreground(WidgetsBinding.instance.lifecycleState);
    if (now != null) return now;

    final done = Completer<bool>();
    final listener = AppLifecycleListener(
      onStateChange: (state) {
        final result = foreground(state);
        if (result != null && !done.isCompleted) done.complete(result);
      },
    );
    try {
      return await done.future;
    } finally {
      listener.dispose();
    }
  }

  /// 检查是否已有生物识别密钥（用户是否在设置里启用过）
  Future<bool> hasBiometricKey() => _manager.hasBiometricKey();

  /// 刚才因为指纹或面容的录入变过，关掉了生物识别。只报一次
  bool takeBiometricsChanged() => _manager.takeBiometricsChanged();

  /// 输错太多次后还要等多久才能再试，不用等时返回 null（锁屏倒计时用）
  Future<Duration?> unlockWaitRemaining() => _manager.unlockWaitRemaining();

  /// 旧版明文库要先用主密码解锁一次，这时锁屏不自动弹生物识别
  Future<bool> needsPasswordUnlock() => _manager.needsPasswordUnlock();

  /// 保存 key 到 Keychain 以供生物识别使用
  Future<void> saveBiometricKey() async {
    await _manager.saveMasterKeyForBiometrics();
  }

  /// 修改主密码后刷新依赖当前 session key 的 provider。
  ///
  /// 失败回滚时数据库连接也会被重开，所以无论成败都要刷新。
  Future<void> changeMasterPassword(
      String oldPassword, String newPassword) async {
    try {
      await _manager.changeMasterPassword(oldPassword, newPassword);
    } finally {
      _ref.read(sessionRevisionProvider.notifier).state++;
      state = _manager.status;
    }
  }

  /// 锁定
  ///
  /// [SessionManager.lock] 的同步部分已把会话置为已锁定，这里立刻同步状态让路由
  /// 跳到锁屏，不等后面的备份收尾。
  ///
  /// [auto] 表示超时自动锁定，其余都算用户手动锁定。
  Future<void> lock({bool auto = false}) async {
    _manuallyLocked = !auto;
    // 会话密钥在 _manager.lock() 里同步清掉，草稿要在这之前拿到快照和密钥副本
    if (_manager.status == VaultStatus.unlocked) {
      _ref.read(editDraftStoreProvider).captureBeforeLock(_manager.fieldKey);
    }
    final done = _manager.lock();
    state = VaultStatus.locked;
    await done;
  }

  /// 锁屏用：上一次是否手动锁定，读一次后清除。
  bool takeManualLock() {
    final manuallyLocked = _manuallyLocked;
    _manuallyLocked = false;
    return manuallyLocked;
  }
}
