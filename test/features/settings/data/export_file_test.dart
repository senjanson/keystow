import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/core/storage/private_file.dart';
import 'package:password_vault/features/settings/data/export_file.dart';

class _Picker extends FilePicker {
  final asked = <String?>[];

  /// 每次选文件、存文件时有没有锁住主窗口
  final locked = <bool>[];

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
    locked.add(lockParentWindow);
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
  }) async {
    locked.add(lockParentWindow);
    return saveTo;
  }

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

  test('Mac 上交给原生侧写到选中的位置，写不进去时报错', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    expect(exportsToFile, isTrue);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    var full = false;
    messenger.setMockMethodCallHandler(exportFilesChannel, (call) async {
      calls.add(call);
      if (full) throw PlatformException(code: 'write_failed');
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(exportFilesChannel, null),
    );
    picker.saveTo = '/picked/a.pvbak';
    Future<bool> save({bool unlocked = true}) => saveExportFile(
          [97],
          fileName: 'a.pvbak',
          dialogTitle: '导出',
          stillUnlocked: () => unlocked,
        );

    expect(await save(), isTrue);
    expect(calls.single.method, 'write');
    expect(calls.single.arguments, {
      'path': '/picked/a.pvbak',
      'bytes': [97],
    });
    await expectLater(
      save(unlocked: false),
      throwsA(isA<ExportLockedException>()),
    );
    expect(calls, hasLength(1));
    full = true;
    await expectLater(save(), throwsA(isA<PlatformException>()));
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

    test('取消、复制出错时也清；出错时返回没有内容的文件，由页面提示', () async {
      expect(await pickImportFile(dialogTitle: 'x'), isNull);
      expect(picker.cleared, 1);

      picker.pickError = Exception('copy failed');
      final failed = await pickImportFile(dialogTitle: 'x');
      expect(failed, isNotNull);
      expect(failed!.bytes, isNull);
      expect(picker.cleared, 2);
    });

    test('选择器已经开着时再点，当成没选', () async {
      for (final code in ['multiple_request', 'already_active']) {
        picker.pickError = PlatformException(code: code);
        expect(await pickImportFile(dialogTitle: 'x'), isNull);
      }
    });
  });

  test('选完文件只在手机上清副本', () async {
    for (final platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;
      await clearPickerCache();
    }
    expect(picker.cleared, 2);
  });

  test('macOS 选文件夹还用 file_picker', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    expect(await pick(), '/from/picker');
    expect(picker.asked, ['start']);
    expect(selector.asked, isEmpty);
  });

  test('Windows 选文件、存文件时锁住主窗口', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    await pickImportFile(dialogTitle: 'x');
    await saveExportFile(
      [97],
      fileName: 'a.csv',
      dialogTitle: '导出',
      stillUnlocked: () => true,
    );
    expect(picker.locked, [true, true]);
  });

  // file_picker 在 Linux 上要另装 zenity 之类的程序，没装就什么都不发生
  group('Linux 用系统自带的窗口，不经过 file_picker', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    late List<MethodCall> calls;
    String? answer;

    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      calls = [];
      messenger.setMockMethodCallHandler(exportFilesChannel, (call) async {
        calls.add(call);
        return answer;
      });
    });
    tearDown(
      () => messenger.setMockMethodCallHandler(exportFilesChannel, null),
    );

    test('选文件夹', () async {
      answer = '/home/me/备份';
      expect(await pick(), '/home/me/备份');
      expect(calls.single.method, 'folder');
      expect(calls.single.arguments, {'title': '选文件夹', 'directory': 'start'});
      answer = null;
      expect(await pick(), isNull);
      expect(picker.asked, isEmpty);
    });

    test('选文件并读进内存，取消时是 null', () async {
      final dir = await Directory.systemTemp.createTemp('import');
      addTearDown(() => dir.delete(recursive: true));
      answer = (File('${dir.path}/导出.CSV')..writeAsStringSync('ab')).path;
      final file = await pickImportFile(
        dialogTitle: '导入',
        type: FileType.custom,
        allowedExtensions: ['csv', '1pux'],
      );
      expect(file!.name, '导出.CSV');
      expect(file.bytes, [97, 98]);
      expect(calls.single.method, 'open');
      expect(calls.single.arguments, {
        'title': '导入',
        'filter': '.csv, .1pux',
        'patterns': ['*.[cC][sS][vV]', '*.1[pP][uU][xX]'],
      });

      answer = null;
      expect(await pickImportFile(dialogTitle: '导入'), isNull);
      expect((calls.last.arguments as Map)['patterns'], isEmpty);
      expect(picker.locked, isEmpty);
    });
  });
}
