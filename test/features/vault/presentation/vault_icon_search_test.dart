import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/theme/app_theme.dart';
import 'package:password_vault/core/theme/keywall_skin.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/vault_icon_picker.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';
import 'package:password_vault/l10n/line_break.dart';

/// 图标选择页按分类名搜索。韩文、日文界面文案里插了看不见的断行控制符，
/// 不能影响搜索。
void main() {
  for (final (code, query, brand) in [
    ('ko', '금융', 'China Merchants Bank'),
    ('ja', '金融', 'China Merchants Bank'),
    ('ja', 'ショッピング', 'Taobao'),
    ('en', 'wechat', 'WeChat'),
    ('de', '微信', 'WeChat'),
  ]) {
    testWidgets('$code 搜“$query”能找到 $brand', (tester) async {
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.fromSkin(keywallLight),
        locale: Locale(code),
        localizationsDelegates: const [
          LineBreakLocalizationsDelegate(),
          ...AppLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showIconPicker(
              context,
              currentType: VaultIconType.auto,
              currentValue: null,
            ),
            child: const Text('open'),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, query);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(brand), findsWidgets);
    });
  }
}
