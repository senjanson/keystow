import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/core/storage/settings_file.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory dir;
  late File file;
  late File broken;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('settings_file');
    file = File(p.join(dir.path, settingsFileName));
    broken = File('${file.path}.broken');
  });
  tearDown(() => dir.delete(recursive: true));

  test('好的、空的、没有的都不动', () async {
    await setAsideIfBroken(file);
    for (final content in ['{"flutter.a":1}', '{}', '']) {
      await file.writeAsString(content);
      await setAsideIfBroken(file);
      expect(await file.readAsString(), content);
    }
    expect(await broken.exists(), isFalse);
  });

  test('半截、全是 0、不是字典的挪开，内容留着', () async {
    for (final bytes in [
      '{"flutter.vault_salt":"ab'.codeUnits,
      List.filled(64, 0),
      [0xff, 0xfe, 0x41],
      '[1]'.codeUnits,
    ]) {
      await file.writeAsBytes(bytes);
      await setAsideIfBroken(file);
      expect(await file.exists(), isFalse);
      expect(await broken.readAsBytes(), bytes);
    }
  });
}
