import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/core/platform/clipboard_bridge_provider.dart';
import 'package:password_vault/features/sync/domain/clipboard_bridge.dart';
import 'package:password_vault/features/sync/domain/sync_models.dart';
import 'package:password_vault/features/sync/presentation/confirm_identity.dart';
import 'package:password_vault/features/sync/presentation/mobile/clipboard_screen.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';
import 'package:password_vault/l10n/generated/app_localizations_zh.dart';

import '../../../support/duo.dart';
import '../../../support/shot.dart';
import '../fake_sync_service.dart';

/// 断言里用的中文文案
final zh = AppLocalizationsZh();

const longName = '市场部公用的 MacBook Pro 16 英寸（2026 年末款）';

class FakeBridge implements ClipboardBridge {
  String? text;
  final written = <String>[];

  @override
  Future<String?> read() async => text;

  @override
  Future<void> write(
    String text, {
    bool sensitive = false,
    Duration clearAfter = const Duration(seconds: 30),
  }) async =>
      written.add(text);

  @override
  Stream<CopiedText> get copied => const Stream.empty();
  @override
  Future<void> startWatching() async {}
  @override
  Future<void> stopWatching() async {}
  @override
  final ValueNotifier<bool> blockedBySystem = ValueNotifier(false);
}

VaultItemModel vaultItem(String id, String title) => VaultItemModel(
      id: id,
      type: VaultItemType.login,
      title: title,
      isFavorite: false,
      createdAt: 0,
      updatedAt: 0,
      useCount: 0,
    );

/// [page] 放在能返回的第二层，下面垫一页“首页”。冲突、剪贴板和条目详情走路由。
Widget syncApp(
  FakeSyncService sync,
  Widget page, {
  ClipboardBridge? bridge,
  IdentityMethod method = IdentityMethod.faceId,
  Future<bool> Function()? biometric,
  Future<bool> Function(String)? password,
  bool dark = false,
  Locale locale = const Locale('zh'),
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
}) {
  final router = GoRouter(
    initialLocation: '/page',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => const Scaffold(body: Text('首页')),
        routes: [
          GoRoute(path: 'page', builder: (_, __) => page),
          GoRoute(
            path: 'conflicts',
            builder: (_, __) => const Scaffold(body: Text('冲突页')),
          ),
          GoRoute(
            path: 'sync/clipboard',
            builder: (_, __) => const ClipboardScreen(),
          ),
          GoRoute(
            path: 'vault/:id',
            builder: (_, s) =>
                Scaffold(body: Text('条目 ${s.pathParameters['id']}')),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  return ProviderScope(
    overrides: [
      ...sync.overrides,
      clipboardBridgeProvider.overrideWithValue(bridge ?? FakeBridge()),
      confirmIdentityMethodProvider.overrideWith((_) => method),
      biometricPromptProvider.overrideWithValue(
        ({required reason}) => biometric?.call() ?? Future.value(true),
      ),
      verifyMasterPasswordProvider
          .overrideWithValue(password ?? (_) async => true),
      vaultListProvider.overrideWith(
        (_) => Stream.value([
          vaultItem('gh', 'GitHub'),
          vaultItem('nf', 'Netflix'),
        ]),
      ),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: shotTheme(dark: dark),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: shotLocalizations,
      routerConfig: router,
      builder: (context, child) => Directionality(
        textDirection: shotDirection(direction),
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
          ),
          child: duoBuilder(context, child),
        ),
      ),
    ),
  );
}

/// 进度条会一直转，不能用 pumpAndSettle。
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// 一台在线电脑、一台离线电脑，自己是手机。
FakeSyncService phoneSync({
  SyncState? state,
  PairingState pairing = const PairingIdle(),
  ClipboardSyncState? clipboard,
}) =>
    FakeSyncService(
      state: state ?? FakeSync.twoPeers(self: DevicePlatform.ios),
      pairing: pairing,
      clipboard: clipboard ?? FakeSync.clips(),
    );
