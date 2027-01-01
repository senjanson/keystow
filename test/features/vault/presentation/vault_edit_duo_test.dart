import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/domain/category_model.dart';
import 'package:password_vault/features/categories/providers/category_provider.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/totp_scanner_screen.dart';
import 'package:password_vault/features/vault/presentation/vault_icon_picker.dart';
import 'package:password_vault/features/vault/presentation/vault_item_edit_screen.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/duo.dart';
import '../../../support/shot.dart';

/// 编辑、扫码、选图标在 iPhone Duo 各形态下的排法，和折叠时不丢内容。

const _item = VaultItemDetail(
  item: VaultItemModel(
    id: 'login',
    type: VaultItemType.login,
    title: 'GitHub',
    isFavorite: true,
    createdAt: 1741400000000,
    updatedAt: 1788400000000,
    useCount: 0,
    iconType: VaultIconType.preset,
    iconValue: 'github',
  ),
  loginData: LoginData(
    username: 'linyi@example.com',
    password: 'k7#Qm-9TzxR4!vLp',
    urls: ['github.com/login', 'gist.github.com'],
    totp: 'JBSWY3DPEHPK3PXP',
    notes: '工作账号。恢复代码打印了一份，放在书房抽屉的蓝色文件夹里。',
    customFields: [
      CustomField(name: '恢复邮箱', value: 'linyi.backup@example.com'),
      CustomField(name: 'PIN', value: '24680', hidden: true),
    ],
  ),
);

/// 各形态下系统键盘的高度，在 iOS 27.2 的模拟器上量的
double _keyboardOf(DuoPose pose) => switch (pose) {
      DuoPose.closed => 305,
      DuoPose.closedWide || DuoPose.closedFlipped => 230,
      DuoPose.tall || DuoPose.laptop => 496,
      _ => 264,
    };

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadAppFonts);

  final loc = lookupAppLocalizations(const Locale('zh'));
  final cameraCalls = <String>[];

  /// 模拟没给相机权限
  var cameraDenied = false;

  setUp(() {
    cameraCalls.clear();
    cameraDenied = false;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const root = 'dev.steenbakker.mobile_scanner/scanner';
    messenger.setMockMethodCallHandler(
      const MethodChannel('$root/method'),
      (call) async {
        cameraCalls.add(call.method);
        return switch (call.method) {
          'state' => cameraDenied ? 2 : 1,
          'request' => false,
          'start' => <String, Object?>{
              'textureId': 1,
              'cameraDirection': 1,
              'currentTorchState': 0,
              'size': {'width': 1080.0, 'height': 1920.0},
            },
          _ => null,
        };
      },
    );
    for (final name in ['event', 'deviceOrientation']) {
      messenger.setMockStreamHandler(
        EventChannel('$root/$name'),
        MockStreamHandler.inline(onListen: (_, __) {}),
      );
    }
  });

  Future<void> settle(WidgetTester tester, [int rounds = 6]) async {
    for (var i = 0; i < rounds; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  void duo(
    String name,
    DuoPose pose,
    Widget Function() home,
    Future<void> Function(WidgetTester tester) body, {
    bool dark = false,
  }) {
    testDuo(name, (tester) async {
      await setDuoPose(tester, pose);
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        final categories = CategoryRepository(db: db);
        for (final (i, n) in const [
          '工作',
          '个人',
          '家庭共享的订阅和会员账号',
          '银行',
          '旅行',
          '游戏',
          '开发',
          '购物',
        ].indexed) {
          await categories.create(
            CategoryModel(
                id: '', name: n, sortOrder: i, colorValue: 0xFF1D6CF0),
          );
        }
      });
      final router = GoRouter(
        initialLocation: '/page',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => const Scaffold(body: Text('首页')),
            routes: [GoRoute(path: 'page', builder: (_, __) => home())],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          vaultRepositoryProvider.overrideWithValue(VaultRepository(
            db: db,
            fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
          )),
          categoryRepositoryProvider
              .overrideWithValue(CategoryRepository(db: db)),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          debugShowCheckedModeBanner: false,
          theme: shotTheme(dark: dark),
          locale: const Locale('zh'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: shotLocalizations,
          builder: (context, child) => duoBuilder(
            context,
            Directionality(
              textDirection: shotDirection(TextDirection.ltr),
              child: child!,
            ),
          ),
        ),
      ));
      await settle(tester);
      expect(tester.takeException(), isNull);
      try {
        await body(tester);
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 6));
        await tester.runAsync(db.close);
      }
    });
  }

  Finder focused() => find.byWidgetPredicate(
        (w) => w is EditableText && w.focusNode.hasFocus,
      );

  Finder field(String text) => find.byWidgetPredicate(
        (w) => w is EditableText && w.controller.text == text,
        skipOffstage: false,
      );

  /// 当前输入框的光标露在屏幕顶和键盘之间，而且没被别的东西盖住
  void expectFocusedVisible(WidgetTester tester, DuoPose pose) {
    final state = tester.state<EditableTextState>(focused());
    final editable = state.renderEditable;
    final caret = editable.getLocalRectForCaret(
      TextPosition(offset: state.textEditingValue.selection.extentOffset),
    );
    final at = editable.localToGlobal(caret.center);
    expect(at.dy, greaterThan(20), reason: pose.name);
    expect(
      at.dy,
      lessThan(pose.size.height - _keyboardOf(pose)),
      reason: pose.name,
    );
    expect(focused().hitTestable(at: Alignment.centerLeft), findsOneWidget,
        reason: pose.name);
  }

  Future<void> keyboard(WidgetTester tester, DuoPose pose) async {
    await setDuoPose(tester, pose, keyboard: _keyboardOf(pose));
    await settle(tester, 8);
  }

  group('编辑', () {
    for (final pose in DuoPose.values) {
      duo('编辑条目：${pose.name}', pose,
          () => const VaultItemEditScreen(existing: _item), (tester) async {
        expect(find.text(loc.vaultEditNavSave).hitTestable(), findsOneWidget);
        expect(find.text(loc.vaultEditNavCancel).hitTestable(), findsOneWidget);
        await saveShot(tester, 'ge_edit_${pose.name}');
      });

      duo('新建：${pose.name}', pose, () => const VaultItemEditScreen(),
          (tester) async {
        expect(find.text(loc.vaultEditTypeCard).hitTestable(), findsOneWidget);
        await saveShot(tester, 'ge_new_${pose.name}');
      });

      duo('键盘弹出时看得见正在输入的框：${pose.name}', pose,
          () => const VaultItemEditScreen(), (tester) async {
        // 标题
        await tester.tap(find.byType(TextFormField).first);
        await keyboard(tester, pose);
        expectFocusedVisible(tester, pose);
        await saveShot(tester, 'ge_kb_title_${pose.name}');
        await tester.enterText(focused(), '招商银行');

        // 数字键盘上方的工具栏
        await setDuoPose(tester, pose);
        await tester.tap(find.text(loc.vaultEditTypeCard));
        await settle(tester, 3);
        final number = find.byType(TextFormField, skipOffstage: false).at(2);
        await tester.ensureVisible(number);
        await tester.pump();
        await tester.tap(number);
        await keyboard(tester, pose);
        expectFocusedVisible(tester, pose);
        final done = find.text(loc.vaultEditKeyboardDone);
        expect(done.hitTestable(), findsOneWidget);
        expect(
          tester.getRect(done).bottom,
          lessThanOrEqualTo(pose.size.height - _keyboardOf(pose)),
        );
        await saveShot(tester, 'ge_kb_number_${pose.name}');
        // “下一项”依次走完卡片的几个框，不跳到别处
        for (var i = 0; i < 4; i++) {
          await tester.tap(find.text(loc.vaultEditKeyboardNext));
          await settle(tester, 5);
          expect(focused(), findsOneWidget);
          expectFocusedVisible(tester, pose);
          if (find.text(loc.vaultEditKeyboardNext).evaluate().isEmpty) break;
        }
      });
    }

    for (final pose in [DuoPose.closed, DuoPose.open]) {
      duo('深色：${pose.name}', pose,
          () => const VaultItemEditScreen(existing: _item), dark: true,
          (tester) async {
        await saveShot(tester, 'ge_edit_${pose.name}_dark');
      });
      duo('深色新建：${pose.name}', pose, () => const VaultItemEditScreen(),
          dark: true, (tester) async {
        await saveShot(tester, 'ge_new_${pose.name}_dark');
      });
    }

    // 新建时展开后列表第一行是空位，之前合上会把标题滚到上面去
    duo('没滚过就一直停在最顶上', DuoPose.open, () => const VaultItemEditScreen(),
        (tester) async {
      for (final pose in [DuoPose.closedWide, DuoPose.open, DuoPose.closed]) {
        await setDuoPose(tester, pose);
        await settle(tester, 4);
        expect(find.text(loc.vaultEditTypeCard).hitTestable(), findsOneWidget,
            reason: pose.name);
        expect(
          tester
              .state<ScrollableState>(find
                  .descendant(
                    of: find.byType(ListView),
                    matching: find.byType(Scrollable),
                  )
                  .first)
              .position
              .pixels,
          0,
          reason: pose.name,
        );
      }
    });

    duo('展开后打字时左页的样子', DuoPose.open,
        () => const VaultItemEditScreen(existing: _item), (tester) async {
      await tester.tap(find.byType(TextFormField).at(1));
      await keyboard(tester, DuoPose.open);
      expectFocusedVisible(tester, DuoPose.open);
      await saveShot(tester, 'ge_kb_edit_open');
    });

    duo('填内容后换遍所有形态，内容、焦点、光标、新增的字段都还在', DuoPose.closed,
        () => const VaultItemEditScreen(), (tester) async {
      Future<void> fill(int index, String text) async {
        final f = find.byType(TextFormField, skipOffstage: false).at(index);
        await tester.ensureVisible(f);
        await tester.enterText(f, text);
        await tester.pump();
      }

      await fill(0, '我的 GitHub');
      await fill(1, 'linyi@example.com');
      await fill(2, 'p@ss-W0rd');
      await fill(3, 'https://a.example.com');
      await tester.ensureVisible(find.text(loc.vaultEditAddUrl));
      await tester.tap(find.text(loc.vaultEditAddUrl));
      await tester.pump();
      await fill(4, 'https://b.example.com');
      final add = find.text(loc.vaultEditAddCustomField);
      await tester.dragUntilVisible(
        add,
        find.byType(ListView),
        const Offset(0, -120),
      );
      await tester.ensureVisible(add);
      await tester.tap(add);
      await tester.pump();
      await tester.dragUntilVisible(
        find.widgetWithText(TextField, loc.vaultEditCustomFieldValueHint),
        find.byType(ListView),
        const Offset(0, -120),
      );
      await tester.enterText(
        find.widgetWithText(TextField, loc.vaultEditCustomFieldNameHint),
        '恢复码',
      );
      final value =
          find.widgetWithText(TextField, loc.vaultEditCustomFieldValueHint);
      await tester.enterText(value, '1111-2222');
      // 光标放在中间
      tester.state<EditableTextState>(focused()).updateEditingValue(
            const TextEditingValue(
              text: '1111-2222',
              selection: TextSelection.collapsed(offset: 4),
            ),
          );
      await tester.pump();
      final state = tester.state<EditableTextState>(focused());

      for (final pose in [...DuoPose.values, ...DuoPose.values.reversed]) {
        await keyboard(tester, pose);
        expect(tester.takeException(), isNull, reason: pose.name);
        // 同一个输入框、同一个光标位置
        expect(tester.state<EditableTextState>(focused()), same(state));
        expect(state.textEditingValue.text, '1111-2222');
        expect(state.textEditingValue.selection.extentOffset, 4);
        expectFocusedVisible(tester, pose);
        // 键盘收起再弹出
        await setDuoPose(tester, pose);
        await settle(tester, 2);
        expect(tester.takeException(), isNull, reason: pose.name);
      }

      // 回到最上面核对全部内容
      await setDuoPose(tester, DuoPose.open);
      await settle(tester, 3);
      expect(field('我的 GitHub'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, 900));
      await settle(tester, 20);
      for (final text in [
        'linyi@example.com',
        'p@ss-W0rd',
        'https://a.example.com',
        'https://b.example.com',
      ]) {
        expect(field(text), findsOneWidget, reason: text);
      }
      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await settle(tester, 20);
      expect(field('恢复码'), findsOneWidget);
      expect(field('1111-2222'), findsOneWidget);
    });

    duo('正在输标题时折叠，焦点和光标跟着搬过去', DuoPose.open, () => const VaultItemEditScreen(),
        (tester) async {
      await tester.enterText(find.byType(TextFormField).first, 'GitHub');
      final state = tester.state<EditableTextState>(focused());
      for (final pose in [...DuoPose.values, ...DuoPose.values.reversed]) {
        await keyboard(tester, pose);
        expect(tester.takeException(), isNull, reason: pose.name);
        expect(tester.state<EditableTextState>(focused()), same(state));
        expect(state.textEditingValue.text, 'GitHub');
        expectFocusedVisible(tester, pose);
      }
    });

    duo('没在输入时折叠，还停在原来那几行', DuoPose.closed,
        () => const VaultItemEditScreen(existing: _item), (tester) async {
      // 把“网址”滚到最上面附近
      await tester.drag(find.byType(ListView), const Offset(0, -330));
      await settle(tester, 2);
      final row = find.text(loc.vaultEditLabelTotp);
      final before = tester.getRect(row).top;
      await setDuoPose(tester, DuoPose.closedWide);
      await settle(tester, 3);
      expect(row, findsOneWidget);
      await setDuoPose(tester, DuoPose.open);
      await settle(tester, 3);
      expect(row, findsOneWidget);
      await setDuoPose(tester, DuoPose.closed);
      await settle(tester, 3);
      expect(tester.getRect(row).top, moreOrLessEquals(before, epsilon: 2));
    });

    duo('“放弃修改”和分类选择开着时折叠，都还在', DuoPose.open, () => const VaultItemEditScreen(),
        (tester) async {
      await tester.enterText(find.byType(TextFormField).first, 'GitHub');
      await tester.tap(find.text(loc.vaultEditNavCancel));
      await settle(tester);
      for (final pose in DuoPose.values) {
        await setDuoPose(tester, pose);
        await settle(tester, 3);
        expect(tester.takeException(), isNull, reason: pose.name);
        expect(
          find.text(loc.vaultEditDiscardKeepEditing).hitTestable(),
          findsOneWidget,
          reason: pose.name,
        );
      }
      await tester.tap(find.text(loc.vaultEditDiscardKeepEditing));
      await settle(tester);
      expect(field('GitHub'), findsOneWidget);

      await setDuoPose(tester, DuoPose.open);
      await settle(tester, 3);
      final category = find.text(loc.vaultEditFieldCategory);
      await tester.dragUntilVisible(
        category,
        find.byType(ListView),
        const Offset(0, -80),
      );
      await tester.ensureVisible(category);
      await tester.pump();
      await tester.tap(category);
      await settle(tester);
      for (final pose in DuoPose.values) {
        await setDuoPose(tester, pose);
        await settle(tester, 3);
        expect(tester.takeException(), isNull, reason: pose.name);
        expect(
          find.text(loc.vaultEditCategoryPickerTitle).hitTestable(),
          findsOneWidget,
          reason: pose.name,
        );
        await saveShot(tester, 'ge_cat_${pose.name}');
      }
      // 最矮的形态里滚得到最后一个分类，选得上
      await setDuoPose(tester, DuoPose.closedWide);
      await settle(tester, 3);
      final last = find.text('购物');
      await tester.dragUntilVisible(
        last,
        find.byType(ListView).last,
        const Offset(0, -80),
      );
      await settle(tester, 3);
      await tester.tap(last);
      await settle(tester);
      expect(find.text(loc.vaultEditCategoryPickerTitle), findsNothing);
      expect(find.text('购物', skipOffstage: false), findsOneWidget);
    });
  });

  group('扫码', () {
    for (final pose in DuoPose.values) {
      duo('扫码：${pose.name}', pose, () => const TotpScannerScreen(),
          (tester) async {
        final manual = find.text(loc.vaultTotpEnterManually);
        expect(manual.hitTestable(), findsOneWidget);
        final button = tester.getRect(manual);
        if (pose.fold case final fold?) {
          expect(fold.overlaps(button), isFalse);
        }
        await saveShot(tester, 'ge_scan_${pose.name}');
      });
    }

    duo('换形态时相机不重建，转完按新方向重开一次', DuoPose.closed, () => const TotpScannerScreen(),
        (tester) async {
      final state = tester.state(find.byType(MobileScanner));
      for (final pose in DuoPose.values) {
        cameraCalls.clear();
        await setDuoPose(tester, pose);
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull, reason: pose.name);
        expect(tester.state(find.byType(MobileScanner)), same(state));
        expect(
          cameraCalls.where((c) => c != 'updateScanWindow'),
          isEmpty,
          reason: '转屏动画中不动相机，只跟着改识别范围',
        );
      }
      await tester.pump(const Duration(milliseconds: 600));
      await settle(tester);
      expect(cameraCalls.where((c) => c == 'start'), hasLength(1));
    });

    for (final pose in DuoPose.values) {
      duo('没有相机权限：${pose.name}', pose, () {
        cameraDenied = true;
        return const TotpScannerScreen();
      }, (tester) async {
        expect(
          find.text(loc.vaultTotpEnterManually).hitTestable(),
          findsOneWidget,
        );
        final open = find.text(loc.vaultTotpOpenSettings);
        await tester.ensureVisible(open);
        await tester.pump();
        expect(open.hitTestable(), findsOneWidget);
        await saveShot(tester, 'ge_scanerr_${pose.name}');
      });
    }
  });

  group('选图标', () {
    for (final pose in DuoPose.values) {
      duo(
          '选图标：${pose.name}',
          pose,
          () => Builder(
                builder: (context) => Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed: () => showIconPicker(
                        context,
                        currentType: VaultIconType.preset,
                        currentValue: 'github',
                      ),
                      child: const Text('open'),
                    ),
                  ),
                ),
              ), (tester) async {
        await tester.tap(find.text('open'));
        await settle(tester);
        expect(find.text(loc.commonDone).hitTestable(), findsOneWidget);
        await saveShot(tester, 'ge_icon_${pose.name}');

        await tester.tap(find.byType(TextField));
        await keyboard(tester, pose);
        await tester.enterText(find.byType(TextField), 'a');
        await settle(tester, 3);
        expect(focused().hitTestable(), findsOneWidget);
        expect(find.text(loc.commonDone).hitTestable(), findsOneWidget);
        expect(
          tester.getRect(find.byType(TextField)).bottom,
          lessThan(pose.size.height - _keyboardOf(pose)),
        );
        expect(find.byType(GridView).hitTestable(), findsWidgets);
        await saveShot(tester, 'ge_iconkb_${pose.name}');
        await setDuoPose(tester, pose);
        await settle(tester, 3);
        expect(
            tester.widget<TextField>(find.byType(TextField)).controller!.text,
            'a');
        await tester.tap(find.text(loc.vaultIconTabUpload));
        await settle(tester, 3);
        final pick = find.text(loc.vaultIconSelectButton);
        await tester.ensureVisible(pick);
        await tester.pump();
        expect(pick.hitTestable(), findsOneWidget);
      });
    }
  });
}
