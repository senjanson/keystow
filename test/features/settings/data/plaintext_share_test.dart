import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/features/settings/data/export_file.dart';
import 'package:password_vault/features/settings/data/plaintext_share.dart';

const _share = MethodChannel('dev.fluttercommunity.plus/share');
const _storage = MethodChannel('com.sen.password_vault/backup_storage');

class _Changes extends ChangeNotifier {
  bool get watched => hasListeners;
  void fire() => notifyListeners();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Directory dir;
  late File file;
  late File copy;
  late _Changes changes;
  late Completer<String> sheet;
  late Completer<void> opened;
  late List<String> native;
  var unlocked = true;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('plaintext_share');
    file = File('${dir.path}/passwords_export_1.csv');
    copy = File('${dir.path}/share_plus/passwords_export_1.csv');
    changes = _Changes();
    sheet = Completer();
    opened = Completer();
    native = [];
    unlocked = true;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    shareCopyLifetime = const Duration(milliseconds: 1);
    messenger.setMockMethodCallHandler(_share, (call) async {
      // 插件在 Android 上另存一份再分享
      copy.parent.createSync(recursive: true);
      file.copySync(copy.path);
      opened.complete();
      return sheet.future;
    });
    messenger.setMockMethodCallHandler(_storage, (call) async {
      native.add(call.method);
      return true;
    });
  });
  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    shareCopyLifetime = const Duration(minutes: 5);
    messenger.setMockMethodCallHandler(_share, null);
    messenger.setMockMethodCallHandler(_storage, null);
    await dir.delete(recursive: true);
  });

  Future<void> share() => sharePlaintextFile(
        file,
        'secret',
        mimeType: 'text/csv',
        subject: 's',
        sharePositionOrigin: const Rect.fromLTWH(0, 0, 1, 1),
        lockChanges: changes,
        stillUnlocked: () => unlocked,
      );

  test('面板开着时锁定：关掉面板，原文件和副本马上删掉', () async {
    final done = expectLater(share(), throwsA(isA<ExportLockedException>()));
    await opened.future;
    expect(plaintextShareOpen, isTrue);
    expect(copy.readAsStringSync(), 'secret');

    changes.fire(); // 别的变化，没锁
    await Future<void>.delayed(Duration.zero);
    expect(native, isEmpty);

    unlocked = false;
    changes.fire();
    await done; // 插件一直没回话也不等
    expect(native, ['dismissShareSheet']);
    expect(file.existsSync(), isFalse);
    expect(copy.existsSync(), isFalse);
    expect(plaintextShareOpen, isFalse);
    expect(changes.watched, isFalse);
  });

  test('正常分享完：原文件马上删，副本过一会儿删，不碰别次的', () async {
    final other = File('${dir.path}/share_plus/passwords_export_2.csv');
    final done = share();
    await opened.future;
    other.writeAsStringSync('x');
    sheet.complete('');
    await done;
    expect(native, isEmpty);
    expect(file.existsSync(), isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(copy.existsSync(), isFalse);
    expect(other.existsSync(), isTrue);
  });

  test('打开面板前就锁定了：不分享，不留文件', () async {
    unlocked = false;
    await expectLater(share(), throwsA(isA<ExportLockedException>()));
    expect(opened.isCompleted, isFalse);
    expect(file.existsSync(), isFalse);
  });
}
