import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;

/// 管理用户自定义图标文件（存于 app support dir/custom_icons/）
class IconStorage {
  static String? _base;

  static Future<String> _getBase() async {
    if (_base != null) return _base!;
    final dir = await getApplicationSupportDirectory();
    _base = p.join(dir.path, 'custom_icons');
    await Directory(_base!).create(recursive: true);
    return _base!;
  }

  /// 将图片字节裁剪为正方形（居中裁剪）并保存，返回文件名（不含路径）
  static Future<String> saveImage(Uint8List bytes, String filename) async {
    final base = await _getBase();

    // 解码 → 居中正方形裁剪 → 缩放到 256x256 → 编码为 PNG
    var decoded = img.decodeImage(bytes);
    if (decoded == null) throw Exception('无法解码图片');

    final size = decoded.width < decoded.height ? decoded.width : decoded.height;
    final x = (decoded.width - size) ~/ 2;
    final y = (decoded.height - size) ~/ 2;
    decoded = img.copyCrop(decoded, x: x, y: y, width: size, height: size);
    decoded = img.copyResize(decoded, width: 256, height: 256);

    final pngBytes = img.encodePng(decoded);
    final file = File(p.join(base, filename));
    await file.writeAsBytes(pngBytes);
    return filename;
  }

  /// 根据文件名获取完整 File 对象
  static Future<File> getFile(String filename) async {
    final base = await _getBase();
    return File(p.join(base, filename));
  }

  /// 删除自定义图标文件
  static Future<void> delete(String filename) async {
    final base = await _getBase();
    final file = File(p.join(base, filename));
    if (await file.exists()) await file.delete();
  }
}
