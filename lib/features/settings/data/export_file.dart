import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/security/auto_lock_hold.dart';
import '../../../core/storage/private_file.dart';

/// 电脑上导出的文件直接存到用户选的位置，手机上交给系统分享。
/// Linux 没有系统分享；Windows 的分享面板里没有“存到文件夹”；Mac 选好分享方式时就算
/// 分享完了，这时删掉临时文件，隔空投送、邮件可能还没开始读。
bool get exportsToFile =>
    defaultTargetPlatform == TargetPlatform.macOS ||
    defaultTargetPlatform == TargetPlatform.windows ||
    defaultTargetPlatform == TargetPlatform.linux;

/// Linux 的文件窗口，见 linux/runner/my_application.cc。不用 file_picker：它要另外装
/// zenity、kdialog 或 qarma，没装时点了没反应。Mac 的写文件也走这个通道，见
/// macos/Runner/AppDelegate.swift
const exportFilesChannel = MethodChannel('com.sen.password_vault/files');

/// 选好位置时密码库已经锁定，没有写出文件。
class ExportLockedException implements Exception {
  const ExportLockedException();
}

/// 让用户选位置并写入 [bytes]。用户取消时返回 false。
///
/// 保存窗口开着时密码库可能被锁定。[stillUnlocked] 在选好位置后查一次，返回 false 就
/// 不写，抛 [ExportLockedException]，否则走近电脑的人点一下保存就能拿到全部内容。
Future<bool> saveExportFile(
  List<int> bytes, {
  required String fileName,
  required String dialogTitle,
  required bool Function() stillUnlocked,
}) async {
  final path = await AutoLockHold.during(() async {
    // Mac 的沙盒里拿到的“下载”是容器里的路径，不指定，让系统停在上次用的文件夹
    final directory = defaultTargetPlatform == TargetPlatform.macOS
        ? null
        : await _downloadsPath();
    if (defaultTargetPlatform == TargetPlatform.linux) {
      return exportFilesChannel.invokeMethod<String>('save', {
        'title': dialogTitle,
        'name': fileName,
        'directory': directory,
      });
    }
    return FilePicker.platform.saveFile(
      dialogTitle: dialogTitle,
      fileName: fileName,
      initialDirectory: directory,
      lockParentWindow: true,
    );
  });
  if (path == null) return false;
  if (!stillUnlocked()) throw const ExportLockedException();
  if (defaultTargetPlatform == TargetPlatform.macOS) {
    // 沙盒只放开了选中的那个文件，旁边建不了临时文件，由原生侧原子写入
    await exportFilesChannel.invokeMethod<void>('write', {
      'path': path,
      'bytes': Uint8List.fromList(bytes),
    });
    return true;
  }
  // 先写到旁边的临时文件再换上去：直接写会先清空选中的旧备份，写到一半 U 盘拔了或空间
  // 满了，新旧两份都没有
  final file = File('$path.${DateTime.now().microsecondsSinceEpoch}.tmp');
  try {
    // 可能是明文密码：先建空文件、收好权限，再写内容
    await file.create();
    await makePrivate(file);
    await file.writeAsBytes(bytes, flush: true);
    await file.rename(path);
  } catch (_) {
    try {
      await file.delete();
    } on FileSystemException {
      // 没建成，或者盘已经拔了
    }
    rethrow;
  }
  return true;
}

/// 选一个文件并读进内存，用户取消时返回 null。读不出来（比如网盘里的文件下载失败）时
/// 返回的文件没有 [PlatformFile.bytes]，由调用方提示。
///
/// 手机上选择器会留下一份副本（见 [clearPickerCache]），选到、取消、复制到一半出错都
/// 当场清掉。
///
/// Windows 上要锁住主窗口：选文件时还能关主窗口的话，程序直接退出，不问没保存的内容。
Future<PlatformFile?> pickImportFile({
  required String dialogTitle,
  FileType type = FileType.any,
  List<String>? allowedExtensions,
}) async {
  try {
    if (defaultTargetPlatform == TargetPlatform.linux) {
      return await _pickLinuxFile(dialogTitle, allowedExtensions ?? const []);
    }
    final result = await AutoLockHold.during(
      () => FilePicker.platform.pickFiles(
        dialogTitle: dialogTitle,
        type: type,
        allowedExtensions: allowedExtensions,
        withData: true,
        lockParentWindow: true,
      ),
    );
    return result?.files.firstOrNull;
  } on Exception catch (e) {
    // 连点了两下，选择器已经开着
    if (e case PlatformException(code: 'multiple_request' || 'already_active')) {
      return null;
    }
    // 不打印内容，里面可能有文件路径
    debugPrint('Picking a file failed: ${e.runtimeType}');
    return PlatformFile(name: '', size: 0);
  } finally {
    await clearPickerCache();
  }
}

Future<PlatformFile?> _pickLinuxFile(
  String title,
  List<String> extensions,
) async {
  // 读文件也算在内：U 盘、网络盘读得慢，读到一半锁定的话就白选了
  return AutoLockHold.during(() async {
    final path = await exportFilesChannel.invokeMethod<String>('open', {
      'title': title,
      'filter': extensions.map((e) => '.$e').join(', '),
      'patterns': [for (final e in extensions) '*.${_anyCase(e)}'],
    });
    if (path == null) return null;
    final bytes = await File(path).readAsBytes();
    return PlatformFile(
      name: path.split('/').last,
      path: path,
      size: bytes.length,
      bytes: bytes,
    );
  });
}

/// 系统按大小写区分，所以每个字母都写成两种：`csv` → `[cC][sS][vV]`
String _anyCase(String extension) => extension.replaceAllMapped(
      RegExp('[a-z]'),
      (m) => '[${m[0]}${m[0]!.toUpperCase()}]',
    );

/// 手机上 file_picker 把选中的文件复制到 App 缓存目录（Android cache/file_picker，
/// iOS tmp），不会自己清。导出的 CSV 是明文，字节读进内存后就要删。
/// 电脑上读的是原文件，没有副本。
Future<void> clearPickerCache() async {
  if (defaultTargetPlatform != TargetPlatform.iOS &&
      defaultTargetPlatform != TargetPlatform.android) {
    return;
  }
  try {
    await FilePicker.platform.clearTemporaryFiles();
    // ignore: avoid_catches_without_on_clauses
  } catch (e) {
    debugPrint('Clearing file picker cache failed: $e');
  }
}

/// 选一个文件夹，用户取消时返回 null。
///
/// Windows 不用 file_picker：它把选中的文件夹对象释放了两次（自己一次，win32 的
/// Finalizer 在垃圾回收时又一次），选完以后过一阵应用会突然崩溃。
Future<String?> pickFolder({
  required String dialogTitle,
  String? initialDirectory,
}) async {
  if (defaultTargetPlatform == TargetPlatform.linux) {
    return exportFilesChannel.invokeMethod<String>('folder', {
      'title': dialogTitle,
      'directory': initialDirectory,
    });
  }
  if (defaultTargetPlatform != TargetPlatform.windows) {
    return FilePicker.platform.getDirectoryPath(
      dialogTitle: dialogTitle,
      initialDirectory: initialDirectory,
    );
  }
  final path = await FileSelectorPlatform.instance.getDirectoryPath(
    initialDirectory: initialDirectory,
  );
  // “此电脑”这类不在磁盘上的位置，返回的是空字符串
  return path == null || path.isEmpty ? null : path;
}

Future<String?> _downloadsPath() async {
  try {
    final dir = await getDownloadsDirectory();
    return dir != null && await dir.exists() ? dir.path : null;
  } catch (_) {
    return null;
  }
}
