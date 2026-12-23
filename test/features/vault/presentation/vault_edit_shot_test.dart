import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/theme/keys/key_art.dart';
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

import '../../../support/shot.dart';

/// 编辑、扫码、选图标三页在各种条目、深浅色、语言和字号下都能画出来、不溢出。
/// 设了 `SHOT_DIR` 时顺便存图，见 `test/support/shot.dart`。

VaultItemModel _item(
  VaultItemType type,
  String title, {
  String? brand,
  String? categoryId,
}) =>
    VaultItemModel(
      id: 'login',
      type: type,
      title: title,
      categoryId: categoryId,
      isFavorite: true,
      createdAt: 1741400000000,
      updatedAt: 1788400000000,
      useCount: 0,
      iconType: brand == null ? VaultIconType.auto : VaultIconType.preset,
      iconValue: brand,
    );

VaultItemDetail _github({String title = 'GitHub', String? brand = 'github'}) =>
    VaultItemDetail(
      item: _item(VaultItemType.login, title, brand: brand),
      loginData: const LoginData(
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

const _en = Locale('en');
const _small = Size(375, 812);

/// 假装相机已经打开，取景框才会显示
void _mockCamera() {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const root = 'dev.steenbakker.mobile_scanner/scanner';
  messenger.setMockMethodCallHandler(
    const MethodChannel('$root/method'),
    (call) async => switch (call.method) {
      'state' => 1,
      'start' => <String, Object?>{
          'textureId': 1,
          'cameraDirection': 1,
          'currentTorchState': 0,
          'size': {'width': 1080.0, 'height': 1920.0},
        },
      _ => null,
    },
  );
  for (final name in ['event', 'deviceOrientation']) {
    messenger.setMockStreamHandler(
      EventChannel('$root/$name'),
      MockStreamHandler.inline(onListen: (_, __) {}),
    );
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadAppFonts);

  Future<void> settle(WidgetTester tester, [int rounds = 8]) async {
    for (var i = 0; i < rounds; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  /// 把 [home] 画出来，执行 [act] 后存图
  void shot(
    String name,
    Widget home, {
    bool dark = false,
    Locale locale = const Locale('zh'),
    double textScale = 1,
    Size size = kDesignSize,
    bool rtl = false,
    TargetPlatform platform = TargetPlatform.android,
    Future<void> Function(WidgetTester tester)? act,
    Future<void> Function(WidgetTester tester)? after,
  }) {
    testWidgets(name, (tester) async {
      useDesignScreen(tester, size: size);
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        final categories = CategoryRepository(db: db);
        for (final (i, (n, color)) in const [
          ('工作', 0xFF1D6CF0),
          ('个人', 0xFFF2482B),
          ('家庭共享的订阅和会员账号', 0xFF137A45),
        ].indexed) {
          await categories.create(
            CategoryModel(id: '', name: n, sortOrder: i, colorValue: color),
          );
        }
      });
      await tester.pumpWidget(ProviderScope(
        overrides: [
          vaultRepositoryProvider.overrideWithValue(VaultRepository(
            db: db,
            fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
          )),
          categoryRepositoryProvider
              .overrideWithValue(CategoryRepository(db: db)),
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
          home: home,
        ),
      ));
      await settle(tester);
      expect(tester.takeException(), isNull);
      await act?.call(tester);
      await settle(tester);
      expect(tester.takeException(), isNull);
      await saveShot(tester, name);
      await after?.call(tester);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    }, variant: TargetPlatformVariant.only(platform));
  }

  /// 键盘弹起：输入框聚焦后系统才给出键盘高度
  void showKeyboard(WidgetTester tester) =>
      tester.view.viewInsets = const FakeViewPadding(bottom: 336 * 2);

  /// 当前聚焦的输入框整个露在顶栏和键盘之间
  void expectFocusedVisible(WidgetTester tester) {
    final focused = find.byWidgetPredicate(
      (w) => w is EditableText && w.focusNode.hasFocus,
    );
    final rect = tester.getRect(focused);
    final screen = tester.view.physicalSize.height / 2;
    expect(rect.bottom, lessThan(screen - 336));
    expect(rect.top, greaterThan(62 + 44));
  }

  Future<void> scrollToEnd(WidgetTester tester) async {
    await tester.drag(find.byType(ListView).first, const Offset(0, -3000));
    await settle(tester, 4);
  }

  Finder field(String text) => find.byWidgetPredicate(
        (w) => w is EditableText && w.controller.text == text,
      );

  group('编辑', () {
    Future<void> reveal(WidgetTester tester) async =>
        tester.tap(find.byIcon(Icons.visibility_outlined).first);

    final github = VaultItemEditScreen(existing: _github());

    shot('edit_new', const VaultItemEditScreen(), after: scrollToEnd);
    shot('edit_login', github, act: reveal, after: scrollToEnd);
    shot('edit_login_dark', github, dark: true, act: reveal);
    shot('edit_login_end', github, act: scrollToEnd);
    shot(
      'edit_long_title',
      VaultItemEditScreen(
        existing: _github(title: '公司内部项目管理平台测试环境', brand: null),
      ),
    );
    shot(
      'edit_new_en',
      const VaultItemEditScreen(),
      locale: _en,
      textScale: 1.3,
      size: _small,
      after: scrollToEnd,
    );
    shot('edit_login_rtl', github, rtl: true, act: reveal, after: scrollToEnd);
    for (final (type, label, tag) in [
      (VaultItemType.card, '卡', 'card'),
      (VaultItemType.identity, '身份', 'identity'),
      (VaultItemType.secureNote, '备注', 'note'),
    ]) {
      shot(
        'edit_new_$tag',
        const VaultItemEditScreen(),
        dark: type == VaultItemType.card,
        act: (tester) => tester.tap(find.text(label).first),
        after: scrollToEnd,
      );
    }
    shot('edit_error', const VaultItemEditScreen(), act: (tester) async {
      await tester.tap(find.text('保存'));
    });
    shot('edit_discard', github, act: (tester) async {
      await tester.enterText(field('GitHub'), 'GitHub 2');
      await tester.pump();
      await tester.tap(find.text('取消'));
    });
    shot('edit_category', github, act: (tester) async {
      await tester.ensureVisible(find.text('分类'));
      await tester.pump();
      await tester.tap(find.text('分类'));
    });
    shot('edit_category_picked', github, act: (tester) async {
      await tester.ensureVisible(find.text('分类'));
      await tester.pump();
      await tester.tap(find.text('分类'));
      await settle(tester);
      await tester.tap(find.text('工作'));
    });

    shot('edit_keyboard', github, act: (tester) async {
      await tester.ensureVisible(field('JBSWY3DPEHPK3PXP'));
      await tester.pump();
      await tester.tap(field('JBSWY3DPEHPK3PXP'));
      await tester.pump();
      showKeyboard(tester);
      await settle(tester);
      expectFocusedVisible(tester);
    });
    // 数字键盘上方多一条“下一项 / 完成”，不能盖住输入框
    shot(
      'edit_keyboard_number',
      const VaultItemEditScreen(),
      platform: TargetPlatform.iOS,
      act: (tester) async {
        await tester.tap(find.text('卡').first);
        await settle(tester, 2);
        await tester.enterText(find.byType(TextFormField).first, '招商银行');
        await tester.tap(find.byType(TextFormField).at(6));
        await tester.pump();
        showKeyboard(tester);
        await settle(tester);
        expect(find.text('下一项'), findsOneWidget);
        expectFocusedVisible(tester);
      },
    );
    shot('edit_keyboard_custom', github, act: (tester) async {
      await scrollToEnd(tester);
      await tester.tap(field('24680'));
      await tester.pump();
      showKeyboard(tester);
      await settle(tester);
      expectFocusedVisible(tester);
    });

    testWidgets('新条目的钥匙和输入内容无关，选中的条目和详情页同一把', (tester) async {
      Future<KeyArt> keyOf(Widget screen, {String? title}) async {
        await tester.pumpWidget(ProviderScope(
          key: UniqueKey(),
          overrides: [
            categoryListProvider.overrideWith((_) => Stream.value([]))
          ],
          child: MaterialApp(
            theme: shotTheme(dark: false),
            localizationsDelegates: shotLocalizations,
            supportedLocales: AppLocalizations.supportedLocales,
            home: screen,
          ),
        ));
        await tester.pump();
        if (title != null) {
          await tester.enterText(find.byType(TextFormField).first, title);
          await tester.pump(const Duration(seconds: 1));
        }
        return tester.widget<KeyArt>(find.byType(KeyArt));
      }

      final a = await keyOf(const VaultItemEditScreen(), title: 'a');
      final b = await keyOf(const VaultItemEditScreen(), title: 'GitHub');
      expect(b.shape, same(a.shape));
      expect(b.palette, same(a.palette));

      final existing = await keyOf(VaultItemEditScreen(existing: _github()));
      expect(existing.shape, same(KeyShape.forId('login')));
      expect(
        existing.palette,
        same(KeyPalette.of(itemId: 'login', brandKey: 'github')),
      );
    });
  });

  group('选图标', () {
    Widget opener(VaultIconType type, String? value) => Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => showIconPicker(
                  context,
                  currentType: type,
                  currentValue: value,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        );
    Future<void> open(WidgetTester tester) async {
      await tester.tap(find.text('open'));
      await settle(tester);
    }

    final github = opener(VaultIconType.preset, 'github');
    shot('icons', github, act: open, after: scrollToEnd);
    shot('icons_dark', github, dark: true, act: open);
    shot(
      'icons_en',
      github,
      locale: _en,
      textScale: 1.3,
      size: _small,
      act: open,
    );
    shot('icons_rtl', github, rtl: true, act: open);
    shot('icons_upload', opener(VaultIconType.auto, null), act: (tester) async {
      await open(tester);
      await tester.tap(find.text('上传'));
    });
    shot('icons_search', github, act: (tester) async {
      await open(tester);
      await tester.enterText(find.byType(TextField), 'a');
      showKeyboard(tester);
      await settle(tester);
      expectFocusedVisible(tester);
      // 键盘弹起时收起了上面的卡片，输入框不能因此失焦、内容不能丢
      expect(field('a'), findsOneWidget);
      // 滚到底时最后一排图标不能被键盘挡住
      await scrollToEnd(tester);
    });
  });

  group('扫码', () {
    setUp(_mockCamera);

    /// 相机真的在“扫”，取景框才画得出来
    Future<void> expectScanning(WidgetTester tester) async {
      final state = tester
          .widget<MobileScanner>(find.byType(MobileScanner))
          .controller!
          .value;
      expect(state.error, isNull);
    }

    shot('scan', const TotpScannerScreen(),
        platform: TargetPlatform.iOS, act: expectScanning);
    shot('scan_dark', const TotpScannerScreen(),
        dark: true, platform: TargetPlatform.iOS, act: expectScanning);
    shot(
      'scan_en',
      const TotpScannerScreen(),
      locale: _en,
      textScale: 1.3,
      size: const Size(402, 715),
      platform: TargetPlatform.iOS,
      act: expectScanning,
    );
    shot('scan_rtl', const TotpScannerScreen(),
        rtl: true, platform: TargetPlatform.iOS, act: expectScanning);
    for (final (locale, scale) in [(const Locale('zh'), 1.0), (_en, 1.3)]) {
      shot(
        'scan_denied_${locale.languageCode}',
        Scaffold(
          body: TotpScannerErrorView(
            error: const MobileScannerException(
              errorCode: MobileScannerErrorCode.permissionDenied,
            ),
            onOpenSettings: () {},
          ),
        ),
        locale: locale,
        textScale: scale,
      );
    }
  });
}
