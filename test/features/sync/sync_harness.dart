import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/features/sync/presentation/confirm_identity.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../support/duo.dart';
import '../../support/shot.dart';
import 'fake_sync_service.dart';

VaultItemModel syncItem(String id, String title, String subtitle,
        {String? brand}) =>
    VaultItemModel(
      id: id,
      type: VaultItemType.login,
      title: title,
      subtitle: subtitle,
      isFavorite: false,
      createdAt: 1741400000000,
      updatedAt: 1788400000000,
      useCount: 0,
      iconType: brand == null ? VaultIconType.auto : VaultIconType.preset,
      iconValue: brand,
    );

/// 打开“设备”或“两边都改过”。前面垫一页，返回时能看出来。
Future<void> pumpSync(
  WidgetTester tester,
  FakeSyncService service,
  Widget page, {
  bool dark = false,
  Locale locale = const Locale('zh'),
  double textScale = 1,
  IdentityMethod identity = IdentityMethod.touchId,
  Future<bool> Function()? biometric,
  Future<bool> Function(String)? password,
  List<Override> overrides = const [],
}) async {
  final nav = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        ...service.overrides,
        ...overrides,
        vaultListProvider.overrideWith(
          (_) => Stream.value([
            syncItem('gh', 'GitHub', 'linyi@example.com', brand: 'github'),
            syncItem('wifi', '家里的 Wi-Fi', 'home-5G'),
            for (var i = 0; i < 40; i++) syncItem('i$i', '条目 $i', ''),
          ]),
        ),
        confirmIdentityMethodProvider.overrideWith((_) async => identity),
        biometricPromptProvider.overrideWithValue(
          ({required reason}) async => await biometric?.call() ?? true,
        ),
        verifyMasterPasswordProvider
            .overrideWithValue(password ?? (_) async => true),
      ],
      child: MaterialApp(
        navigatorKey: nav,
        debugShowCheckedModeBanner: false,
        theme: shotTheme(dark: dark),
        locale: locale,
        localizationsDelegates: shotLocalizations,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: Directionality(
            textDirection: shotDirection(Directionality.of(context)),
            child: duoBuilder(context, child),
          ),
        ),
        home: const Scaffold(body: Text('上一页')),
      ),
    ),
  );
  nav.currentState!.push(
    PageRouteBuilder<void>(pageBuilder: (_, __, ___) => page),
  );
  // 页面里有转圈时不能用 pumpAndSettle
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// 关掉页面，计时器和取消配对都要在测试结束前跑完。
Future<void> leaveSync(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
}
