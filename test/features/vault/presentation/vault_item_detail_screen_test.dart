import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/core/crypto/totp.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/clipboard_service.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/vault_item_detail_screen.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const locale = Locale('zh');
  final loc = lookupAppLocalizations(locale);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> expectCanGoBack(WidgetTester tester, String itemId) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = VaultRepository(
      db: db,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
    );
    await tester.runAsync(() async {
      await repo.create(
        const VaultItemModel(
          id: 'broken',
          type: VaultItemType.login,
          title: 'broken',
          isFavorite: false,
          createdAt: 1,
          updatedAt: 1,
          useCount: 0,
        ),
        '{}',
      );
      await (db.update(db.vaultItems)..where((t) => t.id.equals('broken')))
          .write(
        const VaultItemsCompanion(
          encryptedData: Value('not-a-valid-ciphertext'),
        ),
      );
    });

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const Scaffold(body: Text('home')),
        ),
        GoRoute(
          path: '/vault/:id',
          builder: (_, state) => VaultItemDetailScreen(
            itemId: state.pathParameters['id']!,
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [vaultRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp.router(
          routerConfig: router,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pump();
    router.push('/vault/$itemId');
    await settle(tester);
    expect(find.byType(VaultItemDetailScreen), findsOneWidget);

    // 返回只剩图标，按读屏标签找
    await tester.tap(find.bySemanticsLabel(loc.vaultA11yBack));
    await settle(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(VaultItemDetailScreen), findsNothing);
    expect(find.text('home'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  }

  testWidgets('读不出的条目（健康报告可以点进来）错误页有返回按钮', (tester) async {
    await expectCanGoBack(tester, 'broken');
  });

  testWidgets('条目不存在时也有返回按钮', (tester) async {
    await expectCanGoBack(tester, 'missing');
  });

  group('整行 / 整卡点击复制', () {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    String? clipboard;

    setUp(() {
      clipboard = null;
      // 剪贴板要能读回写入的内容：清除前会读剪贴板确认是自己复制的
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        switch (call.method) {
          case 'Clipboard.setData':
            clipboard = (call.arguments as Map)['text'] as String?;
          case 'Clipboard.getData':
            return clipboard == null ? null : {'text': clipboard};
        }
        return null;
      });
    });

    tearDown(() {
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    });

    /// 建一个登录条目并打开它的详情页，返回收尾函数
    Future<Future<void> Function()> pumpLogin(
      WidgetTester tester,
      LoginData data,
    ) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = VaultRepository(
        db: db,
        fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
      );
      await tester.runAsync(() => repo.create(
            const VaultItemModel(
              id: 'login',
              type: VaultItemType.login,
              title: 'login',
              isFavorite: false,
              createdAt: 1,
              updatedAt: 1,
              useCount: 0,
            ),
            jsonEncode(data.toJson()),
          ));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [vaultRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const VaultItemDetailScreen(itemId: 'login'),
          ),
        ),
      );
      await settle(tester);
      return () async {
        await ClipboardService.clear();
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
        await tester.runAsync(db.close);
      };
    }

    testWidgets('整行点击复制用户名', (tester) async {
      final dispose = await pumpLogin(
        tester,
        const LoginData(username: 'alice@example.com', password: 'pw-secret'),
      );

      // 点的是用户名那一行的标签，不是右侧的复制图标
      await tester.tap(find.text(loc.vaultEditFieldUsername.toUpperCase()));
      await settle(tester);

      expect(clipboard, 'alice@example.com');
      expect(
        find.text(loc.vaultDetailCopiedAutoClear(loc.vaultEditFieldUsername)),
        findsOneWidget,
      );

      await dispose();
    });

    testWidgets('点显示按钮只切换显示，不会顺带复制整行', (tester) async {
      final dispose = await pumpLogin(
        tester,
        const LoginData(password: 'pw-secret'),
      );

      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await settle(tester);
      expect(find.text('pw-secret'), findsOneWidget);
      expect(clipboard, isNull);

      await dispose();
    });

    testWidgets('验证码卡片点击复制的是当前验证码，不是密钥', (tester) async {
      const secret = 'JBSWY3DPEHPK3PXP';
      final dispose = await pumpLogin(
        tester,
        const LoginData(totp: secret),
      );

      await tester.tap(find.text(loc.vaultListQuickCopyLabelTotpCode));
      await settle(tester);

      expect(clipboard, isNot(secret));
      final config = TotpConfig.tryParse(secret)!;
      final now = DateTime.now().millisecondsSinceEpoch;
      expect(
        [config.generate(now), config.generate(now - 30000)],
        contains(clipboard),
      );

      await dispose();
    });

    testWidgets('显示的验证码刚过期时点复制，复制的是新的', (tester) async {
      const uri = 'otpauth://totp/a?secret=JBSWY3DPEHPK3PXP&period=1';
      final dispose = await pumpLogin(tester, const LoginData(totp: uri));

      // 真实时间走过几个周期，但界面的计时器没机会刷新
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2100)),
      );
      final before = DateTime.now().millisecondsSinceEpoch;
      await tester.tap(find.text(loc.vaultListQuickCopyLabelTotpCode));
      final after = DateTime.now().millisecondsSinceEpoch;
      await settle(tester);

      final config = TotpConfig.tryParse(uri)!;
      expect(
        [for (var t = before; t <= after + 1000; t += 1000) config.generate(t)],
        contains(clipboard),
      );

      await dispose();
    });

    testWidgets('主按钮复制完整密码，长密码显示时每个字都在', (tester) async {
      const password = 'correct-Horse7battery!Staple-2048-Zebra#Quilt';
      final dispose = await pumpLogin(
        tester,
        const LoginData(password: password),
      );

      await tester.tap(find.text(loc.vaultListQuickCopyCopyPassword));
      await settle(tester);
      expect(clipboard, password);

      expect(find.textContaining('correct'), findsNothing);
      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await settle(tester);
      final shown = tester.widget<Text>(find.textContaining('correct'));
      expect(shown.textSpan!.toPlainText().replaceAll('\n', ''), password);
      expect(shown.semanticsLabel, password);
      expect(shown.maxLines, isNull);

      await dispose();
    });

    testWidgets('滚到底后返回和编辑仍能点，收藏和更多让出位置', (tester) async {
      final dispose = await pumpLogin(
        tester,
        LoginData(
          password: 'pw-secret',
          notes: List.filled(60, 'line').join('\n'),
        ),
      );
      final semantics = tester.ensureSemantics();
      expect(find.bySemanticsLabel(loc.vaultA11yFavorite), findsOneWidget);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
      await settle(tester);

      expect(
        find.bySemanticsLabel(loc.vaultA11yBack).hitTestable(),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(loc.commonEdit).hitTestable(),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(loc.vaultA11yFavorite).hitTestable(),
        findsNothing,
      );
      semantics.dispose();

      await dispose();
    });

    testWidgets('内容很短也能完全收起，不停在按钮收到一半的地方', (tester) async {
      final dispose = await pumpLogin(
        tester,
        const LoginData(password: 'pw-secret'),
      );
      final semantics = tester.ensureSemantics();
      final header = tester.renderObject<RenderSliverPersistentHeader>(
        find.byType(SliverPersistentHeader),
      );
      final range = header.maxExtent - header.minExtent;
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      final favorite = find.bySemanticsLabel(loc.vaultA11yFavorite);

      // 停在 70%：退回到收藏按钮完整的位置
      position.jumpTo(range * .7);
      await tester.pumpAndSettle();
      expect(position.pixels, moreOrLessEquals(range * .6, epsilon: 1));
      expect(favorite.hitTestable(), findsOneWidget);

      // 停在 85%：继续收到头
      position.jumpTo(range * .85);
      await tester.pumpAndSettle();
      expect(position.pixels, moreOrLessEquals(range, epsilon: 1));
      expect(favorite.hitTestable(), findsNothing);

      semantics.dispose();
      await dispose();
    });

    testWidgets('点收藏后图标变成已收藏', (tester) async {
      final dispose = await pumpLogin(
        tester,
        const LoginData(password: 'pw-secret'),
      );

      await tester.tap(find.bySemanticsLabel(loc.vaultA11yFavorite));
      await settle(tester);
      expect(find.byIcon(Icons.star_rounded), findsOneWidget);

      await dispose();
    });
  });
}
