import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/core/theme/glass.dart';
import 'package:password_vault/features/auth/presentation/lock_screen.dart';
import 'package:password_vault/features/auth/presentation/setup_master_password_screen.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/totp_scanner_screen.dart';
import 'package:password_vault/features/vault/presentation/vault_item_edit_screen.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/camera.dart';
import '../../../support/desktop_app.dart';
import '../../../support/shot.dart';

/// 编辑页里各个输入框：遮不遮、换类型后内容去哪、键盘怎么配、复制后清不清。

class _LockedSession extends SessionManager {
  @override
  VaultStatus get status => VaultStatus.locked;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasBiometricKey() async => false;

  @override
  Future<Duration?> unlockWaitRemaining() async => null;
}

const _hideLabel = '在详情页隐藏';
const _totp = 'JBSWY3DPEHPK3PXP';

VaultItemModel _model(VaultItemType type) => VaultItemModel(
      id: 'x',
      type: type,
      title: '测试条目',
      isFavorite: false,
      createdAt: 1,
      updatedAt: 1,
      useCount: 0,
    );

void main() {
  setUpAll(loadAppFonts);
  final loc = lookupAppLocalizations(const Locale('zh'));

  Finder box(String text) => find.byWidgetPredicate(
        (w) => w is EditableText && w.controller.text == text,
      );
  EditableText editable(WidgetTester tester, String text) =>
      tester.widget<EditableText>(box(text));

  Future<DesktopApp> open(
    WidgetTester tester, [
    VaultItemDetail? detail,
  ]) async {
    final app = await pumpDesktopApp(tester, phone: true, items: const []);
    if (detail == null) {
      unawaited(app.router.push('/vault/edit'));
    } else {
      await tester.runAsync(
        () => app.repo.create(detail.item, detail.toEncryptedJson()),
      );
      unawaited(
        app.router.push('/vault/x/edit', extra: await app.detail('x')),
      );
    }
    await app.settle();
    expect(find.byType(VaultItemEditScreen), findsOneWidget);
    return app;
  }

  /// [text] 所在那一行里的按钮
  Finder button(String text, String label) => find.descendant(
        of: find
            .ancestor(
              of: box(text),
              matching: find.byWidgetPredicate((w) => w is Row),
            )
            .first,
        matching: find.bySemanticsLabel(label),
      );

  Future<void> tap(DesktopApp app, Finder finder) async {
    // 已经点得到就不滚：滚到贴着顶栏的位置反而点不中
    if (finder.hitTestable().evaluate().isEmpty) {
      await app.tester.ensureVisible(finder);
      await app.settle();
    }
    await app.tester.tap(finder);
    await app.settle();
  }

  Future<void> scrollTo(DesktopApp app, Finder finder) async {
    await app.tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .descendant(
            of: find.byType(VaultItemEditScreen),
            matching: find.byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            ),
          )
          .first,
    );
    await app.settle();
  }

  Future<void> save(DesktopApp app) =>
      tap(app, find.text(loc.vaultEditNavSave));

  VaultItemDetail withField({required bool hidden}) => VaultItemDetail(
        item: _model(VaultItemType.login),
        loginData: LoginData(
          username: 'me',
          customFields: [
            CustomField(name: '恢复码', value: 'code-1', hidden: hidden),
          ],
        ),
      );

  Future<CustomField> savedField(DesktopApp app) async =>
      (await app.detail('x')).loginData!.customFields.single;

  group('自定义字段', () {
    testWidgets('点眼睛只是看一下，保存后在详情页仍然隐藏', (tester) async {
      final app = await open(tester, withField(hidden: true));
      await scrollTo(app, box('code-1'));
      expect(editable(tester, 'code-1').obscureText, isTrue);
      await tap(app, button('code-1', loc.vaultA11yShow));
      expect(editable(tester, 'code-1').obscureText, isFalse);
      await tap(app, button('code-1', loc.vaultA11yHide));
      expect(editable(tester, 'code-1').obscureText, isTrue);
      await tap(app, button('code-1', loc.vaultA11yShow));

      await tester.enterText(find.byType(TextFormField).first, '改了标题');
      await save(app);
      expect((await savedField(app)).hidden, isTrue);
      await app.close();
    });

    testWidgets('名称和值都改了，不认识的部分也留着', (tester) async {
      final app = await open(
        tester,
        VaultItemDetail(
          item: _model(VaultItemType.login),
          loginData: const LoginData(
            customFields: [
              CustomField(name: '恢复码', value: 'code-1', extra: {'kind': 'x'}),
            ],
          ),
        ),
      );
      await scrollTo(app, box('code-1'));
      await tester.enterText(box('code-1'), 'code-2');
      await tester.enterText(box('恢复码'), '新名称');
      await save(app);
      final field = await savedField(app);
      expect((field.name, field.value), ('新名称', 'code-2'));
      expect(field.extra, {'kind': 'x'});
      await app.close();
    });

    testWidgets('“在详情页隐藏”开关才决定存成什么', (tester) async {
      final app = await open(tester, withField(hidden: false));
      await scrollTo(app, find.text(_hideLabel));
      // 不隐藏的字段本来就看得见，没有眼睛
      expect(button('code-1', loc.vaultA11yShow), findsNothing);
      expect(button('code-1', loc.vaultA11yHide), findsNothing);
      await tap(app, find.text(_hideLabel));
      expect(editable(tester, 'code-1').obscureText, isTrue);
      await save(app);
      expect((await savedField(app)).hidden, isTrue);
      await app.close();
    });

    testWidgets('关掉开关后不再隐藏', (tester) async {
      final app = await open(tester, withField(hidden: true));
      await scrollTo(app, find.text(_hideLabel));
      await tap(
        app,
        find.descendant(
          of: find
              .ancestor(
                of: find.text(_hideLabel),
                matching: find.byType(Row),
              )
              .first,
          matching: find.byType(GlassSwitch),
        ),
      );
      expect(editable(tester, 'code-1').obscureText, isFalse);
      await save(app);
      expect((await savedField(app)).hidden, isFalse);
      await app.close();
    });
  });

  group('验证码密钥', () {
    testWidgets('已存的默认遮住，点眼睛才看得见', (tester) async {
      final app = await open(
        tester,
        VaultItemDetail(
          item: _model(VaultItemType.login),
          loginData: const LoginData(totp: _totp),
        ),
      );
      await scrollTo(app, box(_totp));
      expect(editable(tester, _totp).obscureText, isTrue);
      await tap(app, button(_totp, loc.vaultA11yShow));
      expect(editable(tester, _totp).obscureText, isFalse);
      await tap(app, button(_totp, loc.vaultA11yHide));
      expect(editable(tester, _totp).obscureText, isTrue);
      await app.close();
    });

    testWidgets('原来没有的，手动输入时看得见；扫码填进来的遮住', (tester) async {
      mockCamera();
      final app = await open(tester);
      final hint = find.ancestor(
        of: find.text(loc.vaultEditTotpHint),
        matching: find.byType(TextField),
      );
      await scrollTo(app, hint);
      await tester.enterText(hint, 'JBSW');
      await app.settle();
      expect(editable(tester, 'JBSW').obscureText, isFalse);

      await tap(app, button('JBSW', loc.vaultA11yScanQr));
      Navigator.of(tester.element(find.byType(TotpScannerScreen)))
          .pop(const TotpScanResult(secret: _totp));
      await app.settle();
      expect(editable(tester, _totp).obscureText, isTrue);
      await app.close();
    });
  });

  group('新建时换类型', () {
    Finder type(String label) => find.descendant(
          of: find.byType(KeySegmented<VaultItemType>),
          matching: find.text(label),
        );

    testWidgets('备注和正文互相带过去', (tester) async {
      final app = await open(tester);
      await tester.enterText(find.byType(TextFormField).first, '标题');
      await tap(app, type(loc.vaultEditTypeNote));
      final note = find.ancestor(
        of: find.text(loc.vaultEditHintSecureNote),
        matching: find.byType(TextField),
      );
      await tester.enterText(note, '恢复码 1234');
      await app.settle();
      for (final label in [
        loc.vaultEditTypeCard,
        loc.vaultEditTypeIdentity,
        loc.vaultEditTypeLogin,
      ]) {
        await tester.drag(
          find
              .descendant(
                of: find.byType(VaultItemEditScreen),
                matching: find.byWidgetPredicate(
                  (w) =>
                      w is Scrollable && w.axisDirection == AxisDirection.down,
                ),
              )
              .first,
          const Offset(0, 3000),
        );
        await app.settle();
        await tap(app, type(label));
        await scrollTo(app, box('恢复码 1234'));
      }
      await save(app);
      expect(find.byType(VaultItemEditScreen), findsNothing);
      final saved = (await tester.runAsync(app.repo.getAll))!.single;
      expect(saved.type, VaultItemType.login);
      expect((await app.detail(saved.id)).loginData!.notes, '恢复码 1234');
      await app.close();
    });

    testWidgets('带不过去的，保存时说明是哪几项；返回编辑后内容还在', (tester) async {
      final app = await open(tester);
      await tester.enterText(find.byType(TextFormField).first, '标题');
      await tester.enterText(
        find.ancestor(
          of: find.text('user@example.com'),
          matching: find.byType(TextField),
        ),
        'me@example.com',
      );
      await app.settle();
      await tap(app, type(loc.vaultEditTypeIdentity));
      // 只是切换时不打扰
      expect(find.text('有内容不会保存'), findsNothing);

      await save(app);
      expect(find.text('有内容不会保存'), findsOneWidget);
      await saveShot(tester, 'edit_leftover');
      expect(
        find.textContaining(loc.vaultEditFieldUsername),
        findsOneWidget,
      );
      expect(find.textContaining(loc.vaultEditFieldPassword), findsNothing);
      await tap(app, find.text(loc.vaultEditDiscardKeepEditing));
      expect(find.byType(VaultItemEditScreen), findsOneWidget);
      expect(await tester.runAsync(app.repo.getAll), isEmpty);
      await tap(app, type(loc.vaultEditTypeLogin));
      expect(box('me@example.com'), findsOneWidget);

      await tap(app, type(loc.vaultEditTypeIdentity));
      await save(app);
      await tap(app, find.text('仍然保存'));
      expect(find.byType(VaultItemEditScreen), findsNothing);
      expect(
        (await tester.runAsync(app.repo.getAll))!.single.type,
        VaultItemType.identity,
      );
      await app.close();
    });
  });

  testWidgets('手机上备注里复制的内容到时从剪贴板清掉，地址不管', (tester) async {
    final app = await open(
      tester,
      VaultItemDetail(
        item: _model(VaultItemType.identity),
        identityData: const IdentityData(address: '地址一行', notes: '恢复码 99'),
      ),
    );
    Future<void> copy(String text) async {
      await scrollTo(app, box(text));
      final field = tester.state<EditableTextState>(box(text));
      field.widget.focusNode.requestFocus();
      await tester.pump();
      field.selectAll(SelectionChangedCause.keyboard);
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await app.settle();
      expect(desktopClipboard, text);
      await tester.pump(const Duration(seconds: 31));
      await tester.pump();
    }

    await copy('地址一行');
    expect(desktopClipboard, '地址一行');
    await copy('恢复码 99');
    expect(desktopClipboard, isNot('恢复码 99'));
    await app.close();
  });

  void expectNoSmartPunctuation(WidgetTester tester, Finder field) {
    final config =
        tester.state<EditableTextState>(field).textInputConfiguration;
    expect(config.obscureText, isFalse);
    expect(config.smartQuotesType, SmartQuotesType.disabled);
    expect(config.smartDashesType, SmartDashesType.disabled);
  }

  testWidgets('编辑页看得见的密码、密钥、自定义字段都不让键盘换引号和短横线', (tester) async {
    final app = await open(
      tester,
      VaultItemDetail(
        item: _model(VaultItemType.login),
        loginData: const LoginData(
          password: 'pw--"1"',
          totp: _totp,
          customFields: [CustomField(name: 'PIN', value: 'a--b')],
        ),
      ),
    );
    await tap(app, button('pw--"1"', loc.vaultA11yShow));
    expectNoSmartPunctuation(tester, box('pw--"1"'));
    await scrollTo(app, box(_totp));
    await tap(app, button(_totp, loc.vaultA11yShow));
    expectNoSmartPunctuation(tester, box(_totp));
    await scrollTo(app, box('a--b'));
    expectNoSmartPunctuation(tester, box('a--b'));
    await app.close();
  });

  for (final (name, page) in [
    ('建库页', const SetupMasterPasswordScreen() as Widget),
    ('锁屏', const LockScreen()),
  ]) {
    testWidgets('$name 显示主密码时也不让键盘换引号和短横线', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view
        ..physicalSize = const Size(1200, 2700)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sessionManagerProvider.overrideWithValue(_LockedSession()),
          ],
          child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: page,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byIcon(Icons.visibility_outlined).first);
      await tester.pump();
      expectNoSmartPunctuation(tester, find.byType(EditableText).first);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
