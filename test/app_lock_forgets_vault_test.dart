import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/app.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/platform/credential_identity_sync.dart';
import 'package:password_vault/core/router/app_router.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/providers/password_health_provider.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';

class _FakeSessionManager extends SessionManager {
  final AppDatabase db;
  bool locked = false;

  _FakeSessionManager(this.db);

  @override
  VaultStatus get status => locked ? VaultStatus.locked : VaultStatus.unlocked;

  @override
  AppDatabase? get database => locked ? null : db;

  @override
  Uint8List? get fieldKey =>
      locked ? null : Uint8List.fromList(List<int>.filled(32, 4));

  @override
  Future<void> initialize() async {}

  @override
  Future<void> lock() async => locked = true;
}

/// 每个 provider 现在留在内存里的值。直接 read 的话会触发重建，看不出锁定后留着什么。
class _Held extends ProviderObserver {
  final values = <ProviderBase<Object?>, Object?>{};

  @override
  void didAddProvider(
    ProviderBase<Object?> provider,
    Object? value,
    ProviderContainer container,
  ) =>
      values[provider] = value;

  @override
  void didUpdateProvider(
    ProviderBase<Object?> provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) =>
      values[provider] = newValue;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('锁定后内存里不再留着标题、用户名和搜索结果，也不清掉系统的键盘建议', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final suggestions = <Object?>[];
    CredentialIdentityChannel.debugIsSupportedOverride = true;
    addTearDown(
        () => CredentialIdentityChannel.debugIsSupportedOverride = null);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      CredentialIdentityChannel.channel,
      (call) async {
        suggestions.add(call.arguments);
        return true;
      },
    );
    final db = AppDatabase(NativeDatabase.memory());
    final manager = _FakeSessionManager(db);
    await tester.runAsync(() async {
      final repo = VaultRepository(db: db, fieldKey: manager.fieldKey!);
      for (final id in ['live', 'trashed']) {
        await repo.create(
          VaultItemModel(
            id: id,
            type: VaultItemType.login,
            title: 'SecretBank',
            subtitle: 'me',
            isFavorite: false,
            createdAt: 1,
            updatedAt: 1,
            useCount: 0,
          ),
          '{"username":"me","password":"123","urls":["bank.com"]}',
        );
      }
      await repo.delete('trashed');
    });
    final held = _Held();
    final container = ProviderContainer(
      observers: [held],
      overrides: [
        sessionManagerProvider.overrideWithValue(manager),
        routerProvider.overrideWithValue(
          GoRouter(
            routes: [
              GoRoute(path: '/', builder: (_, __) => const SizedBox.shrink()),
            ],
          ),
        ),
      ],
    );
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 60));
      }
    }

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    // 打开过密码库、废纸篓和健康页，又离开了
    final pages = [
      for (final provider in <ProviderListenable<Object?>>[
        vaultListProvider,
        trashListProvider,
        vaultTitleSortKeysProvider,
        passwordHealthReportProvider,
      ])
        container.listen(provider, (_, __) {}),
    ];
    final suggesting =
        container.listen(credentialIdentitySyncProvider, (_, __) {});
    container.read(searchNotifierProvider.notifier).search('bank');
    container.read(vaultSearchQueryProvider.notifier).state = 'bank';
    await settle();

    String text(ProviderBase<Object?> provider) {
      String items(Iterable<VaultItemModel> list) =>
          list.map((i) => '${i.title}/${i.subtitle}').join();
      return switch (held.values[provider]) {
        AsyncValue<List<VaultItemModel>> v => items(v.valueOrNull ?? const []),
        AsyncValue<PasswordHealthReport> v =>
          items(v.valueOrNull?.weak ?? const []),
        final v => '$v',
      };
    }

    final watched = <ProviderBase<Object?>>[
      vaultListProvider,
      trashListProvider,
      searchNotifierProvider,
      passwordHealthReportProvider,
    ];
    for (final p in watched) {
      expect(text(p), contains('SecretBank'), reason: '$p 解锁时有内容');
    }
    expect(held.values[vaultTitleSortKeysProvider], isNotEmpty);
    expect(suggestions, hasLength(1));
    expect(held.values[vaultSearchQueryProvider], 'bank');
    expect(held.values[credentialIdentitySyncProvider], isNotNull);

    for (final page in [...pages, suggesting]) {
      page.close();
    }
    await container.read(vaultStatusProvider.notifier).lock();
    await settle();

    for (final p in watched) {
      expect(text(p), isEmpty, reason: '$p 锁定后');
    }
    expect(held.values[vaultTitleSortKeysProvider], isEmpty);
    expect(held.values[vaultSearchQueryProvider], isNull);
    expect(held.values[credentialIdentitySyncProvider], isNull);
    expect(suggestions, hasLength(1), reason: '锁定不清空系统的建议');

    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await tester.runAsync(db.close);
    await tester.pump(const Duration(seconds: 5));
  });
}
