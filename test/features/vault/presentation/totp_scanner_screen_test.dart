import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:password_vault/core/theme/glass.dart';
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
          find.ancestor(of: child, matching: find.byType(GlassPill)).first,
        );

    final cancel = pillOf(find.text(loc.vaultTotpNavCancel));
    expect(cancel.height, lessThan(48));
    expect(cancel.top, lessThan(120));

    final torch = pillOf(find.byIcon(Icons.flash_off));
    expect(torch.height, lessThan(48));
    expect(torch.width, lessThan(48));

    // 底部“手动输入”是整行大按钮，贴着屏幕底部
    final manual = tester.getRect(find.byType(KeyButton).last);
    expect(
      find.descendant(
        of: find.byType(KeyButton).last,
        matching: find.text(loc.vaultTotpEnterManually),
      ),
      findsOneWidget,
    );
    expect(manual.width, 390 - 24 * 2);
    expect(manual.height, lessThan(72));
    expect(manual.bottom, greaterThan(780));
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

  Future<AppLocalizations> pumpErrorView(
    WidgetTester tester,
    MobileScannerErrorCode code, {
    VoidCallback? onOpenSettings,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: Scaffold(
          body: TotpScannerErrorView(
            error: MobileScannerException(errorCode: code),
            onOpenSettings: onOpenSettings ?? () {},
          ),
        ),
      ),
    );
    return AppLocalizations.of(
      tester.element(find.byType(TotpScannerErrorView)),
    );
  }

  testWidgets('相机权限被拒时说明原因，并给出去设置的按钮', (tester) async {
    var opened = 0;
    final loc = await pumpErrorView(
      tester,
      MobileScannerErrorCode.permissionDenied,
      onOpenSettings: () => opened++,
    );

    expect(find.text(loc.vaultTotpPermissionDeniedTitle), findsOneWidget);
    expect(find.text(loc.vaultTotpPermissionDeniedBody), findsOneWidget);
    expect(find.textContaining('MobileScannerException'), findsNothing);

    await tester.tap(find.text('去设置'));
    expect(opened, 1);
  });

  testWidgets('其他相机错误只给通用说明，没有去设置按钮', (tester) async {
    final loc =
        await pumpErrorView(tester, MobileScannerErrorCode.genericError);

    expect(find.text(loc.vaultTotpCameraErrorTitle), findsOneWidget);
    expect(find.text(loc.vaultTotpOpenSettings), findsNothing);
    expect(find.textContaining('genericError'), findsNothing);
  });
}
