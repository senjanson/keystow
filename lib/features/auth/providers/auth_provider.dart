import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/session_manager.dart';

/// 全局 SessionManager 单例
final sessionManagerProvider = Provider<SessionManager>((ref) {
  return SessionManager();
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

  VaultStatusNotifier(this._ref, this._manager) : super(VaultStatus.uninitialized) {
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

  /// 保存 key 到 Keychain 以供生物识别使用
  Future<void> saveBiometricKey() async {
    await _manager.saveMasterKeyForBiometrics();
  }

  /// 修改主密码后刷新依赖当前 session key 的 provider。
  Future<void> changeMasterPassword(String oldPassword, String newPassword) async {
    await _manager.changeMasterPassword(oldPassword, newPassword);
    _ref.read(sessionRevisionProvider.notifier).state++;
    state = _manager.status;
  }

  /// 锁定
  Future<void> lock() async {
    await _manager.lock();
    state = VaultStatus.locked;
  }
}
