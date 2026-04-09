import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/session_manager.dart';

/// 全局 SessionManager 单例
final sessionManagerProvider = Provider<SessionManager>((ref) {
  return SessionManager();
});

/// Vault 状态 provider
final vaultStatusProvider = StateNotifierProvider<VaultStatusNotifier, VaultStatus>((ref) {
  final manager = ref.watch(sessionManagerProvider);
  return VaultStatusNotifier(manager);
});

class VaultStatusNotifier extends StateNotifier<VaultStatus> {
  final SessionManager _manager;

  VaultStatusNotifier(this._manager) : super(VaultStatus.uninitialized) {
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
  Future<bool> unlockWithBiometrics() async {
    final ok = await _manager.unlockWithBiometrics();
    if (ok) state = VaultStatus.unlocked;
    return ok;
  }

  /// 检查是否已有生物识别密钥（用户是否在设置里启用过）
  Future<bool> hasBiometricKey() => _manager.hasBiometricKey();

  /// 保存 key 到 Keychain 以供生物识别使用
  Future<void> saveBiometricKey() async {
    await _manager.saveMasterKeyForBiometrics();
  }

  /// 锁定
  Future<void> lock() async {
    await _manager.lock();
    state = VaultStatus.locked;
  }
}
