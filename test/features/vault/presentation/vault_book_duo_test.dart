import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/router/app_router.dart';
import 'package:password_vault/core/router/main_shell.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/core/theme/keys/key_art.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/domain/category_model.dart';
import 'package:password_vault/features/categories/providers/category_provider.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/vault_item_detail_screen.dart';
import 'package:password_vault/features/vault/presentation/vault_item_edit_screen.dart';
import 'package:password_vault/features/vault/presentation/vault_list_screen.dart';
import 'package:password_vault/features/vault/providers/password_health_provider.dart';
import 'package:password_vault/features/vault/providers/vault_book_provider.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/duo.dart';
import '../../../support/shot.dart';

/// 密码库首页和详情在 iPhone Duo 各形态下的样子，以及折叠、展开时两边的转换。

class _FakeSessionManager implements SessionManager {
  @override
  VaultStatus status = VaultStatus.unlocked;

  @override
  AppDatabase? get database => null;

  @override
  Uint8List? get fieldKey => null;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> lock() async => status = VaultStatus.locked;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

final _now = DateTime.now().millisecondsSinceEpoch;

VaultItemModel _item(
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
      createdAt: _now,
      updatedAt: _now,
      lastUsedAt: usedMinutesAgo == null ? null : _now - usedMinutesAgo * 60000,
      useCount: 0,
    );

final _demo = [
  _item('github', 'GitHub', 'linyi@example.com',
      usedMinutesAgo: 0, favorite: true),
  _item('cmb', '招商银行', '尾号 6411',
      usedMinutesAgo: 60, category: 'card', type: VaultItemType.card),
  _item('spotify', 'Spotify', 'linyi@example.com',
      usedMinutesAgo: 180, category: 'media'),
  _item('notion', 'Notion', 'linyi@example.com', category: 'work'),
  _item('figma', 'Figma', 'linyi@example.com', category: 'work'),
  _item('bilibili', '哔哩哔哩', 'linyi_88', category: 'media'),
  _item('wechat', '微信', 'linyi_88', category: 'home'),
  _item('note', '家里的 Wi-Fi', '路由器背面',
      type: VaultItemType.secureNote, brand: false),
  _item('me', '林一', 'linyi@example.com',
      type: VaultItemType.identity, brand: false),
  _item(
      'long', 'International Business Account', 'someone.with.long@example.com',
      category: 'work', brand: false),
];

String _data(VaultItemModel i) => jsonEncode(switch (i.type) {
      VaultItemType.login => const LoginData(
          username: 'linyi@example.com',
          password: 'k7#Qm-9TzxR4!vLp',
          urls: ['https://github.com/login'],
          totp: 'JBSWY3DPEHPK3PXP',
          notes: '工作账号。恢复代码打印了一份，放在书房抽屉的蓝色文件夹里。',
          customFields: [
            CustomField(name: '恢复邮箱', value: 'linyi.backup@example.com'),
            CustomField(name: 'PIN', value: '24680', hidden: true),
          ],
          passwordHistory: [
            PasswordHistoryEntry(
              password: 'old#One-2026',
              changedAt: 1788400000000,
            ),
          ],
        ).toJson(),
      VaultItemType.card => const CardData(
          cardholderName: 'LIN YI',
          number: '6225880212346411',
          expMonth: '08',
          expYear: '2031',
          cvv: '123',
          brand: '银联',
        ).toJson(),
      VaultItemType.identity => const IdentityData(
          firstName: '一',
          lastName: '林',
          email: 'linyi@example.com',
          phone: '+86 138 0000 0000',
          address: '上海市徐汇区漕溪北路 1 号',
        ).toJson(),
      VaultItemType.secureNote => const SecureNoteData(
          notes: '网络名 LINYI-5G，密码贴在路由器背面。',
        ).toJson(),
    });

class _App {
  final WidgetTester tester;
  final AppDatabase db;
  final VaultRepository repo;
  final ProviderContainer container;
  _App(this.tester, this.db, this.repo, this.container);

  GoRouter get router => container.read(routerProvider);
  String? get opened => container.read(openedVaultItemProvider);

  Future<int> uses(String id) async {
    final rows = await tester.runAsync(() => db.select(db.vaultItems).get());
    return rows!.firstWhere((r) => r.id == id).useCount;
  }

  Future<int> totalUses() async {
    final rows = await tester.runAsync(() => db.select(db.vaultItems).get());
    return rows!.fold<int>(0, (n, r) => n + r.useCount);
  }
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 80));
  }
}

Future<_App> _pump(
  WidgetTester tester,
  DuoPose pose, {
  List<VaultItemModel>? items,
  bool dark = false,
  bool rtl = false,
  double textScale = 1,
}) async {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
  await setDuoPose(tester, pose);
  final db = AppDatabase(NativeDatabase.memory());
  final repo = VaultRepository(
    db: db,
    fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
  );
  final cats = CategoryRepository(db: db);
  final all = items ?? _demo;
  await tester.runAsync(() async {
    for (final (i, (id, name)) in const [
      ('work', '工作'),
      ('home', '家庭'),
      ('card', '银行卡'),
      ('media', '影音'),
    ].indexed) {
      await cats.create(CategoryModel(id: id, name: name, sortOrder: i));
    }
    for (final i in all) {
      await repo.create(i, _data(i), preserveMetadata: true);
    }
  });
  final container = ProviderContainer(
    overrides: [
      sessionManagerProvider.overrideWithValue(_FakeSessionManager()),
      vaultRepositoryProvider.overrideWithValue(repo),
      categoryRepositoryProvider.overrideWithValue(cats),
      passwordHealthReportProvider.overrideWith(
        (ref) => PasswordHealthReport.empty,
      ),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: shotTheme(dark: dark),
        locale: const Locale('zh'),
        localizationsDelegates: shotLocalizations,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: container.read(routerProvider),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: Directionality(
            textDirection:
                shotDirection(rtl ? TextDirection.rtl : TextDirection.ltr),
            child: Builder(builder: (context) => duoBuilder(context, child)),
          ),
        ),
      ),
    ),
  );
  await _settle(tester);
  final app = _App(tester, db, repo, container);
  expect(tester.takeException(), isNull);
  return app;
}

Future<void> _close(_App app) async {
  final tester = app.tester;
  expect(tester.takeException(), isNull);
  await tester.pumpWidget(const SizedBox.shrink());
  app.container.dispose();
  await tester.pump(const Duration(seconds: 1));
  await tester.runAsync(app.db.close);
}

/// 左页、单列列表里的一行
Finder _row(String title) => find.descendant(
      of: find.byType(VaultListScreen),
      matching: find.descendant(
        of: find.byType(Dismissible),
        matching: find.text(title),
      ),
    );

String? _paneItem(WidgetTester tester) {
  final pane = find.byType(VaultItemPane);
  return pane.evaluate().isEmpty
      ? null
      : tester.widget<VaultItemPane>(pane).item.id;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadAppFonts);

  group('截图', () {
    for (final pose in DuoPose.values) {
      testDuo('首页 ${pose.name}', (tester) async {
        final app = await _pump(tester, pose);
        await saveShot(tester, 'vault_home_${pose.name}');
        await _close(app);
      });
      testDuo('详情 ${pose.name}', (tester) async {
        final app = await _pump(tester, pose);
        // 展开时直接打开的会并进右页，这里从健康报告进，看单独的样子
        final book = pose.size.width > 900;
        if (book) {
          app.router.push('/health');
          await _settle(tester);
        }
        app.router.push('/vault/github');
        await _settle(tester);
        expect(find.byType(VaultItemDetailScreen), findsOneWidget);
        await saveShot(tester, 'vault_detail_${pose.name}');
        await _close(app);
      });
    }

    testDuo('深色', (tester) async {
      final app = await _pump(tester, DuoPose.open, dark: true);
      await saveShot(tester, 'vault_home_open_dark');
      await setDuoPose(tester, DuoPose.closed);
      await _settle(tester);
      await saveShot(tester, 'vault_home_closed_dark');
      app.router.push('/vault/github');
      await _settle(tester);
      await saveShot(tester, 'vault_detail_closed_dark');
      await setDuoPose(tester, DuoPose.laptop);
      await _settle(tester);
      await saveShot(tester, 'vault_detail_laptop_dark');
      await _close(app);
    });

    testDuo('空密码库', (tester) async {
      final app = await _pump(tester, DuoPose.open, items: const []);
      for (final pose in DuoPose.values) {
        await setDuoPose(tester, pose);
        await _settle(tester);
        await saveShot(tester, 'vault_empty_${pose.name}');
      }
      await _close(app);
    });

    testDuo('从右往左', (tester) async {
      final app = await _pump(tester, DuoPose.open, rtl: true);
      await saveShot(tester, 'vault_home_open_rtl');
      await setDuoPose(tester, DuoPose.tall);
      await _settle(tester);
      await saveShot(tester, 'vault_home_tall_rtl');
      await setDuoPose(tester, DuoPose.closed);
      app.router.push('/vault/github');
      await _settle(tester);
      await saveShot(tester, 'vault_detail_closed_rtl');
      await _close(app);
    });

    // 各种条目、长标题、大字号，每种形态都不溢出
    for (final id in const ['cmb', 'note', 'me', 'long']) {
      testDuo('条目 $id 在各形态下', (tester) async {
        final app = await _pump(tester, DuoPose.closed, textScale: 1.3);
        app.router.push('/vault/$id');
        await _settle(tester);
        for (final pose in DuoPose.values) {
          await setDuoPose(tester, pose);
          await _settle(tester);
          await saveShot(tester, 'vault_${id}_${pose.name}');
        }
        await _close(app);
      });
    }

    testDuo('弹层', (tester) async {
      final app = await _pump(tester, DuoPose.open);
      await tester.longPress(_row('Notion'));
      await _settle(tester);
      expect(find.text('复制验证码'), findsOneWidget);
      await saveShot(tester, 'vault_quick_open');
      await setDuoPose(tester, DuoPose.closed);
      await _settle(tester);
      expect(find.text('复制验证码'), findsOneWidget);
      await saveShot(tester, 'vault_quick_closed');
      await _close(app);
    });
  });

  group('右页', () {
    testDuo('默认显示第一条但不算使用，点了才记一次', (tester) async {
      final app = await _pump(tester, DuoPose.open);
      expect(_paneItem(tester), 'github');
      expect(app.opened, isNull);
      expect(await app.totalUses(), 0);

      await tester.tap(_row('Notion'));
      await _settle(tester);
      expect(_paneItem(tester), 'notion');
      expect(app.opened, 'notion');
      expect(find.byType(VaultItemDetailScreen), findsNothing);
      expect(await app.uses('notion'), 1);

      // 已经翻到这一条了，再点不重复记
      await tester.tap(_row('Notion'));
      await _settle(tester);
      expect(await app.uses('notion'), 1);
      expect(await app.totalUses(), 1);
      await _close(app);
    });

    testDuo('右页的密码默认遮住，换条目后重新遮住', (tester) async {
      final app = await _pump(tester, DuoPose.open);
      final pane = find.byType(VaultItemPane);
      Finder eye(IconData i) =>
          find.descendant(of: pane, matching: find.byIcon(i));
      expect(find.bySemanticsLabel('k7#Qm-9TzxR4!vLp'), findsNothing);
      await tester.tap(eye(Icons.visibility_outlined).first);
      await tester.pump();
      expect(eye(Icons.visibility_off_outlined), findsOneWidget);
      await tester.tap(_row('Notion'));
      await _settle(tester);
      expect(eye(Icons.visibility_off_outlined), findsNothing);
      await _close(app);
    });

    testDuo('筛选换了，没点过的跟着列表走，点过的不变', (tester) async {
      final app = await _pump(tester, DuoPose.open);
      await tester.tap(find.text('工作').first);
      await _settle(tester);
      expect(
        app.container.read(vaultCategoryFilterProvider),
        'work',
      );
      final first = _paneItem(tester);
      expect(['notion', 'figma', 'long'], contains(first));

      await tester.tap(_row('Figma'));
      await _settle(tester);
      await tester.tap(find.text('家庭').first);
      await _settle(tester);
      expect(_paneItem(tester), 'figma');
      await _close(app);
    });

    testDuo('搜索时右页不变，点结果翻到右页，无结果也不空', (tester) async {
      final app = await _pump(tester, DuoPose.open);
      await tester.tap(find.bySemanticsLabel('搜索'));
      await _settle(tester);
      expect(_paneItem(tester), 'github');
      final before = tester.getRect(find.byType(VaultItemPane));

      await setDuoPose(tester, DuoPose.open, keyboard: 300);
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump(const Duration(milliseconds: 300));
      await _settle(tester);
      expect(_paneItem(tester), 'github');
      // 键盘只挤左页
      expect(tester.getRect(find.byType(VaultItemPane)), before);

      await tester.enterText(find.byType(TextField), 'fig');
      await tester.pump(const Duration(milliseconds: 300));
      await _settle(tester);
      await saveShot(tester, 'vault_search_open');
      await tester.tap(_row('Figma'));
      await _settle(tester);
      expect(_paneItem(tester), 'figma');
      expect(find.byType(TextField), findsOneWidget);
      expect(await app.uses('figma'), 1);
      await _close(app);
    });

    testDuo('右页删除条目，首页还在，回到默认的那一条', (tester) async {
      final app = await _pump(tester, DuoPose.open);
      await tester.tap(_row('Notion'));
      await _settle(tester);
      await tester.tap(find.descendant(
        of: find.byType(VaultItemPane),
        matching: find.byIcon(Icons.more_horiz_rounded),
      ));
      await _settle(tester);
      await tester.tap(find.text('删除'));
      await _settle(tester);
      await tester.tap(find.text('移入废纸篓').last);
      await _settle(tester);
      expect(find.byType(VaultListScreen), findsOneWidget);
      expect(_row('Notion'), findsNothing);
      expect(_paneItem(tester), 'github');
      expect(app.opened, isNull);
      await _close(app);
    });

    testDuo('左滑删除正在看的条目', (tester) async {
      final app = await _pump(tester, DuoPose.open);
      await tester.tap(_row('Notion'));
      await _settle(tester);
      await tester.drag(_row('Notion'), const Offset(-420, 0));
      await _settle(tester);
      await tester.tap(find.text('移入废纸篓').last);
      await _settle(tester);
      await _settle(tester);
      expect(_paneItem(tester), 'github');
      expect(app.opened, isNull);

      // 合上时没有点开的条目，留在列表
      await setDuoPose(tester, DuoPose.closed);
      await _settle(tester);
      expect(find.byType(VaultItemDetailScreen), findsNothing);
      await _close(app);
    });

    testDuo('收藏默认显示的条目后右页不跳走，也不算使用', (tester) async {
      final app = await _pump(tester, DuoPose.open);
      await tester.tap(find.descendant(
        of: find.byType(VaultItemPane),
        matching: find.byIcon(Icons.star_rounded),
      ));
      await _settle(tester);
      expect(_paneItem(tester), 'github');
      expect(
        find.descendant(
          of: find.byType(VaultItemPane),
          matching: find.byIcon(Icons.star_outline_rounded),
        ),
        findsOneWidget,
      );
      expect(await app.totalUses(), 0);
      await _close(app);
    });

    testDuo('编辑保存后右页刷新', (tester) async {
      final app = await _pump(tester, DuoPose.open);
      await tester.tap(_row('Notion'));
      await _settle(tester);
      await tester.tap(find.descendant(
        of: find.byType(VaultItemPane),
        matching: find.text('编辑'),
      ));
      await _settle(tester);
      expect(find.byType(VaultItemEditScreen), findsOneWidget);
      // 编辑页保存时做的两件事：写库、让详情重新读
      final detail = await tester.runAsync(() => app.repo.getDetail('notion'));
      await tester.runAsync(
        () => app.repo.update(
          detail!.item.copyWith(title: 'Notion 新'),
          jsonEncode(const LoginData(username: 'new@example.com').toJson()),
        ),
      );
      app.container.invalidate(vaultItemDetailProvider('notion'));
      app.router.pop();
      await _settle(tester);
      expect(_paneItem(tester), 'notion');
      expect(
        find.descendant(
          of: find.byType(VaultItemPane),
          matching: find.text('new@example.com'),
        ),
        findsOneWidget,
      );
      expect(await app.uses('notion'), 1);
      await _close(app);
    });

    testDuo('锁定后清空选中', (tester) async {
      final app = await _pump(tester, DuoPose.open);
      await tester.tap(_row('Notion'));
      await _settle(tester);
      expect(app.opened, 'notion');
      await app.container.read(vaultStatusProvider.notifier).lock();
      await _settle(tester);
      expect(find.byType(VaultListScreen), findsNothing);
      expect(app.opened, isNull);
      tester.takeException();
      await _close(app);
    });
  });

  group('折叠', () {
    testDuo('合上打开详情→展开→再合上→返回', (tester) async {
      final app = await _pump(tester, DuoPose.closed);
      await tester.tap(_row('Notion'));
      await _settle(tester);
      expect(find.byType(VaultItemDetailScreen), findsOneWidget);
      expect(await app.uses('notion'), 1);

      // 只画一帧就已经是右页，没有退场动画，也没有空白
      await setDuoPose(tester, DuoPose.open);
      expect(find.byType(VaultItemDetailScreen), findsNothing);
      expect(_paneItem(tester), 'notion');
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        find.descendant(
          of: find.byType(VaultItemPane),
          matching: find.text('复制密码'),
        ),
        findsOneWidget,
      );
      await _settle(tester);
      expect(app.opened, 'notion');

      await setDuoPose(tester, DuoPose.closed);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(VaultItemDetailScreen), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(VaultItemDetailScreen)),
        Offset.zero,
      );
      await _settle(tester);

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await _settle(tester);
      expect(find.byType(VaultItemDetailScreen), findsNothing);
      expect(find.byType(VaultListScreen), findsOneWidget);
      expect(await app.uses('notion'), 1);
      expect(await app.totalUses(), 1);

      // 已经退回列表了，再展开、合上不会又冒出来
      await setDuoPose(tester, DuoPose.open);
      await _settle(tester);
      expect(_paneItem(tester), 'github');
      await setDuoPose(tester, DuoPose.closed);
      await _settle(tester);
      expect(find.byType(VaultItemDetailScreen), findsNothing);
      await _close(app);
    });

    testDuo('展开和合上都在新尺寸的第一帧就换好', (tester) async {
      final app = await _pump(tester, DuoPose.closed);
      app.router.push('/vault/notion');
      await _settle(tester);
      tester.view.physicalSize = DuoPose.open.size * 2;
      await tester.pump();
      expect(find.byType(VaultItemDetailScreen), findsNothing);
      expect(_paneItem(tester), 'notion');
      tester.view.physicalSize = DuoPose.closed.size * 2;
      await tester.pump();
      expect(find.byType(VaultItemDetailScreen), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await _settle(tester);
      await _close(app);
    });

    testDuo('编辑页盖着时展开，关掉后再并进右页', (tester) async {
      final app = await _pump(tester, DuoPose.closed);
      await tester.tap(_row('Notion'));
      await _settle(tester);
      await tester.tap(find.text('编辑'));
      await _settle(tester);
      expect(find.byType(VaultItemEditScreen), findsOneWidget);

      await setDuoPose(tester, DuoPose.open);
      await _settle(tester);
      expect(find.byType(VaultItemEditScreen), findsOneWidget);
      expect(app.opened, isNull);

      app.router.pop();
      await _settle(tester);
      expect(find.byType(VaultItemEditScreen), findsNothing);
      expect(find.byType(VaultItemDetailScreen), findsNothing);
      expect(_paneItem(tester), 'notion');
      expect(find.byType(VaultListScreen), findsOneWidget);
      expect(await app.uses('notion'), 1);
      await _close(app);
    });

    testDuo('展开时编辑，合上后关掉编辑页，看到单独的详情', (tester) async {
      final app = await _pump(tester, DuoPose.open);
      await tester.tap(_row('Notion'));
      await _settle(tester);
      await tester.tap(find.descendant(
        of: find.byType(VaultItemPane),
        matching: find.text('编辑'),
      ));
      await _settle(tester);
      await setDuoPose(tester, DuoPose.closed);
      await _settle(tester);
      expect(find.byType(VaultItemEditScreen), findsOneWidget);
      app.router.pop();
      await _settle(tester);
      expect(find.byType(VaultItemDetailScreen), findsOneWidget);
      app.router.pop();
      await _settle(tester);
      expect(find.byType(VaultListScreen), findsOneWidget);
      expect(await app.uses('notion'), 1);
      await _close(app);
    });

    testDuo('从健康报告打开的详情展开时不合并', (tester) async {
      final app = await _pump(tester, DuoPose.closed);
      app.router.push('/health');
      await _settle(tester);
      app.router.push('/vault/notion');
      await _settle(tester);
      await setDuoPose(tester, DuoPose.open);
      await _settle(tester);
      expect(find.byType(VaultItemDetailScreen), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
      expect(app.opened, isNull);
      await _close(app);
    });

    testDuo('在别的页签合上，回密码库是列表，再展开还是那一条', (tester) async {
      final app = await _pump(tester, DuoPose.open);
      await tester.tap(_row('Notion'));
      await _settle(tester);
      app.router.go('/generator');
      await _settle(tester);
      await setDuoPose(tester, DuoPose.closed);
      await _settle(tester);
      app.router.go('/vault');
      await _settle(tester);
      expect(find.byType(VaultItemDetailScreen), findsNothing);
      await setDuoPose(tester, DuoPose.open);
      await _settle(tester);
      expect(_paneItem(tester), 'notion');
      await _close(app);
    });

    testDuo('弹窗开着时展开，关掉弹窗再并', (tester) async {
      final app = await _pump(tester, DuoPose.closed);
      app.router.push('/vault/notion');
      await _settle(tester);
      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await _settle(tester);
      await tester.tap(find.text('删除'));
      await _settle(tester);
      await setDuoPose(tester, DuoPose.open);
      await _settle(tester);
      expect(find.text('移入废纸篓'), findsWidgets);
      await tester.tap(find.text('取消'));
      await _settle(tester);
      expect(find.byType(VaultItemDetailScreen), findsNothing);
      expect(_paneItem(tester), 'notion');
      await _close(app);
    });

    for (final (from, to) in [
      (DuoPose.closed, DuoPose.open),
      (DuoPose.open, DuoPose.closed),
      (DuoPose.open, DuoPose.tall),
      (DuoPose.closed, DuoPose.closedWide),
      (DuoPose.closed, DuoPose.closed),
    ]) {
      testDuo('删除的确认框开着时从 ${from.name} 换到 ${to.name}，确认后照样删掉', (tester) async {
        final app = await _pump(tester, from);
        if (from == DuoPose.open) {
          await tester.tap(_row('Notion'));
        } else {
          app.router.push('/vault/notion');
        }
        await _settle(tester);
        await tester.tap(
          find
              .descendant(
                of: from == DuoPose.open
                    ? find.byType(VaultListScreen)
                    : find.byType(VaultItemDetailScreen),
                matching: find.byIcon(Icons.more_horiz_rounded),
              )
              .last,
        );
        await _settle(tester);
        await tester.tap(find.text('删除'));
        await _settle(tester);
        await setDuoPose(tester, to);
        await _settle(tester);
        await tester.tap(find.text('移入废纸篓').last);
        await _settle(tester);

        final left = (await tester.runAsync(app.repo.getAll))!;
        expect(left.map((i) => i.id), isNot(contains('notion')));
        // 回到首页，不停在已经删掉的那一条上
        expect(find.byType(VaultItemDetailScreen), findsNothing);
        expect(find.byType(VaultListScreen), findsOneWidget);
        expect(_row('Notion'), findsNothing);
        expect(_row('GitHub'), findsOneWidget);
        await _close(app);
      });
    }

    for (final (from, to) in [
      (DuoPose.closed, DuoPose.tall),
      (DuoPose.open, DuoPose.tall),
      (DuoPose.tall, DuoPose.closed),
      (DuoPose.closed, DuoPose.open),
      (DuoPose.closed, DuoPose.closed),
    ]) {
      testDuo('左滑删除的确认框开着时从 ${from.name} 换到 ${to.name}，确认后照样删掉',
          (tester) async {
        final app = await _pump(tester, from);
        await tester.drag(_row('Notion'), const Offset(-420, 0));
        await _settle(tester);
        await setDuoPose(tester, to);
        await _settle(tester);
        await tester.tap(find.text('移入废纸篓').last);
        await _settle(tester);

        final left = (await tester.runAsync(app.repo.getAll))!;
        expect(left.map((i) => i.id), isNot(contains('notion')));
        expect(_row('Notion'), findsNothing);
        expect(_row('GitHub'), findsOneWidget);
        await _close(app);
      });
    }

    for (final (from, to) in [
      (DuoPose.closed, DuoPose.tall),
      (DuoPose.open, DuoPose.tall),
      (DuoPose.closed, DuoPose.laptop),
      (DuoPose.tall, DuoPose.closed),
      (DuoPose.closed, DuoPose.closed),
    ]) {
      testDuo('废纸篓彻底删除的确认框开着时从 ${from.name} 换到 ${to.name}，确认后照样删掉',
          (tester) async {
        final app = await _pump(tester, from);
        await tester.runAsync(() => app.repo.delete('notion'));
        app.router.push('/trash').ignore();
        await _settle(tester);
        await tester.tap(find.byIcon(Icons.more_horiz_rounded).last);
        await _settle(tester);
        await tester.tap(find.text('彻底删除').last);
        await _settle(tester);
        await setDuoPose(tester, to);
        await _settle(tester);
        await tester.tap(find.text('删除').last);
        await _settle(tester);

        expect(tester.takeException(), isNull);
        expect(
            await tester.runAsync(() => app.repo.getDetail('notion')), isNull);
        await _close(app);
      });
    }

    testDuo('左滑删除的确认框开着时换形态，取消就不删', (tester) async {
      final app = await _pump(tester, DuoPose.closed);
      await tester.drag(_row('Notion'), const Offset(-420, 0));
      await _settle(tester);
      await setDuoPose(tester, DuoPose.tall);
      await _settle(tester);
      await tester.tap(find.text('取消').last);
      await _settle(tester);
      final left = (await tester.runAsync(app.repo.getAll))!;
      expect(left.map((i) => i.id), contains('notion'));
      await _close(app);
    });

    testDuo('换遍各形态，搜索词、筛选、滚动位置都在', (tester) async {
      final many = [
        for (var i = 0; i < 60; i++)
          _item('i$i', '条目 $i', 'user$i', category: 'work', brand: false),
        _item('fav', '收藏的', 'a', favorite: true, brand: false),
      ];
      final app = await _pump(tester, DuoPose.closed, items: many);
      app.container.read(vaultCategoryFilterProvider.notifier).set('work');
      await _settle(tester);
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -1500),
      );
      await _settle(tester);

      // 列表最上面那一条，换形态后仍在屏幕上半截
      String top() {
        final titles = <(double, String)>[];
        for (final e in find.byType(Dismissible).evaluate()) {
          final y =
              (e.renderObject! as RenderBox).localToGlobal(Offset.zero).dy;
          final key = (e.widget.key! as ValueKey).value as String;
          titles.add((y, key));
        }
        titles.removeWhere((t) => t.$1 < 180);
        titles.sort((a, b) => a.$1.compareTo(b.$1));
        return titles.first.$2;
      }

      int order(String id) => int.parse(id.substring(1));
      final start = order(top());
      for (final pose in [...DuoPose.values, DuoPose.closed]) {
        await setDuoPose(tester, pose);
        await _settle(tester);
        expect(tester.takeException(), isNull, reason: pose.name);
        expect(app.container.read(vaultCategoryFilterProvider), 'work');
        expect((order(top()) - start).abs(), lessThan(5), reason: pose.name);
      }

      await tester.tap(find.bySemanticsLabel('搜索'));
      await _settle(tester);
      await tester.enterText(find.byType(TextField), '条目 1');
      await tester.pump(const Duration(milliseconds: 300));
      await _settle(tester);
      for (final pose in DuoPose.values) {
        await setDuoPose(tester, pose);
        await _settle(tester);
        expect(tester.takeException(), isNull, reason: pose.name);
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
          '条目 1',
        );
        expect(_row('条目 1'), findsOneWidget);
      }
      await _close(app);
    });

    testDuo('详情的滚动位置跟着折叠走', (tester) async {
      final app = await _pump(tester, DuoPose.closed);
      app.router.push('/vault/github');
      await _settle(tester);
      double offset(Finder page) => tester
          .state<ScrollableState>(
            find.descendant(of: page, matching: find.byType(Scrollable)).first,
          )
          .position
          .pixels;
      await tester.drag(
        find.descendant(
          of: find.byType(VaultItemDetailScreen),
          matching: find.byType(SingleChildScrollView),
        ),
        const Offset(0, -200),
      );
      await _settle(tester);
      final at = offset(find.byType(VaultItemDetailScreen));
      expect(at, greaterThan(100));
      await setDuoPose(tester, DuoPose.open);
      await _settle(tester);
      expect(offset(find.byType(VaultItemPane)), closeTo(at, 1));
      await setDuoPose(tester, DuoPose.closed);
      await _settle(tester);
      expect(offset(find.byType(VaultItemDetailScreen)), closeTo(at, 1));
      await _close(app);
    });

    testDuo('合上的详情页有竖排导航', (tester) async {
      final app = await _pump(tester, DuoPose.closed);
      app.router.push('/vault/github');
      await _settle(tester);
      final rail = find.descendant(
        of: find.byType(VaultItemDetailScreen),
        matching: find.byType(DuoRail),
      );
      expect(rail, findsOneWidget);
      expect(
        find.descendant(of: rail, matching: find.byIcon(Icons.add_rounded)),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is KeyArt && w.shape == KeyShape.forId('github'),
        ),
        findsWidgets,
      );
      await _close(app);
    });
  });
}
