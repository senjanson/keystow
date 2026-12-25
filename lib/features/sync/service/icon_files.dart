import 'dart:io';
import 'dart:typed_data';

import '../../vault/data/icon_storage.dart';

/// 自定义图标文件。测试里每台设备用自己的一份。
abstract interface class IconFiles {
  Future<bool> exists(String name);
  Future<Uint8List?> read(String name);

  /// [png] 来自对方，实现里要重新解码再编码，不能原样落盘
  Future<void> save(String name, Uint8List png);
  Future<void> delete(String name);
}

class VaultIconFiles implements IconFiles {
  const VaultIconFiles();

  Future<File> _file(String name) => IconStorage.getFile(name);

  @override
  Future<bool> exists(String name) async => (await _file(name)).exists();

  @override
  Future<Uint8List?> read(String name) async {
    final file = await _file(name);
    return await file.exists() ? file.readAsBytes() : null;
  }

  @override
  Future<void> save(String name, Uint8List png) async {
    await IconStorage.saveImage(png, name);
  }

  @override
  Future<void> delete(String name) => IconStorage.delete(name);
}
