import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import 'export_file.dart';

const _channel = MethodChannel('com.sen.password_vault/backup_storage');

/// 明文文件的分享面板还开着。
bool get plaintextShareOpen => _open > 0;
int _open = 0;

/// 把明文 [text] 写进临时文件 [file] 交给系统分享，结束后删掉它。
///
/// 分享面板是系统的，锁定时换掉的只是它后面的页面，拿到手机的人还能接着把全部密码发
/// 出去。所以面板开着时密码库锁定了（[lockChanges] 通知后 [stillUnlocked] 返回 false），
/// 就关掉面板、马上删掉文件，抛 [ExportLockedException]。
Future<void> sharePlaintextFile(
  File file,
  String text, {
  required String mimeType,
  required String subject,
  required Rect sharePositionOrigin,
  required Listenable lockChanges,
  required bool Function() stillUnlocked,
}) async {
  // share_plus 在 Android 上把文件另存到 `<缓存目录>/share_plus/`，下次分享才清
  final copy = File(
    p.join(p.dirname(file.path), 'share_plus', p.basename(file.path)),
  );
  final locked = Completer<void>();
  void onChange() {
    if (!stillUnlocked() && !locked.isCompleted) locked.complete();
  }

  lockChanges.addListener(onChange);
  _open++;
  try {
    if (!stillUnlocked()) throw const ExportLockedException();
    await file.writeAsString(text);
    if (!stillUnlocked()) throw const ExportLockedException();
    final share = Share.shareXFiles(
      [XFile(file.path, mimeType: mimeType)],
      subject: subject,
      sharePositionOrigin: sharePositionOrigin,
    );
    // 关掉面板后不等插件回话：它可能不回
    await Future.any([share, locked.future]);
    if (locked.isCompleted) {
      share.ignore();
      await _dismissShareSheet();
      throw const ExportLockedException();
    }
  } finally {
    _open--;
    lockChanges.removeListener(onChange);
    await _delete(file);
    if (locked.isCompleted) {
      await _delete(copy);
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      // 分享返回时接收方可能还在读，不能马上删，过一会儿再删；这期间进程被杀的话，
      // 启动时的清理会兜底
      Timer(shareCopyLifetime, () => copy.delete().ignore());
    }
  }
}

@visibleForTesting
Duration shareCopyLifetime = const Duration(minutes: 5);

Future<void> _dismissShareSheet() async {
  try {
    await _channel.invokeMethod<bool>('dismissShareSheet');
  } catch (e) {
    debugPrint('Dismissing share sheet failed: ${e.runtimeType}');
  }
}

Future<void> _delete(File file) async {
  try {
    if (await file.exists()) await file.delete();
  } on FileSystemException catch (e) {
    debugPrint('Deleting plaintext export failed: ${e.osError?.errorCode}');
  }
}
