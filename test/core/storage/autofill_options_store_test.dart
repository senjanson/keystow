import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:password_vault/core/storage/autofill_options_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
  late Directory dir;

  File optionsFile() => File(p.join(dir.path, 'vault.db.autofill'));

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('pv_autofill_options_test');
    messenger.setMockMethodCallHandler(pathChannel, (_) async => dir.path);
  });

  tearDown(() async {
    messenger.setMockMethodCallHandler(pathChannel, null);
    await dir.delete(recursive: true);
  });

  test('默认关闭，读取不会建文件', () async {
    expect(await readAutofillCopyOneTimeCode(), isFalse);
    expect(await optionsFile().exists(), isFalse);
  });

  test('打开、关闭都能读回，不留临时文件', () async {
    await writeAutofillCopyOneTimeCode(true);
    expect(await readAutofillCopyOneTimeCode(), isTrue);
    expect(jsonDecode(await optionsFile().readAsString()),
        {'copyOneTimeCode': true});

    await writeAutofillCopyOneTimeCode(false);
    expect(await readAutofillCopyOneTimeCode(), isFalse);
    expect(await File('${optionsFile().path}.tmp').exists(), isFalse);
  });

  test('文件坏了或类型不对时当关闭', () async {
    for (final raw in [
      '',
      '{',
      '[]',
      '{}',
      '{"copyOneTimeCode":1}',
      '{"copyOneTimeCode":"true"}',
    ]) {
      await optionsFile().writeAsString(raw);
      expect(await readAutofillCopyOneTimeCode(), isFalse, reason: raw);
    }
  });
}
