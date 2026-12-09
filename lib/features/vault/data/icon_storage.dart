import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:image/image.dart' as img;

import '../../../core/storage/vault_data_directory.dart';

/// 管理用户自定义图标文件（存于密码库数据目录/custom_icons/，见 [vaultDataDirectory]）
class IconStorage {
  static String? _base;

  static bool isSafeFilename(String filename) {
    if (filename.isEmpty) return false;
    final basename = p.basename(filename);
    if (basename != filename) return false;
    if (filename.contains('..') ||
        filename.contains('/') ||
        filename.contains('\\')) {
      return false;
    }
    return RegExp(r'^[A-Za-z0-9._-]+$').hasMatch(filename);
  }

  static String _requireSafeFilename(String filename) {
    if (!isSafeFilename(filename)) {
      throw ArgumentError.value(filename, 'filename', '非法图标文件名');
    }
    return filename;
  }

  /// 图标目录的完整路径，不存在时创建。
  static Future<String> baseDirectoryPath() => _getBase();

  static Future<String> _getBase() async {
    if (_base != null) return _base!;
    final dir = await vaultDataDirectory();
    _base = p.join(dir.path, customIconsDirName);
    await Directory(_base!).create(recursive: true);
    return _base!;
  }

  /// 将图片字节裁剪为正方形（居中裁剪）并保存，返回文件名（不含路径）
  static Future<String> saveImage(Uint8List bytes, String filename) async {
    final base = await _getBase();
    final safeFilename = _requireSafeFilename(filename);

    // 解码 → 居中正方形裁剪 → 缩放到 256x256 → 编码为 PNG
    var decoded = img.decodeImage(bytes);
    if (decoded == null) throw const FormatException('Unable to decode image');

    final size = decoded.width < decoded.height ? decoded.width : decoded.height;
    final x = (decoded.width - size) ~/ 2;
    final y = (decoded.height - size) ~/ 2;
    decoded = img.copyCrop(decoded, x: x, y: y, width: size, height: size);
    decoded = img.copyResize(decoded, width: 256, height: 256);

    final pngBytes = img.encodePng(decoded);
    final file = File(p.join(base, safeFilename));
    await file.writeAsBytes(pngBytes);
    return safeFilename;
  }

  /// 根据文件名获取完整 File 对象
  static Future<File> getFile(String filename) async {
    final base = await _getBase();
    return File(p.join(base, _requireSafeFilename(filename)));
  }

  /// 删除自定义图标文件
  static Future<void> delete(String filename) async {
    final base = await _getBase();
    final file = File(p.join(base, _requireSafeFilename(filename)));
    if (await file.exists()) await file.delete();
  }
}
