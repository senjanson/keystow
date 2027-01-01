import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/router/main_shell.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/core/theme/app_skin.dart';
import 'package:password_vault/core/theme/app_theme.dart';
import 'package:password_vault/core/theme/keywall_skin.dart';
import 'package:password_vault/features/auth/presentation/lock_screen.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/providers/category_provider.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/vault_item_detail_screen.dart';
import 'package:password_vault/features/vault/presentation/vault_list_screen.dart';
import 'package:password_vault/features/vault/providers/password_health_provider.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../support/biometrics.dart';

/// 浅色、深色下，主要页面都能正常画出来、没有溢出；文字和底色对比度够用。
class _LockedSession extends SessionManager {
  @override
  VaultStatus get status => VaultStatus.locked;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> lock() async {}

  @override
  Future<bool> hasBiometricKey() async => true;

  @override
  Future<bool> needsPasswordUnlock() async => false;

  @override
  Future<bool> unlockWithBiometrics({required String reason}) async => false;
}

const _skins = <(String, AppSkin)>[
  ('浅色', keywallLight),
  ('深色', keywallDark),
];

/// WCAG 相对亮度对比度。半透明前景先叠到背景上再算。
double _contrast(Color fg, Color bg) {
  final f = Color.alphaBlend(fg, bg).computeLuminance();
  final g = bg.computeLuminance();
  final hi = f > g ? f : g;
  final lo = f > g ? g : f;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const authChannel = MethodChannel('plugins.flutter.io/local_auth');

  setUp(() {
    mockAndroidBiometrics();
    messenger.setMockMethodCallHandler(authChannel, (call) async {
      return switch (call.method) {
        'getAvailableBiometrics' => <String>['face'],
        'isDeviceSupported' => true,
        _ => null,
      };
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(authChannel, null);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  void usePhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1125, 2436);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<(AppDatabase, VaultRepository)> seed(WidgetTester tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = VaultRepository(
      db: db,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
    );
    await tester.runAsync(() async {
      await repo.create(
        const VaultItemModel(
          id: 'login',
          type: VaultItemType.login,
          title: 'GitHub',
          subtitle: 'me@example.com',
          isFavorite: true,
          createdAt: 1,
          updatedAt: 1,
          useCount: 0,
        ),
        '{"username":"me@example.com","password":"Correct-Horse-9",'
        '"urls":["https://github.com"],"totp":"JBSWY3DPEHPK3PXP"}',
      );
      await repo.create(
        const VaultItemModel(
          id: 'card',
          type: VaultItemType.card,
          title: 'Visa',
          isFavorite: false,
          createdAt: 2,
          updatedAt: 2,
          useCount: 0,
        ),
        '{"cardholderName":"ME","number":"4111111111111111"}',
      );
      await repo.create(
        const VaultItemModel(
          id: 'note',
          type: VaultItemType.secureNote,
          title: 'Wi-Fi',
          isFavorite: false,
          createdAt: 3,
          updatedAt: 3,
          useCount: 0,
        ),
        '{"notes":"hello"}',
      );
    });
    return (db, repo);
  }

  group('对比度', () {
    for (final (name, skin) in _skins) {
      test(name, () {
        final card = skin.surfaceOpaque;
        // 正文在卡片上、在背景上都要清楚
        expect(_contrast(skin.textPrimary, card), greaterThan(7));
        expect(_contrast(skin.textPrimary, skin.bg), greaterThan(7));
        // 次要文字至少到正文小字的 4.5
        expect(_contrast(skin.textSecondary, card), greaterThan(4.5));
        // 辅助文字也是正文大小，写在背景、卡片、浅底上都要够
        for (final ground in [skin.bg, card, skin.fillSubtle]) {
          expect(_contrast(skin.textTertiary, ground), greaterThan(4.5));
        }
        // 强调色按钮上的字
        expect(_contrast(skin.onAccent, skin.accent), greaterThan(4.5));
        expect(_contrast(skin.onStrongFill, skin.strongFill), greaterThan(7));
        expect(_contrast(skin.onNoticeFill, skin.noticeFill), greaterThan(4.5));
        // 导航：选中和未选中的文字
        expect(
          _contrast(skin.onNavBarSelected, skin.navBarSelected),
          greaterThan(7),
        );
        expect(_contrast(skin.navBarIdle, skin.navBarFill), greaterThan(4.5));
        // 强调色块、开关看得出来
        expect(_contrast(skin.accent, card), greaterThan(3));
        // 会当文字用的颜色
        for (final c in [
          skin.accentText,
          skin.success,
          skin.warning,
          skin.danger,
          skin.passwordDigit,
          skin.passwordSymbol,
        ]) {
          expect(_contrast(c, card), greaterThan(4.5));
          expect(_contrast(c, skin.bg), greaterThan(4.5));
        }
      });
    }
  });

  group('ThemeData 跟皮肤', () {
    for (final (name, skin) in _skins) {
      test(name, () {
        final theme = AppTheme.fromSkin(skin);
        expect(theme.extension<AppSkin>(), same(skin));
        expect(theme.brightness, skin.brightness);
        expect(theme.textSelectionTheme.cursorColor, skin.accent);
        final overlay = AppTheme.overlayStyleFor(skin);
        // 深色皮肤：Android 图标浅色、iOS 按深色背景处理
        expect(
          overlay.statusBarIconBrightness,
          skin.isDark ? Brightness.light : Brightness.dark,
        );
        expect(overlay.statusBarBrightness, skin.brightness);
      });
    }
  });

  group('锁屏', () {
    for (final (name, skin) in _skins) {
      testWidgets(name, (tester) async {
        usePhone(tester);
        final container = ProviderContainer(
          overrides: [
            sessionManagerProvider.overrideWithValue(_LockedSession())
          ],
        );
        addTearDown(container.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.fromSkin(skin),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const LockScreen(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        expect(find.text('Keystow'), findsOneWidget);
      });
    }
  });

  group('首页（在底部导航里）', () {
    for (final (name, skin) in _skins) {
      testWidgets(name, (tester) async {
        usePhone(tester);
        final (db, repo) = await seed(tester);
        final router = GoRouter(
          initialLocation: '/vault',
          routes: [
            ShellRoute(
              builder: (_, __, child) => MainShell(child: child),
              routes: [
                GoRoute(
                  path: '/vault',
                  builder: (_, __) => const VaultListScreen(),
                ),
                for (final p in ['/generator', '/settings'])
                  GoRoute(path: p, builder: (_, __) => const SizedBox()),
              ],
            ),
          ],
        );
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              vaultRepositoryProvider.overrideWithValue(repo),
              categoryRepositoryProvider.overrideWithValue(
                CategoryRepository(db: db),
              ),
              passwordHealthReportProvider
                  .overrideWith((ref) => PasswordHealthReport.empty),
            ],
            child: MaterialApp.router(
              theme: AppTheme.fromSkin(skin),
              locale: const Locale('zh'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            ),
          ),
        );
        await settle(tester);
        expect(tester.takeException(), isNull);
        expect(find.text('GitHub'), findsWidgets);
        expect(find.text('Visa'), findsOneWidget);

        // 往上滚，大标题收起、吸顶区盖住列表，都不应出错
        await tester.drag(find.text('Wi-Fi'), const Offset(0, -300));
        await settle(tester);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
        await tester.runAsync(db.close);
      });
    }
  });

  group('详情页', () {
    for (final (name, skin) in _skins) {
      testWidgets(name, (tester) async {
        usePhone(tester);
        final (db, repo) = await seed(tester);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [vaultRepositoryProvider.overrideWithValue(repo)],
            child: MaterialApp(
              theme: AppTheme.fromSkin(skin),
              locale: const Locale('zh'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const VaultItemDetailScreen(itemId: 'login'),
            ),
          ),
        );
        await settle(tester);
        expect(tester.takeException(), isNull);
        expect(find.text('GitHub'), findsWidgets);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
        await tester.runAsync(db.close);
      });
    }
  });
}
