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
final vaultStatusProvider = StateNotifierProvider<VaultStatusNotifier, VaultStatus>((ref) {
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
    await _manager.setupMasterPassword(password);
    state = _manager.status;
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
    if (ok) state = VaultStatus.unlocked;
    return ok;
  }

  /// 检查是否已有生物识别密钥（用户是否在设置里启用过）
  Future<bool> hasBiometricKey() => _manager.hasBiometricKey();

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
  Future<void> changeMasterPassword(String oldPassword, String newPassword) async {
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
