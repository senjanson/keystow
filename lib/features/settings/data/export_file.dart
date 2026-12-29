import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/security/auto_lock_hold.dart';
import '../../../core/storage/private_file.dart';

/// Windows、Linux 上导出的文件直接存到用户选的位置，其他系统交给系统分享。
/// Linux 没有系统分享；Windows 的分享面板里没有“存到文件夹”。
bool get exportsToFile =>
    defaultTargetPlatform == TargetPlatform.windows ||
    defaultTargetPlatform == TargetPlatform.linux;

/// Linux 的保存窗口，见 linux/runner/my_application.cc
const exportFilesChannel = MethodChannel('com.sen.password_vault/files');

/// 让用户选位置并写入 [bytes]。用户取消时返回 false。
Future<bool> saveExportFile(
  List<int> bytes, {
  required String fileName,
  required String dialogTitle,
}) async {
  final path = await AutoLockHold.during(() async {
    final directory = await _downloadsPath();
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
    );
  });
  if (path == null) return false;
  final file = File(path);
  // 可能是明文密码：先建空文件、收好权限，再写内容
  await file.create();
  await makePrivate(file);
  await file.writeAsBytes(bytes, flush: true);
  return true;
}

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
