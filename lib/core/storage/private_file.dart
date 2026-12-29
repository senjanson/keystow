import 'dart:io';

import 'package:flutter/foundation.dart';

/// Linux 上新建的文件默认同一台电脑的其他用户也能读，收成只有自己能读写。
///
/// 其他系统按用户目录或沙盒隔开，不用管。U 盘这类不支持权限的位置改不了，不算失败。
Future<void> makePrivate(FileSystemEntity entity) async {
  if (!Platform.isLinux && !debugForcePrivateFiles) return;
  try {
    final result = await Process.run(
      'chmod',
      [entity is Directory ? '700' : '600', entity.path],
    );
    if (result.exitCode != 0) debugPrint('[Storage] chmod 没成功');
  } on ProcessException catch (e) {
    debugPrint('[Storage] chmod 运行不了：${e.errorCode}');
  }
}

@visibleForTesting
bool debugForcePrivateFiles = false;
