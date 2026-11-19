import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/core/theme/app_skin.dart';
import 'package:password_vault/core/theme/app_theme.dart';
import 'package:password_vault/core/theme/skins/aurora_skin.dart';
import 'package:password_vault/core/theme/skins/paper_skin.dart';
import 'package:password_vault/core/theme/skins/vault_night_skin.dart';
import 'package:password_vault/features/categories/domain/category_model.dart';
import 'package:password_vault/features/categories/presentation/category_manage_screen.dart';
import 'package:password_vault/features/categories/providers/category_provider.dart';
import 'package:password_vault/features/generator/presentation/generator_bottom_sheet.dart';
import 'package:password_vault/features/generator/presentation/generator_screen.dart';
import 'package:password_vault/features/generator/providers/generator_providers.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/totp_scanner_screen.dart';
import 'package:password_vault/features/vault/presentation/trash_screen.dart';
import 'package:password_vault/features/vault/presentation/vault_icon_picker.dart';
import 'package:password_vault/features/vault/presentation/vault_item_detail_screen.dart';
import 'package:password_vault/features/vault/presentation/widgets/vault_item_icon.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

/// 阶段 4 第一批迁移（4.10～4.12、N7）：分类管理、图标选择、生成器弹窗 / 页签、
/// 废纸篓、扫码页、详情页在两套深色和纸感浅色下都能画出来、不溢出；
/// 每套皮肤再在 375 宽、中英文、文字放大 1.3 倍下各画一次（N7 改成 16 后的走查）。
///
/// 测试默认字体每个字都是 1em 宽的方块，英文比真机宽一倍左右，量不出真实的溢出。
/// 所以先从 Flutter SDK 自带的 material_fonts 加载 Roboto 顶替默认字体：英文按真实
/// 字宽排版，中文 Roboto 里没有，仍回退到 1em 方块（和真实中文字宽一致）。
/// 找不到 SDK 字体时英文组合跳过。

final _skins = <(String, AppSkin)>[
  ('极光玻璃·深', auroraDark),
  ('深夜保险库', vaultNightDark),
  ('暖调纸感·浅', paperLight),
];

/// (语言, 文字缩放)
const _layouts = <(Locale, double)>[
  (Locale('zh'), 1.0),
  (Locale('zh'), 1.3),
  (Locale('en'), 1.0),
  (Locale('en'), 1.3),
];

/// Flutter SDK 自带的 Roboto（`flutter precache` 下载的 material_fonts）
final _robotoDir = '${Platform.environment['FLUTTER_ROOT']}'
    '/bin/cache/artifacts/material_fonts';
const _robotoFiles = [
  'Roboto-Regular.ttf',
  'Roboto-Medium.ttf',
  'Roboto-Bold.ttf',
];
final _hasRoboto = Platform.environment['FLUTTER_ROOT'] != null &&
    _robotoFiles.every((f) => File('$_robotoDir/$f').existsSync());

Future<void> _loadRoboto() async {
  final loader = FontLoader('Roboto');
  for (final f in _robotoFiles) {
    loader.addFont(
      File('$_robotoDir/$f').readAsBytes().then(ByteData.sublistView),
    );
  }
  await loader.load();
}

Widget _app({
  required AppSkin skin,
  required Locale locale,
  required double scale,
  required Widget home,
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      theme: AppTheme.fromSkin(skin),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
        ),
        child: child!,
      ),
      home: home,
    ),
  );
}

/// 375 × 812 的逻辑尺寸
void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1125, 2436);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 60));
  }
}

/// 生成器历史：固定几条，不连数据库
class _FixedHistory extends GeneratorHistoryNotifier {
  _FixedHistory(List<String> history) : super(_NoSession()) {
    state = history;
  }

  @override
  Future<void> add(String password) async {}
}

class _NoSession implements SessionManager {
  @override
  AppDatabase? get database => null;

  @override
  Uint8List? get fieldKey => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  if (_hasRoboto) setUpAll(_loadRoboto);

  for (final (skinName, skin) in _skins) {
    for (final (locale, scale) in _layouts) {
      final tag = '$skinName / ${locale.languageCode} ×$scale';
      // 没有真实字宽的英文排版量出来的溢出不可信
      final skip = locale.languageCode == 'en' && !_hasRoboto;

      testWidgets('分类管理和编辑弹窗：$tag', (tester) async {
        _phone(tester);
        final cats = [
          for (final (i, c) in kCategoryColors.take(4).indexed)
            CategoryModel(
              id: 'c$i',
              name: i == 0 ? 'A very long category name for layout' : '分类 $i',
              icon: kCategoryIcons.keys.elementAt(i),
              colorValue: c.toARGB32(),
              sortOrder: i,
            ),
        ];
        await tester.pumpWidget(_app(
          skin: skin,
          locale: locale,
          scale: scale,
          overrides: [
            categoryListProvider.overrideWith((_) => Stream.value(cats)),
            vaultListProvider.overrideWith((_) => Stream.value(const [])),
          ],
          home: const CategoryManageScreen(),
        ));
        await tester.pump();
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('分类 1'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.add_rounded));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
      }, skip: skip);

      testWidgets('分类管理空态：$tag', (tester) async {
        _phone(tester);
        await tester.pumpWidget(_app(
          skin: skin,
          locale: locale,
          scale: scale,
          overrides: [
            categoryListProvider.overrideWith((_) => Stream.value(const [])),
          ],
          home: const CategoryManageScreen(),
        ));
        await tester.pump();
        await tester.pump();
        expect(tester.takeException(), isNull);
      }, skip: skip);

      testWidgets('图标选择弹层（品牌 / 上传）：$tag', (tester) async {
        _phone(tester);
        await tester.pumpWidget(_app(
          skin: skin,
          locale: locale,
          scale: scale,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => showIconPicker(
                    context,
                    currentType: VaultIconType.preset,
                    currentValue: 'apple',
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ));
        await tester.tap(find.text('open'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);

        final loc = lookupAppLocalizations(locale);
        await tester.tap(find.text(loc.vaultIconTabUpload));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      }, skip: skip);

      testWidgets('生成器弹窗三种模式：$tag', (tester) async {
        _phone(tester);
        SharedPreferences.setMockInitialValues({});
        await tester.pumpWidget(_app(
          skin: skin,
          locale: locale,
          scale: scale,
          home: const Scaffold(body: GeneratorBottomSheet()),
        ));
        await tester.pump();
        expect(tester.takeException(), isNull);

        final loc = lookupAppLocalizations(locale);
        for (final mode in [loc.genModePassphrase, loc.genModePin]) {
          await tester.tap(find.text(mode));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 200));
          expect(tester.takeException(), isNull);
        }
      }, skip: skip);

      testWidgets('生成器页签（含历史、口令模式）：$tag', (tester) async {
        _phone(tester);
        SharedPreferences.setMockInitialValues({});
        await tester.pumpWidget(_app(
          skin: skin,
          locale: locale,
          scale: scale,
          overrides: [
            generatorHistoryProvider.overrideWith(
              (_) => _FixedHistory([
                'Xk9#mP2qL!v8Rt4zW7yB',
                'correct-horse-battery-staple',
              ]),
            ),
          ],
          home: const GeneratorScreen(),
        ));
        await tester.pump();
        await tester.pump();
        expect(tester.takeException(), isNull);

        // 打开历史，滚到底让历史卡建出来
        await tester.tap(find.byIcon(Icons.history));
        await tester.pump();
        await tester.drag(
            find.byType(CustomScrollView), const Offset(0, -2000));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
        expect(find.text('correct-horse-battery-staple'), findsOneWidget);

        final loc = lookupAppLocalizations(locale);
        await tester.drag(find.byType(CustomScrollView), const Offset(0, 2000));
        await tester.pump();
        await tester.tap(find.text(loc.genModePassphrase));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      }, skip: skip);

      testWidgets('废纸篓：$tag', (tester) async {
        _phone(tester);
        final now = DateTime.now().millisecondsSinceEpoch;
        final items = [
          VaultItemModel(
            id: 't1',
            type: VaultItemType.login,
            title: 'GitHub account with a fairly long title',
            subtitle: 'someone.with.a.long.name@example.com',
            isFavorite: false,
            createdAt: now,
            updatedAt: now,
            useCount: 0,
            deletedAt: now - const Duration(days: 3).inMilliseconds,
            iconType: VaultIconType.preset,
            iconValue: 'github',
          ),
          VaultItemModel(
            id: 't2',
            type: VaultItemType.secureNote,
            title: '笔记',
            isFavorite: false,
            createdAt: now,
            updatedAt: now,
            useCount: 0,
            deletedAt: now,
          ),
        ];
        await tester.pumpWidget(_app(
          skin: skin,
          locale: locale,
          scale: scale,
          overrides: [
            trashListProvider.overrideWith((_) => Stream.value(items)),
          ],
          home: const TrashScreen(),
        ));
        await tester.pump();
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('笔记'), findsOneWidget);
      }, skip: skip);

      testWidgets('扫码页：$tag', (tester) async {
        _phone(tester);
        await tester.pumpWidget(_app(
          skin: skin,
          locale: locale,
          scale: scale,
          home: const TotpScannerScreen(),
        ));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull);
        // 遮罩不随皮肤变：页面底色在任何皮肤下都是深色
        final scaffold = tester.widget<Scaffold>(
          find.descendant(
            of: find.byType(TotpScannerScreen),
            matching: find.byType(Scaffold),
          ),
        );
        expect(scaffold.backgroundColor!.computeLuminance(), lessThan(0.05));
      }, skip: skip);

      testWidgets('详情页（登录条目全字段）：$tag', (tester) async {
        _phone(tester);
        final db = AppDatabase(NativeDatabase.memory());
        final repo = VaultRepository(
          db: db,
          fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
        );
        await tester.runAsync(() => repo.create(
              const VaultItemModel(
                id: 'login',
                type: VaultItemType.login,
                title: 'Apple ID with a rather long account title',
                isFavorite: true,
                createdAt: 1,
                updatedAt: 1,
                useCount: 0,
                iconType: VaultIconType.preset,
                iconValue: 'apple',
              ),
              jsonEncode(const LoginData(
                urls: ['https://appleid.apple.com/account/manage/section'],
                username: 'someone.with.a.long.name@example.com',
                password: 'Xk9#mP2qL!v8Rt4zW7yB',
                totp: 'JBSWY3DPEHPK3PXP',
                notes: '备注第一行\nSecond line of notes',
                customFields: [
                  CustomField(name: 'Security question', value: 'answer'),
                  CustomField(name: 'PIN', value: '1234', hidden: true),
                ],
                passwordHistory: [
                  PasswordHistoryEntry(password: 'old-pass', changedAt: 1),
                ],
              ).toJson()),
            ));
        await tester.pumpWidget(_app(
          skin: skin,
          locale: locale,
          scale: scale,
          overrides: [vaultRepositoryProvider.overrideWithValue(repo)],
          home: const VaultItemDetailScreen(itemId: 'login'),
        ));
        await _settle(tester);
        expect(tester.takeException(), isNull);
        expect(find.byType(VaultItemIcon), findsOneWidget);

        await tester.drag(find.byType(ListView), const Offset(0, -2000));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
        await tester.runAsync(db.close);
      }, skip: skip);
    }
  }

  group('品牌图标在深色皮肤下垫浅色底板', () {
    Future<void> pumpIcon(
      WidgetTester tester,
      AppSkin skin,
      VaultIconType type,
    ) async {
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.fromSkin(skin),
        home: Center(
          child: VaultItemIcon(
            iconType: type,
            iconValue: type == VaultIconType.preset ? 'apple' : null,
            itemType: VaultItemType.login,
          ),
        ),
      ));
    }

    final darkSkins = <(String, AppSkin)>[
      ('极光玻璃·深', auroraDark),
      ('深夜保险库', vaultNightDark),
      ('暖调纸感·深', paperDark),
    ];
    final lightSkins = <(String, AppSkin)>[
      ('极光玻璃·浅', auroraLight),
      ('暖调纸感·浅', paperLight),
    ];

    for (final (name, skin) in darkSkins) {
      testWidgets('$name：品牌图标有浅色底板', (tester) async {
        await pumpIcon(tester, skin, VaultIconType.preset);
        final plate = find.byKey(VaultItemIcon.plateKey);
        expect(plate, findsOneWidget);
        final color = tester.widget<ColoredBox>(plate).color;
        // 浅色：比皮肤的卡片底亮得多，黑色标志放上去看得清
        expect(color.computeLuminance(), greaterThan(0.6));
        expect(color.a, 1.0);
      });

      testWidgets('$name：类型图标（没有品牌图）不垫底板', (tester) async {
        await pumpIcon(tester, skin, VaultIconType.auto);
        expect(find.byKey(VaultItemIcon.plateKey), findsNothing);
      });
    }

    for (final (name, skin) in lightSkins) {
      testWidgets('$name：品牌图标不垫底板', (tester) async {
        await pumpIcon(tester, skin, VaultIconType.preset);
        expect(find.byType(Image), findsOneWidget);
        expect(find.byKey(VaultItemIcon.plateKey), findsNothing);
      });
    }
  });
}
