import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/theme/keys/key_art.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/domain/category_model.dart';
import 'package:password_vault/features/categories/providers/category_provider.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/vault_list_screen.dart';
import 'package:password_vault/features/vault/providers/password_health_provider.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/shot.dart';

/// 首页各状态的截图；不设 SHOT_DIR 时只检查不溢出、不报错。
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadAppFonts);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 80));
    }
  }

  final now = DateTime.now().millisecondsSinceEpoch;
  VaultItemModel item(
    String key,
    String title,
    String subtitle, {
    int? usedMinutesAgo,
    String? category,
    bool favorite = false,
    VaultItemType type = VaultItemType.login,
    bool brand = true,
  }) =>
      VaultItemModel(
        id: key,
        type: type,
        title: title,
        subtitle: subtitle,
        iconType: brand ? VaultIconType.preset : VaultIconType.auto,
        iconValue: brand ? key : null,
        categoryId: category,
        isFavorite: favorite,
        createdAt: now,
        updatedAt: now,
        lastUsedAt:
            usedMinutesAgo == null ? null : now - usedMinutesAgo * 60000,
        useCount: 1,
      );

  List<VaultItemModel> demo({bool english = false}) => [
        item('notion', 'Notion', 'linyi@example.com', favorite: true),
        item('alipay', english ? 'Alipay' : '支付宝', 'linyi@example.com',
            favorite: true),
        item('bilibili', english ? 'Bilibili' : '哔哩哔哩', 'linyi_88',
            category: 'media'),
        item('wechat', english ? 'WeChat' : '微信', 'linyi_88', category: 'home'),
        item('figma', 'Figma', 'linyi@example.com', category: 'work'),
        item('github', 'GitHub', 'linyi@example.com',
            usedMinutesAgo: 0, category: 'work'),
        item('cmb', english ? 'China Merchants Bank' : '招商银行',
            english ? '•••• 6411' : '尾号 6411',
            usedMinutesAgo: 60, category: 'card', type: VaultItemType.card),
        item('spotify', 'Spotify', 'linyi@example.com',
            usedMinutesAgo: 180, category: 'media'),
        item('note', english ? 'Home Wi-Fi' : '家里的 Wi-Fi', 'note',
            type: VaultItemType.secureNote, brand: false),
      ];

  Future<void> shot(
    WidgetTester tester,
    String name, {
    bool dark = false,
    Locale locale = const Locale('zh'),
    Size size = kDesignSize,
    double textScale = 1,
    bool rtl = false,
    bool empty = false,
    Future<void> Function()? act,
  }) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
    useDesignScreen(tester, size: size);
    final english = locale.languageCode == 'en';
    final db = AppDatabase(NativeDatabase.memory());
    final repo = VaultRepository(
      db: db,
      fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
    );
    final cats = CategoryRepository(db: db);
    final items = empty ? <VaultItemModel>[] : demo(english: english);
    await tester.runAsync(() async {
      for (final (i, (id, zh, en)) in const [
        ('work', '工作', 'Work'),
        ('home', '家庭', 'Family'),
        ('card', '银行卡', 'Bank cards'),
        ('media', '影音', 'Entertainment'),
      ].indexed) {
        await cats.create(
          CategoryModel(id: id, name: english ? en : zh, sortOrder: i),
        );
      }
      for (final i in items) {
        await repo.create(
          i,
          i.type == VaultItemType.login
              ? '{"username":"linyi@example.com","password":"pw","totp":"JBSWY3DPEHPK3PXP"}'
              : '{}',
          preserveMetadata: true,
        );
      }
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vaultRepositoryProvider.overrideWithValue(repo),
          categoryRepositoryProvider.overrideWithValue(cats),
          passwordHealthReportProvider.overrideWith(
            (ref) => empty
                ? PasswordHealthReport.empty
                : PasswordHealthReport(
                    weak: items.take(3).toList(),
                    reusedGroups: [items.take(2).toList()],
                    unreadable: const [],
                    total: items.length,
                  ),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: shotTheme(dark: dark),
          locale: locale,
          localizationsDelegates: shotLocalizations,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: Directionality(
              textDirection:
                  shotDirection(rtl ? TextDirection.rtl : TextDirection.ltr),
              child: child!,
            ),
          ),
          home: const VaultListScreen(),
        ),
      ),
    );
    await settle(tester);
    if (act != null) {
      await act();
      await settle(tester);
    }
    expect(tester.takeException(), isNull);
    await saveShot(tester, name);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  }

  testWidgets('浅色', (t) => shot(t, 'home_light'));
  testWidgets('深色', (t) => shot(t, 'home_dark', dark: true));
  testWidgets('空密码库', (t) => shot(t, 'home_empty', empty: true));
  testWidgets(
    '搜索',
    (t) => shot(t, 'home_search', act: () async {
      await t.tap(find.bySemanticsLabel('搜索'));
      await settle(t);
      await t.enterText(find.byType(TextField), 'li');
      await t.pump(const Duration(milliseconds: 300));
      await settle(t);
      expect(find.text('Notion'), findsOneWidget);
    }),
  );
  testWidgets(
    '快速复制',
    (t) => shot(t, 'home_quick', act: () async {
      await t.longPress(find.text('Notion'));
      await settle(t);
      expect(find.text('复制验证码'), findsOneWidget);
    }),
  );
  testWidgets(
    '删除确认',
    (t) => shot(t, 'home_delete', act: () async {
      await t.drag(find.text('支付宝'), const Offset(-360, 0));
      await settle(t);
      expect(find.textContaining('「支付宝」'), findsOneWidget);
    }),
  );
  testWidgets(
    '英文大字号',
    (t) => shot(
      t,
      'home_en_large',
      locale: const Locale('en'),
      size: const Size(375, 812),
      textScale: 1.3,
    ),
  );
  testWidgets('从右往左', (t) => shot(t, 'home_rtl', rtl: true));
  testWidgets(
    '英文大字号的弹层和空密码库不溢出',
    (t) async {
      const en = Locale('en');
      const small = Size(375, 667);
      await shot(t, 'home_empty_en',
          locale: en, size: small, textScale: 1.3, empty: true);
      await shot(t, 'home_quick_en', locale: en, size: small, textScale: 1.3,
          act: () async {
        await t.drag(find.byType(CustomScrollView), const Offset(0, -350));
        await settle(t);
        await t.longPress(find.text('Notion'));
      });
      await shot(t, 'home_sort_en',
          locale: en,
          size: small,
          textScale: 1.3,
          act: () => t.tap(find.bySemanticsLabel('Sort')));
    },
  );
  testWidgets(
    '滚下去后换分类，标签留在吸顶位置',
    (t) => shot(t, 'home_filter', act: () async {
      await t.drag(find.byType(CustomScrollView), const Offset(0, -500));
      await settle(t);
      final before = t.getTopLeft(find.text('全部')).dy;
      await t.tap(find.text('影音').first);
      await settle(t);
      expect(find.text('Notion'), findsNothing);
      expect(find.byType(KeyChip), findsWidgets);
      // 条目变少后内容不够长，标签可以往下回，但不会跑到吸顶位置上面
      expect(t.getTopLeft(find.text('全部')).dy, greaterThanOrEqualTo(before));
    }),
  );
}
