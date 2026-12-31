import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/away_clear.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/sync/providers/sync_providers.dart';
import '../../features/sync/service/lan_sync_service.dart';
import '../security/session_manager.dart';
import 'linux_system_lock.dart';

/// 人离开了电脑的几种情况，名字和 windows/runner/flutter_window.cpp 里的一致。
/// 可能同时有几种：锁屏后又睡眠，醒来时屏幕还锁着。
enum SystemAway { sleep, lock, switched }

/// Windows、Linux：电脑睡眠、锁屏、切换到别的用户时锁上密码库，和自动锁定的设置无关。
/// Mac 由 MacDesktopHost 做。
///
/// 不放进 widget 树：窗口最小化时 Flutter 不出帧，widget 不会重建。
class SystemLockHost {
  SystemLockHost(this._container);

  static const channel = MethodChannel('com.sen.password_vault/system_lock');

  final ProviderContainer _container;
  final _away = <SystemAway>{};

  Future<void> start() async {
    _container.listen(vaultStatusProvider, (_, status) {
      // 能在窗口里解锁，说明屏幕没锁。锁屏程序中途退出、不会再说“解开了”时靠这里恢复
      if (status == VaultStatus.unlocked) {
        _away.clear();
        _updateSync();
      }
      // 窗口最小化时不出帧，补画一帧：缩略图、下次露面时都不是锁定前的内容
      if (!SchedulerBinding.instance.framesEnabled) {
        SchedulerBinding.instance.scheduleForcedFrame();
      }
    });
    if (defaultTargetPlatform == TargetPlatform.linux) {
      await LinuxSystemLock(onAway: onAway, onLock: lockVault).start();
      return;
    }
    channel.setMethodCallHandler((call) async {
      final reason = SystemAway.values.asNameMap()[call.method];
      if (reason != null) onAway(reason, call.arguments as bool);
      return null;
    });
  }

  @visibleForTesting
  void onAway(SystemAway reason, bool away) {
    away ? _away.add(reason) : _away.remove(reason);
    _updateSync();
    if (away) lockVault();
  }

  void lockVault() {
    AwayClear.systemLocks.value++;
    if (_container.read(vaultStatusProvider) != VaultStatus.unlocked) return;
    unawaited(
      _container.read(vaultStatusProvider.notifier).lock(auto: true),
    );
  }

  /// 人不在时同步服务不碰剪贴板
  void _updateSync() {
    try {
      final sync = _container.read(syncServiceProvider);
      if (sync is LanSyncService) sync.setScreenLocked(_away.isNotEmpty);
    } catch (_) {
      // 没有接上同步服务（测试、演示）
    }
  }
}
