import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/features/settings/data/cloud_backup_service.dart';

const _pathProvider = MethodChannel('plugins.flutter.io/path_provider');
const _googleSignIn = MethodChannel('plugins.flutter.io/google_sign_in');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final bytes = Uint8List.fromList([1, 2, 3]);

  late Directory tmp;
  late List<Completer<Map<String, dynamic>?>> hungSignIns;

  List<String> tempFiles() =>
      tmp.listSync().map((e) => e.uri.pathSegments.last).toList();

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('cloud_backup_test');
    hungSignIns = [];
    SharedPreferences.setMockInitialValues({'cloud_gdrive_enabled': true});
    CloudBackupService.uploadTimeout = const Duration(milliseconds: 50);

    messenger.setMockMethodCallHandler(_pathProvider, (_) async => tmp.path);
    messenger.setMockMethodCallHandler(_googleSignIn, (call) {
      if (call.method != 'signInSilently') return Future.value();
      final hung = Completer<Map<String, dynamic>?>();
      hungSignIns.add(hung);
      return hung.future;
    });
  });

  tearDown(() async {
    messenger.setMockMethodCallHandler(_pathProvider, null);
    messenger.setMockMethodCallHandler(_googleSignIn, null);
    await tmp.delete(recursive: true);
  });

  /// 等底层上传结束，不留给下一个用例。
  Future<void> finishHungUpload() async {
    // GoogleSignIn 把排队的登录串起来，前一个结束后才发下一个，所以要放行几轮
    for (var round = 0; round < 5; round++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      for (final hung in hungSignIns) {
        if (!hung.isCompleted) hung.complete(null);
      }
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }

  test('超时后返回失败，临时文件留到上传真正结束才删', () async {
    final ok = await CloudBackupService.uploadIfEnabled(bytes, 'a.pvbak',
        vaultId: 'aaaaaaaaaaaa');

    expect(ok, isFalse);
    expect(tempFiles(), hasLength(1));

    await finishHungUpload();
    expect(tempFiles(), isEmpty);
  });

  test('上一批没结束时不发起新上传，结束后可以继续', () async {
    expect(
      await CloudBackupService.uploadIfEnabled(bytes, 'a.pvbak',
          vaultId: 'aaaaaaaaaaaa'),
      isFalse,
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final signInsBefore = hungSignIns.length;

    final second = await CloudBackupService.uploadIfEnabled(bytes, 'b.pvbak',
        vaultId: 'aaaaaaaaaaaa');

    expect(second, isFalse);
    // 没有第二个临时文件，也没有再发起登录
    expect(tempFiles(), hasLength(1));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(hungSignIns, hasLength(signInsBefore));

    await finishHungUpload();

    // 账号没登录，这一批很快结束并返回失败，但确实发起了
    final third = await CloudBackupService.uploadIfEnabled(bytes, 'c.pvbak',
        vaultId: 'aaaaaaaaaaaa');
    await finishHungUpload();
    expect(third, isFalse);
    expect(hungSignIns.length, greaterThan(signInsBefore));
    expect(tempFiles(), isEmpty);
  });

  test('上一批一直卡着、超过 5 个超时后放弃它，新一批照常发起', () async {
    expect(
      await CloudBackupService.uploadIfEnabled(bytes, 'a.pvbak',
          vaultId: 'aaaaaaaaaaaa'),
      isFalse,
    );
    expect(tempFiles(), hasLength(1));

    // 还没到放弃的时间：跳过，不写新的临时文件
    expect(
      await CloudBackupService.uploadIfEnabled(bytes, 'b.pvbak',
          vaultId: 'aaaaaaaaaaaa'),
      isFalse,
    );
    expect(tempFiles(), hasLength(1));

    await Future<void>.delayed(const Duration(milliseconds: 300));
    final third = CloudBackupService.uploadIfEnabled(bytes, 'c.pvbak',
        vaultId: 'aaaaaaaaaaaa');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    // 第一批的文件还在（它还没结束），第三批写了自己的
    expect(tempFiles(), hasLength(2));
    expect(await third, isFalse);

    // 第一批最后结束时，不能解除第三批之后的占用判断，也要删掉自己的文件
    await finishHungUpload();
    expect(tempFiles(), isEmpty);
  });

  test('同时发起两批时第二批直接失败', () async {
    final first = CloudBackupService.uploadIfEnabled(bytes, 'a.pvbak',
        vaultId: 'aaaaaaaaaaaa');
    final second = CloudBackupService.uploadIfEnabled(bytes, 'b.pvbak',
        vaultId: 'aaaaaaaaaaaa');

    expect(await second, isFalse);
    expect(await first, isFalse);
    await finishHungUpload();
    expect(tempFiles(), isEmpty);
  });

  test('没有启用任何云服务时不写临时文件，返回成功', () async {
    SharedPreferences.setMockInitialValues({});

    expect(
        await CloudBackupService.uploadIfEnabled(bytes, 'a.pvbak',
            vaultId: 'aaaaaaaaaaaa'),
        isTrue);
    expect(tempFiles(), isEmpty);
  });
  group('isICloudUsable（A6）', () {
    tearDown(() => CloudBackupService.debugICloudUsableOverride = null);

    test('不是 iOS / macOS 时不可用', () async {
      expect(await CloudBackupService.isICloudUsable(), isFalse);
    });

    test('可以在测试里替换探测结果', () async {
      CloudBackupService.debugICloudUsableOverride = () async => true;
      expect(await CloudBackupService.isICloudUsable(), isTrue);
    });
  });
}
