import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/clipboard_bridge_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../vault/providers/vault_providers.dart';
import '../domain/sync_models.dart';
import 'lan_peer_discovery.dart';
import 'lan_sync_service.dart';
import 'linux_secret_store.dart';
import 'sync_profile.dart';

/// 真正的同步服务：`syncServiceProvider.overrideWith(createLanSyncService)`。
///
/// 要在 SessionManager 初始化之后、启动时就读一次，不能等到打开同步页面。
LanSyncService createLanSyncService(Ref ref) {
  final platform = DevicePlatform.parse(Platform.operatingSystem);
  final service = LanSyncService(
    session: ref.watch(sessionManagerProvider),
    discovery: LanPeerDiscovery(),
    clipboardBridge: ref.watch(clipboardBridgeProvider),
    secrets: platform == DevicePlatform.linux
        ? LinuxSecretStore(KeychainSecretStore())
        : KeychainSecretStore(),
    platform: platform,
    defaultName: _defaultName(platform),
    onVaultChanged: () {
      // 列表、搜索和自动填充索引跟着数据库变；正打开着的详情和自动备份要另外通知
      ref.invalidate(vaultItemDetailProvider);
      ref.read(vaultRepositoryProvider)?.onChanged?.call();
    },
  );
  unawaited(service.start());

  // 系统会冻结后台的手机 App，留着的连接只会变成半开的
  final lifecycle = AppLifecycleListener(
    onHide: platform.isDesktop ? null : () => service.setForeground(false),
    onShow: platform.isDesktop ? null : () => service.setForeground(true),
    onResume: service.recheckPermission,
  );
  ref.onDispose(() {
    lifecycle.dispose();
    unawaited(service.dispose());
  });
  return service;
}

/// 系统不给 App 看手机的名字，用户可以在同步页面里改
String _defaultName(DevicePlatform platform) => switch (platform) {
      DevicePlatform.ios => 'iPhone',
      DevicePlatform.android => 'Android',
      _ => Platform.localHostname
          .replaceFirst(RegExp(r'\.(local|lan)$'), '')
          .replaceAll('-', ' '),
    };
