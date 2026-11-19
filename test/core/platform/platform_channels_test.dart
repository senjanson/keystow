import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/platform/autofill_status_service.dart';
import 'package:password_vault/core/platform/screen_security_service.dart';

/// B3：截屏开关；B25：自动填充服务状态。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  group('ScreenSecurityService', () {
    late AppDatabase db;
    late List<MethodCall> calls;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      calls = [];
      ScreenSecurityService.debugIsSupportedOverride = true;
      messenger.setMockMethodCallHandler(ScreenSecurityService.channel,
          (call) async {
        calls.add(call);
        return null;
      });
    });

    tearDown(() async {
      ScreenSecurityService.debugIsSupportedOverride = null;
      messenger.setMockMethodCallHandler(ScreenSecurityService.channel, null);
      await db.close();
    });

    test('默认不允许截屏', () async {
      expect(await ScreenSecurityService.readAllowScreenshots(db), isFalse);
    });

    test('保存设置并立刻应用', () async {
      await ScreenSecurityService.setAllowScreenshots(db, true);

      expect(await ScreenSecurityService.readAllowScreenshots(db), isTrue);
      expect(calls.single.method, 'setSecure');
      expect(calls.single.arguments, {'secure': false});

      await ScreenSecurityService.setAllowScreenshots(db, false);
      expect(calls.last.arguments, {'secure': true});
    });

    test('applyUserSetting 按保存的设置应用', () async {
      await db.setSetting(ScreenSecurityService.settingKey, 'true');

      await ScreenSecurityService.applyUserSetting(db);

      expect(calls.single.arguments, {'secure': false});
    });

    test('原生调用失败不抛出', () async {
      messenger.setMockMethodCallHandler(ScreenSecurityService.channel,
          (call) async => throw PlatformException(code: 'x'));

      await ScreenSecurityService.apply(true);
    });

    test('不支持的平台不调原生', () async {
      ScreenSecurityService.debugIsSupportedOverride = false;

      await ScreenSecurityService.apply(true);

      expect(calls, isEmpty);
    });
  });

  group('AutofillStatusService', () {
    late List<MethodCall> calls;
    Object? isEnabledResult;

    setUp(() {
      calls = [];
      isEnabledResult = true;
      AutofillStatusService.debugIsSupportedOverride = true;
      messenger.setMockMethodCallHandler(AutofillStatusService.channel,
          (call) async {
        calls.add(call);
        if (call.method == 'isEnabled') {
          if (isEnabledResult is PlatformException) {
            throw isEnabledResult as PlatformException;
          }
          return isEnabledResult;
        }
        return true;
      });
    });

    tearDown(() {
      AutofillStatusService.debugIsSupportedOverride = null;
      messenger.setMockMethodCallHandler(AutofillStatusService.channel, null);
    });

    test('查询是否已启用', () async {
      expect(await AutofillStatusService.isEnabled(), isTrue);
      isEnabledResult = false;
      expect(await AutofillStatusService.isEnabled(), isFalse);
    });

    test('查询失败按未启用处理', () async {
      isEnabledResult = PlatformException(code: 'x');
      expect(await AutofillStatusService.isEnabled(), isFalse);
    });

    test('打开系统设置', () async {
      await AutofillStatusService.openSystemSettings();
      expect(calls.single.method, 'openSettings');
    });

    test('不支持的平台不调原生，按未启用处理', () async {
      AutofillStatusService.debugIsSupportedOverride = false;

      expect(await AutofillStatusService.isEnabled(), isFalse);
      await AutofillStatusService.openSystemSettings();
      expect(calls, isEmpty);
    });
  });
}
