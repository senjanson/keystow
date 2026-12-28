import 'package:file_picker/file_picker.dart';
import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/features/settings/data/export_file.dart';

class _Picker extends FilePicker {
  final asked = <String?>[];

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

  for (final platform in [TargetPlatform.macOS, TargetPlatform.linux]) {
    test('${platform.name} 还用 file_picker', () async {
      debugDefaultTargetPlatformOverride = platform;
      expect(await pick(), '/from/picker');
      expect(picker.asked, ['start']);
      expect(selector.asked, isEmpty);
    });
  }
}
