import 'dart:async';
import 'dart:io';

// googleapis 没有导出错误详情的类型，只在测试里构造时要用
// ignore: depend_on_referenced_packages
import 'package:_discoveryapis_commons/_discoveryapis_commons.dart'
    show ApiRequestErrorDetail;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/googleapis_auth.dart'
    show AccessDeniedException;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/features/settings/data/backup_status.dart';
import 'package:password_vault/features/settings/data/cloud_backup_service.dart';

const _pathProvider = MethodChannel('plugins.flutter.io/path_provider');
const _googleSignIn = MethodChannel('plugins.flutter.io/google_sign_in');
const _iCloudPlugin = MethodChannel('icloud_storage');
const _backupStorage = MethodChannel('com.sen.password_vault/backup_storage');

/// 传到所有开了的云端，全部成功才返回 true。
Future<bool> uploadEnabled(
  Uint8List bytes,
  String fileName, {
  required String vaultId,
}) async {
  final targets = await CloudBackupService.enabledTargets();
  final ok = await CloudBackupService.upload(
    bytes,
    fileName,
    vaultId: vaultId,
    targets: targets,
  );
  return ok.containsAll(targets);
}

class _FakeDriveApi extends Fake implements drive.DriveApi {
  _FakeDriveApi(this.files);

  @override
  final _FakeFiles files;
}

/// 每个方法先记下调用，再按 [failures] 抛错（用一次少一个），没有错误时返回正常结果。
class _FakeFiles extends Fake implements drive.FilesResource {
  final calls = <String>[];
  final failures = <String, List<Object>>{};
  List<drive.File> folders = [];
  List<drive.File> backups = [];
  bool? trashed;
  Stream<List<int>>? download;

  void _call(String name) {
    calls.add(name);
    final pending = failures[name];
    if (pending != null && pending.isNotEmpty) throw pending.removeAt(0);
  }

  @override
  Future<Object> get(String fileId,
      {bool? acknowledgeAbuse,
      String? includeLabels,
      String? includePermissionsForView,
      bool? supportsAllDrives,
      bool? supportsTeamDrives,
      String? $fields,
      drive.DownloadOptions downloadOptions =
          drive.DownloadOptions.metadata}) async {
    _call('get');
    if (downloadOptions == drive.DownloadOptions.fullMedia) {
      return drive.Media(download!, null);
    }
    return drive.File()
      ..id = fileId
      ..trashed = trashed
      ..mimeType = 'application/vnd.google-apps.folder';
  }

  @override
  Future<drive.FileList> list(
      {String? corpora,
      String? corpus,
      String? driveId,
      bool? includeItemsFromAllDrives,
      String? includeLabels,
      String? includePermissionsForView,
      bool? includeTeamDriveItems,
      String? orderBy,
      int? pageSize,
      String? pageToken,
      String? q,
      String? spaces,
      bool? supportsAllDrives,
      bool? supportsTeamDrives,
      String? teamDriveId,
      String? $fields}) async {
    final marker = q!.contains('appProperties');
    _call(marker ? 'findFolder' : 'list');
    return drive.FileList()..files = marker ? folders : backups;
  }

  @override
  Future<drive.File> create(drive.File request,
      {bool? enforceSingleParent,
      bool? ignoreDefaultVisibility,
      String? includeLabels,
      String? includePermissionsForView,
      bool? keepRevisionForever,
      String? ocrLanguage,
      bool? supportsAllDrives,
      bool? supportsTeamDrives,
      bool? useContentAsIndexableText,
      String? $fields,
      drive.UploadOptions uploadOptions = drive.UploadOptions.defaultOptions,
      drive.Media? uploadMedia}) async {
    _call(uploadMedia == null ? 'createFolder' : 'upload');
    return drive.File()..id = 'new';
  }
}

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
    CloudBackupService.debugGDriveAvailableOverride = true;
    CloudBackupService.debugICloudAvailableOverride = true;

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
    CloudBackupService.debugGDriveAvailableOverride = null;
    CloudBackupService.debugICloudAvailableOverride = null;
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
    final ok = await uploadEnabled(bytes, 'a.pvbak', vaultId: 'aaaaaaaaaaaa');

    expect(ok, isFalse);
    expect(tempFiles(), hasLength(1));

    await finishHungUpload();
    expect(tempFiles(), isEmpty);
  });

  test('上一批没结束时不发起新上传，结束后可以继续', () async {
    expect(
      await uploadEnabled(bytes, 'a.pvbak', vaultId: 'aaaaaaaaaaaa'),
      isFalse,
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final signInsBefore = hungSignIns.length;

    final second =
        await uploadEnabled(bytes, 'b.pvbak', vaultId: 'aaaaaaaaaaaa');

    expect(second, isFalse);
    // 没有第二个临时文件，也没有再发起登录
    expect(tempFiles(), hasLength(1));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(hungSignIns, hasLength(signInsBefore));

    await finishHungUpload();

    // 账号没登录，这一批很快结束并返回失败，但确实发起了
    final third =
        await uploadEnabled(bytes, 'c.pvbak', vaultId: 'aaaaaaaaaaaa');
    await finishHungUpload();
    expect(third, isFalse);
    expect(hungSignIns.length, greaterThan(signInsBefore));
    expect(tempFiles(), isEmpty);
  });

  test('上一批一直卡着、超过 5 个超时后放弃它，新一批照常发起', () async {
    expect(
      await uploadEnabled(bytes, 'a.pvbak', vaultId: 'aaaaaaaaaaaa'),
      isFalse,
    );
    expect(tempFiles(), hasLength(1));

    // 还没到放弃的时间：跳过，不写新的临时文件
    expect(
      await uploadEnabled(bytes, 'b.pvbak', vaultId: 'aaaaaaaaaaaa'),
      isFalse,
    );
    expect(tempFiles(), hasLength(1));

    await Future<void>.delayed(const Duration(milliseconds: 300));
    final third = uploadEnabled(bytes, 'c.pvbak', vaultId: 'aaaaaaaaaaaa');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    // 第一批的文件还在（它还没结束），第三批写了自己的
    expect(tempFiles(), hasLength(2));
    expect(await third, isFalse);

    // 第一批最后结束时，不能解除第三批之后的占用判断，也要删掉自己的文件
    await finishHungUpload();
    expect(tempFiles(), isEmpty);
  });

  test('同时发起两批时第二批直接失败', () async {
    final first = uploadEnabled(bytes, 'a.pvbak', vaultId: 'aaaaaaaaaaaa');
    final second = uploadEnabled(bytes, 'b.pvbak', vaultId: 'aaaaaaaaaaaa');

    expect(await second, isFalse);
    expect(await first, isFalse);
    await finishHungUpload();
    expect(tempFiles(), isEmpty);
  });

  test('没有启用任何云服务时不写临时文件，返回成功', () async {
    SharedPreferences.setMockInitialValues({});

    expect(
        await uploadEnabled(bytes, 'a.pvbak', vaultId: 'aaaaaaaaaaaa'), isTrue);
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

  group('iCloud 存放位置和上传状态', () {
    const vaultId = 'aaaaaaaaaaaa';
    String auto(String time) => 'pv_auto_u${time}_$vaultId.pvbak';
    final justWritten = auto('2026-12-22T10-00-00-000-0001');
    late List<MethodCall> native;
    late List<MethodCall> plugin;
    late List<String> cloudPaths;
    late Set<String> notUploaded;
    late Object? writeResult;
    late Object? stateResult;
    late bool uploadedKnown;

    setUp(() {
      uploadedKnown = true;
      native = [];
      plugin = [];
      cloudPaths = [];
      notUploaded = {};
      writeResult = true;
      stateResult = 'uploading';
      SharedPreferences.setMockInitialValues({'cloud_icloud_enabled': true});
      CloudBackupService.uploadTimeout = const Duration(seconds: 5);
      CloudBackupService.debugNativeICloudOverride = true;
      messenger.setMockMethodCallHandler(_backupStorage, (call) async {
        native.add(call);
        return switch (call.method) {
          'iosICloudWriteBackup' => writeResult,
          'iosICloudUploadState' => stateResult,
          _ => null,
        };
      });
      messenger.setMockMethodCallHandler(_iCloudPlugin, (call) async {
        plugin.add(call);
        if (call.method != 'gather') return null;
        return [
          for (final path in cloudPaths)
            {
              'relativePath': path,
              'sizeInBytes': 3,
              'creationDate': 1.0,
              'contentChangeDate': 1.0,
              'isDownloading': false,
              'downloadStatus':
                  'NSMetadataUbiquitousItemDownloadingStatusCurrent',
              'isUploading': false,
              'isUploaded': uploadedKnown ? !notUploaded.contains(path) : null,
              'hasUnresolvedConflicts': false,
            },
        ];
      });
    });

    tearDown(() {
      CloudBackupService.debugNativeICloudOverride = null;
      messenger.setMockMethodCallHandler(_backupStorage, null);
      messenger.setMockMethodCallHandler(_iCloudPlugin, null);
    });

    Future<bool> upload() => uploadEnabled(
          bytes,
          justWritten,
          vaultId: vaultId,
        );

    test('只列出 Documents/backups/ 下的备份', () async {
      cloudPaths = [
        'Documents/backups/a.pvbak',
        'backups/old.pvbak',
        'Documents/b.pvbak',
        'Documents/backups/sub/c.pvbak',
        'Documents/backups/note.txt',
      ];
      final files = await CloudBackupService.listICloudBackups();
      expect(files.map((f) => f.id), ['a.pvbak']);
    });

    test('轮转只删本库的旧备份，不碰别的库和用户的文件', () async {
      final own = [
        for (var i = 1; i <= 6; i++) auto('2026-12-22T09-00-00-000-000$i'),
      ];
      cloudPaths = [
        for (final name in [...own, justWritten]) 'Documents/backups/$name',
        'Documents/backups/pv_auto_u2020-01-01T00-00-00-000-0001_bbbbbbbbbbbb.pvbak',
        'Documents/backups/mine.pvbak',
        'Documents/${own.first}',
      ];
      expect(await upload(), isTrue);
      final deleted = [
        for (final c in plugin)
          if (c.method == 'delete')
            (c.arguments as Map)['cloudFileName'] as String,
      ];
      expect(deleted, isNotEmpty);
      expect(
        deleted.toSet().difference(
          {for (final name in own) 'Documents/backups/$name'},
        ),
        isEmpty,
      );
    });

    List<String> deleted() => [
          for (final c in plugin)
            if (c.method == 'delete')
              ((c.arguments as Map)['cloudFileName'] as String)
                  .split('/')
                  .last,
        ];

    test('传不上去的备份再多，也不会把已上传的挤掉；自己也不会越积越多', () async {
      final uploaded = [
        auto('2026-12-01T09-00-00-000-0001'),
        auto('2026-12-02T09-00-00-000-0001'),
      ];
      final pending = [
        for (var day = 10; day < 22; day++)
          for (final hour in ['08', '09', '10'])
            auto('2026-12-${day}T$hour-00-00-000-0001'),
      ];
      cloudPaths = [
        for (final name in [...uploaded, ...pending, justWritten])
          'Documents/backups/$name',
      ];
      notUploaded = {
        for (final name in [...pending, justWritten]) 'Documents/backups/$name',
      };

      expect(await upload(), isTrue);

      final gone = deleted();
      expect(gone.toSet().intersection({...uploaded, justWritten}), isEmpty);
      expect(pending.length - gone.length, lessThanOrEqualTo(10));
      expect(gone, isNot(contains(pending.last)));
    });

    test('拿不到上传状态时一份都不删', () async {
      uploadedKnown = false;
      cloudPaths = [
        for (var i = 10; i < 40; i++)
          'Documents/backups/${auto('2026-12-21T09-00-00-000-00$i')}',
      ];
      expect(await upload(), isTrue);
      expect(deleted(), isEmpty);
    });

    test('文件名有中文、空格、百分号时列出真名，下载也用真名', () async {
      const name = '我的 备份 100%.pvbak';
      cloudPaths = [
        'Documents/backups/${Uri.encodeComponent(name)}',
        'Documents/backups/%E6.pvbak',
      ];
      final files = await CloudBackupService.listICloudBackups();
      expect(files.map((f) => f.id), [name]);
      expect(files.single.name, name);
    });

    test('空间不足记下从什么时候开始，等待上传时不清，传上去了才清', () async {
      Future<DateTime?> fullSince() async =>
          (await BackupStatusStore.read()).iCloudFullSince;
      await upload();
      expect(await CloudBackupService.iCloudUploadState(), isNotNull);
      expect(await fullSince(), isNull);

      stateResult = 'quotaExceeded';
      await CloudBackupService.iCloudUploadState();
      final since = await fullSince();
      expect(since, isNotNull);

      final before = BackupStatusStore.revision.value;
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await CloudBackupService.iCloudUploadState();
      stateResult = 'uploading';
      await CloudBackupService.iCloudUploadState();
      expect(await fullSince(), since);
      // 设置页收到变化就会再查一次状态，没变也通知的话停不下来
      expect(BackupStatusStore.revision.value, before);

      stateResult = 'uploaded';
      await CloudBackupService.iCloudUploadState();
      expect(await fullSince(), isNull);

      stateResult = 'quotaExceeded';
      await CloudBackupService.iCloudUploadState();
      await CloudBackupService.setICloudEnabled(false);
      expect(await fullSince(), isNull);
    });

    test('写入走原生通道，之后能查到这份备份的上传状态', () async {
      expect(await CloudBackupService.iCloudUploadState(), isNull);
      expect(await upload(), isTrue);
      expect(plugin.where((c) => c.method == 'upload'), isEmpty);
      for (final state in ICloudUploadState.values) {
        stateResult = state.name;
        expect(await CloudBackupService.iCloudUploadState(), state);
      }
      expect((native.last.arguments as Map)['fileName'], justWritten);
      stateResult = null;
      expect(await CloudBackupService.iCloudUploadState(), isNull);
    });

    test('写入失败时返回失败，不记文件名，也不轮转', () async {
      writeResult = false;
      expect(await upload(), isFalse);
      expect(plugin, isEmpty);
      expect(await CloudBackupService.iCloudUploadState(), isNull);
    });

    test('关掉再打开后，不再显示之前那份的状态', () async {
      await upload();
      await CloudBackupService.setICloudEnabled(false);
      await CloudBackupService.setICloudEnabled(true);
      expect(await CloudBackupService.iCloudUploadState(), isNull);
    });
  });

  group('Google Drive 失败时说清原因', () {
    const vaultId = 'aaaaaaaaaaaa';
    const user = {'email': 'a@example.com', 'id': '1'};
    late _FakeFiles files;
    late List<String> signInCalls;
    late Map<String, Object? Function()> signIn;

    PlatformException error(String code, [String? message]) =>
        PlatformException(code: code, message: message);

    drive.DetailedApiRequestError api(int status, [String? reason]) =>
        drive.DetailedApiRequestError(status, 'x', errors: [
          ApiRequestErrorDetail(reason: reason),
        ]);

    setUp(() async {
      files = _FakeFiles();
      signInCalls = [];
      signIn = {
        'signInSilently': () => user,
        'signIn': () => user,
        'requestScopes': () => true,
        'getTokens': () => {'accessToken': 't'},
      };
      CloudBackupService.uploadTimeout = const Duration(seconds: 5);
      CloudBackupService.debugDriveApiOverride = _FakeDriveApi(files);
      messenger.setMockMethodCallHandler(_googleSignIn, (call) async {
        signInCalls.add(call.method);
        return signIn[call.method]?.call();
      });
      CloudBackupService.debugResetGoogleSignIn();
    });

    tearDown(() => CloudBackupService.debugDriveApiOverride = null);

    Future<bool> upload() => uploadEnabled(
          bytes,
          'a.pvbak',
          vaultId: vaultId,
        );

    Future<String?> cachedFolder() async =>
        (await SharedPreferences.getInstance())
            .getString('cloud_gdrive_folder_id');

    test('第一次上传会建文件夹，成功后没有问题', () async {
      expect(await upload(), isTrue);
      expect(files.calls, ['findFolder', 'createFolder', 'upload', 'list']);
      expect(await cachedFolder(), 'new');
      expect(await CloudBackupService.gDriveIssue(), isNull);
    });

    test('上传时的各种错误', () async {
      final cases = <Object, GDriveIssue>{
        api(403, 'storageQuotaExceeded'): GDriveIssue.quotaExceeded,
        api(403, 'insufficientPermissions'): GDriveIssue.permissionMissing,
        api(403, 'accessNotConfigured'): GDriveIssue.other,
        api(401): GDriveIssue.signInRequired,
        api(500): GDriveIssue.other,
        const SocketException('x'): GDriveIssue.offline,
        TimeoutException('x'): GDriveIssue.offline,
      };
      for (final MapEntry(key: thrown, value: issue) in cases.entries) {
        files.failures['upload'] = [thrown];
        expect(await upload(), isFalse, reason: '$thrown');
        expect(await CloudBackupService.gDriveIssue(), issue,
            reason: '$thrown');
      }
      expect(await upload(), isTrue);
      expect(await CloudBackupService.gDriveIssue(), isNull, reason: '成功后清掉');
    });

    test('令牌被拒：清掉缓存再试一次，还不行才算登录失效', () async {
      files.failures['findFolder'] = [AccessDeniedException('invalid_token')];
      expect(await upload(), isTrue);
      expect(signInCalls.where((c) => c == 'clearAuthCache'), hasLength(1));
      expect(await CloudBackupService.gDriveIssue(), isNull);

      files.failures['get'] = [
        AccessDeniedException('invalid_token'),
        AccessDeniedException('invalid_token'),
      ];
      expect(await upload(), isFalse);
      expect(
        await CloudBackupService.gDriveIssue(),
        GDriveIssue.signInRequired,
        reason: '插件还记着账号，也不能显示已连接',
      );
    });

    test('没网时不丢文件夹缓存，也不新建文件夹', () async {
      expect(await upload(), isTrue);
      files.calls.clear();
      files.failures['get'] = [const SocketException('x')];
      expect(await upload(), isFalse);
      expect(files.calls, ['get']);
      expect(await cachedFolder(), 'new');
    });

    test('查找文件夹失败时不当成没有备份，也不新建', () async {
      files.failures['findFolder'] = [api(500), api(500)];
      expect(await upload(), isFalse);
      expect(files.calls, ['findFolder']);
      await expectLater(
        CloudBackupService.listDriveBackups(),
        throwsA(isA<GDriveException>()),
      );
    });

    test('文件夹被删掉（404）后重建', () async {
      expect(await upload(), isTrue);
      files.calls.clear();
      files.failures['get'] = [api(404)];
      expect(await upload(), isTrue);
      expect(files.calls, contains('createFolder'));
    });

    test('静默登录：断网不算登录失效', () async {
      final cases = <PlatformException, GDriveIssue>{
        // iOS 断网时插件报的就是“取消”
        error('sign_in_canceled', 'org.openid.appauth.general'):
            GDriveIssue.offline,
        error('network_error'): GDriveIssue.offline,
        error('exception', 'NetworkError'): GDriveIssue.offline,
        error('sign_in_required', 'com.google.GIDSignIn'):
            GDriveIssue.signInRequired,
        error('sign_in_failed', 'org.openid.appauth.oauth_token'):
            GDriveIssue.signInRequired,
      };
      for (final MapEntry(key: thrown, value: issue) in cases.entries) {
        signIn['signInSilently'] = () => throw thrown;
        expect(await CloudBackupService.gDriveIssue(), issue,
            reason: '$thrown');
      }
    });

    test('登录结果', () async {
      signIn['signIn'] = () => null;
      expect(await CloudBackupService.signInGoogle(),
          GoogleSignInOutcome.canceled);
      signIn['signIn'] = () => throw error('network_error');
      expect(
          await CloudBackupService.signInGoogle(), GoogleSignInOutcome.offline);
      signIn['signIn'] = () => throw error('sign_in_failed');
      expect(
          await CloudBackupService.signInGoogle(), GoogleSignInOutcome.failed);
      signIn['signIn'] = () => user;
      signIn['requestScopes'] = () => false;
      expect(await CloudBackupService.signInGoogle(),
          GoogleSignInOutcome.permissionDenied);
      signIn['requestScopes'] = () => true;
      expect(
          await CloudBackupService.signInGoogle(), GoogleSignInOutcome.success);
    });

    test('没给权限时，没开 Drive 备份就登出，好让用户换账号；开了的不动', () async {
      signIn['requestScopes'] = () => false;
      await CloudBackupService.signInGoogle();
      expect(signInCalls, isNot(contains('signOut')));

      SharedPreferences.setMockInitialValues({});
      expect(await CloudBackupService.signInGoogle(),
          GoogleSignInOutcome.permissionDenied);
      expect(signInCalls.last, 'signOut');
    });

    test('重新登录后不沿用上一个账号的记录', () async {
      expect(await upload(), isTrue);
      await BackupStatusStore.record(
        BackupTarget.googleDrive,
        BackupTargetOutcome.success,
        fingerprint: 'x',
      );
      expect(
          await CloudBackupService.signInGoogle(), GoogleSignInOutcome.success);
      expect(await cachedFolder(), isNull);
      expect(
          await BackupStatusStore.fingerprint(BackupTarget.googleDrive), isNull);
    });

    test('上次的备份在不在：删了、进回收站才算不在，没网和出错不算', () async {
      expect(await CloudBackupService.isGDriveBackupMissing(), isTrue,
          reason: '旧版本没记文件 id');
      expect(await upload(), isTrue);
      expect(await CloudBackupService.isGDriveBackupMissing(), isFalse);

      files.trashed = true;
      expect(await CloudBackupService.isGDriveBackupMissing(), isTrue);
      files.trashed = null;
      files.failures['get'] = [api(404)];
      expect(await CloudBackupService.isGDriveBackupMissing(), isTrue);

      for (final e in [
        const SocketException('x'),
        TimeoutException('x'),
        api(500),
        api(403, 'insufficientPermissions'),
      ]) {
        files.failures['get'] = [e];
        expect(await CloudBackupService.isGDriveBackupMissing(), isFalse,
            reason: '$e');
      }
    });

    test('下载到一半没有新数据时按断网报错，不会一直等', () async {
      CloudBackupService.stallTimeout = const Duration(milliseconds: 50);
      addTearDown(() =>
          CloudBackupService.stallTimeout = const Duration(seconds: 30));
      final stalled = StreamController<List<int>>()..add([1, 2]);
      addTearDown(stalled.close);
      files.download = stalled.stream;

      await expectLater(
        CloudBackupService.downloadDriveBackup('1')
            .timeout(const Duration(seconds: 5)),
        throwsA(isA<GDriveException>()
            .having((e) => e.issue, 'issue', GDriveIssue.offline)),
      );

      files.download = Stream.fromIterable([
        [1, 2],
        [3],
      ]);
      expect(await CloudBackupService.downloadDriveBackup('1'), [1, 2, 3]);
    });

    test('查状态时静默登录一直没结果：按断网算，不占着我们的队列', () async {
      CloudBackupService.stallTimeout = const Duration(milliseconds: 50);
      addTearDown(() =>
          CloudBackupService.stallTimeout = const Duration(seconds: 30));
      CloudBackupService.debugResetGoogleSignIn();
      signIn['signInSilently'] = () => Completer<Object?>().future;
      expect(
        await CloudBackupService.gDriveIssue()
            .timeout(const Duration(seconds: 5)),
        GDriveIssue.offline,
      );
      // 不碰插件的操作能接着做
      await CloudBackupService.endRestoreSignIn()
          .timeout(const Duration(seconds: 5));
    });

    test('取令牌一直没结果：Android 多半在等用户授权，算要重新登录；iOS 算断网', () async {
      CloudBackupService.stallTimeout = const Duration(milliseconds: 50);
      addTearDown(() {
        debugDefaultTargetPlatformOverride = null;
        CloudBackupService.stallTimeout = const Duration(seconds: 30);
      });
      for (final (platform, stuck, issue) in [
        // 静默登录不会打开授权页，没结果就是网络问题
        (TargetPlatform.android, 'signInSilently', GDriveIssue.offline),
        (TargetPlatform.android, 'getTokens', GDriveIssue.signInRequired),
        (TargetPlatform.iOS, 'getTokens', GDriveIssue.offline),
      ]) {
        // 插件会让下一次调用排在卡住的那次后面
        CloudBackupService.debugResetGoogleSignIn();
        signIn['signInSilently'] = () => user;
        signIn[stuck] = () => Completer<Object?>().future;
        debugDefaultTargetPlatformOverride = platform;
        await expectLater(
          CloudBackupService.listDriveBackups(),
          throwsA(isA<GDriveException>().having((e) => e.issue, 'issue', issue)),
          reason: '$platform $stuck',
        );
      }
    });

    test('授权被撤销后重新登录会真的弹出登录，而不是沿用旧账号', () async {
      files.failures['upload'] = [api(401)];
      expect(await upload(), isFalse);
      signInCalls.clear();
      expect(
          await CloudBackupService.signInGoogle(), GoogleSignInOutcome.success);
      expect(
        signInCalls.where((c) => c == 'signOut' || c == 'signIn'),
        ['signOut', 'signIn'],
      );
      expect(await CloudBackupService.gDriveIssue(), isNull);
    });
  });

  test('Google 卡住时 iCloud 照样成功，下一次也不受影响', () async {
    // 机器忙时写临时文件会超过 50 毫秒，iCloud 会被误算成超时
    CloudBackupService.uploadTimeout = const Duration(seconds: 1);
    SharedPreferences.setMockInitialValues({
      'cloud_gdrive_enabled': true,
      'cloud_icloud_enabled': true,
    });
    CloudBackupService.debugNativeICloudOverride = true;
    messenger.setMockMethodCallHandler(_backupStorage, (_) async => true);
    messenger.setMockMethodCallHandler(_iCloudPlugin, (_) async => []);
    addTearDown(() {
      CloudBackupService.debugNativeICloudOverride = null;
      messenger.setMockMethodCallHandler(_backupStorage, null);
      messenger.setMockMethodCallHandler(_iCloudPlugin, null);
    });
    CloudBackupService.debugResetGoogleSignIn();

    for (final name in ['a.pvbak', 'b.pvbak']) {
      expect(
        await CloudBackupService.upload(
          bytes,
          name,
          vaultId: 'aaaaaaaaaaaa',
          targets: {BackupTarget.iCloud, BackupTarget.googleDrive},
        ),
        {BackupTarget.iCloud},
      );
    }
    await finishHungUpload();
    expect(tempFiles(), isEmpty);
  });

  test('关掉一个云备份，不清掉另一个的失败记录', () async {
    for (final target in [BackupTarget.iCloud, BackupTarget.googleDrive]) {
      await BackupStatusStore.record(target, BackupTargetOutcome.failed);
    }
    await CloudBackupService.setICloudEnabled(false);
    expect(
      (await BackupStatusStore.read()).failing,
      [BackupTarget.googleDrive],
    );
  });
}
