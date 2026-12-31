import 'dart:async';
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
  PlatformFile? picked;
  Exception? pickError;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async {
    if (pickError case final e?) throw e;
    final file = picked;
    return file == null ? null : FilePickerResult([file]);
  }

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

/// 磁盘满：只写进去一部分就报错。
class _FullDiskFile extends Fake implements File {
  _FullDiskFile(this.path);

  @override
  final String path;

  File get _real => Zone.root.run(() => File(path));

  @override
  Future<File> create({bool recursive = false, bool exclusive = false}) async {
    await _real.create(recursive: recursive, exclusive: exclusive);
    return this;
  }

  @override
  Future<File> writeAsBytes(
    List<int> bytes, {
    FileMode mode = FileMode.write,
    bool flush = false,
  }) async {
    _real.writeAsBytesSync(bytes.take(3).toList(), mode: mode);
    throw FileSystemException('No space left on device', path);
  }

  @override
  Future<FileSystemEntity> delete({bool recursive = false}) =>
      _real.delete(recursive: recursive);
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
        await saveExportFile(
          [97],
          fileName: 'a.csv',
          dialogTitle: '导出',
          stillUnlocked: () => true,
        ),
        isTrue,
      );
      final stat = File(path).statSync();
      expect(stat.mode & 0x1ff, 0x180, reason: path); // 600
      expect(File(path).readAsStringSync(), 'a');
    }
    await makePrivate(dir);
    expect(dir.statSync().mode & 0x1ff, 0x1c0); // 700
  });

  test('选位置期间密码库锁定了就不写', () async {
    final dir = await Directory.systemTemp.createTemp('export');
    addTearDown(() => dir.delete(recursive: true));
    final old = File('${dir.path}/a.csv')..writeAsStringSync('old');
    picker.saveTo = old.path;

    await expectLater(
      saveExportFile(
        [97],
        fileName: 'a.csv',
        dialogTitle: '导出',
        stillUnlocked: () => false,
      ),
      throwsA(isA<ExportLockedException>()),
    );
    expect(dir.listSync().map((e) => e.path), [old.path]);
    expect(old.readAsStringSync(), 'old');
  });

  test('写到一半失败时，选中的旧文件还是原样，也不留临时文件', () async {
    final dir = await Directory.systemTemp.createTemp('export');
    addTearDown(() => dir.delete(recursive: true));
    final old = File('${dir.path}/a.pvbak')..writeAsStringSync('old backup');
    picker.saveTo = old.path;

    await IOOverrides.runZoned(
      () => expectLater(
        saveExportFile(
          List.filled(100, 97),
          fileName: 'a.pvbak',
          dialogTitle: '导出',
          stillUnlocked: () => true,
        ),
        throwsA(isA<FileSystemException>()),
      ),
      createFile: _FullDiskFile.new,
    );

    expect(old.readAsStringSync(), 'old backup');
    expect(dir.listSync(), hasLength(1));
  });

  group('选要导入的文件', () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.android);

    test('选到后读进内存并清掉副本', () async {
      picker.picked = PlatformFile(
        name: 'a.csv',
        size: 1,
        bytes: Uint8List.fromList([97]),
      );
      expect((await pickImportFile(dialogTitle: 'x'))!.bytes, [97]);
      expect(picker.cleared, 1);
    });

    test('取消、复制出错时也清', () async {
      expect(await pickImportFile(dialogTitle: 'x'), isNull);
      expect(picker.cleared, 1);

      picker.pickError = Exception('copy failed');
      await expectLater(pickImportFile(dialogTitle: 'x'), throwsException);
      expect(picker.cleared, 2);
    });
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
