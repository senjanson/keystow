import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/vault_item_edit_screen.dart';
import 'package:password_vault/features/vault/providers/vault_editor_provider.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../../support/desktop.dart';
import '../../../support/desktop_app.dart';

/// 秘密输入框都不参加系统自动填充：不然系统里装的其他密码管理器会问要不要保存。
/// 锁屏和建库页的见 away_clear_test.dart
void main() {
  final loc = lookupAppLocalizations(const Locale('zh'));

  void expectNoHints(WidgetTester tester) {
    final secrets = tester
        .widgetList<EditableText>(find.byType(EditableText))
        .where((f) => f.obscureText);
    expect(secrets, isNotEmpty);
    for (final field in secrets) {
      expect(field.autofillHints, isNull);
    }
  }

  testDesktop('电脑的编辑页', (tester) async {
    final app = await pumpDesktopApp(tester);
    app.container
        .read(vaultEditingProvider.notifier)
        .open(VaultEditing(existing: await app.detail('github')));
    await app.settle();
    expectNoHints(tester);
    await app.close();
  });

  testWidgets('手机的编辑页，包括隐藏的自定义字段', (tester) async {
    final app = await pumpDesktopApp(tester, phone: true);
    final saved = await app.detail('github');
    final data = saved.loginData!.toJson()
      ..['customFields'] = [
        const CustomField(name: 'PIN', value: '2468', hidden: true).toJson(),
      ];
    app.router.push(
      '/vault/github/edit',
      extra: VaultItemDetail(
        item: saved.item,
        loginData: LoginData.fromJson(data),
      ),
    );
    await app.settle();
    expect(find.byType(VaultItemEditScreen), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('2468'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(VaultItemEditScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expectNoHints(tester);
    await app.close();
  });

  testDesktop('修改主密码的弹窗', (tester) async {
    final app = await pumpDesktopApp(tester);
    app.router.go('/settings');
    await app.settle();
    await tester.tap(find.text(loc.settingsSectionSecurity).first);
    await app.settle();
    await tester.tap(find.text(loc.settingsChangeMasterPassword).last);
    await app.settle();
    expectNoHints(tester);
    await app.close();
  });
}
