import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/core/storage/private_file.dart';
import 'package:password_vault/features/settings/data/export_file.dart';

class _Picker extends FilePicker {
  final asked = <String?>[];

  String? saveTo;
  int cleared = 0;

  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async =>
      saveTo;

  @override
  Future<bool?> clearTemporaryFiles() async {
    cleared++;
    return true;
  }

  @override
  Future<String?> getDirectoryPath({
    String? dialogTitle,
    bool lockParentWindow = false,
    String? initialDirectory,
  }) async {
    asked.add(initialDirectory);
    return '/from/picker';
  }
}

class _Selector extends FileSelectorPlatform {
  final asked = <String?>[];
  String? answer = r'D:\备份';

  @override
  Future<String?> getDirectoryPath({
    String? initialDirectory,
    String? confirmButtonText,
  }) async {
    asked.add(initialDirectory);
    return answer;
  }
}

void main() {
  late _Picker picker;
  late _Selector selector;

  setUp(() {
    FilePicker.platform = picker = _Picker();
    FileSelectorPlatform.instance = selector = _Selector();
  });
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  Future<String?> pick() =>
      pickFolder(dialogTitle: '选文件夹', initialDirectory: 'start');

  test('Windows 选文件夹不经过 file_picker', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    expect(await pick(), r'D:\备份');
    expect(selector.asked, ['start']);
    expect(picker.asked, isEmpty);
  });

  test('Windows 上取消、选了没有路径的位置都当成没选', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    selector.answer = null;
    expect(await pick(), isNull);
    selector.answer = '';
    expect(await pick(), isNull);
  });

  test('Linux 上导出的文件只有自己能读，盖掉旧文件也一样', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final dir = await Directory.systemTemp.createTemp('export');
    addTearDown(() => dir.delete(recursive: true));
    debugForcePrivateFiles = true;
    addTearDown(() => debugForcePrivateFiles = false);
    final old = File('${dir.path}/旧 的.csv')..writeAsStringSync('很长的旧内容');
    await Process.run('chmod', ['644', old.path]);
    for (final path in [old.path, '${dir.path}/-新.csv']) {
      picker.saveTo = path;
      expect(
        await saveExportFile([97], fileName: 'a.csv', dialogTitle: '导出'),
        isTrue,
      );
      final stat = File(path).statSync();
      expect(stat.mode & 0x1ff, 0x180, reason: path); // 600
      expect(File(path).readAsStringSync(), 'a');
    }
    await makePrivate(dir);
    expect(dir.statSync().mode & 0x1ff, 0x1c0); // 700
  });

  test('选完文件只在手机上清副本', () async {
    for (final platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;
      await clearPickerCache();
    }
    expect(picker.cleared, 2);
  });

  for (final platform in [TargetPlatform.macOS, TargetPlatform.linux]) {
    test('${platform.name} 还用 file_picker', () async {
      debugDefaultTargetPlatformOverride = platform;
      expect(await pick(), '/from/picker');
      expect(picker.asked, ['start']);
      expect(selector.asked, isEmpty);
    });
  }
}
