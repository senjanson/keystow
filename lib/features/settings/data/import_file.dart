import 'dart:isolate';
import 'dart:typed_data';

import 'bitwarden_encrypted_json.dart';
import 'bitwarden_json_importer.dart';
import 'import_entry.dart';
import 'kdbx_reader.dart';
import 'keepass_xml_importer.dart';

/// 打开的导出文件：要么已经读出了条目，要么还要密码。
sealed class OpenedImportFile {
  const OpenedImportFile();
}

/// 不需要密码，条目已经读出来了。
final class ReadyImportFile extends OpenedImportFile {
  final ImportBatch batch;

  const ReadyImportFile(this.batch);
}

/// 要密码才能打开的导出。
enum LockedImportKind {
  /// Bitwarden 设了文件密码的 JSON 导出。
  bitwarden,

  /// KeePass 的 .kdbx，主密码加可选的密钥文件。
  keePass,
}

/// 要密码才能读的文件。只有数据没有闭包，[unlock] 在后台 isolate 里派生密钥。
final class LockedImportFile extends OpenedImportFile {
  final LockedImportKind kind;
  final BitwardenPasswordProtectedExport? _bitwarden;
  final Uint8List? _kdbx;

  const LockedImportFile.bitwarden(BitwardenPasswordProtectedExport export)
      : kind = LockedImportKind.bitwarden,
        _bitwarden = export,
        _kdbx = null;

  const LockedImportFile.keePass(Uint8List bytes)
      : kind = LockedImportKind.keePass,
        _bitwarden = null,
        _kdbx = bytes;

  /// KeePass 的数据库可以只用密钥文件、不设密码。
  bool get acceptsKeyFile => kind == LockedImportKind.keePass;

  /// 解开并读出条目。密码（或密钥文件）不对时抛 [ImportWrongPasswordException]，
  /// 可以换个密码再调。
  ///
  /// 派生密钥要几秒，放在后台 isolate 里跑，不卡界面。
  Future<ImportBatch> unlock(String password, {List<int>? keyFile}) {
    final bitwarden = _bitwarden;
    final kdbx = _kdbx;
    return Isolate.run(() => _unlock(bitwarden, kdbx, password, keyFile));
  }
}

Future<ImportBatch> _unlock(
  BitwardenPasswordProtectedExport? bitwarden,
  Uint8List? kdbx,
  String password,
  List<int>? keyFile,
) async {
  if (bitwarden != null) {
    final json = await bitwarden.decrypt(password);
    final export = BitwardenJsonExport.parseText(json);
    if (export == null) {
      throw const FormatException('Decrypted Bitwarden data is not an export');
    }
    return ImportBatch.build(export.length, export.entryAt);
  }
  final doc = await KdbxFile.parseHeader(kdbx!).decrypt(
    password,
    keyFile: keyFile,
  );
  return KeePassXmlExport.fromDocument(doc);
}
