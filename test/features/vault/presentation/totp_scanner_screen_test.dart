import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/features/vault/presentation/totp_scanner_screen.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('顶栏的取消和闪光灯是小药丸，不会被拉成整屏高', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('zh'),
        home: TotpScannerScreen(),
      ),
    );
    await tester.pump();
    final loc = AppLocalizations.of(
      tester.element(find.byType(TotpScannerScreen)),
    );

    Rect pillOf(Finder child) => tester.getRect(
          find.ancestor(of: child, matching: find.byType(ClipRRect)).first,
        );

    final cancel = pillOf(find.text(loc.vaultTotpNavCancel));
    expect(cancel.height, lessThan(48));
    expect(cancel.top, lessThan(120));

    final torch = pillOf(find.byIcon(Icons.flash_off));
    expect(torch.height, lessThan(48));
    expect(torch.width, lessThan(48));

    // 底部“手动输入”也只包住文字，不横贯整屏
    final manual = pillOf(find.text(loc.vaultTotpEnterManually));
    expect(manual.width, lessThan(300));
    expect(manual.height, lessThan(48));
  });

  testWidgets('点“手动输入密钥”带着标记返回，表单据此聚焦 TOTP 输入框', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    TotpScanResult? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await Navigator.of(context).push<TotpScanResult>(
                MaterialPageRoute(builder: (_) => const TotpScannerScreen()),
              );
            },
            child: const Text('scan'),
          ),
        ),
      ),
    );
    // 扫描线动画一直在跑，不能 pumpAndSettle
    await tester.tap(find.text('scan'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final loc = AppLocalizations.of(
      tester.element(find.byType(TotpScannerScreen)),
    );

    await tester.tap(find.text(loc.vaultTotpEnterManually));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(TotpScannerScreen), findsNothing);
    expect(result?.manualEntry, isTrue);
  });
}
