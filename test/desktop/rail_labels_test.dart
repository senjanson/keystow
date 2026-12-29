import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/core/theme/fit_label.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../support/desktop.dart';
import '../support/desktop_app.dart';
import '../support/label_fit.dart';
import '../support/shot.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final locale in AppLocalizations.supportedLocales) {
    testDesktop('左侧导航的字放得下，也不会小得看不清：$locale', (tester) async {
      final app = await pumpDesktopApp(tester, locale: locale);
      final labels = find.byWidgetPredicate(
        (w) => w is FitLabel && w.style.fontSize == 12,
      );
      expect(labels, findsNWidgets(4));
      for (final e in labels.evaluate()) {
        final label = (e.widget as FitLabel).text;
        final shown = shownLabel(
          tester,
          find.descendant(
            of: find.byWidget(e.widget),
            matching: find.byType(RichText),
          ),
          12,
        );
        expect(shown.clipped, isFalse, reason: label);
        expect(shown.scale * 12, greaterThan(8.9), reason: label);
      }
      await app.close();
    });
  }
}
