import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/features/settings/data/third_party_licenses.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('许可页里有 EFF 词表署名和 SQLCipher 声明、内置字体的 OFL，只注册一次', () async {
    ThirdPartyLicenses.ensureRegistered();
    ThirdPartyLicenses.ensureRegistered();

    final entries = await LicenseRegistry.licenses.toList();
    final eff = entries
        .where((e) => e.packages.contains('EFF Large Wordlist'))
        .toList();
    final sqlCipher =
        entries.where((e) => e.packages.contains('SQLCipher')).toList();

    expect(eff, hasLength(1));
    expect(sqlCipher, hasLength(1));
    final effText = eff.single.paragraphs.map((p) => p.text).join('\n');
    expect(effText, contains('CC BY 3.0'));
    expect(effText, contains('Electronic Frontier Foundation'));
    final sqlText = sqlCipher.single.paragraphs.map((p) => p.text).join('\n');
    expect(sqlText, contains('Zetetic LLC'));

    for (final name in ThirdPartyLicenses.fontLicenses.keys) {
      final font = entries.where((e) => e.packages.contains(name)).toList();
      expect(font, hasLength(1), reason: name);
      expect(
        font.single.paragraphs.map((p) => p.text).join('\n'),
        contains('SIL OPEN FONT LICENSE'),
        reason: name,
      );
    }
  });
}
