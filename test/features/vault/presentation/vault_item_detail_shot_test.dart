import 'dart:convert';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/vault_item_detail_screen.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/shot.dart';

/// 详情页在各种条目、深浅色、语言和字号下都能画出来、不溢出。
/// 设了 `SHOT_DIR` 时顺便存图，见 `test/support/shot.dart`。

const _password = 'k7#Qm-9TzxR4!vLp';

const _login = LoginData(
  username: 'linyi@example.com',
  password: _password,
  urls: ['https://github.com/login'],
  totp: 'JBSWY3DPEHPK3PXP',
  notes: '工作账号。恢复代码打印了一份，放在书房抽屉的蓝色文件夹里。',
  customFields: [
    CustomField(name: '恢复邮箱', value: 'linyi.backup@example.com'),
    CustomField(name: 'PIN', value: '24680', hidden: true),
  ],
  passwordHistory: [
    PasswordHistoryEntry(password: 'old#One-2026', changedAt: 1788400000000),
    PasswordHistoryEntry(password: 'old#Two-2025', changedAt: 1763600000000),
  ],
);

VaultItemModel _item(
  VaultItemType type,
  String title, {
  String id = 'login',
  String? brand,
  String? subtitle,
}) =>
    VaultItemModel(
      id: id,
      type: type,
      title: title,
      subtitle: subtitle,
      isFavorite: true,
      createdAt: 1741400000000,
      updatedAt: 1788400000000,
      useCount: 0,
      iconType: brand == null ? VaultIconType.auto : VaultIconType.preset,
      iconValue: brand,
    );

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadAppFonts);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  void shot(
    String name,
    VaultItemModel item,
    Map<String, dynamic> data, {
    bool dark = false,
    Locale locale = const Locale('zh'),
    double textScale = 1,
    Size size = kDesignSize,
    bool rtl = false,
    Future<void> Function(WidgetTester tester)? act,
  }) {
    testWidgets(name, (tester) async {
      useDesignScreen(tester, size: size);
      final db = AppDatabase(NativeDatabase.memory());
      final repo = VaultRepository(
        db: db,
        fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
      );
      await tester.runAsync(() async {
        await repo.create(item, jsonEncode(data));
        // 新建时会写成当前时间，改回固定日期才能看出日期放不放得下
        await db.update(db.vaultItems).write(VaultItemsCompanion(
              createdAt: Value(item.createdAt),
              updatedAt: Value(item.updatedAt),
            ));
      });
      await tester.pumpWidget(ProviderScope(
        overrides: [vaultRepositoryProvider.overrideWithValue(repo)],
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
          home: VaultItemDetailScreen(itemId: item.id),
        ),
      ));
      await settle(tester);
      await act?.call(tester);
      await settle(tester);
      expect(tester.takeException(), isNull);
      await saveShot(tester, name);

      // 整页滚到底，下面的内容也不能溢出
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
      await settle(tester);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    });
  }

  Future<void> reveal(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.visibility_outlined).first);
    await tester.pump();
  }

  final github = _item(VaultItemType.login, 'GitHub', brand: 'github');

  shot('detail_login_light', github, _login.toJson(), act: reveal);
  shot('detail_login_strength', github, _login.toJson(), act: (tester) async {
    // 密码强度靠行尾，和下面整宽的内容右边对齐，不贴着“密码”两个字
    final loc = lookupAppLocalizations(const Locale('zh'));
    final strength = tester.getRect(find.text(loc.authSetupStrengthVeryStrong));
    expect(strength.right, closeTo(kDesignSize.width - 22, 6));
  });
  shot('detail_login_dark', github, _login.toJson(), dark: true, act: reveal);
  shot('detail_scrolled', github, _login.toJson(), act: (tester) async {
    final loc = lookupAppLocalizations(const Locale('zh'));
    await tester.scrollUntilVisible(
      find.text(loc.vaultDetailPasswordHistoryShow(2)),
      100,
    );
    await tester.pump();
    await tester.ensureVisible(
      find.text(loc.vaultDetailPasswordHistoryShow(2)),
    );
    await tester.pump();
    await tester.tap(find.text(loc.vaultDetailPasswordHistoryShow(2)));
    await tester.pump();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
  });
  shot(
    'detail_card',
    _item(VaultItemType.card, '招商银行', id: 'card-9'),
    const CardData(
      cardholderName: 'LIN YI',
      number: '5555444433336411',
      brand: 'MasterCard',
      expMonth: '08',
      expYear: '2029',
      cvv: '987',
    ).toJson(),
  );
  shot(
    'detail_identity',
    _item(VaultItemType.identity, '身份资料', id: 'identity-3'),
    const IdentityData(
      firstName: '一',
      lastName: '林',
      email: 'linyi@example.com',
      phone: '+86 138 0000 0000',
      address: '上海市徐汇区漕溪北路 100 号 3 单元 1201 室',
      notes: '快递放门卫。',
    ).toJson(),
  );
  shot(
    'detail_note',
    _item(VaultItemType.secureNote, '家里的无线网络和路由器设置', id: 'note-5'),
    SecureNoteData(
      notes: List.filled(
        3,
        '客厅路由器在电视柜后面，重启时先拔电源，等一分钟再插。\n访客网络每个月换一次密码。',
      ).join('\n\n'),
    ).toJson(),
    dark: true,
  );
  shot(
    'detail_en_large',
    _item(
      VaultItemType.login,
      'Northwestern Mutual Retirement',
      id: 'long-2',
    ),
    const LoginData(
      username: 'a.very.long.username.for.testing@mail.example.com',
      password: 'correct-Horse7battery!Staple-2048-Zebra#Quilt',
      urls: ['https://login.northwesternmutual.example.com/account/signin'],
      totp: 'JBSWY3DPEHPK3PXP',
      passwordHistory: [PasswordHistoryEntry(password: 'x', changedAt: 1)],
    ).toJson(),
    locale: const Locale('en'),
    textScale: 1.3,
    size: const Size(375, 812),
    act: reveal,
  );
  shot('detail_rtl', github, _login.toJson(), rtl: true, act: reveal);
  shot(
    'detail_card_en_large',
    _item(VaultItemType.card, 'Bank', id: 'card-9'),
    const CardData(number: '5555444433336411', expMonth: '08', cvv: '987')
        .toJson(),
    locale: const Locale('en'),
    textScale: 1.3,
    size: const Size(375, 667),
    act: reveal,
  );
  shot('detail_mid', github, _login.toJson(), act: (tester) async {
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -170));
  });
  shot('detail_delete', github, _login.toJson(), act: (tester) async {
    final loc = lookupAppLocalizations(const Locale('zh'));
    await tester.tap(find.byIcon(Icons.more_horiz_rounded));
    await settle(tester);
    await tester.tap(find.text(loc.commonDelete));
    await settle(tester);
    expect(find.text(loc.vaultListTrashDialogTitle), findsWidgets);
    await saveShot(tester, 'detail_delete_dialog');
    await tester.tap(find.text(loc.commonCancel));
  });
}
