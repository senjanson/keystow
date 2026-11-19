import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/router/main_shell.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/core/theme/app_skin.dart';
import 'package:password_vault/core/theme/app_theme.dart';
import 'package:password_vault/core/theme/glass_dialog.dart';
import 'package:password_vault/core/theme/skins/aurora_skin.dart';
import 'package:password_vault/core/theme/skins/paper_skin.dart';
import 'package:password_vault/core/theme/skins/vault_night_skin.dart';
import 'package:password_vault/features/auth/presentation/forgot_master_password_screen.dart';
import 'package:password_vault/features/auth/presentation/setup_master_password_screen.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/providers/category_provider.dart';
import 'package:password_vault/features/settings/data/vault_id.dart';
import 'package:password_vault/features/settings/presentation/backup_restore_flow.dart';
import 'package:password_vault/features/settings/presentation/import_progress_dialog.dart';
import 'package:password_vault/features/settings/presentation/restore_screen.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/health_report_screen.dart';
import 'package:password_vault/features/vault/presentation/vault_item_edit_screen.dart';
import 'package:password_vault/features/vault/presentation/vault_list_screen.dart';
import 'package:password_vault/features/vault/providers/password_health_provider.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

/// 阶段 4 第二批迁移（4.12、N4、N5、N7）：建库、忘记主密码、恢复、弹窗、首页、
/// 编辑、健康页在两套深色和纸感浅色下都能画出来、不溢出；N7 改成 16 的页面再在
/// 375 宽、中英文、文字放大 1.3 倍下各画一次。

final _skins = <(String, AppSkin)>[
  ('极光玻璃·深', auroraDark),
  ('深夜保险库', vaultNightDark),
  ('暖调纸感·浅', paperLight),
];

/// N7 走查用：(语言, 文字缩放)
const _layouts = <(Locale, double)>[
  (Locale('zh'), 1.0),
  (Locale('zh'), 1.3),
  (Locale('en'), 1.0),
  (Locale('en'), 1.3),
];

class _Session extends SessionManager {
  final VaultStatus fixedStatus;
  final AppDatabase? db;
  _Session(this.fixedStatus, {this.db});

  @override
  VaultStatus get status => fixedStatus;

  @override
  AppDatabase? get database => db;

  @override
  Uint8List? get fieldKey => Uint8List.fromList(List<int>.filled(32, 5));

  @override
  Future<void> initialize() async {}
}

Widget _textScale(BuildContext context, Widget? child, double scale) =>
    MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(scale),
      ),
      child: child!,
    );

MaterialApp _app(
  AppSkin skin,
  Widget home, {
  Locale locale = const Locale('zh'),
  double textScale = 1,
}) {
  return MaterialApp(
    theme: AppTheme.fromSkin(skin),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => _textScale(context, child, textScale),
    home: home,
  );
}

/// iPhone 逻辑宽 375（应用按 375 宽缩放，测试里直接用 375）
void _use375(WidgetTester tester) {
  tester.view.physicalSize = const Size(375 * 3, 812 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> _settle(WidgetTester tester, {int rounds = 8}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 60));
  }
}

/// 等到 [finder] 出现（数据库读取走真实异步，轮数不固定）
Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 40 && finder.evaluate().isEmpty; i++) {
    await _settle(tester, rounds: 1);
  }
  expect(finder, findsWidgets);
}

/// 卸载页面并走完 drift 取消 stream 的定时器
Future<void> _dispose(WidgetTester tester, [AppDatabase? db]) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
  if (db != null) await tester.runAsync(db.close);
}

VaultRepository _repo(AppDatabase db) => VaultRepository(
      db: db,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
    );

Future<void> _createLogin(
  VaultRepository repo,
  String id,
  String password, {
  String? title,
}) =>
    repo.create(
      VaultItemModel(
        id: id,
        type: VaultItemType.login,
        title: title ?? id,
        isFavorite: false,
        createdAt: 1,
        updatedAt: 1,
        useCount: 0,
      ),
      '{"username":"me@example.com","password":"$password"}',
    );

/// 弹窗外面那层遮罩的颜色（页面路由自己的 barrier 没有颜色，排除掉）
Color? _dialogBarrierColor(WidgetTester tester) {
  final colors = tester
      .widgetList<ModalBarrier>(find.byType(ModalBarrier))
      .map((b) => b.color)
      .whereType<Color>()
      .where((c) => c.a > 0)
      .toList();
  return colors.isEmpty ? null : colors.last;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const authChannel = MethodChannel('plugins.flutter.io/local_auth');

  setUp(() {
    // 让建库页显示生物识别那一行（GlassRow + 开关）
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

  group('建库页', () {
    for (final (name, skin) in _skins) {
      for (final (locale, scale) in _layouts) {
        testWidgets('$name · ${locale.languageCode} · ×$scale', (tester) async {
          _use375(tester);
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                sessionManagerProvider.overrideWithValue(
                  _Session(VaultStatus.uninitialized),
                ),
              ],
              child: _app(
                skin,
                const SetupMasterPasswordScreen(),
                locale: locale,
                textScale: scale,
              ),
            ),
          );
          await _settle(tester, rounds: 3);
          expect(tester.takeException(), isNull);

          // 弱密码：强度条和提示文字变成 danger
          await tester.enterText(find.byType(EditableText).first, '12345678');
          await tester.pump();
          expect(tester.takeException(), isNull);
          final loc = lookupAppLocalizations(locale);
          final weak =
              tester.widget<Text>(find.text(loc.authSetupStrengthWeak));
          expect(weak.style?.color, skin.danger);

          // 主按钮用强调色，文字用 onAccent
          final create =
              tester.widget<Text>(find.text(loc.authSetupCreateButton));
          expect(create.style?.color, skin.onAccent);
        });
      }
    }
  });

  group('忘记主密码页', () {
    for (final (name, skin) in _skins) {
      for (final (locale, scale) in _layouts) {
        testWidgets('$name · ${locale.languageCode} · ×$scale', (tester) async {
          _use375(tester);
          await tester.pumpWidget(
            _app(
              skin,
              const ForgotMasterPasswordScreen(),
              locale: locale,
              textScale: scale,
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
          final loc = lookupAppLocalizations(locale);
          final body =
              tester.widget<Text>(find.text(loc.lockForgotRestoreBody));
          expect(body.style?.color, skin.textSecondary);
        });
      }
    }
  });

  group('恢复页', () {
    const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
    late Directory tmp;

    setUp(() {
      tmp = Directory.systemTemp.createTempSync('skin_batch2_restore');
      final backups = Directory('${tmp.path}/backups')..createSync();
      File('${backups.path}/'
              'pv_auto_u2026-11-01T08-00-00-000-0001_0123456789ab.pvbak')
          .writeAsStringSync('x');
      SharedPreferences.setMockInitialValues({
        'auto_backup_directory': backups.path,
      });
      messenger.setMockMethodCallHandler(pathProvider, (_) async => tmp.path);
    });

    tearDown(() {
      messenger.setMockMethodCallHandler(pathProvider, null);
      tmp.deleteSync(recursive: true);
    });

    for (final (name, skin) in _skins) {
      testWidgets('$name · 还没有密码库', (tester) async {
        _use375(tester);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sessionManagerProvider.overrideWithValue(
                _Session(VaultStatus.uninitialized),
              ),
            ],
            child: _app(skin, const RestoreScreen(), textScale: 1.3),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      });

      testWidgets('$name · 备份列表', (tester) async {
        _use375(tester);
        final db = AppDatabase(NativeDatabase.memory());
        await tester.runAsync(
          () => db.setSetting(vaultIdSettingKey, '0123456789ab'),
        );
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sessionManagerProvider.overrideWithValue(
                _Session(VaultStatus.unlocked, db: db),
              ),
            ],
            child: _app(skin, const RestoreScreen(), textScale: 1.3),
          ),
        );
        await _settle(tester, rounds: 5);
        expect(tester.takeException(), isNull);
        final loc = lookupAppLocalizations(const Locale('zh'));
        expect(find.textContaining(loc.restoreThisVault), findsOneWidget);
        await _dispose(tester, db);
      });
    }
  });

  group('弹窗', () {
    for (final (name, skin) in _skins) {
      testWidgets('$name · 确认框遮罩用皮肤的 scrim，底色看得清', (tester) async {
        _use375(tester);
        await tester.pumpWidget(
          _app(
            skin,
            Builder(
              builder: (context) => TextButton(
                onPressed: () => showGlassConfirm(
                  context: context,
                  title: '删除条目',
                  content: '删除后可在废纸篓找回',
                  cancelLabel: '取消',
                  confirmLabel: '删除',
                  destructive: true,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        expect(_dialogBarrierColor(tester), skin.scrim);

        // 底色是不透明卡片色（玻璃皮肤留 8% 透明度），不是写死的近白
        final box = tester
            .widgetList<Container>(
              find.descendant(
                of: find.byType(GlassDialog),
                matching: find.byType(Container),
              ),
            )
            .map((c) => c.decoration)
            .whereType<BoxDecoration>()
            .firstWhere((d) => d.boxShadow != null);
        final glass = skin.surfaceMaterial == SkinSurfaceMaterial.glass;
        expect(
          box.color,
          glass
              ? skin.surfaceOpaque.withValues(alpha: 0.92)
              : skin.surfaceOpaque,
        );

        final content = tester.widget<Text>(find.text('删除后可在废纸篓找回'));
        expect(content.style?.color, skin.textSecondary);
        final confirm = tester.widget<Text>(find.text('删除'));
        expect(confirm.style?.color, skin.danger);
      });

      testWidgets('$name · 备份密码框（带错误）和导入进度框', (tester) async {
        _use375(tester);
        late BuildContext ctx;
        await tester.pumpWidget(
          _app(
            skin,
            Builder(
              builder: (context) {
                ctx = context;
                return const SizedBox.expand();
              },
            ),
          ),
        );
        final loc = lookupAppLocalizations(const Locale('zh'));

        showDialog<String>(
          context: ctx,
          barrierColor: ctx.skin.scrim,
          builder: (_) => const BackupPasswordDialog(
            title: '输入备份密码',
            error: '密码不对',
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          tester.widget<Text>(find.text('密码不对')).style?.color,
          skin.danger,
        );
        Navigator.of(ctx).pop();
        await tester.pumpAndSettle();

        final close = showImportProgressDialog(
          ctx,
          loc,
          progress: ValueNotifier((3, 10)),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
        expect(_dialogBarrierColor(tester), skin.scrim);
        expect(
            find.text(loc.settingsImportProgressCount(3, 10)), findsOneWidget);
        close();
        await tester.pump(const Duration(milliseconds: 400));
      });
    }
  });

  group('首页', () {
    Future<(AppDatabase, GoRouter)> pumpHome(
      WidgetTester tester,
      AppSkin skin,
    ) async {
      _use375(tester);
      final db = AppDatabase(NativeDatabase.memory());
      final repo = _repo(db);
      await tester.runAsync(() async {
        for (var i = 0; i < 14; i++) {
          final n = i.toString().padLeft(2, '0');
          await _createLogin(repo, 'id$n', 'pw$n', title: 'Item $n');
        }
      });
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
      await _settle(tester);
      await _waitFor(tester, find.textContaining('Item '));
      return (db, router);
    }

    for (final (name, skin) in _skins) {
      testWidgets('$name · 吸顶搜索区：玻璃皮肤模糊、实色皮肤不模糊', (tester) async {
        final (db, _) = await pumpHome(tester, skin);
        expect(tester.takeException(), isNull);

        // 往上滚，让大标题收起、吸顶区盖在列表上
        await tester.drag(
          find
              .byWidgetPredicate(
                (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
              )
              .first,
          const Offset(0, -400),
        );
        await _settle(tester);
        expect(tester.takeException(), isNull);

        final header = find.byWidgetPredicate(
          (w) =>
              w is SliverPersistentHeader &&
              w.pinned &&
              w.delegate.runtimeType.toString() ==
                  '_SearchFilterHeaderDelegate',
        );
        expect(header, findsOneWidget);
        final blurs = find.descendant(
          of: header,
          matching: find.byType(BackdropFilter),
        );
        final glass = skin.surfaceMaterial == SkinSurfaceMaterial.glass;
        // 吸顶区里的搜索药丸本身也按材质模糊，所以玻璃皮肤至少两层
        if (glass) {
          expect(blurs, findsAtLeastNWidgets(2));
        } else {
          expect(blurs, findsNothing);
          final fills = tester
              .widgetList<ColoredBox>(
                find.descendant(of: header, matching: find.byType(ColoredBox)),
              )
              .map((b) => b.color);
          expect(fills, contains(skin.bgTop));
        }
        await _dispose(tester, db);
      });

      testWidgets('$name · 搜索结果：键盘弹起时最后一条能滚到键盘上方', (tester) async {
        final (db, _) = await pumpHome(tester, skin);
        await tester.tap(find.byIcon(Icons.search_rounded).first);
        await _settle(tester);
        await tester.enterText(find.byType(TextField), 'Item');
        await _settle(tester);
        await _waitFor(tester, find.textContaining('Item '));

        // 模拟键盘弹起：底部导航隐藏，搜索页随 Scaffold 缩到键盘上方
        const keyboard = 300.0;
        tester.view.viewInsets = const FakeViewPadding(bottom: keyboard * 3);
        await _settle(tester);
        expect(tester.takeException(), isNull);

        final results = find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        );
        await tester.fling(results.last, const Offset(0, -3000), 3000);
        await _settle(tester);
        final position = tester.state<ScrollableState>(results.last).position;
        expect(position.pixels, position.maxScrollExtent);
        // 滚到底时最靠下的那条结果整条在键盘上方
        final bottoms = find
            .textContaining('Item ')
            .evaluate()
            .map((e) => tester.getRect(find.byWidget(e.widget)).bottom);
        expect(bottoms, isNotEmpty);
        expect(
          bottoms.reduce((a, b) => a > b ? a : b),
          lessThanOrEqualTo(812 - keyboard),
        );
        expect(tester.takeException(), isNull);

        tester.view.resetViewInsets();
        await _dispose(tester, db);
      });
    }
  });

  group('编辑页', () {
    for (final (name, skin) in _skins) {
      for (final (locale, scale) in _layouts) {
        testWidgets('$name · ${locale.languageCode} · ×$scale', (tester) async {
          _use375(tester);
          final db = AppDatabase(NativeDatabase.memory());
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                vaultRepositoryProvider.overrideWithValue(_repo(db)),
                categoryRepositoryProvider.overrideWithValue(
                  CategoryRepository(db: db),
                ),
              ],
              child: _app(
                skin,
                const VaultItemEditScreen(),
                locale: locale,
                textScale: scale,
              ),
            ),
          );
          await _settle(tester);
          expect(tester.takeException(), isNull);

          // 加一行自定义字段，看字段行、添加行、分割线都不溢出
          final loc = lookupAppLocalizations(locale);
          final add = find.text(loc.vaultEditAddCustomField);
          await tester.scrollUntilVisible(
            add,
            200,
            scrollable: find
                .byWidgetPredicate(
                  (w) =>
                      w is Scrollable && w.axisDirection == AxisDirection.down,
                )
                .first,
          );
          await tester.tap(add);
          await _settle(tester, rounds: 3);
          expect(tester.takeException(), isNull);

          await _dispose(tester, db);
        });
      }
    }
  });

  group('健康页', () {
    for (final (name, skin) in _skins) {
      for (final (locale, scale) in _layouts) {
        testWidgets('$name · ${locale.languageCode} · ×$scale', (tester) async {
          _use375(tester);
          final db = AppDatabase(NativeDatabase.memory());
          final repo = _repo(db);
          await tester.runAsync(() async {
            await _createLogin(repo, 'weak', '123',
                title: 'A very long title for a weak entry');
            await _createLogin(repo, 'dup1', 'unique-Pass-word-42!x');
            await _createLogin(repo, 'dup2', 'unique-Pass-word-42!x');
          });
          await tester.pumpWidget(
            ProviderScope(
              overrides: [vaultRepositoryProvider.overrideWithValue(repo)],
              child: _app(
                skin,
                const HealthReportScreen(),
                locale: locale,
                textScale: scale,
              ),
            ),
          );
          for (var i = 0; i < 6; i++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 100)),
            );
            await tester.pump(const Duration(milliseconds: 100));
          }
          expect(tester.takeException(), isNull);
          expect(find.text('dup1'), findsOneWidget);
          await _dispose(tester, db);
        });
      }
    }
  });
}
