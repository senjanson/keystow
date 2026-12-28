import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/security/auto_lock_hold.dart';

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
  await File(path).writeAsBytes(bytes, flush: true);
  return true;
}

Future<String?> _downloadsPath() async {
  try {
    final dir = await getDownloadsDirectory();
    return dir != null && await dir.exists() ? dir.path : null;
  } catch (_) {
    return null;
  }
}
